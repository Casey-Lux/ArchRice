#!/usr/bin/env python3
"""Cambia el fondo de escritorio aleatoriamente usando feh."""

from pathlib import Path
import random
import shutil
import subprocess
import sys

WALLPAPER_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}


def main() -> int:
    feh = shutil.which("feh")
    if feh is None:
        print("wallpaper.py: feh no está instalado", file=sys.stderr)
        return 1

    wallpaper_dir = Path.home() / "wallpapers"
    if not wallpaper_dir.is_dir():
        print(f"wallpaper.py: no existe {wallpaper_dir}", file=sys.stderr)
        return 1

    candidates = sorted(
        path
        for path in wallpaper_dir.iterdir()
        if path.is_file() and path.suffix.lower() in WALLPAPER_EXTENSIONS
    )
    if not candidates:
        print(f"wallpaper.py: no hay imágenes en {wallpaper_dir}", file=sys.stderr)
        return 1

    subprocess.run([feh, "--bg-fill", str(random.choice(candidates))], check=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
