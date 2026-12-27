#!/usr/bin/env bash
# Recorrido guiado por las funciones de hypr-aurora.
#
# Abre las vistas principales del panel, el overview y la ayuda para mostrar
# cómo funciona el escritorio. No cambia la configuración ni el fondo.
set -u

AUTO=0
DELAY=4
NO_NOTIF=0

log()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }

usage() {
    cat <<'EOF'
Uso: ./demo-aurora.sh [opciones]

Muestra un recorrido por hypr-aurora: panel principal, Atajos, Ajustes, Temas,
Red/BT, Notificaciones, overview y ayuda. Al terminar deja todo cerrado.

Opciones:
  --auto         Avanza automáticamente sin pedir Enter
  --delay SEG    Segundos entre pasos en modo --auto (por defecto 4)
  --sin-notif    No envía la notificación de ejemplo
  -h, --help     Muestra esta ayuda
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --auto) AUTO=1; shift ;;
        --delay) DELAY="${2:-}"; [[ "$DELAY" =~ ^[0-9]+([.][0-9]+)?$ ]] || { echo "Delay no válido" >&2; exit 2; }; shift 2 ;;
        --delay=*) DELAY="${1#*=}"; shift ;;
        --sin-notif) NO_NOTIF=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Opción desconocida: $1" >&2; usage >&2; exit 2 ;;
    esac
done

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
        if [[ -S "$w" ]]; then export WAYLAND_DISPLAY="$(basename "$w")"; break; fi
    done
fi

for cmd in hyprctl hypr-panel hypr-overview hypr-ayuda; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Falta el comando $cmd. Instala hypr-aurora primero (./install.sh)." >&2
        exit 1
    fi
done
if ! timeout 5 hyprctl version >/dev/null 2>&1; then
    echo "Hyprland no responde. Ejecuta la demo desde dentro de la sesión Hyprland." >&2
    exit 1
fi

cerrar_vistas() {
    if [[ "$(hypr-panel status 2>/dev/null || echo false)" == "true" ]]; then
        hypr-panel close >/dev/null 2>&1 || true
    fi
    if [[ "$(hypr-overview status 2>/dev/null || echo false)" == "true" ]]; then
        hypr-overview close >/dev/null 2>&1 || true
    fi
    if [[ "$(hypr-ayuda status 2>/dev/null || echo false)" == "true" ]]; then
        hypr-ayuda close >/dev/null 2>&1 || true
    fi
}
trap 'cerrar_vistas; echo; echo "Demo finalizada. Vistas cerradas."' EXIT
trap 'exit 130' INT TERM

esperar() {
    if [[ $AUTO -eq 1 || ! -t 0 ]]; then
        sleep "$DELAY"
    else
        read -r -p "    Pulsa Enter para continuar…" _ || true
    fi
}

paso() {
    printf '\n\033[1;35m▸ %s\033[0m\n' "$1"
    printf '  %s\n' "$2"
    [[ -n "${3:-}" ]] && printf '  \033[2m%s\033[0m\n' "$3"
}

mostrar_info() {
    if command -v hypr-wallpaper >/dev/null 2>&1; then
        hypr-wallpaper --list 2>/dev/null | python3 -c '
import json, os, sys
try:
    d = json.load(sys.stdin)
except Exception:
    raise SystemExit
fondos = d.get("fondos") or []
fondo = os.path.basename(d.get("actual") or "—")
tema = d.get("tema") or {}
rot = d.get("rotacion") or {}
print("Fondos disponibles: %d · fondo actual: %s" % (len(fondos), fondo))
print("Tema: paleta=%s · esquema=%s · modo=%s" % (tema.get("paleta", "—"), tema.get("esquema", "—"), tema.get("modo", "—")))
print("Rotación: %s · cada %s min" % ("activada" if rot.get("activo") else "desactivada", rot.get("minutos", "—")))
' 2>/dev/null || true
    fi
}

printf '\033[1m=== Demo de hypr-aurora ===\033[0m\n'
echo "Recorrido guiado por el escritorio. No se cambiará tu configuración."
echo "Atajos clave: SUPER+ALT+D panel · SUPER+ALT+R menú de apps · SUPER+Tab overview · F1 ayuda"
[[ $AUTO -eq 1 ]] && echo "Modo automático: ${DELAY}s por paso."
esperar

# 1. Panel principal
paso "Panel de control" \
    "Audio (salida maestra, micrófono y apps), brillo, acciones rápidas y estado del sistema." \
    "También puedes abrirlo con SUPER+ALT+D; se cierra con Esc o clic fuera."
hypr-panel open >/dev/null 2>&1 || true
sleep 0.4
esperar

# 2. Atajos
paso "Atajos de teclado" \
    "138 acciones editables; las que ya tienen combinación asignada se ven resaltadas en color." \
    "Puedes cambiar una tecla o crear atajos nuevos para aplicaciones y acciones."
hypr-panel atajos >/dev/null 2>&1 || true
sleep 0.3
esperar

# 3. Ajustes
paso "Ajustes del escritorio" \
    "Márgenes, bordes, blur, sombras, opacidades, animaciones, layout, teclado, fuente y escala." \
    "Cada cambio se aplica al instante y se guarda en ajustes_usuario.lua."
hypr-panel ajustes >/dev/null 2>&1 || true
sleep 0.3
esperar

# 4. Temas
paso "Temas y fondos" \
    "Miniaturas, importar fondos propios, rotación automática y paleta automática o temas famosos." \
    "Con paleta Automática, al cambiar el fondo también cambian los colores de todo el escritorio."
mostrar_info
hypr-panel temas >/dev/null 2>&1 || true
sleep 0.3
esperar

# 5. Red y Bluetooth
paso "Red y Bluetooth" \
    "Wi-Fi con contraseña, conexiones Ethernet/VPN, Bluetooth y emparejamiento de dispositivos." \
    "Si no hay adaptador, la vista lo indica y deja disponibles las conexiones por cable."
hypr-panel red >/dev/null 2>&1 || true
sleep 0.3
esperar

# 6. Notificaciones
if [[ $NO_NOTIF -eq 0 ]] && command -v notify-send >/dev/null 2>&1; then
    notify-send -a hypr-aurora -t 4000 "hypr-aurora" "Notificación de ejemplo: también queda en el historial" >/dev/null 2>&1 || true
fi
paso "Notificaciones" \
    "Las notificaciones aparecen con mako y se guardan en el historial (hasta 100)." \
    "En Waybar, el icono 󰋚 abre esta vista; clic derecho descarta las visibles."
hypr-panel notificaciones >/dev/null 2>&1 || true
sleep 0.4
esperar

hypr-panel close >/dev/null 2>&1 || true
sleep 0.3

# 7. Overview
paso "Overview de espacios" \
    "Tarjetas con los espacios y sus ventanas; pulsa una para ir a ella." \
    "Se abre con SUPER+Tab."
hypr-overview open >/dev/null 2>&1 || true
sleep 0.4
esperar
hypr-overview close >/dev/null 2>&1 || true
sleep 0.3

# 8. Ayuda
paso "Ayuda integrada" \
    "Chuleta de atajos, ratón, capturas, grabación, temas y consejos de uso." \
    "Se abre con F1 o SUPER+F1 y se desplaza con la rueda."
hypr-ayuda open >/dev/null 2>&1 || true
sleep 0.4
esperar
hypr-ayuda close >/dev/null 2>&1 || true

printf '\n\033[1;32m¡Recorrido terminado!\033[0m\n'
cat <<'EOF'
Más información:
  - Ayuda dentro del escritorio: F1 / SUPER+F1
  - Guías en el repo: docs/instalacion.md · docs/uso-paso-a-paso.md · docs/guia-uso.md
  - Verificación completa: ./verificar-instalacion.sh
EOF
