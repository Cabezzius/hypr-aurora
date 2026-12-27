#!/usr/bin/env python3
"""Utilidades compartidas por los scripts de Hyprland (menús wofi, avisos, diálogos)."""

from __future__ import annotations

import importlib.machinery
import importlib.util
import shutil
import subprocess
from pathlib import Path

HOME = Path.home()
_MENU_MOD = None


def _menu_mod():
    """Carga hyprlauncher-menu para reutilizar su wofi estilizado (iconos, foco, clic fuera)."""
    global _MENU_MOD
    if _MENU_MOD is None:
        ruta = HOME / ".local" / "bin" / "hyprlauncher-menu"
        loader = importlib.machinery.SourceFileLoader("hyprlauncher_menu_mod", str(ruta))
        spec = importlib.util.spec_from_loader(loader.name, loader)
        mod = importlib.util.module_from_spec(spec)
        loader.exec_module(mod)
        _MENU_MOD = mod
    return _MENU_MOD


def elegir(opciones: list[tuple[str, Path | None]], prompt: str = "Menú") -> str | None:
    """Muestra opciones (etiqueta, icono PNG/SVG o None) en wofi y devuelve la elegida."""
    try:
        return _menu_mod().elegir(opciones, prompt)
    except Exception:
        # Reserva mínima si hyprlauncher-menu fallase
        wofi = shutil.which("wofi")
        if not wofi:
            return None
        lineas = "\n".join(t for t, _ in opciones) + "\n"
        try:
            r = subprocess.run([wofi, "--dmenu", "--prompt", prompt], input=lineas,
                               capture_output=True, text=True, timeout=120)
        except (OSError, subprocess.SubprocessError):
            return None
        salida = r.stdout.strip()
        return salida.splitlines()[0] if salida else None


def notificar(titulo: str, mensaje: str = "", app: str = "Hyprland",
              reemplazar: str | None = None, expirar: int = 2500) -> None:
    """Envía una notificación por mako."""
    notify = shutil.which("notify-send")
    if not notify:
        return
    cmd = [notify, "-a", app, "-t", str(expirar)]
    if reemplazar:
        cmd += ["-h", f"string:x-canonical-private-synchronous:{reemplazar}"]
    cmd.append(titulo)
    if mensaje:
        cmd.append(mensaje)
    try:
        subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3)
    except (OSError, subprocess.SubprocessError):
        pass


def confirmar(titulo: str, texto: str) -> bool:
    """Pregunta Sí/No con zenity; devuelve True si se acepta."""
    zenity = shutil.which("zenity")
    if not zenity:
        return True
    try:
        r = subprocess.run([zenity, "--question", "--title", titulo, "--text", texto,
                            "--width", "380", "--ok-label", "Sí", "--cancel-label", "No"],
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120)
        return r.returncode == 0
    except (OSError, subprocess.SubprocessError):
        return False


def escalar(titulo: str, texto: str, valor: int, minimo: int = 0,
            maximo: int = 100, paso: int = 1) -> int | None:
    """Deslizador zenity; devuelve el entero elegido o None si se cancela."""
    zenity = shutil.which("zenity")
    if not zenity:
        return None
    try:
        r = subprocess.run([
            zenity, "--scale", "--title", titulo, "--text", texto,
            "--min-value", str(minimo), "--max-value", str(maximo),
            "--value", str(valor), "--step", str(paso), "--width", "380",
        ], capture_output=True, text=True, timeout=120)
    except (OSError, subprocess.SubprocessError):
        return None
    if r.returncode != 0:
        return None
    try:
        return int(float(r.stdout.strip()))
    except ValueError:
        return None


def barra(pct: int, ancho: int = 20) -> str:
    """Barra de progreso textual para notificaciones."""
    pct = max(0, min(150, int(round(pct))))
    llenos = max(0, min(ancho, round(ancho * min(pct, 100) / 100)))
    return "█" * llenos + "░" * (ancho - llenos)
