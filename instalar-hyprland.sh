#!/usr/bin/env bash
# Instalación completa de Hyprland + hypr-aurora en Arch Linux.
#
# Instala los paquetes necesarios, configura SDDM con autologin a Hyprland
# (opcional), ejecuta install.sh y deja el sistema listo para entrar en
# hypr-aurora. Pensado para ejecutarse como usuario normal con sudo desde una
# TTY de Arch Linux o desde una sesión existente.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

DRY_RUN=0
SKIP_UPDATE=0
USE_SDDM=1
AUTOLOGIN=1
START_SDDM=1
MONITOR_ARG=""
MODE_ARG=""

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; }

usage() {
    cat <<'EOF'
Uso: ./instalar-hyprland.sh [opciones]

Instala Hyprland, sus dependencias y la configuración de hypr-aurora en Arch Linux,
configura SDDM (con autologin a Hyprland) y ejecuta install.sh.

Opciones:
  --dry-run          Muestra el plan sin instalar ni modificar nada
  --skip-update      No ejecuta 'pacman -Syu' antes de instalar los paquetes
  --no-sddm          No instala/configura SDDM (solo paquetes + configuración)
  --no-autologin     Configura SDDM sin autologin (elige el usuario y sesión)
  --no-start         No inicia SDDM automáticamente desde la TTY
  --monitor NOMBRE   Monitor para hyprpaper/hyprlock (si no, se intenta detectar)
  --mode MODO        Modo del monitor para hyprland.lua (p. ej. 1920x1080@100)
  -h, --help         Muestra esta ayuda

Requisitos: Arch Linux, usuario normal con sudo, git (para clonar el repo) y
conexión a internet. Si partes de una TTY sin git:
  sudo pacman -S --needed git
  git clone https://github.com/Cabezzius/hypr-aurora.git
  cd hypr-aurora
  ./instalar-hyprland.sh
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) DRY_RUN=1; shift ;;
        --skip-update) SKIP_UPDATE=1; shift ;;
        --no-sddm) USE_SDDM=0; shift ;;
        --no-autologin) AUTOLOGIN=0; shift ;;
        --no-start) START_SDDM=0; shift ;;
        --monitor) MONITOR_ARG="${2:-}"; [[ -n "$MONITOR_ARG" ]] || { err "Falta el nombre del monitor"; exit 2; }; shift 2 ;;
        --monitor=*) MONITOR_ARG="${1#*=}"; shift ;;
        --mode) MODE_ARG="${2:-}"; [[ -n "$MODE_ARG" ]] || { err "Falta el modo del monitor"; exit 2; }; shift 2 ;;
        --mode=*) MODE_ARG="${1#*=}"; shift ;;
        -h|--help) usage; exit 0 ;;
        *) err "Opción desconocida: $1"; usage; exit 2 ;;
    esac
done

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    err "No ejecutes este script como root. Ejecútalo como tu usuario normal; pedirá sudo cuando haga falta."
    exit 1
fi
if [[ ! -f /etc/arch-release ]]; then
    err "Este instalador es para Arch Linux (no se encontró /etc/arch-release)."
    exit 1
fi
command -v pacman >/dev/null 2>&1 || { err "No se encontró pacman."; exit 1; }
if [[ $DRY_RUN -eq 0 ]]; then
    command -v sudo >/dev/null 2>&1 || { err "Falta sudo. Instálalo primero (por ejemplo desde root: pacman -S --needed sudo)."; exit 1; }
fi
if [[ ! -f "$REPO_DIR/install.sh" ]]; then
    err "No se encontró install.sh junto a este script (¿estás dentro del repositorio hypr-aurora?)."
    exit 1
fi

USUARIO="$(id -un)"
if [[ ! "$USUARIO" =~ ^[a-zA-Z_][a-zA-Z0-9_-]*$ ]]; then
    err "Nombre de usuario no válido: $USUARIO"
    exit 1
fi

# Paquetes base de Hyprland + hypr-aurora
PAQUETES=(
    git hyprland hyprpaper hypridle hyprlock hyprlauncher hyprpicker hyprshutdown
    hyprpolkitagent hyprcursor waybar wofi mako matugen quickshell
    kitty dolphin networkmanager network-manager-applet libnotify zenity
    grim slurp swappy wf-recorder wl-clipboard cliphist playerctl libpulse
    pipewire pipewire-pulse wireplumber
    ddcutil brightnessctl bluez bluez-utils bluedevil
    python python-gobject xdg-user-dirs
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji breeze
    gcc pkgconf gtk3
    sddm polkit
)

mostrar_cmd() {
    printf '    '
    printf '%q ' "$@"
    printf '\n'
}

ejecutar_sudo() {
    if [[ $DRY_RUN -eq 1 ]]; then
        mostrar_cmd sudo "$@"
    else
        sudo "$@"
    fi
}

# Si no estamos dentro de Hyprland, intentar detectar el monitor conectado por DRM
if [[ -z "$MONITOR_ARG" && -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    for estado in /sys/class/drm/card*-*/status; do
        [[ -f "$estado" ]] || continue
        if [[ "$(cat "$estado" 2>/dev/null || true)" == "connected" ]]; then
            base="${estado%/status}"
            nombre="${base##*/}"
            nombre="${nombre#*-}"
            if [[ -n "$nombre" ]]; then
                MONITOR_ARG="$nombre"
                log "Monitor detectado por DRM: $MONITOR_ARG"
                break
            fi
        fi
    done
    if [[ -z "$MONITOR_ARG" ]]; then
        warn "No se detectó ningún monitor conectado por DRM; se usará el valor por defecto de install.sh (puedes pasar --monitor)."
    fi
fi

log "Plan de instalación para el usuario $USUARIO"
log "Repositorio: $REPO_DIR"
if [[ $DRY_RUN -eq 1 ]]; then
    log "(dry-run) No se modificará nada"
fi

if [[ $SKIP_UPDATE -eq 0 ]]; then
    log "Actualizando el sistema (pacman -Syu)..."
    if [[ $DRY_RUN -eq 0 ]]; then
        if ! sudo pacman-key --list-keys >/dev/null 2>&1; then
            log "Inicializando el llavero de pacman..."
            sudo pacman-key --init
            sudo pacman-key --populate archlinux
        fi
    fi
    ejecutar_sudo pacman -Syu --noconfirm
else
    log "Saltando la actualización completa del sistema (--skip-update)"
fi

log "Instalando paquetes de Hyprland y hypr-aurora..."
ejecutar_sudo pacman -S --needed --noconfirm "${PAQUETES[@]}"

# Configuración de SDDM
if [[ $USE_SDDM -eq 1 ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
        log "(dry-run) Se configuraría SDDM como gestor de sesión ($( [[ $AUTOLOGIN -eq 1 ]] && echo "autologin a Hyprland para $USUARIO" || echo "sin autologin" ))"
    else
        if [[ ! -f /usr/share/wayland-sessions/hyprland.desktop ]]; then
            warn "No existe /usr/share/wayland-sessions/hyprland.desktop; no se configurará el autologin."
        else
            DM_ACTUAL=""
            if [[ -L /etc/systemd/system/display-manager.service ]]; then
                DM_ACTUAL="$(basename "$(readlink -f /etc/systemd/system/display-manager.service)")"
            fi
            if [[ -n "$DM_ACTUAL" && "$DM_ACTUAL" != "sddm.service" ]]; then
                warn "Ya hay otro gestor de sesión configurado ($DM_ACTUAL); no se sustituye. Elige la sesión Hyprland al iniciar sesión."
            else
                sudo systemctl enable sddm.service
                sudo systemctl set-default graphical.target
                if [[ $AUTOLOGIN -eq 1 ]]; then
                    sudo mkdir -p /etc/sddm.conf.d
                    printf '[Autologin]\nUser=%s\nSession=hyprland\nRelogin=true\n' "$USUARIO" \
                        | sudo tee /etc/sddm.conf.d/10-hypr-aurora-autologin.conf >/dev/null
                    sudo chmod 644 /etc/sddm.conf.d/10-hypr-aurora-autologin.conf
                    log "SDDM habilitado con autologin de $USUARIO a la sesión Hyprland."
                else
                    log "SDDM habilitado sin autologin; elige la sesión Hyprland al iniciar sesión."
                fi
            fi
        fi
    fi
fi

# Instalación de configuraciones, scripts, fondos y estilos
INSTALL_ARGS=()
[[ -n "$MONITOR_ARG" ]] && INSTALL_ARGS+=(--monitor "$MONITOR_ARG")
[[ -n "$MODE_ARG" ]] && INSTALL_ARGS+=(--mode "$MODE_ARG")
if [[ $DRY_RUN -eq 1 ]]; then
    INSTALL_ARGS+=(--dry-run)
fi
log "Ejecutando install.sh..."
( cd "$REPO_DIR" && ./install.sh "${INSTALL_ARGS[@]}" )

# Arrancar SDDM si estamos en una TTY (sin sesión gráfica) y no se pidió --no-start
if [[ $DRY_RUN -eq 0 && $USE_SDDM -eq 1 && $START_SDDM -eq 1 ]]; then
    SDDM_ACTIVO="$(systemctl is-active sddm.service 2>/dev/null || true)"
    if [[ "$SDDM_ACTIVO" != "active" && -z "${WAYLAND_DISPLAY:-}" && -z "${DISPLAY:-}" ]]; then
        log "Iniciando SDDM para entrar en Hyprland..."
        echo "    (La sesión gráfica de Hyprland se abrirá automáticamente si el autologin está activo)"
        sleep 1
        sudo systemctl start sddm.service || warn "No se pudo iniciar SDDM; ejecútalo a mano: sudo systemctl start sddm.service"
    fi
fi

if [[ $DRY_RUN -eq 1 ]]; then
    log "Simulación terminada. No se modificó nada."
else
    echo
    log "Hyprland + hypr-aurora instalados."
    cat <<EOF
    Si ya estás en Hyprland: cierra sesión y vuelve a entrar para aplicar todo.
    Si estabas en una TTY y SDDM no se inició: sudo systemctl start sddm.service
    Después, dentro de Hyprland, ejecuta:
      ./verificar-instalacion.sh    # comprueba que todo funciona
      ./demo-aurora.sh              # recorrido guiado por las funciones
EOF
fi
