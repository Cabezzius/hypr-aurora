#!/usr/bin/env bash
# Instalador de hyprland-dots: copia configs/scripts, sustituye @HOME@/@PICTURES@/@MONITOR@,
# hace copia de seguridad de lo existente y genera los colores/estilos con matugen.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
IGNORE_MISSING=0
MONITOR_ARG=""
MODE_ARG=""

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; }

usage() {
    cat <<'EOF'
Uso: ./install.sh [opciones]

Opciones:
  --dry-run          Muestra lo que haría sin copiar nada.
  --ignore-missing   Continúa aunque falten dependencias (se avisa).
  --monitor NOMBRE   Nombre del monitor para hyprpaper/hyprlock (p. ej. HDMI-A-1, DP-1).
                     Si no se indica, se intenta detectar con hyprctl.
  --mode MODO        Modo del monitor para hyprland.lua (p. ej. 1920x1080@100 o preferred).
                     Si no se indica, se detecta el modo activo o se usa preferred.
  -h, --help         Muestra esta ayuda.

Variables útiles:
  MONITOR=NOMBRE ./install.sh      Equivale a --monitor.
  HYPR_BRIGHTNESS_DISPLAY=N        Fuerza el número de display DDC/CI para hypr-brightness.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=1; shift ;;
        --ignore-missing) IGNORE_MISSING=1; shift ;;
        --monitor) MONITOR_ARG="${2:-}"; [[ -n "$MONITOR_ARG" ]] || { err "Falta el nombre del monitor"; exit 2; }; shift 2 ;;
        --monitor=*) MONITOR_ARG="${1#*=}"; shift ;;
        --mode) MODE_ARG="${2:-}"; [[ -n "$MODE_ARG" ]] || { err "Falta el modo del monitor"; exit 2; }; shift 2 ;;
        --mode=*) MODE_ARG="${1#*=}"; shift ;;
        -h|--help) usage; exit 0 ;;
        *) err "Opción desconocida: $1"; usage; exit 2 ;;
    esac
done

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    err "No ejecutes el instalador como root; debe instalarse en tu usuario."
    exit 1
fi

HOME="${HOME:?No se encontró HOME}"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config"
DATA_DIR="$HOME/.local/share"

# ---------- Dependencias ----------
declare -A REQ_CMDS=(
    [hyprctl]=hyprland [hyprpaper]=hyprpaper [hypridle]=hypridle [hyprlock]=hyprlock
    [hyprlauncher]=hyprlauncher [hyprpicker]=hyprpicker [hyprshutdown]=hyprshutdown
    [waybar]=waybar [wofi]=wofi [mako]=mako [matugen]=matugen [quickshell]=quickshell
    [notify-send]=libnotify [zenity]=zenity [kitty]=kitty [dolphin]=dolphin
    [grim]=grim [slurp]=slurp [swappy]=swappy [wf-recorder]=wf-recorder
    [wl-copy]=wl-clipboard [cliphist]=cliphist [playerctl]=playerctl [pactl]=libpulse
    [nmcli]=networkmanager [nm-applet]=network-manager-applet [python3]=python
    [xdg-user-dir]=xdg-user-dirs [gcc]=gcc [pkg-config]=pkgconf
)
declare -A OPT_CMDS=(
    [ddcutil]=ddcutil [brightnessctl]=brightnessctl [bluetoothctl]=bluez-utils
    [bluedevil-wizard]=bluedevil [nvidia-smi]=nvidia-utils
)

missing=()
for cmd in "${!REQ_CMDS[@]}"; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("${REQ_CMDS[$cmd]}")
done
if command -v python3 >/dev/null 2>&1 && ! python3 -c 'import gi' >/dev/null 2>&1; then
    missing+=("python-gobject")
fi
if [[ ! -e /usr/lib/systemd/user/hyprpolkitagent.service ]]; then
    missing+=("hyprpolkitagent")
fi
if [[ ${#missing[@]} -gt 0 ]]; then
    mapfile -t missing < <(printf '%s\n' "${missing[@]}" | sort -u)
    warn "Faltan dependencias obligatorias: ${missing[*]}"
    if command -v pacman >/dev/null 2>&1; then
        echo "    Instálalas con: sudo pacman -S --needed ${missing[*]}"
    fi
    if [[ $IGNORE_MISSING -eq 0 ]]; then
        err "Abortando. Usa --ignore-missing si quieres continuar igualmente."
        exit 1
    fi
fi
opt_faltan=()
for cmd in "${!OPT_CMDS[@]}"; do
    command -v "$cmd" >/dev/null 2>&1 || opt_faltan+=("${OPT_CMDS[$cmd]}")
done
if [[ ${#opt_faltan[@]} -gt 0 ]]; then
    mapfile -t opt_faltan < <(printf '%s\n' "${opt_faltan[@]}" | sort -u)
    log "Opcionales no instalados (se omiten sus funciones): ${opt_faltan[*]}"
fi
if command -v fc-match >/dev/null 2>&1 && ! fc-match "JetBrainsMono Nerd Font" 2>/dev/null | grep -qi "JetBrainsMono"; then
    warn "No parece estar ttf-jetbrains-mono-nerd instalada; los iconos Nerd Font no se verán bien."
fi

# ---------- Directorios XDG / monitor ----------
PICS_DIR="${XDG_PICTURES_DIR:-}"
if [[ -z "$PICS_DIR" ]] && command -v xdg-user-dir >/dev/null 2>&1; then
    PICS_DIR="$(xdg-user-dir PICTURES 2>/dev/null || true)"
fi
if [[ -z "$PICS_DIR" || "$PICS_DIR" == "$HOME" ]]; then
    if [[ -d "$HOME/Pictures" ]]; then PICS_DIR="$HOME/Pictures"; else PICS_DIR="$HOME/Imágenes"; fi
fi

MONITOR="${MONITOR_ARG:-${MONITOR:-}}"
if [[ -z "$MONITOR" ]]; then
    if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" && -n "${XDG_RUNTIME_DIR:-}" ]]; then
        MONITOR="$(hyprctl -j monitors 2>/dev/null | python3 -c 'import json,sys
try:
    m=json.load(sys.stdin)
    print(next((x.get("name","") for x in m if x.get("focused")), m[0].get("name","") if m else ""))
except Exception:
    pass' 2>/dev/null || true)"
    fi
    MONITOR="${MONITOR:-HDMI-A-1}"
fi
if [[ ! "$MONITOR" =~ ^[A-Za-z0-9._:-]+$ ]]; then
    err "Nombre de monitor no válido: $MONITOR"
    exit 2
fi
log "Monitor para hyprpaper/hyprlock: $MONITOR"
MODE="${MODE_ARG:-${MODE:-}}"
if [[ -z "$MODE" ]]; then
    if command -v hyprctl >/dev/null 2>&1 && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" && -n "${XDG_RUNTIME_DIR:-}" ]]; then
        MODE="$(hyprctl -j monitors 2>/dev/null | python3 -c 'import json,sys
try:
    m=json.load(sys.stdin)
    x=next((x for x in m if x.get("focused")), m[0] if m else None)
    if x and x.get("width") and x.get("height"):
        hz=round(float(x.get("refreshRate") or x.get("refresh") or 60))
        print(str(x["width"]) + "x" + str(x["height"]) + "@" + str(hz))
except Exception:
    pass' 2>/dev/null || true)"
    fi
    MODE="${MODE:-preferred}"
fi
if [[ ! "$MODE" =~ ^[A-Za-z0-9._@x-]+$ ]]; then
    err "Modo de monitor no válido: $MODE"
    exit 2
fi
log "Modo de monitor para hyprland.lua: $MODE"
log "Carpeta de imágenes: $PICS_DIR"
if [[ -z "$MONITOR_ARG" && -z "${MONITOR:-}" && "$MONITOR" == "HDMI-A-1" ]] && [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    warn "No se pudo detectar el monitor (Hyprland no está en ejecución); se usa HDMI-A-1. Usa --monitor si no coincide."
fi

# ---------- Backup ----------
TS="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DATA_DIR/hyprland-dots-backup-$TS"
if [[ $DRY_RUN -eq 1 ]]; then
    log "(dry-run) Se haría copia de seguridad en $BACKUP"
else
    mkdir -p "$BACKUP/config" "$BACKUP/bin"
    chmod 700 "$BACKUP"
    for d in hypr waybar wofi mako matugen quickshell; do
        if [[ -e "$CONFIG_DIR/$d" ]]; then
            cp -a "$CONFIG_DIR/$d" "$BACKUP/config/$d"
        fi
    done
    shopt -s nullglob
    for f in "$BIN_DIR"/hypr*; do
        [[ -f "$f" ]] && cp -a "$f" "$BACKUP/bin/$(basename "$f")"
    done
    shopt -u nullglob
    log "Copia de seguridad guardada en: $BACKUP"
fi

# ---------- Funciones de copia ----------
render_file() {
    local src="$1" dst="$2" mode="${3:-644}"
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '    (dry-run) %s -> %s\n' "${src#"$REPO_DIR"/}" "${dst#"$HOME"/}"
        return 0
    fi
    mkdir -p "$(dirname "$dst")"
    python3 - "$src" "$dst" "$HOME" "$PICS_DIR" "$MONITOR" "$MODE" <<'PY'
import sys
src, dst, home, pics, monitor, mode = sys.argv[1:7]
txt = open(src, encoding="utf-8").read()
txt = txt.replace("@HOME@", home).replace("@PICTURES@", pics).replace("@MONITOR@", monitor).replace("@MODE@", mode)
open(dst, "w", encoding="utf-8").write(txt)
PY
    chmod "$mode" "$dst"
}

copy_file() {
    local src="$1" dst="$2" mode="${3:-644}"
    if [[ $DRY_RUN -eq 1 ]]; then
        printf '    (dry-run) %s -> %s\n' "${src#"$REPO_DIR"/}" "${dst#"$HOME"/}"
        return 0
    fi
    mkdir -p "$(dirname "$dst")"
    install -m "$mode" "$src" "$dst"
}

# ---------- Configs de Hyprland y apps ----------
log "Instalando configuraciones..."
render_file "$REPO_DIR/config/hypr/hyprland.lua"    "$CONFIG_DIR/hypr/hyprland.lua"    644
render_file "$REPO_DIR/config/hypr/hypridle.conf"   "$CONFIG_DIR/hypr/hypridle.conf"   644
render_file "$REPO_DIR/config/hypr/hyprlock.conf"   "$CONFIG_DIR/hypr/hyprlock.conf"   644
render_file "$REPO_DIR/config/hypr/hyprpaper.conf"  "$CONFIG_DIR/hypr/hyprpaper.conf"  644
copy_file   "$REPO_DIR/config/hypr/hyprlauncher.conf" "$CONFIG_DIR/hypr/hyprlauncher.conf" 644
if [[ -f "$CONFIG_DIR/hypr/atajos_usuario.lua" ]]; then
    log "Se conserva tu archivo de atajos personalizados: ~/.config/hypr/atajos_usuario.lua"
else
    copy_file "$REPO_DIR/config/hypr/atajos_usuario.lua" "$CONFIG_DIR/hypr/atajos_usuario.lua" 644
fi
if [[ -f "$CONFIG_DIR/hypr/atajos_custom.lua" ]]; then
    log "Se conservan tus atajos nuevos (aplicaciones/comandos): ~/.config/hypr/atajos_custom.lua"
else
    copy_file "$REPO_DIR/config/hypr/atajos_custom.lua" "$CONFIG_DIR/hypr/atajos_custom.lua" 644
fi
if [[ -f "$CONFIG_DIR/hypr/ajustes_usuario.lua" ]]; then
    log "Se conservan tus ajustes visuales y de teclado: ~/.config/hypr/ajustes_usuario.lua"
else
    copy_file "$REPO_DIR/config/hypr/ajustes_usuario.lua" "$CONFIG_DIR/hypr/ajustes_usuario.lua" 644
fi
if [[ -f "$CONFIG_DIR/hypr/tema_usuario.json" ]]; then
    log "Se conserva tu tema (fondo, esquema, modo y contraste): ~/.config/hypr/tema_usuario.json"
else
    copy_file "$REPO_DIR/config/hypr/tema_usuario.json" "$CONFIG_DIR/hypr/tema_usuario.json" 644
fi
if [[ -f "$CONFIG_DIR/hypr/barra_usuario.json" ]]; then
    log "Se conserva tu configuración de la barra: ~/.config/hypr/barra_usuario.json"
else
    copy_file "$REPO_DIR/config/hypr/barra_usuario.json" "$CONFIG_DIR/hypr/barra_usuario.json" 644
fi
render_file "$REPO_DIR/config/waybar/config.jsonc"  "$CONFIG_DIR/waybar/config.jsonc"  644
render_file "$REPO_DIR/config/wofi/hypr-menu.conf"  "$CONFIG_DIR/wofi/hypr-menu.conf"  644
render_file "$REPO_DIR/config/matugen/config.toml"  "$CONFIG_DIR/matugen/config.toml"  644
render_file "$REPO_DIR/config/quickshell/overview/shell.qml" "$CONFIG_DIR/quickshell/overview/shell.qml" 644
render_file "$REPO_DIR/config/quickshell/panel/shell.qml" "$CONFIG_DIR/quickshell/panel/shell.qml" 644
copy_file   "$REPO_DIR/config/quickshell/panel/Deslizador.qml" "$CONFIG_DIR/quickshell/panel/Deslizador.qml" 644
copy_file   "$REPO_DIR/config/quickshell/panel/GraficaLinea.qml" "$CONFIG_DIR/quickshell/panel/GraficaLinea.qml" 644
render_file "$REPO_DIR/config/quickshell/ayuda/shell.qml" "$CONFIG_DIR/quickshell/ayuda/shell.qml" 644
render_file "$REPO_DIR/config/quickshell/bienvenida/shell.qml" "$CONFIG_DIR/quickshell/bienvenida/shell.qml" 644
render_file "$REPO_DIR/config/quickshell/vista-previa/shell.qml" "$CONFIG_DIR/quickshell/vista-previa/shell.qml" 644

if [[ -d "$REPO_DIR/config/matugen/templates" ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
        echo "    (dry-run) config/matugen/templates/* -> .config/matugen/templates/"
    else
        mkdir -p "$CONFIG_DIR/matugen/templates"
        cp -a "$REPO_DIR/config/matugen/templates/." "$CONFIG_DIR/matugen/templates/"
    fi
fi

# ---------- Scripts ----------
log "Instalando scripts en $BIN_DIR..."
shopt -s nullglob
for src in "$REPO_DIR"/bin/*; do
    [[ -f "$src" ]] || continue
    copy_file "$src" "$BIN_DIR/$(basename "$src")" 755
done
shopt -u nullglob
if [[ $DRY_RUN -eq 0 && -x "$BIN_DIR/hypr-barra" ]]; then
    "$BIN_DIR/hypr-barra" --sync --no-reload >/dev/null 2>&1 || true
fi

# ---------- Extensión de wofi: rueda mueve la selección y clic activa ----------
WOFI_SCROLL_SRC="$REPO_DIR/src/wofi-scroll.c"
if [[ -f "$WOFI_SCROLL_SRC" ]]; then
    log "Compilando extensión de rueda/clic para wofi..."
    if [[ $DRY_RUN -eq 1 ]]; then
        echo "    (dry-run) src/wofi-scroll.c -> $BIN_DIR/hypr-wofi-scroll.so"
    elif command -v gcc >/dev/null 2>&1 && command -v pkg-config >/dev/null 2>&1 && pkg-config --exists gtk+-3.0; then
        read -r -a GTK_CFLAGS <<< "$(pkg-config --cflags gtk+-3.0)"
        read -r -a GTK_LIBS <<< "$(pkg-config --libs gtk+-3.0)"
        if gcc -O2 -fstack-protector-strong -D_FORTIFY_SOURCE=2 -shared -fPIC \
                -Wl,-z,relro -Wl,-z,now \
                -o "$BIN_DIR/hypr-wofi-scroll.so" "$WOFI_SCROLL_SRC" \
                "${GTK_CFLAGS[@]}" "${GTK_LIBS[@]}" -ldl; then
            chmod 755 "$BIN_DIR/hypr-wofi-scroll.so"
        else
            warn "No se pudo compilar hypr-wofi-scroll.so; wofi conservará su comportamiento normal."
        fi
    else
        warn "Falta gcc, pkg-config o las cabeceras de GTK3; instala gcc pkgconf gtk3 para la extensión de wofi."
    fi
fi

# ---------- Módulo CFFI de Waybar: espacios con vista previa al pasar ----------
ESPACIOS_SRC="$REPO_DIR/src/waybar-espacios.c"
ESPACIOS_SO="$CONFIG_DIR/waybar/cffi/waybar-espacios.so"
if [[ -f "$ESPACIOS_SRC" ]]; then
    log "Compilando módulo de espacios para Waybar..."
    if [[ $DRY_RUN -eq 1 ]]; then
        echo "    (dry-run) src/waybar-espacios.c -> .config/waybar/cffi/waybar-espacios.so"
    elif command -v gcc >/dev/null 2>&1 && command -v pkg-config >/dev/null 2>&1 && pkg-config --exists gtk+-3.0; then
        mkdir -p "$(dirname "$ESPACIOS_SO")"
        read -r -a GTK_CFLAGS <<< "$(pkg-config --cflags gtk+-3.0)"
        read -r -a GTK_LIBS <<< "$(pkg-config --libs gtk+-3.0)"
        if gcc -O2 -Wall -Wextra -fstack-protector-strong -D_FORTIFY_SOURCE=2 -shared -fPIC \
                -Wl,-z,relro -Wl,-z,now \
                -o "$ESPACIOS_SO" "$ESPACIOS_SRC" \
                "${GTK_CFLAGS[@]}" "${GTK_LIBS[@]}"; then
            chmod 755 "$ESPACIOS_SO"
        else
            warn "No se pudo compilar waybar-espacios.so; los espacios de Waybar no estarán disponibles."
        fi
    else
        warn "Falta gcc, pkg-config o las cabeceras de GTK3; instala gcc pkgconf gtk3 para el módulo de espacios de Waybar."
    fi
fi

# ---------- Fondos libres de ejemplo ----------
log "Instalando fondos libres de ejemplo en $PICS_DIR/fondos..."
WP_DIR="$PICS_DIR/fondos"
WP_DST=""
WALLS_INSTALADOS=0
shopt -s nullglob
for WP_SRC in "$REPO_DIR"/assets/wallpapers/fondo-*; do
    [[ -f "$WP_SRC" ]] || continue
    WALLS_INSTALADOS=$((WALLS_INSTALADOS + 1))
    WP_DST="$WP_DIR/$(basename "$WP_SRC")"
    if [[ -e "$WP_DST" ]]; then
        log "El fondo ya existe, no se sobrescribe: $WP_DST"
    elif [[ $DRY_RUN -eq 1 ]]; then
        log "Se copiaría el fondo libre $(basename "$WP_SRC") en $WP_DST"
    else
        mkdir -p "$WP_DIR"
        install -m 644 "$WP_SRC" "$WP_DST"
        log "Copiado fondo libre: $(basename "$WP_SRC")"
    fi
done
shopt -u nullglob
if [[ $WALLS_INSTALADOS -eq 0 ]]; then
    warn "No hay fondos en $REPO_DIR/assets/wallpapers; asegúrate de que existe el fondo indicado en hyprpaper.conf"
fi
# El tema inicial debe generarse desde el mismo fondo que muestra hyprpaper
WP_ACTIVO="$WP_DIR/fondo-aurora.png"
if [[ $DRY_RUN -eq 0 && -f "$CONFIG_DIR/hypr/hyprpaper.conf" ]]; then
    ruta_conf="$(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' "$CONFIG_DIR/hypr/hyprpaper.conf" 2>/dev/null | head -n1)"
    if [[ -n "$ruta_conf" && -f "$ruta_conf" ]]; then
        WP_ACTIVO="$ruta_conf"
    fi
fi

# ---------- Servicios de usuario para la sesión Hyprland ----------
log "Configurando servicios de usuario (hyprland-session.target.wants)..."
WANTS_DIR="$CONFIG_DIR/systemd/user/hyprland-session.target.wants"
if [[ $DRY_RUN -eq 1 ]]; then
    echo "    (dry-run) enlazar waybar, mako, hyprpaper, hypridle y hyprpolkitagent en $WANTS_DIR"
else
    mkdir -p "$WANTS_DIR"
    for unit in hypridle hyprpaper hyprpolkitagent mako waybar; do
        src="/usr/lib/systemd/user/$unit.service"
        if [[ -e "$src" ]]; then
            ln -sfn "$src" "$WANTS_DIR/$unit.service"
        else
            warn "No existe $src; se omite el enlace de $unit"
        fi
    done
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user daemon-reload >/dev/null 2>&1 || true
    fi
fi

# ---------- Tema con matugen ----------
if [[ $DRY_RUN -eq 1 ]]; then
    if [[ -n "$WP_ACTIVO" ]]; then
        log "(dry-run) Se generaría el tema con matugen a partir de $WP_ACTIVO"
    else
        warn "(dry-run) No hay fondos que instalar para ejecutar matugen"
    fi
else
    if command -v matugen >/dev/null 2>&1 && [[ -f "$WP_ACTIVO" ]]; then
        log "Generando estilos con el tema guardado desde $WP_ACTIVO..."
        if ! "$BIN_DIR/hypr-wallpaper" --regenerar-colores "$WP_ACTIVO" --json >/dev/null 2>&1; then
            warn "No se pudo regenerar con el tema guardado; usando matugen por defecto."
            if ! matugen image "$WP_ACTIVO" --prefer saturation --mode dark --config "$CONFIG_DIR/matugen/config.toml" --quiet; then
                warn "matugen falló; revisa la salida anterior y ejecútalo a mano."
            fi
        fi
    else
        warn "No se ejecutó matugen (falta matugen o el fondo). Genera los estilos a mano."
    fi

    faltan_gen=0
    for f in \
        "$CONFIG_DIR/waybar/style.css" \
        "$CONFIG_DIR/wofi/hypr-menu.css" \
        "$CONFIG_DIR/mako/config" \
        "$CONFIG_DIR/hypr/colores.lua" \
        "$CONFIG_DIR/hypr/hyprlock-colores.conf" \
        "$CONFIG_DIR/quickshell/overview/Colores.js" \
        "$CONFIG_DIR/quickshell/panel/Colores.js" \
        "$CONFIG_DIR/quickshell/ayuda/Colores.js" \
        "$CONFIG_DIR/quickshell/bienvenida/Colores.js" \
        "$CONFIG_DIR/quickshell/vista-previa/Colores.js"; do
        if [[ ! -f "$f" ]]; then
            warn "No se generó: $f"
            faltan_gen=1
        fi
    done
    if [[ $faltan_gen -eq 0 ]]; then
        log "Estilos generados correctamente."
    fi
fi

# ---------- Fin ----------
echo
log "Instalación completada."
if [[ $DRY_RUN -eq 1 ]]; then
    echo "    (modo dry-run: no se modificó nada)"
else
    cat <<EOF
    Backup:      $BACKUP
    Configs:     $CONFIG_DIR/{hypr,waybar,wofi,mako,matugen,quickshell}
    Scripts:     $BIN_DIR/hypr*
    Fondo:       $WP_ACTIVO

Siguientes pasos:
  1) Cierra sesión y vuelve a entrar en Hyprland (recomendado): así arrancan
     todos los servicios, paneles y autostart nuevos. Si prefieres no salir,
     ejecuta 'hyprctl reload' y:
     'systemctl --user restart waybar mako hypridle hyprpaper hyprpolkitagent'
     (hyprlauncher, nm-applet y el historial del portapapeles necesitan una
     sesión nueva).
  2) Prueba: SUPER+Tab (overview), SUPER+ALT+D (panel), F1 o SUPER+F1 (ayuda).
  3) Al entrar por primera vez verás la ventana de bienvenida; puedes reabrirla
     cuando quieras con 'hypr-bienvenida' (o 'hypr-bienvenida --reset').
  4) Si el brillo DDC/CI no funciona en tu monitor, indica el display con
     HYPR_BRIGHTNESS_DISPLAY=N (ver 'ddcutil detect --brief').
EOF
fi
