#!/usr/bin/env bash
# Restaura la configuración previa desde la copia de seguridad creada por install.sh.
set -euo pipefail

HOME="${HOME:?No se encontró HOME}"
CONFIG_DIR="$HOME/.config"
BIN_DIR="$HOME/.local/bin"
DATA_DIR="$HOME/.local/share"
BACKUP="${1:-}"

if [[ -z "$BACKUP" ]]; then
    BACKUP="$(ls -dt "$HOME"/.local/share/hyprland-dots-backup-* 2>/dev/null | head -n1 || true)"
fi

if [[ -z "$BACKUP" || ! -d "$BACKUP" ]]; then
    echo "No se encontró ninguna copia de seguridad en ~/.local/share/hyprland-dots-backup-*." >&2
    echo "Uso: ./uninstall.sh [/ruta/a/hyprland-dots-backup-YYYYMMDD-HHMMSS]" >&2
    exit 1
fi

# Seguridad: la copia debe pertenecer a este usuario/HOME (evita restaurar backups de otro HOME)
EXPECTED_PREFIX="$DATA_DIR/hyprland-dots-backup-"
EXPECTED_PREFIX_REAL="$(realpath -m -- "$EXPECTED_PREFIX")"
BACKUP_REAL="$(realpath -m -- "$BACKUP")"
if [[ "$BACKUP_REAL" != "$EXPECTED_PREFIX_REAL"* || ! -d "$BACKUP_REAL" ]]; then
    echo "La copia indicada no está bajo $EXPECTED_PREFIX" >&2
    echo "Backup recibido: $BACKUP" >&2
    exit 1
fi
BACKUP="$BACKUP_REAL"

echo "Restaurando desde: $BACKUP"

# Detener y retirar el servicio de rotación de fondos creado por hypr-wallpaper
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user disable --now hypr-wallpaper-rotate.service >/dev/null 2>&1 || true
fi
rm -f "$CONFIG_DIR/systemd/user/hypr-wallpaper-rotate.service" \
      "$CONFIG_DIR/systemd/user/hyprland-session.target.wants/hypr-wallpaper-rotate.service"

if [[ -d "$BACKUP/config" && ! -L "$BACKUP/config" ]]; then
    for d in "$BACKUP"/config/*; do
        [[ -d "$d" && ! -L "$d" ]] || continue
        name="$(basename -- "$d")"
        case "$name" in ""|"."|".."|*/*) continue ;; esac
        rm -rf -- "$CONFIG_DIR/$name"
        cp -a -- "$d" "$CONFIG_DIR/$name"
        echo "  restaurado ~/.config/$name"
    done
fi

if [[ -d "$BACKUP/bin" && ! -L "$BACKUP/bin" ]]; then
    mkdir -p "$BIN_DIR"
    for f in "$BACKUP"/bin/*; do
        [[ -f "$f" && ! -L "$f" ]] || continue
        name="$(basename -- "$f")"
        case "$name" in ""|"."|".."|*/*) continue ;; esac
        cp -a -- "$f" "$BIN_DIR/$name"
        echo "  restaurado ~/.local/bin/$name"
    done
fi

echo
echo "Restauración completada. Recarga Hyprland o cierra sesión; los archivos"
echo "instalados que no existían antes (p. ej. scripts nuevos o quickshell/) pueden"
echo "eliminarse a mano si no estaban en tu backup."
