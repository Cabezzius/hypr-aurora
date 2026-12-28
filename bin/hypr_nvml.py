#!/usr/bin/env python3
"""Lectura rápida de la GPU NVIDIA para hypr-aurora.

Usa NVML mediante ctypes (menos de 1 ms por consulta) y recurre a
nvidia-smi si la biblioteca o la tarjeta no están disponibles.
Devuelve un diccionario con: name, util, temp, mem_used, mem_total,
power, power_limit, clock_sm, clock_mem y pstate.
"""

from __future__ import annotations

import ctypes
from ctypes import Structure, byref, c_uint, c_ulonglong, create_string_buffer


class _Utilizacion(Structure):
    _fields_ = [("gpu", c_uint), ("memory", c_uint)]


class _Memoria(Structure):
    _fields_ = [
        ("total", c_ulonglong),
        ("free", c_ulonglong),
        ("used", c_ulonglong),
    ]


def _leer_nvml() -> dict:
    try:
        lib = ctypes.CDLL("libnvidia-ml.so.1")
        if lib.nvmlInit_v2() != 0:
            return {}
        cantidad = c_uint(0)
        if lib.nvmlDeviceGetCount_v2(byref(cantidad)) != 0 or cantidad.value < 1:
            lib.nvmlShutdown()
            return {}
        handle = ctypes.c_void_p()
        if lib.nvmlDeviceGetHandleByIndex_v2(0, byref(handle)) != 0:
            lib.nvmlShutdown()
            return {}

        nombre_buf = create_string_buffer(96)
        lib.nvmlDeviceGetName(handle, nombre_buf, 96)
        nombre = nombre_buf.value.decode(errors="ignore").strip()

        util = _Utilizacion()
        temp = c_uint(0)
        mem = _Memoria()
        potencia = c_uint(0)
        limite = c_uint(0)
        reloj_sm = c_uint(0)
        reloj_mem = c_uint(0)
        pstate = c_uint(0)

        if lib.nvmlDeviceGetUtilizationRates(handle, byref(util)) != 0:
            lib.nvmlShutdown()
            return {}
        if lib.nvmlDeviceGetTemperature(handle, 0, byref(temp)) != 0:
            lib.nvmlShutdown()
            return {}
        if lib.nvmlDeviceGetMemoryInfo(handle, byref(mem)) != 0:
            lib.nvmlShutdown()
            return {}
        lib.nvmlDeviceGetPowerUsage(handle, byref(potencia))
        lib.nvmlDeviceGetPowerManagementLimit(handle, byref(limite))
        lib.nvmlDeviceGetClockInfo(handle, 1, byref(reloj_sm))
        lib.nvmlDeviceGetClockInfo(handle, 2, byref(reloj_mem))
        lib.nvmlDeviceGetPerformanceState(handle, byref(pstate))
        lib.nvmlShutdown()

        return {
            "name": nombre or "GPU NVIDIA",
            "util": int(util.gpu),
            "temp": int(temp.value),
            "mem_used": int(mem.used // 1048576),
            "mem_total": int(mem.total // 1048576),
            "power": round(potencia.value / 1000.0, 1),
            "power_limit": round(limite.value / 1000.0, 1),
            "clock_sm": int(reloj_sm.value),
            "clock_mem": int(reloj_mem.value),
            "pstate": f"P{int(pstate.value)}",
        }
    except (OSError, AttributeError, ValueError):
        return {}


def _leer_smi() -> dict:
    import shutil
    import subprocess

    nvsmi = shutil.which("nvidia-smi")
    if not nvsmi:
        return {}
    campos = (
        "name,utilization.gpu,temperature.gpu,memory.used,memory.total,"
        "power.draw,power.limit,clocks.sm,clocks.mem,pstate"
    )
    try:
        r = subprocess.run(
            [nvsmi, f"--query-gpu={campos}", "--format=csv,noheader,nounits"],
            capture_output=True, text=True, timeout=3,
        )
    except (OSError, subprocess.SubprocessError):
        return {}
    if r.returncode != 0 or not r.stdout.strip():
        return {}
    v = [x.strip() for x in r.stdout.splitlines()[0].split(",")]
    try:
        nombre, util, temp, mused, mtotal, pw, plim, sm, memclk, pstate = v[:10]
        return {
            "name": nombre,
            "util": int(float(util)),
            "temp": int(float(temp)),
            "mem_used": int(float(mused)),
            "mem_total": int(float(mtotal)),
            "power": round(float(pw), 1),
            "power_limit": round(float(plim), 1),
            "clock_sm": int(float(sm)),
            "clock_mem": int(float(memclk)),
            "pstate": pstate,
        }
    except (ValueError, IndexError):
        return {}


def leer_gpu() -> dict:
    """Devuelve las métricas de la primera GPU NVIDIA o un diccionario vacío."""
    datos = _leer_nvml()
    if datos:
        return datos
    return _leer_smi()
