"""Builds the game's icon: assets/icon/icon.png (window and taskbar) and icon.ico (the .exe).

If the final art assets/game/ui/app_icon.png exists (1024x1024, see assets/game/ui/TODO.md) it is
used; otherwise a TEMPORARY icon is drawn: a water drop over the sacred rock on a plum disc.
Run from the project root: python tools/art/make_icon.py
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
FINAL = ROOT / "assets/game/ui/app_icon.png"
OUT = ROOT / "assets/icon"


def temporary_icon(size: int = 1024) -> Image.Image:
    s = size / 256
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse((8 * s, 8 * s, 248 * s, 248 * s), fill=(48, 26, 52, 255))
    d.ellipse((8 * s, 8 * s, 248 * s, 248 * s), outline=(240, 144, 78, 255), width=int(6 * s))
    # the split rock
    d.polygon([(58 * s, 206 * s), (96 * s, 120 * s), (122 * s, 112 * s), (124 * s, 206 * s)], fill=(26, 18, 38, 255))
    d.polygon([(132 * s, 206 * s), (134 * s, 112 * s), (160 * s, 120 * s), (198 * s, 206 * s)], fill=(26, 18, 38, 255))
    # the drop, with a soft glow
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((88 * s, 70 * s, 168 * s, 190 * s), fill=(127, 240, 226, 120))
    img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(14 * s)))
    d = ImageDraw.Draw(img)
    d.polygon([(128 * s, 46 * s), (152 * s, 104 * s), (104 * s, 104 * s)], fill=(127, 240, 226, 255))
    d.ellipse((102 * s, 86 * s, 154 * s, 160 * s), fill=(127, 240, 226, 255))
    d.ellipse((114 * s, 104 * s, 126 * s, 124 * s), fill=(235, 255, 252, 255))
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    source = Image.open(FINAL).convert("RGBA") if FINAL.exists() else temporary_icon()
    source.resize((256, 256), Image.LANCZOS).save(OUT / "icon.png", optimize=True)
    source.save(OUT / "icon.ico", sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    print("wrote assets/icon/icon.png and icon.ico from", "final art" if FINAL.exists() else "the TEMPORARY drawing")


if __name__ == "__main__":
    main()
