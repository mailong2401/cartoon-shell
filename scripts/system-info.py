"""Return fastfetch-compatible system information, with a Linux stdlib fallback."""

import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys


def read(path, default=""):
    try:
        return Path(path).read_text().strip()
    except OSError:
        return default


def collect():
    try:
        release = platform.freedesktop_os_release()
    except OSError:
        release = {}
    cpu_blocks = read("/proc/cpuinfo").split("\n\n")
    cpus = [dict(line.split(":", 1) for line in block.splitlines() if ":" in line) for block in cpu_blocks if block]
    cpus = [{key.strip(): value.strip() for key, value in cpu.items()} for cpu in cpus]
    cpu = cpus[0] if cpus else {}
    physical = {(entry.get("physical id", "0"), entry.get("core id", str(index))) for index, entry in enumerate(cpus)}
    memory = {}
    for line in read("/proc/meminfo").splitlines():
        key, value = line.split(":", 1)
        memory[key] = int(value.split()[0]) * 1024
    disk = shutil.disk_usage("/")
    return [
        {"type": "OS", "result": {"prettyName": release.get("PRETTY_NAME", platform.system()), "version": release.get("VERSION_ID", "")}},
        {"type": "Kernel", "result": {"release": platform.release(), "architecture": platform.machine()}},
        {"type": "Uptime", "result": {"uptime": float(read("/proc/uptime", "0").split()[0]) * 1000}},
        {"type": "Host", "result": {"vendor": read("/sys/class/dmi/id/sys_vendor"), "family": read("/sys/class/dmi/id/product_name")}},
        {"type": "CPU", "result": {"cpu": cpu.get("model name", platform.machine()), "cores": {"physical": len(physical) or os.cpu_count(), "logical": os.cpu_count()}, "frequency": {"base": float(cpu.get("cpu MHz", "0"))}}},
        {"type": "Memory", "result": {"total": memory.get("MemTotal", 0), "used": memory.get("MemTotal", 0) - memory.get("MemAvailable", 0)}},
        {"type": "Disk", "result": [{"mountpoint": "/", "bytes": {"total": disk.total, "used": disk.used, "available": disk.free}}]},
        {"type": "WM", "result": {"prettyName": os.environ.get("XDG_CURRENT_DESKTOP", "Wayland")}},
        {"type": "Shell", "result": {"prettyName": Path(os.environ.get("SHELL", "/bin/sh")).name}},
    ]


if __name__ == "__main__":
    fastfetch = shutil.which("fastfetch")
    if fastfetch:
        result = subprocess.run([fastfetch, "--format", "json"], capture_output=True, text=True)
        if result.returncode == 0:
            try:
                json.loads(result.stdout)
                sys.stdout.write(result.stdout)
                sys.exit(0)
            except ValueError:
                pass
    print(json.dumps(collect()))
