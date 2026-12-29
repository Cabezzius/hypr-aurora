#!/usr/bin/env bash
# Verificación posterior a la instalación de hypr-aurora.
# Comprueba entorno, comandos, archivos, configuración de Hyprland, atajos,
# servicios, Quickshell, autostart y utilidades del escritorio.
set -u

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PASS=0
WARN=0
FAIL=0

if [[ -t 1 ]]; then
    C_OK=$'\033[1;32m'; C_WARN=$'\033[1;33m'; C_FAIL=$'\033[1;31m'; C_OFF=$'\033[0m'
else
    C_OK=""; C_WARN=""; C_FAIL=""; C_OFF=""
fi

ok()   { PASS=$((PASS + 1)); printf '%s  PASS%s %s\n' "$C_OK" "$C_OFF" "$*"; }
warn() { WARN=$((WARN + 1)); printf '%s  WARN%s %s\n' "$C_WARN" "$C_OFF" "$*"; }
bad()  { FAIL=$((FAIL + 1)); printf '%s  FAIL%s %s\n' "$C_FAIL" "$C_OFF" "$*"; }
seccion() { printf '\n\033[1m== %s ==\033[0m\n' "$*"; }

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export PATH="$HOME/.local/bin:$PATH"
if [[ -z "${DBUS_SESSION_BUS_ADDRESS:-}" && -S "$XDG_RUNTIME_DIR/bus" ]]; then
    export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
fi
if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    firma="$(ls -dt "$XDG_RUNTIME_DIR"/hypr/*/ 2>/dev/null | head -n1 | xargs -r basename)"
    [[ -n "$firma" ]] && export HYPRLAND_INSTANCE_SIGNATURE="$firma"
fi
if [[ -z "${WAYLAND_DISPLAY:-}" ]]; then
    for w in "$XDG_RUNTIME_DIR"/wayland-*; do
        if [[ -S "$w" ]]; then
            export WAYLAND_DISPLAY="$(basename "$w")"
            break
        fi
    done
fi

seccion "Sistema y sesión Hyprland"
if [[ -f /etc/arch-release ]]; then
    ok "Arch Linux detectado"
else
    warn "No se encontró /etc/arch-release (¿no es Arch Linux?)"
fi

if command -v hyprctl >/dev/null 2>&1; then
    if timeout 5 hyprctl version >"$TMP/hyprver" 2>&1; then
        ok "Hyprland en ejecución: $(head -n1 "$TMP/hyprver")"
    else
        bad "Hyprland no responde (¿estás dentro de una sesión Hyprland?): $(head -n1 "$TMP/hyprver")"
    fi
    if timeout 5 hyprctl monitors >"$TMP/monitors" 2>&1 && grep -q "Monitor " "$TMP/monitors"; then
        ok "Monitor(es) detectado(s): $(grep -m1 '^Monitor ' "$TMP/monitors" | sed 's/^Monitor //')"
    else
        bad "No se pudo consultar el monitor con hyprctl"
    fi
else
    bad "No se encontró hyprctl"
fi

seccion "Comandos y scripts"
REQ_CMDS=(
    hyprctl hyprpaper hypridle hyprlock hyprlauncher hyprpicker hyprshutdown
    waybar wofi mako matugen qs notify-send zenity kitty dolphin grim slurp
    swappy wf-recorder wl-copy cliphist playerctl pactl nmcli nm-applet
    python3 xdg-user-dir gcc pkg-config
)
faltan=()
for c in "${REQ_CMDS[@]}"; do
    command -v "$c" >/dev/null 2>&1 || faltan+=("$c")
done
if [[ ${#faltan[@]} -eq 0 ]]; then
    ok "Todos los comandos necesarios están instalados"
else
    bad "Faltan comandos: ${faltan[*]}"
fi
if [[ -e /usr/lib/systemd/user/hyprpolkitagent.service ]]; then
    ok "Unidad hyprpolkitagent instalada"
else
    bad "No existe /usr/lib/systemd/user/hyprpolkitagent.service"
fi

REQ_SCRIPTS=(
    hypr-bienvenida hypr-panel hypr-overview hypr-ayuda hypr-wallpaper hypr-atajos hypr-ajustes
    hypr-mixer hypr-red-bt hypr-notificaciones hyprlauncher-menu
    hypr-window-manager hypr-screenshot hypr-record hypr-dnd hypr-idle
    hypr-steam-guard hypr-apagar-pantalla
    hypr-brightness hypr-gpu-info hypr-mic-status hypr-network-menu
    hypr-session-menu hypr-panel-data hypr-rendimiento hypr-perfil-auto hypr-barra
    hypr-espacios hypr-vista-previa
    hypr_ui.py hypr_nvml.py
)
faltan=()
for s in "${REQ_SCRIPTS[@]}"; do
    [[ -x "$HOME/.local/bin/$s" ]] || faltan+=("$s")
done
if [[ ${#faltan[@]} -eq 0 ]]; then
    ok "Scripts de hypr-aurora instalados en ~/.local/bin"
else
    bad "Faltan scripts ejecutables en ~/.local/bin: ${faltan[*]}"
fi
if [[ -f "$HOME/.local/bin/hypr-wofi-scroll.so" ]]; then
    ok "Extensión de rueda/clic para wofi compilada"
else
    warn "No existe ~/.local/bin/hypr-wofi-scroll.so; wofi funcionará sin rueda/clic extendidos"
fi
if [[ -f "$HOME/.config/waybar/cffi/waybar-espacios.so" ]]; then
    ok "Módulo CFFI de espacios para Waybar compilado"
else
    bad "No existe ~/.config/waybar/cffi/waybar-espacios.so (ejecuta ./install.sh)"
fi

seccion "Archivos y tema"
REQ_FILES=(
    hypr/hyprland.lua hypr/hyprpaper.conf hypr/hyprlock.conf hypr/hypridle.conf
    hypr/atajos_usuario.lua hypr/atajos_custom.lua hypr/ajustes_usuario.lua
    hypr/tema_usuario.json hypr/colores.lua hypr/hyprlock-colores.conf
    hypr/barra_usuario.json
    waybar/config.jsonc waybar/style.css wofi/hypr-menu.conf wofi/hypr-menu.css
    mako/config matugen/config.toml
    quickshell/overview/shell.qml quickshell/overview/Colores.js
    quickshell/panel/shell.qml quickshell/panel/Colores.js quickshell/panel/GraficaLinea.qml
    quickshell/ayuda/shell.qml quickshell/ayuda/Colores.js
    quickshell/bienvenida/shell.qml quickshell/bienvenida/Colores.js
    quickshell/vista-previa/shell.qml quickshell/vista-previa/Colores.js
    waybar/cffi/waybar-espacios.so
)
faltan=()
for f in "${REQ_FILES[@]}"; do
    [[ -s "$HOME/.config/$f" ]] || faltan+=("$f")
done
if [[ ${#faltan[@]} -eq 0 ]]; then
    ok "Configuraciones y archivos generados por matugen presentes"
else
    bad "Faltan o están vacíos: ${faltan[*]}"
fi

if [[ -f "$HOME/.config/hypr/hyprlock.conf" ]] && grep -q '^source = ' "$HOME/.config/hypr/hyprlock.conf" \
   && [[ -f "$HOME/.config/hypr/hyprlock-colores.conf" ]] \
   && grep -q '\$color_primary' "$HOME/.config/hypr/hyprlock-colores.conf"; then
    ok "hyprlock carga los colores del tema desde hyprlock-colores.conf"
else
    bad "hyprlock no está usando los colores generados por matugen"
fi

WP_CONF="$HOME/.config/hypr/hyprpaper.conf"
if [[ -f "$WP_CONF" ]]; then
    WP_PATH="$(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' "$WP_CONF" | head -n1)"
    WP_MON="$(sed -n 's/^[[:space:]]*monitor[[:space:]]*=[[:space:]]*//p' "$WP_CONF" | head -n1)"
    if [[ -n "$WP_PATH" && -f "$WP_PATH" ]]; then
        ok "Fondo configurado existe: $WP_PATH"
    else
        bad "El fondo configurado en hyprpaper.conf no existe: ${WP_PATH:-<vacío>}"
    fi
    if command -v hyprctl >/dev/null 2>&1 && timeout 5 hyprctl -j monitors >"$TMP/mon.json" 2>/dev/null; then
        MON_REAL="$(python3 - "$TMP/mon.json" <<'PY'
import json, sys
try:
    mons = json.load(open(sys.argv[1]))
    m = next((x for x in mons if x.get("focused")), mons[0] if mons else {})
    print(m.get("name", ""))
except Exception:
    print("")
PY
)"
        if [[ -z "$MON_REAL" || -z "$WP_MON" || "$WP_MON" == "$MON_REAL" ]]; then
            ok "Monitor de hyprpaper.conf coincide con el activo (${WP_MON:-—})"
        else
            warn "hyprpaper.conf usa monitor '$WP_MON' pero el activo es '$MON_REAL'; ajusta el monitor o usa hypr-wallpaper --set"
        fi
    fi
fi

seccion "Configuración de Hyprland"
if command -v hyprctl >/dev/null 2>&1; then
    if timeout 5 hyprctl configerrors >"$TMP/cerr" 2>&1; then
        if [[ -z "$(tr -d '[:space:]' < "$TMP/cerr")" ]]; then
            ok "hyprctl configerrors: sin errores"
        else
            bad "Errores de configuración de Hyprland: $(head -n2 "$TMP/cerr" | tr '\n' ' ')"
        fi
    else
        bad "No se pudo ejecutar hyprctl configerrors"
    fi
    if timeout 5 hyprctl deprecated-config >"$TMP/dep" 2>&1; then
        if [[ -z "$(tr -d '[:space:]' < "$TMP/dep")" || "$(cat "$TMP/dep")" == *"all good"* ]]; then
            ok "Sin opciones obsoletas de Hyprland"
        else
            warn "Avisos de configuración obsoleta: $(head -n1 "$TMP/dep")"
        fi
    fi
fi

if timeout 8 hypr-atajos --list >"$TMP/atajos.json" 2>"$TMP/atajos.err"; then
    if python3 - "$TMP/atajos.json" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
raise SystemExit(0 if isinstance(d, list) and len(d) >= 100 else 1)
PY
    then
        n_atajos="$(python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1]))))' "$TMP/atajos.json")"
        ok "hypr-atajos: $n_atajos acciones registradas"
    else
        bad "hypr-atajos --list no devolvió una lista válida"
    fi
else
    bad "hypr-atajos --list falló: $(head -n1 "$TMP/atajos.err")"
fi

if command -v hyprctl >/dev/null 2>&1 && timeout 5 hyprctl binds -j >"$TMP/binds.json" 2>/dev/null; then
    if python3 - "$TMP/binds.json" >"$TMP/binds.txt" <<'PY'
import json, sys
try:
    b = json.load(open(sys.argv[1]))
except Exception:
    print("no se pudo leer hyprctl binds -j")
    raise SystemExit(1)
present = {(str(x.get("key", "")).lower(), x.get("modmask")) for x in b}
esperados = [
    ("f1", 0), ("f1", 64), ("tab", 64), ("d", 72), ("r", 72),
    ("w", 72), ("v", 72), ("l", 64),
]
faltan = [f"{k}" for k, mod in esperados if (k, mod) not in present]
if faltan:
    print(" ".join(faltan))
    raise SystemExit(1)
PY
    then
        ok "Atajos principales presentes (F1, overview, panel, launcher, fondos, mixer, bloqueo)"
    else
        warn "Algunos atajos por defecto no están asignados (pueden haberse personalizado): $(tr '\n' ' ' < "$TMP/binds.txt")"
    fi
fi

seccion "Servicios, paneles y autostart"
INACTIVOS=()
for u in waybar mako hypridle hyprpaper hyprpolkitagent; do
    estado="$(systemctl --user is-active "$u" 2>/dev/null || true)"
    [[ "$estado" == "active" ]] || INACTIVOS+=("$u(${estado:-desconocido})")
done
if [[ ${#INACTIVOS[@]} -eq 0 ]]; then
    ok "Servicios activos: waybar, mako, hypridle, hyprpaper, hyprpolkitagent"
else
    bad "Servicios inactivos: ${INACTIVOS[*]} (cierra sesión y vuelve a entrar o reinícialos con systemctl --user)"
fi

if command -v qs >/dev/null 2>&1; then
    timeout 8 qs list --all >"$TMP/qs.txt" 2>/dev/null || true
    ocultas=()
    for cfg in overview panel ayuda bienvenida; do
        if grep -q "quickshell/$cfg/shell.qml" "$TMP/qs.txt"; then
            if ! timeout 4 "hypr-$cfg" status 2>/dev/null | grep -qx true; then
                ocultas+=("$cfg")
            fi
        fi
    done
    if [[ ${#ocultas[@]} -eq 0 ]]; then
        ok "Quickshell bajo demanda: sin instancias ocultas (en reposo no queda ninguna)"
    else
        bad "Instancias Quickshell ocultas: ${ocultas[*]} (ejecuta hypr-<vista> --restart o ciérralas)"
    fi
else
    bad "No se encontró el comando qs (quickshell)"
fi

if timeout 5 hypr-panel status >/dev/null 2>&1; then
    ok "hypr-panel responde"
else
    bad "hypr-panel no responde"
fi

faltan_auto=()
pgrep -x hyprlauncher >/dev/null 2>&1 || faltan_auto+=("hyprlauncher")
pgrep -x nm-applet >/dev/null 2>&1 || faltan_auto+=("nm-applet")
pgrep -f '[w]l-paste --type .*cliphist' >/dev/null 2>&1 || faltan_auto+=("cliphist")
if [[ ${#faltan_auto[@]} -eq 0 ]]; then
    ok "Autostart activo: hyprlauncher, nm-applet y portapapeles (wl-paste + cliphist)"
else
    warn "Autostart no activo: ${faltan_auto[*]} (suele arrancar al cerrar sesión y volver a entrar)"
fi

seccion "Datos y utilidades"
if timeout 10 hypr-panel-data >"$TMP/datos.json" 2>"$TMP/datos.err"; then
    if python3 - "$TMP/datos.json" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
claves = ["audio", "cpu", "memory", "gpu", "network", "monitor", "wallpaper", "uptime"]
raise SystemExit(0 if all(k in d for k in claves) else 1)
PY
    then
        ok "hypr-panel-data genera el JSON de estado completo"
    else
        bad "hypr-panel-data no devolvió todas las claves esperadas"
    fi
else
    bad "hypr-panel-data falló: $(head -n1 "$TMP/datos.err")"
fi

if timeout 8 hypr-mixer --list >"$TMP/mixer.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert "sinks" in d and "sources" in d and "streams" in d' "$TMP/mixer.json" 2>/dev/null; then
    ok "hypr-mixer --list devuelve estado de audio válido"
else
    warn "hypr-mixer --list no devolvió JSON válido (¿PipeWire/PulseAudio?)"
fi

if timeout 8 hypr-wallpaper --list >"$TMP/wall.json" 2>/dev/null; then
    if python3 - "$TMP/wall.json" <<'PY'
import json, os, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
fondos = d.get("fondos") or []
actual = d.get("actual") or ""
raise SystemExit(0 if len(fondos) >= 1 and actual and os.path.isfile(actual) else 1)
PY
    then
        n_fondos="$(python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1])).get("fondos",[])))' "$TMP/wall.json")"
        ok "hypr-wallpaper: $n_fondos fondos disponibles y fondo actual válido"
    else
        bad "hypr-wallpaper --list no encuentra fondos o el fondo actual no existe"
    fi
else
    bad "hypr-wallpaper --list falló"
fi

if timeout 8 hypr-red-bt --list >"$TMP/red.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert "wifi" in d and "bluetooth" in d' "$TMP/red.json" 2>/dev/null; then
    ok "hypr-red-bt --list devuelve estado de red/Bluetooth válido"
else
    warn "hypr-red-bt --list no respondió (¿NetworkManager/BlueZ no están activos?)"
fi

if timeout 8 hypr-ajustes --list >"$TMP/ajustes.json" 2>/dev/null \
   && python3 - "$TMP/ajustes.json" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
perfiles = d.get("perfiles") or {}
esc = [p.get("id") for p in perfiles.get("escritorio", [])]
ent = [p.get("id") for p in perfiles.get("entrada", [])]
comb = [p.get("id") for p in perfiles.get("combinados", [])]
activo = d.get("perfil_activo") or {}
auto = d.get("auto") or {}
raise SystemExit(0 if {"rendimiento", "equilibrado", "bonito"} <= set(esc)
                 and {"touchpad", "raton", "teclado"} <= set(ent)
                 and {"clasico", "portatil", "foco"} <= set(comb)
                 and "escritorio" in activo and "entrada" in activo and "combinado" in activo
                 and "escritorio" in auto and "entrada" in auto else 1)
PY
then
    ok "hypr-ajustes --list incluye perfiles, combinaciones y modo automático"
else
    bad "hypr-ajustes --list no devolvió los perfiles esperados"
fi

if timeout 8 hypr-perfil-auto --status >"$TMP/auto.json" 2>/dev/null \
   && python3 - "$TMP/auto.json" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
estado = d.get("estado") or {}
auto = d.get("auto") or {}
raise SystemExit(0 if d.get("ok") and estado.get("energia") in ("bateria", "corriente")
                 and "touchpad" in estado and "escritorio" in auto and "entrada" in auto else 1)
PY
then
    ok "hypr-perfil-auto --status detecta energía y touchpad"
else
    bad "hypr-perfil-auto --status no devolvió el estado esperado"
fi

if timeout 8 hypr-steam-guard --status >"$TMP/steam-guard.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d.get("ok") and "vigilante" in d and "steam" in d and "inhibido" in d' "$TMP/steam-guard.json" 2>/dev/null; then
    ok "hypr-steam-guard --status informa del vigilante de Steam"
else
    bad "hypr-steam-guard --status falló"
fi

if timeout 8 hypr-barra --list >"$TMP/barra-config.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d.get("ok") and d.get("posicion") in ("top","bottom","left","right") and isinstance(d.get("grosor"), int) and isinstance(d.get("opacidad"), (int, float))' "$TMP/barra-config.json" 2>/dev/null; then
    ok "hypr-barra --list devuelve posición, grosor y opacidad válidos"
else
    bad "hypr-barra --list falló"
fi

if timeout 8 hypr-espacios --datos >"$TMP/espacios.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); ids={x.get("id") for x in d if isinstance(x, dict)}; assert isinstance(d, list) and {1,2,3,4,5} <= ids and all("flags" in x and "iconos" in x for x in d)' "$TMP/espacios.json" 2>/dev/null; then
    ok "hypr-espacios --datos devuelve los espacios 1–5 con iconos y clases"
else
    bad "hypr-espacios --datos no devolvió el estado esperado"
fi

if timeout 8 hypr-ajustes --list >"$TMP/ajustes.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); v=d.get("valores") or {}; assert "waybar_vistas_previas" in v and "overview_vistas_previas" in v' "$TMP/ajustes.json" 2>/dev/null; then
    ok "Ajustes de vista previa (overview y Waybar) presentes"
else
    bad "Faltan los ajustes de vista previa en hypr-ajustes --list"
fi

if timeout 8 hypr-ajustes --aplicar-colores >"$TMP/colores.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d.get("ok") is True' "$TMP/colores.json" 2>/dev/null; then
    ok "hypr-ajustes --aplicar-colores actualiza bordes sin recargar Hyprland"
else
    bad "hypr-ajustes --aplicar-colores falló"
fi

if grep -q 'layouts_espacios.lua' "$HOME/.config/hypr/hyprland.lua" 2>/dev/null \
   && grep -q -- '--aplicar-colores' "$HOME/.config/matugen/config.toml" 2>/dev/null; then
    ok "Layouts de espacios persistentes y hook de colores sin recarga completa"
else
    bad "Falta la persistencia de layouts o el hook --aplicar-colores"
fi

if timeout 8 hypr-wallpaper --list >"$TMP/paleta.json" 2>/dev/null \
   && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); r=d.get("roles_paleta") or []; c=(d.get("paleta_personalizada") or {}).get("colores") or {}; a=d.get("colores_actuales") or {}; assert len(r)==15 and len(c)==15 and len(a)==15 and isinstance(d.get("temas_personalizados"), list)' "$TMP/paleta.json" 2>/dev/null; then
    ok "hypr-wallpaper --list expone los 15 roles, la paleta personalizada y los temas guardados"
else
    bad "hypr-wallpaper --list no devolvió la paleta personalizada completa o los temas guardados"
fi

if timeout 8 hypr-rendimiento --datos >"$TMP/rend.json" 2>/dev/null \
   && python3 - "$TMP/rend.json" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
cpu, mem, gpu = d.get("cpu") or {}, d.get("memory") or {}, d.get("gpu") or {}
raise SystemExit(0 if "usage" in cpu and "pct" in mem and "temp" in cpu and isinstance(gpu, dict) else 1)
PY
then
    ok "hypr-rendimiento --datos devuelve métricas de CPU, memoria y GPU"
else
    bad "hypr-rendimiento --datos no devolvió las métricas esperadas"
fi

if timeout 8 hypr-bienvenida --datos >"$TMP/bienvenida.json" 2>/dev/null \
   && python3 - "$TMP/bienvenida.json" <<'PY'
import json, sys
try:
    d = json.load(open(sys.argv[1]))
except Exception:
    raise SystemExit(1)
claves = ["saludo", "usuario", "fecha", "resumen", "pasos", "tarjetas", "atajos", "consejo"]
raise SystemExit(0 if all(k in d for k in claves) and d.get("pasos") and d.get("tarjetas") and d.get("atajos") else 1)
PY
then
    ok "hypr-bienvenida --datos genera la bienvenida dinámica"
else
    bad "hypr-bienvenida --datos no devolvió los datos esperados"
fi

echo
if [[ $FAIL -eq 0 ]]; then
    printf '%sResultado:%s %d correctos, %d avisos, %d errores\n' "$C_OK" "$C_OFF" "$PASS" "$WARN" "$FAIL"
    echo "Instalación verificada correctamente."
    [[ $WARN -gt 0 ]] && echo "Revisa los avisos anteriores si quieres dejarlo perfecto."
    echo "Siguiente paso: ./demo-aurora.sh"
    exit 0
else
    printf '%sResultado:%s %d correctos, %d avisos, %d errores\n' "$C_FAIL" "$C_OFF" "$PASS" "$WARN" "$FAIL"
    echo "Hay errores que corregir. Revisa las líneas FAIL y, si acabas de instalar,"
    echo "cierra sesión y vuelve a entrar en Hyprland antes de repetir la verificación."
    exit 1
fi
