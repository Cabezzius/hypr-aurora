#!/usr/bin/env bash
# Restaura la configuración previa desde la copia de seguridad creada por install.sh.
set -euo pipefail

HOME="${HOME:?No se encontró HOME}"
CONFIG_DIR="$HOME/.config"
BIN_DIR="$HOME/.local/bin"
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
EXPECTED_PREFIX="$HOME/.local/share/hyprland-dots-backup-"
if [[ "$BACKUP" != "$EXPECTED_PREFIX"* ]]; then
    echo "La copia indicada no está bajo $EXPECTED_PREFIX" >&2
    echo "Backup recibido: $BACKUP" >&2
    exit 1
fi

echo "Restaurando desde: $BACKUP"

if [[ -d "$BACKUP/config" ]]; then
    for d in "$BACKUP"/config/*; do
        [[ -d "$d" ]] || continue
        name="$(basename "$d")"
        rm -rf "$CONFIG_DIR/$name"
        cp -a "$d" "$CONFIG_DIR/$name"
        echo "  restaurado ~/.config/$name"
    done
fi

if [[ -d "$BACKUP/bin" ]]; then
    mkdir -p "$BIN_DIR"
    for f in "$BACKUP"/bin/*; do
        [[ -f "$f" ]] || continue
        cp -a "$f" "$BIN_DIR/$(basename "$f")"
        echo "  restaurado ~/.local/bin/$(basename "$f")"
    done
fi

echo
echo "Restauración completada. Recarga Hyprland o cierra sesión; los archivos"
echo "instalados que no existían antes (p. ej. scripts nuevos o quickshell/) pueden"
echo "eliminarse a mano si no estaban en tu backup."
