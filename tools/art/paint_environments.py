"""Paints the TEMPORARY scenery for The Hidden Source: one environment per level theme.

Reference: assets/references/world-board/reference-board.webp (the user's world board). It shows
a sunlit jungle with a waterfall and mossy arches, a crimson savanna sunset with acacias, and a
moonlit night around a giant carved stone face. Level 2 uses the original painted V9 crimson
sunset plates (the user's favourite), with their distant waterfall painted dry. Board palette: navy #2D355B, red #9B2524,
ochre #CC742B, ivory #EEC698, teal #3E7184, dark #3B252A.

Themes, following the story (the waters of the world are drying up; the heroine climbs to the
sacred rock that hides their source):
  forest  Edge of the Forest   sunlit jungle, a distant waterfall, mossy arches, red flowers
  falls   The Dry Falls        the original painted crimson sunset (V9 plates), its fall run dry
  stone   Stone Giants         violet dusk, seated stone colossi and carved heads
  hollow  The Thorn Hollow     a dark gorge of thorn vines and glowing fungi
  source  The Sacred Rock      moonlit night, the great stone face, the last thin fall

Output, per theme, in assets/art/temp/env/<theme>/ (game slots, see AssetLibrary):
  far.png 1600x960, middle.png 1600x800, near.png 1600x800  tile horizontally without seams
  fg_1.png .. fg_3.png 480x320                               near silhouettes; base at y 200
  top.png 512x96 (row 36 is the walkable edge), face.png 256x256, ledge.png 512x48
and assets/art/temp/env/previews/<theme>.png, a 1280x720 composite of the layers as the game
places them at its reference camera. The preview is a mockup composed here, not engine pixels.

Deterministic: the same script gives the same pixels. Run from the project root:
  python tools/art/paint_environments.py [theme ...]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/art/temp/env"
SS = 2  # supersampling for anti-aliased shape edges

FAR = (1600, 960)
MIDDLE = (1600, 800)
NEAR = (1600, 800)
# Screen y of each layer's image top at the reference camera, and of the ground (world y 600).
LAYER_TOP = {"far": -200, "middle": -60, "near": -20}
GROUND_SCREEN = 540


# --- Colour and canvas -------------------------------------------------------------------------

def C(hex_code: str) -> np.ndarray:
    h = hex_code.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)], np.float32)


def mix(a: np.ndarray, b: np.ndarray, t: float) -> np.ndarray:
    return a * (1.0 - t) + b * t


class Canvas:
    """Straight-alpha RGBA float canvas that tiles horizontally."""

    def __init__(self, w: int, h: int):
        self.w, self.h = w, h
        self.rgb = np.zeros((h, w, 3), np.float32)
        self.a = np.zeros((h, w), np.float32)
        self.ys = np.arange(h, dtype=np.float32)[:, None]
        self.xs = np.arange(w, dtype=np.float32)[None, :]

    def over(self, mask: np.ndarray, colour) -> None:
        m = np.clip(mask, 0.0, 1.0)
        col = colour if isinstance(colour, np.ndarray) and colour.ndim == 3 else np.broadcast_to(colour, (self.h, self.w, 3))
        new_a = m + self.a * (1.0 - m)
        safe = np.maximum(new_a, 1e-6)[..., None]
        self.rgb = (col * m[..., None] + self.rgb * (self.a * (1.0 - m))[..., None]) / safe
        self.a = new_a

    def glow(self, mask: np.ndarray, colour: np.ndarray, strength: float = 1.0) -> None:
        """Brightens what is already there (screen blend) and adds a little alpha."""
        m = np.clip(mask * strength, 0.0, 1.0)[..., None]
        self.rgb = 1.0 - (1.0 - self.rgb) * (1.0 - colour * m)
        self.a = np.maximum(self.a, np.clip(mask * strength * 0.6, 0, 1))

    def vertical(self, stops: list[tuple[float, str]]) -> np.ndarray:
        """Colour field from (y fraction, colour) stops."""
        ys = self.ys[:, 0] / (self.h - 1)
        pos = [p for p, _ in stops]
        out = np.zeros((self.h, 3), np.float32)
        for ch in range(3):
            out[:, ch] = np.interp(ys, pos, [C(c)[ch] for _, c in stops])
        return np.broadcast_to(out[:, None, :], (self.h, self.w, 3)).copy()

    def image(self) -> Image.Image:
        rgba = np.dstack([np.clip(self.rgb, 0, 1), np.clip(self.a, 0, 1)])
        return Image.fromarray((rgba * 255 + 0.5).astype(np.uint8), "RGBA")


def wrap_blur(mask: np.ndarray, sigma: float) -> np.ndarray:
    if sigma <= 0:
        return mask
    return gaussian_filter(mask, sigma, mode=("nearest", "wrap"))


def periodic_noise(w: int, h: int, cell: float, seed: int, octaves: int = 3, stretch: tuple[float, float] = (1, 1)) -> np.ndarray:
    """Value noise in 0..1 that tiles horizontally across w."""
    rng = np.random.default_rng(seed)
    total = np.zeros((h, w), np.float32)
    amp, norm = 1.0, 0.0
    for o in range(octaves):
        size = cell / (2 ** o)
        gw = max(2, int(round(w / (size * stretch[0]))))
        gh = max(2, int(round(h / (size * stretch[1])))) + 1
        grid = rng.random((gh, gw)).astype(np.float32)
        tiled = np.tile(grid, (1, 3))
        img = Image.fromarray(tiled, "F").resize((w * 3, h), Image.BICUBIC)
        total += np.asarray(img)[:, w:2 * w] * amp
        norm += amp
        amp *= 0.5
    return np.clip(total / norm, 0, 1)


def periodic_noise_2d(size: int, cell: float, seed: int, octaves: int = 4) -> np.ndarray:
    """Value noise in 0..1 that tiles in both directions across a square of size."""
    rng = np.random.default_rng(seed)
    total = np.zeros((size, size), np.float32)
    amp, norm = 1.0, 0.0
    for o in range(octaves):
        g = max(2, int(round(size / (cell / (2 ** o)))))
        grid = np.tile(rng.random((g, g)).astype(np.float32), (3, 3))
        img = Image.fromarray(grid, "F").resize((size * 3, size * 3), Image.BICUBIC)
        total += np.asarray(img)[size:2 * size, size:2 * size] * amp
        norm += amp
        amp *= 0.5
    return np.clip(total / norm, 0, 1)


class Shapes:
    """Collects shapes and rasterizes them into one anti-aliased, horizontally wrapping mask."""

    def __init__(self, w: int, h: int, wrap: bool = True):
        self.w, self.h, self.wrap = w, h, wrap
        self.items: list[tuple] = []

    def poly(self, pts) -> "Shapes":
        self.items.append(("poly", [(float(x), float(y)) for x, y in pts]))
        return self

    def ellipse(self, cx, cy, rx, ry) -> "Shapes":
        self.items.append(("ellipse", (cx - rx, cy - ry, cx + rx, cy + ry)))
        return self

    def line(self, pts, width) -> "Shapes":
        self.items.append(("line", [(float(x), float(y)) for x, y in pts], width))
        return self

    def taper(self, pts, w0, w1) -> "Shapes":
        """A stroke along pts whose width goes from w0 to w1."""
        pts = [np.array(p, np.float32) for p in pts]
        left, right = [], []
        for i, p in enumerate(pts):
            a = pts[max(i - 1, 0)]
            b = pts[min(i + 1, len(pts) - 1)]
            d = b - a
            n = np.array([-d[1], d[0]]) / (np.linalg.norm(d) + 1e-6)
            wdt = (w0 + (w1 - w0) * i / max(1, len(pts) - 1)) * 0.5
            left.append(p + n * wdt)
            right.append(p - n * wdt)
        return self.poly(left + right[::-1])

    def mask(self) -> np.ndarray:
        img = Image.new("L", (self.w * SS, self.h * SS), 0)
        d = ImageDraw.Draw(img)
        offsets = (-self.w, 0, self.w) if self.wrap else (0,)
        for off in offsets:
            for item in self.items:
                if item[0] == "poly":
                    d.polygon([((x + off) * SS, y * SS) for x, y in item[1]], fill=255)
                elif item[0] == "ellipse":
                    x0, y0, x1, y1 = item[1]
                    d.ellipse(((x0 + off) * SS, y0 * SS, (x1 + off) * SS, y1 * SS), fill=255)
                else:
                    pts = [((x + off) * SS, y * SS) for x, y in item[1]]
                    d.line(pts, fill=255, width=max(1, int(item[2] * SS)), joint="curve")
                    r = item[2] * SS / 2
                    for x, y in (pts[0], pts[-1]):
                        d.ellipse((x - r, y - r, x + r, y + r), fill=255)
        img = img.resize((self.w, self.h), Image.LANCZOS)
        return np.asarray(img, np.float32) / 255.0


def bezier(p0, p1, p2, steps=16):
    out = []
    for i in range(steps + 1):
        t = i / steps
        out.append(((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
                    (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]))
    return out


def ridge_line(w: int, base: float, waves: list[tuple[int, float]], seed: int) -> np.ndarray:
    """A periodic skyline: base + sum of sines with integer cycles per tile."""
    rng = np.random.default_rng(seed)
    xs = np.arange(w, dtype=np.float32)
    y = np.full(w, base, np.float32)
    for cycles, amp in waves:
        y += amp * np.sin(2 * math.pi * cycles * xs / w + rng.uniform(0, 2 * math.pi))
    return y


def below(cv: Canvas, line: np.ndarray, soft: float = 1.0) -> np.ndarray:
    return np.clip((cv.ys - line[None, :]) / soft + 0.5, 0, 1)


def shade(cv: Canvas, base: np.ndarray, light: np.ndarray, mask: np.ndarray, offset: tuple[int, int], width: float) -> np.ndarray:
    """Colour field: base, with a lit rim where the mask's edge faces the light offset."""
    dx, dy = int(round(offset[0] * 0.5)), int(round(offset[1] * 0.5))
    shifted = np.roll(np.roll(mask, dy, axis=0), dx, axis=1)
    rim = np.clip(mask - shifted, 0, 1)
    rim = np.clip(wrap_blur(rim, width * 0.5) * 1.3, 0, 1)
    return mix(np.broadcast_to(base, (cv.h, cv.w, 3)), np.broadcast_to(light, (cv.h, cv.w, 3)), rim[..., None] * 0.7)


def texture(cv: Canvas, seed: int, amount: float = 0.08, cell: float = 90) -> None:
    """Painterly variation: soft blotches plus a faint horizontal brush grain."""
    blot = periodic_noise(cv.w, cv.h, cell, seed, 3)
    grain = periodic_noise(cv.w, cv.h, 26, seed + 1, 2, stretch=(4.0, 0.5))
    k = 1.0 + (blot - 0.5) * amount * 2 + (grain - 0.5) * amount * 0.4
    cv.rgb = np.clip(cv.rgb * k[..., None], 0, 1)


def stars(cv: Canvas, count: int, top: float, bottom: float, seed: int, colour: str = "#F4ECFF") -> None:
    rng = np.random.default_rng(seed)
    s = Shapes(cv.w, cv.h)
    big = Shapes(cv.w, cv.h)
    for _ in range(count):
        x, y = rng.uniform(0, cv.w), rng.uniform(top, bottom) ** 1.0
        r = rng.choice([0.7, 0.9, 1.1, 1.6], p=[0.45, 0.3, 0.17, 0.08])
        (big if r > 1.2 else s).ellipse(x, y, r, r)
    m = s.mask() * 0.75
    b = big.mask()
    cv.over(m, C(colour))
    cv.over(b, C(colour))
    cv.glow(wrap_blur(b, 3), C(colour), 0.5)


def sky_disc(cv: Canvas, cx, cy, r, colour, glow_colour, glow_r, glow_strength=0.9) -> None:
    m = Shapes(cv.w, cv.h).ellipse(cx, cy, r, r).mask()
    dx = np.abs(cv.xs - cx)
    dx = np.minimum(dx, cv.w - dx)   # wraps, so the halo has no seam at the tile edge
    halo = np.exp(-((dx ** 2 + (cv.ys - cy) ** 2) / (2 * glow_r ** 2)))
    cv.glow(halo.astype(np.float32), C(glow_colour), glow_strength)
    cv.over(m, C(colour))


def clouds(cv: Canvas, seed: int, n: int, y0: float, y1: float, colour: str, alpha: float, size=(160, 22), soft=6) -> None:
    rng = np.random.default_rng(seed)
    s = Shapes(cv.w, cv.h)
    for _ in range(n):
        x, y = rng.uniform(0, cv.w), rng.uniform(y0, y1)
        length = rng.uniform(0.6, 1.4) * size[0]
        for k in range(5):
            s.ellipse(x + rng.uniform(-0.5, 0.5) * length, y + rng.uniform(-0.4, 0.4) * size[1],
                      length * rng.uniform(0.3, 0.6), size[1] * rng.uniform(0.5, 1.0))
    cv.over(wrap_blur(s.mask(), soft) * alpha, C(colour))


# --- Motifs ------------------------------------------------------------------------------------

def jungle_tree(s: Shapes, canopy: Shapes, x, base, height, rng, lean=0.0, trunk_w=34) -> None:
    top = (x + lean * height, base - height)
    mid = (x + lean * height * 0.4 + rng.uniform(-20, 20), base - height * 0.5)
    s.taper(bezier((x, base + 40), mid, top, 12), trunk_w * 1.6, trunk_w * 0.55)
    # buttress roots
    for side in (-1, 1):
        s.poly([(x + side * trunk_w * 0.3, base - 60), (x + side * trunk_w * 2.0, base + 30), (x, base + 30)])
    for k in range(16):
        a = rng.uniform(0, 2 * math.pi)
        rr = rng.uniform(0.2, 1.0) * height * 0.34
        canopy.ellipse(top[0] + math.cos(a) * rr * 1.4, top[1] + math.sin(a) * rr * 0.55,
                       height * rng.uniform(0.09, 0.17), height * rng.uniform(0.07, 0.12))


def acacia(s: Shapes, x, base, height, rng) -> None:
    fork = (x + rng.uniform(-10, 10), base - height * 0.55)
    s.taper([(x, base + 30), (x + 4, base - height * 0.3), fork], 26, 14)
    crown = base - height
    spread = height * rng.uniform(0.9, 1.25)
    for side in (-1, 1):
        tip = (fork[0] + side * spread * 0.45, crown + 18)
        s.taper(bezier(fork, (fork[0] + side * spread * 0.18, fork[1] - height * 0.18), tip, 10), 13, 5)
    # flat umbrella crown, layered in three uneven slabs
    for k in range(3):
        cy = crown - k * 10 + rng.uniform(-4, 4)
        w = spread * (1.0 - k * 0.22)
        cx = fork[0] + rng.uniform(-0.08, 0.08) * spread
        pts = []
        for i in range(25):
            t = i / 24
            px = cx - w / 2 + w * t
            py = cy - math.sin(t * math.pi) * (16 + k * 4) + rng.uniform(-3, 3)
            pts.append((px, py))
        for i in range(25):
            t = 1 - i / 24
            px = cx - w / 2 + w * t
            py = cy + 10 + math.sin(t * math.pi) * 4 + rng.uniform(-5, 5)
            pts.append((px, py))
        s.poly(pts)


def arch_ruin(cv: Canvas, x, base, w, h, thickness, colour, light, shadow, moss, seed, haze=None, haze_t=0.0) -> None:
    s = Shapes(cv.w, cv.h)
    s.poly([(x, base), (x, base - h + w * 0.5), (x + w, base - h + w * 0.5), (x + w, base)])
    s.ellipse(x + w / 2, base - h + w * 0.5, w / 2, w / 2)
    hole = Shapes(cv.w, cv.h)
    iw = w - 2 * thickness
    hole.poly([(x + thickness, base + 2), (x + thickness, base - h + w * 0.5 + thickness * 0.3),
               (x + w - thickness, base - h + w * 0.5 + thickness * 0.3), (x + w - thickness, base + 2)])
    hole.ellipse(x + w / 2, base - h + w * 0.5 + thickness * 0.3, iw / 2, iw / 2)
    m = np.clip(s.mask() - hole.mask(), 0, 1)
    # broken stones: notch the crown
    rng = np.random.default_rng(seed)
    notch = Shapes(cv.w, cv.h)
    for _ in range(3):
        nx = x + rng.uniform(0.1, 0.9) * w
        notch.poly([(nx - 14, base - h - 30), (nx + 16, base - h - 30), (nx + 6, base - h + rng.uniform(10, 40))])
    m = np.clip(m - notch.mask(), 0, 1)
    col = shade(cv, colour, light, m, (6, 6), 3)
    side = np.clip((cv.xs - x) / max(1, w), 0, 1)
    col = mix(col, np.broadcast_to(shadow, col.shape), (side[..., None] * 0.35 * (m[..., None] > 0)))
    noise = periodic_noise(cv.w, cv.h, 40, seed + 5, 3)
    moss_m = np.clip((noise - 0.55) * 5, 0, 1) * np.clip((cv.ys - (base - h)) / h, 0, 1) ** 0.3
    col = mix(col, np.broadcast_to(moss, col.shape), moss_m[..., None] * 0.8)
    if haze is not None:
        col = mix(col, np.broadcast_to(haze, col.shape), haze_t)
    cv.over(m, col)
    # block seams
    seams = Shapes(cv.w, cv.h)
    for k in range(1, int(h / 46)):
        yy = base - k * 46
        seams.line([(x + 2, yy), (x + thickness - 2, yy)], 2).line([(x + w - thickness + 2, yy), (x + w - 2, yy)], 2)
    cv.over(seams.mask() * m * 0.45, shadow)


def stone_face(cv: Canvas, cx, top, h, stone, light, shadow, moss, seed, eyes_closed=True, haze=None, haze_t=0.0, rim_side=-1) -> np.ndarray:
    """A serene carved face, frontal, with long ears and a headband. Returns its mask."""
    w = h * 0.62
    head = Shapes(cv.w, cv.h)
    head.poly([(cx - w * 0.5, top + h * 0.18), (cx - w * 0.52, top + h * 0.55), (cx - w * 0.38, top + h * 0.86),
               (cx - w * 0.16, top + h * 0.99), (cx + w * 0.16, top + h * 0.99), (cx + w * 0.38, top + h * 0.86),
               (cx + w * 0.52, top + h * 0.55), (cx + w * 0.5, top + h * 0.18)])
    head.ellipse(cx, top + h * 0.2, w * 0.5, h * 0.2)
    # long ears
    for side in (-1, 1):
        head.ellipse(cx + side * w * 0.54, top + h * 0.48, w * 0.09, h * 0.2)
    m = head.mask()
    # lighting: lit from rim_side
    t = np.clip((cv.xs - (cx - w * 0.55)) / (w * 1.1), 0, 1)
    if rim_side > 0:
        t = 1 - t
    col = mix(np.broadcast_to(light, (cv.h, cv.w, 3)), np.broadcast_to(stone, (cv.h, cv.w, 3)), np.clip(t * 4.0, 0, 1)[..., None])
    col = mix(col, np.broadcast_to(shadow, col.shape), np.clip((t - 0.5) * 1.6, 0, 1)[..., None])
    noise = periodic_noise(cv.w, cv.h, 30, seed, 3)
    col = col * (0.9 + noise[..., None] * 0.2)
    if haze is not None:
        col = mix(col, np.broadcast_to(haze, col.shape), haze_t)
    cv.over(m, col)
    dark = mix(shadow, np.zeros(3, np.float32), 0.35)
    if haze is not None:
        dark = mix(dark, haze, haze_t * 0.8)
    f = Shapes(cv.w, cv.h)
    # headband
    band = Shapes(cv.w, cv.h).poly([(cx - w * 0.5, top + h * 0.2), (cx + w * 0.5, top + h * 0.2),
                                    (cx + w * 0.5, top + h * 0.27), (cx - w * 0.5, top + h * 0.27)])
    cv.over(band.mask() * m * 0.55, dark)
    for side in (-1, 1):
        ex = cx + side * w * 0.2
        ey = top + h * 0.43
        # brow arc
        f.line(bezier((ex - side * w * 0.16, ey - h * 0.035), (ex, ey - h * 0.09), (ex + side * w * 0.14, ey - h * 0.02), 10), max(2, h * 0.014))
        if eyes_closed:
            f.line(bezier((ex - w * 0.12, ey), (ex, ey + h * 0.03), (ex + w * 0.12, ey), 10), max(2, h * 0.016))
        else:
            f.ellipse(ex, ey, w * 0.09, h * 0.022)
        # cheek line
        f.line(bezier((ex + side * w * 0.05, ey + h * 0.1), (ex + side * w * 0.12, ey + h * 0.22), (ex + side * w * 0.06, ey + h * 0.33), 8), max(1.5, h * 0.008))
    # nose
    f.line(bezier((cx - w * 0.02, top + h * 0.42), (cx - w * 0.04, top + h * 0.56), (cx - w * 0.09, top + h * 0.64), 10), max(2, h * 0.012))
    f.line(bezier((cx - w * 0.09, top + h * 0.645), (cx, top + h * 0.675), (cx + w * 0.09, top + h * 0.645), 10), max(2, h * 0.012))
    # lips
    f.line(bezier((cx - w * 0.13, top + h * 0.77), (cx, top + h * 0.79), (cx + w * 0.13, top + h * 0.77), 10), max(2, h * 0.014))
    f.line(bezier((cx - w * 0.08, top + h * 0.82), (cx, top + h * 0.84), (cx + w * 0.08, top + h * 0.82), 10), max(1.5, h * 0.009))
    cv.over(f.mask() * m * 0.8, dark)
    # nose shadow plane
    plane = Shapes(cv.w, cv.h).poly([(cx + w * 0.0, top + h * 0.4), (cx + w * 0.07, top + h * 0.64), (cx - w * 0.02, top + h * 0.64)])
    cv.over(plane.mask() * 0.35, dark)
    # cracks and moss
    rng = np.random.default_rng(seed)
    cr = Shapes(cv.w, cv.h)
    for _ in range(4):
        x0, y0 = cx + rng.uniform(-0.4, 0.4) * w, top + rng.uniform(0.15, 0.9) * h
        pts = [(x0, y0)]
        for _ in range(5):
            x0 += rng.uniform(-14, 14) * h / 400
            y0 += rng.uniform(10, 26) * h / 400
            pts.append((x0, y0))
        cr.line(pts, max(1.2, h * 0.005))
    cv.over(cr.mask() * m * 0.55, dark)
    moss_n = periodic_noise(cv.w, cv.h, 26, seed + 9, 3)
    top_bias = np.clip(1.0 - (cv.ys - top) / (h * 0.5), 0, 1) + np.clip((cv.ys - top - h * 0.75) / (h * 0.3), 0, 1)
    moss_m = np.clip((moss_n - 0.5) * 4 * top_bias, 0, 1) * m
    mcol = moss if haze is None else mix(moss, haze, haze_t)
    cv.over(moss_m * 0.85, mcol)
    return m


def thorn_vine(s: Shapes, pts, w0, w1, rng, thorn=14, spacing=26) -> None:
    s.taper(pts, w0, w1)
    total = 0.0
    for i in range(1, len(pts)):
        a, b = np.array(pts[i - 1]), np.array(pts[i])
        seg = np.linalg.norm(b - a)
        d = (b - a) / (seg + 1e-6)
        n = np.array([-d[1], d[0]])
        k = 0.0
        while k < seg:
            if (total + k) % spacing < 1e-3 or k == 0:
                frac = (i - 1 + k / max(seg, 1)) / max(1, len(pts) - 1)
                wdt = (w0 + (w1 - w0) * frac) * 0.5
                side = 1 if rng.random() < 0.5 else -1
                p = a + d * k
                L = thorn * (0.6 + 0.6 * (1 - frac)) * rng.uniform(0.7, 1.2)
                base1 = p + n * side * wdt - d * 5
                base2 = p + n * side * wdt + d * 5
                tip = p + n * side * (wdt + L) + d * L * 0.5
                s.poly([tuple(base1), tuple(tip), tuple(base2)])
            k += spacing * rng.uniform(0.7, 1.3)
        total += seg


def glow_plants(cv: Canvas, xs_list, base, rng, stem: np.ndarray, bulb: str, glow: str, size=1.0) -> None:
    st = Shapes(cv.w, cv.h)
    bl = Shapes(cv.w, cv.h)
    for x in xs_list:
        for k in range(rng.integers(3, 6)):
            h = rng.uniform(40, 110) * size
            lean = rng.uniform(-30, 30) * size
            tip = (x + lean + rng.uniform(-10, 10), base - h)
            st.taper(bezier((x + rng.uniform(-8, 8), base + 10), (x + lean * 0.2, base - h * 0.6), tip, 8), 5 * size, 2 * size)
            bl.ellipse(tip[0], tip[1], rng.uniform(3, 5) * size, rng.uniform(4, 7) * size)
            # broad leaves
            for side in (-1, 1):
                lx = x + side * rng.uniform(8, 20) * size
                st.poly([(x, base + 6), (lx + side * 26 * size, base - rng.uniform(20, 45) * size), (lx, base + 6)])
    cv.over(st.mask(), stem)
    bm = bl.mask()
    cv.glow(np.clip(wrap_blur(bm, 16 * size) * 6, 0, 1), C(glow), 0.55)
    cv.glow(np.clip(wrap_blur(bm, 5 * size) * 3, 0, 1), C(glow), 0.8)
    cv.over(bm, mix(C(bulb), C(glow), 0.35))


def waterfall(cv: Canvas, x, top, bottom, w0, w1, seed, colours=("#E9FBFF", "#9DE3F0", "#5FB7D0"), glow=None, alpha=1.0) -> None:
    s = Shapes(cv.w, cv.h).poly([(x - w0 / 2, top), (x + w0 / 2, top), (x + w1 / 2, bottom), (x - w1 / 2, bottom)])
    m = s.mask()
    streak = periodic_noise(cv.w, cv.h, 60, seed, 3, stretch=(0.12, 3.0))
    col = np.where((streak > 0.55)[..., None], C(colours[0]), np.where((streak > 0.42)[..., None], C(colours[1]), C(colours[2])))
    if glow:
        cv.glow(wrap_blur(m, 18), C(glow), 0.45 * alpha)
    cv.over(m * alpha, col.astype(np.float32))
    mist = Shapes(cv.w, cv.h)
    rng = np.random.default_rng(seed)
    for _ in range(9):
        mist.ellipse(x + rng.uniform(-1, 1) * w1, bottom - rng.uniform(0, 30), w1 * rng.uniform(0.4, 0.9), rng.uniform(14, 30))
    cv.over(wrap_blur(mist.mask(), 10) * 0.75 * alpha, C(colours[0]))


def leaf(s: Shapes, base, angle, length, width) -> None:
    d = np.array([math.cos(angle), math.sin(angle)])
    n = np.array([-d[1], d[0]])
    b = np.array(base)
    pts = []
    for i in range(13):
        t = i / 12
        pts.append(tuple(b + d * length * t + n * width * math.sin(t * math.pi) * (1 - 0.3 * t)))
    for i in range(13):
        t = 1 - i / 12
        pts.append(tuple(b + d * length * t - n * width * math.sin(t * math.pi) * (1 - 0.3 * t)))
    s.poly(pts)


def grass(s: Shapes, x0, x1, base, rng, density=0.5, h=(18, 46), lean=0.35) -> None:
    x = x0
    while x < x1:
        hh = rng.uniform(*h)
        tip = (x + rng.uniform(-lean, lean) * hh, base - hh)
        s.poly([(x - 3, base + 4), tip, (x + 3, base + 4)])
        x += rng.uniform(2, 9) / density


def fern(s: Shapes, base, angle, length, rng) -> None:
    pts = bezier(base, (base[0] + math.cos(angle) * length * 0.5, base[1] + math.sin(angle) * length * 0.5 - length * 0.15),
                 (base[0] + math.cos(angle) * length, base[1] + math.sin(angle) * length + length * 0.1), 12)
    s.taper(pts, 6, 1.5)
    for i in range(2, len(pts) - 1):
        p = np.array(pts[i])
        d = np.array(pts[i + 1]) - np.array(pts[i - 1])
        d /= np.linalg.norm(d) + 1e-6
        n = np.array([-d[1], d[0]])
        L = length * 0.22 * (1 - i / len(pts)) + 6
        for side in (-1, 1):
            leaf(s, tuple(p), math.atan2(*(n * side + d * 0.6)[::-1]), L, L * 0.22)


# --- Environments ------------------------------------------------------------------------------

V9 = ROOT / "assets/art/v9/environment"


def plate(path: Path, size: tuple[int, int], top: int, seam: int) -> Canvas:
    """One of the original painted V9 plates, scaled to the layer's width, placed `top` rows
    down (the rows above repeat its top row), with its sides cross-faded over `seam` px so it
    tiles horizontally."""
    w, h = size
    src = Image.open(path).convert("RGBA")
    scaled = src.resize((w + seam, round(src.height * (w + seam) / src.width)), Image.LANCZOS)
    arr = np.asarray(scaled, np.float32) / 255.0
    # wrap: the extra `seam` columns on the right give way to the first `seam` columns along a
    # ragged, noisy line (a straight cross-fade would ghost one tree through another)
    rng = np.random.default_rng(seam)
    n = gaussian_filter(rng.random((arr.shape[0], seam)).astype(np.float32), (18, 10))
    n = (n - n.min()) / max(1e-6, n.max() - n.min())
    t = np.linspace(0.0, 1.0, seam, dtype=np.float32)[None, :]
    t = np.clip((t + (n - 0.5) * 0.9 - 0.5) * 7.0 + 0.5, 0.0, 1.0)[..., None]
    body = arr[:, :w].copy()
    tail = arr[:, w:]
    body[:, :seam] = tail * (1.0 - t) + body[:, :seam] * t
    # the rows above: the painting's top edge smoothed sideways, easing into it over 24 rows
    smooth = gaussian_filter(body[:6].mean(axis=0, keepdims=True), (0, 40, 0), mode="wrap")
    ease = np.clip((np.arange(top, dtype=np.float32) - (top - 24)) / 24.0, 0.0, 1.0)[:, None, None]
    fill = smooth * (1.0 - ease) + body[:1] * ease
    rows = np.concatenate([fill[:top], body], axis=0)[:h]
    if rows.shape[0] < h:
        rows = np.concatenate([rows, np.repeat(rows[-1:], h - rows.shape[0], axis=0)], axis=0)
    cv = Canvas(w, h)
    cv.rgb = rows[..., :3].copy()
    cv.a = rows[..., 3].copy()
    return cv


FALL_BOX = (1150, 1270, 740, 900)   # the plate's distant waterfall, in far-layer pixels


def dry_the_fall(far: Canvas) -> None:
    """The plate's distant waterfall, run dry (this is the Dry Falls): its blue-green water is
    recoloured to the surrounding rock, keeping its brightness, so a pale bleached streak stays
    where the water ran."""
    x0, x1, y0, y1 = FALL_BOX
    region = far.rgb[y0:y1, x0:x1]
    r, g, b = region[..., 0], region[..., 1], region[..., 2]
    water = np.clip((np.maximum(g, b) - r) * 6.0, 0.0, 1.0)
    water = gaussian_filter(water, 1.2)
    rock = C("#7A3A4E")
    lum = region.mean(axis=2, keepdims=True)
    bleached = rock * (0.55 + lum * 1.4)
    far.rgb[y0:y1, x0:x1] = region * (1.0 - water[..., None]) + bleached * water[..., None]


def forest() -> dict:
    rng = np.random.default_rng(101)
    haze = C("#CFE6B8")
    far = Canvas(*FAR)
    far.over(np.ones((far.h, far.w), np.float32), far.vertical([(0, "#3E9EB0"), (0.35, "#7CC8B8"), (0.62, "#E8E49A"), (1, "#D8D888")]))
    sky_disc(far, 420, 300, 46, "#FFF6D2", "#FFF3B8", 260, 0.55)
    clouds(far, 7, 9, 150, 420, "#FFFBEA", 0.55, (200, 26), 8)
    for i, (base, col, t, waves, seed) in enumerate([
            (560, "#86BC92", 0.0, [(2, 40), (5, 18), (11, 7)], 11),
            (630, "#5E9E6A", 0.0, [(3, 34), (7, 14), (13, 6)], 12),
            (700, "#3E8250", 0.0, [(2, 22), (6, 16), (17, 5)], 13)]):
        line = ridge_line(far.w, base, waves, seed)
        m = below(far, line)
        far.over(m, shade(far, C(col), mix(C(col), C("#F4F0B8"), 0.5), m, (0, 8), 2))
        # canopy bumps on the ridge
        bumps = Shapes(far.w, far.h)
        for x in range(0, far.w, 22):
            bumps.ellipse(x + rng.uniform(-6, 6), line[x % far.w] + 6, rng.uniform(14, 26), rng.uniform(10, 18))
        bm = bumps.mask()
        far.over(bm, shade(far, C(col), mix(C(col), C("#F6F2C0"), 0.55), bm, (0, 6), 2))
        if i == 0:
            # the distant falls, pouring off a high cliff into the forest
            cliff = Shapes(far.w, far.h).poly([(1020, 700), (1060, 380), (1110, 330), (1250, 320), (1300, 360), (1330, 700)])
            cm = cliff.mask()
            far.over(cm, shade(far, far.vertical([(0, "#6E9A7E"), (1, "#4E7A5E")]), C("#E8EDB8"), cm, (8, 6), 3))
            cap = Shapes(far.w, far.h)
            for x in range(1030, 1320, 18):
                cap.ellipse(x, 335 + abs(x - 1180) * 0.08, rng.uniform(16, 26), rng.uniform(10, 16))
            cpm = cap.mask()
            far.over(cpm, shade(far, C("#4E9A5A"), C("#D8EC9A"), cpm, (0, 6), 2))
            waterfall(far, 1180, 345, 660, 40, 66, 21, ("#FFFFFF", "#E2F8F8", "#A8DCE0"), alpha=1.0)
    far.over(below(far, np.full(far.w, 770.0), 40), C("#4E8A5C"))
    texture(far, 31, 0.05)

    mid = Canvas(*MIDDLE)
    # mossy arches in the middle distance
    arch_ruin(mid, 260, 640, 170, 300, 38, C("#5E6E5A"), C("#C8D894"), C("#34443A"), C("#4E8A3A"), 41, haze, 0.12)
    arch_ruin(mid, 1180, 650, 120, 210, 30, C("#5E6E5A"), C("#C8D894"), C("#34443A"), C("#4E8A3A"), 42, haze, 0.12)
    trunks = Shapes(mid.w, mid.h)
    canopy = Shapes(mid.w, mid.h)
    for x, hgt, lean in [(90, 520, 0.03), (640, 600, -0.04), (930, 480, 0.05), (1460, 560, -0.02)]:
        jungle_tree(trunks, canopy, x, 640, hgt, rng, lean)
    tm = trunks.mask()
    mid.over(tm, shade(mid, C("#3B4A30"), C("#C8C27A"), tm, (5, 0), 3))
    cm = canopy.mask()
    edge = periodic_noise(mid.w, mid.h, 24, 51, 2)
    cm = np.clip((wrap_blur(cm, 3) - 0.5 + (edge - 0.5) * 0.7) * 5 + 0.5, 0, 1)
    ccol = mid.vertical([(0, "#4E9440"), (0.25, "#2E6E34"), (0.5, "#1E4E2A")])
    leafy = periodic_noise(mid.w, mid.h, 14, 52, 2)
    ccol = ccol * (0.82 + leafy[..., None] * 0.36)
    cm = cm * np.clip(mid.ys / 40.0, 0, 1)   # transparent top row: nothing to extend above the layer
    mid.over(cm, shade(mid, ccol, C("#A8D860"), cm, (10, 12), 6))
    vines = Shapes(mid.w, mid.h)
    for _ in range(26):
        x = rng.uniform(0, mid.w)
        y0 = rng.uniform(60, 220)
        L = rng.uniform(120, 300)
        vines.line(bezier((x, y0), (x + rng.uniform(-20, 20), y0 + L * 0.5), (x + rng.uniform(-10, 10), y0 + L), 10), 2.5)
    mid.over(vines.mask() * cm.max() * (cm > -1) * np.clip(wrap_blur(cm, 30) * 3, 0, 1), C("#2C5A30"))
    # sun shafts
    shafts = Shapes(mid.w, mid.h)
    for x in (380, 820, 1300):
        shafts.poly([(x, 0), (x + 70, 0), (x - 160, 700), (x - 300, 700)])
    mid.glow(wrap_blur(shafts.mask(), 30) * 0.1, C("#FFF6C8"))
    # undergrowth bank
    bank_line = ridge_line(mid.w, 640, [(4, 14), (9, 8), (23, 4)], 61)
    bank = below(mid, bank_line)
    bumps = Shapes(mid.w, mid.h)
    for x in range(0, mid.w, 30):
        bumps.ellipse(x, bank_line[x] + 4, rng.uniform(20, 40), rng.uniform(14, 26))
    bank = np.maximum(bank, bumps.mask())
    mid.over(bank, shade(mid, C("#2F5E34"), C("#9CCB5C"), bank, (0, 8), 3))
    texture(mid, 71, 0.07)

    near = Canvas(*NEAR)
    s = Shapes(near.w, near.h)
    flowers = Shapes(near.w, near.h)
    for x in (120, 520, 980, 1350):
        for k in range(7):
            fern(s, (x + rng.uniform(-40, 40), 800), rng.uniform(-2.6, -0.5), rng.uniform(150, 260), rng)
        for k in range(3):
            fx, fy = x + rng.uniform(-90, 90), rng.uniform(718, 770)   # screen 478-530, below her band
            for p in range(5):
                a = p / 5 * 2 * math.pi
                leaf(flowers, (fx, fy), a, 22, 8)
    m = s.mask()
    near.over(m, shade(near, near.vertical([(0, "#2F6B34"), (1, "#14301C")]), C("#7DBA4A"), m, (0, 6), 2))
    fm = flowers.mask()
    near.over(fm, shade(near, C("#A8483A"), C("#E08A6A"), fm, (0, 3), 1.5))
    texture(near, 81, 0.06)

    fgs = []
    for i in range(3):
        cv = Canvas(480, 320)
        s = Shapes(cv.w, cv.h, wrap=False)
        r2 = np.random.default_rng(900 + i)
        for k in range(6):
            leaf(s, (r2.uniform(60, 420), 230), r2.uniform(-2.6, -0.55), r2.uniform(120, 200), r2.uniform(20, 34))
        s.poly([(0, 200), (480, 200), (480, 320), (0, 320)])
        cv.over(s.mask(), C("#0F2414"))
        fl = Shapes(cv.w, cv.h, wrap=False)
        fx = r2.uniform(120, 360)
        for p in range(5):
            leaf(fl, (fx, 90), p / 5 * 2 * math.pi, 26, 9)
        cv.over(fl.mask() * 0.9, C("#B8281E"))
        fgs.append(cv)

    return {"far": far, "middle": mid, "near": near, "fg": fgs, "near_base": "#14301C",
            "terrain": {"surface": "#2F6B34", "surface_light": "#9CCB5C", "soil": "#5A4632", "face": "#2B2A22",
                         "face_light": "#4A4632", "lip": "#B6DC6A", "tuft": "#3C7E3A", "ledge": "#6B4A2E", "ledge_top": "#9CCB5C",
                         "kind": "grass", "seed": 1}}


def falls() -> dict:
    """The original painted crimson sunset (V9 plates, the user's favourite) for the far and
    middle layers, with its distant waterfall painted dry; drawn ferns, foreground and terrain
    in its plum and crimson palette."""
    rng = np.random.default_rng(202)
    far = plate(V9 / "far.png", FAR, 120, 220)
    dry_the_fall(far)
    # The middle plate's trees reach both edges, so a cut would show. It repeats as the plate
    # plus its mirror image (3200 px wide), which joins without a seam.
    src = Image.open(V9 / "middle.png").convert("RGBA").resize(MIDDLE, Image.LANCZOS)
    arr = np.asarray(src, np.float32) / 255.0
    arr = np.concatenate([arr, arr[:, ::-1]], axis=1)
    mid = Canvas(MIDDLE[0] * 2, MIDDLE[1])
    mid.rgb = arr[..., :3].copy()
    mid.a = arr[..., 3] * np.clip(mid.ys / 40.0, 0, 1)   # transparent top row: nothing to extend above

    near = Canvas(*NEAR)
    s = Shapes(near.w, near.h)
    flowers = Shapes(near.w, near.h)
    for x in (120, 520, 980, 1350):
        for k in range(7):
            fern(s, (x + rng.uniform(-40, 40), 800), rng.uniform(-2.6, -0.5), rng.uniform(150, 260), rng)
        for k in range(3):
            fx, fy = x + rng.uniform(-90, 90), rng.uniform(718, 770)   # screen 478-530, below her band
            for p in range(5):
                a = p / 5 * 2 * math.pi
                leaf(flowers, (fx, fy), a, 22, 8)
    m = s.mask()
    near.over(m, shade(near, near.vertical([(0, "#3A2850"), (1, "#1A1226")]), C("#B04A5A"), m, (0, 6), 2))
    fm = flowers.mask()
    near.over(fm, shade(near, C("#8A2438"), C("#E0603E"), fm, (0, 3), 1.5))
    texture(near, 81, 0.06)

    fgs = []
    for i in range(3):
        cv = Canvas(480, 320)
        s = Shapes(cv.w, cv.h, wrap=False)
        r2 = np.random.default_rng(900 + i)
        for k in range(6):
            leaf(s, (r2.uniform(60, 420), 230), r2.uniform(-2.6, -0.55), r2.uniform(120, 200), r2.uniform(20, 34))
        s.poly([(0, 200), (480, 200), (480, 320), (0, 320)])
        cv.over(s.mask(), C("#140C1C"))
        fl = Shapes(cv.w, cv.h, wrap=False)
        fx = r2.uniform(120, 360)
        for p in range(5):
            leaf(fl, (fx, 90), p / 5 * 2 * math.pi, 26, 9)
        cv.over(fl.mask() * 0.9, C("#B8281E"))
        fgs.append(cv)

    return {"far": far, "middle": mid, "near": near, "fg": fgs, "near_base": "#1A1226",
            "terrain": {"surface": "#6A3048", "surface_light": "#E8784A", "soil": "#4E2442", "face": "#2C1C34",
                         "face_light": "#4E2C48", "lip": "#F0904E", "tuft": "#D8A040", "ledge": "#4A2A3E", "ledge_top": "#E8784A",
                         "kind": "dry", "seed": 2}}


def stone() -> dict:
    rng = np.random.default_rng(303)
    haze = C("#B87896")
    far = Canvas(*FAR)
    far.over(np.ones((far.h, far.w), np.float32), far.vertical([(0, "#241A48"), (0.35, "#5A3A78"), (0.6, "#B4628A"), (0.75, "#F09A74"), (1, "#F6B488")]))
    stars(far, 120, 0, 300, 311)
    clouds(far, 27, 9, 300, 560, "#E88A86", 0.4, (240, 14), 4)
    # seated colossi far away, lost in haze
    giants = Shapes(far.w, far.h)
    for gx, gh in [(330, 380), (1150, 440)]:
        base = 740
        giants.ellipse(gx, base - gh * 0.82, gh * 0.075, gh * 0.09)                     # head
        giants.poly([(gx - gh * 0.05, base - gh * 0.74), (gx + gh * 0.05, base - gh * 0.74),
                     (gx + gh * 0.07, base - gh * 0.68), (gx - gh * 0.07, base - gh * 0.68)])  # neck
        giants.ellipse(gx - gh * 0.17, base - gh * 0.63, gh * 0.1, gh * 0.07)           # shoulders
        giants.ellipse(gx + gh * 0.17, base - gh * 0.63, gh * 0.1, gh * 0.07)
        giants.poly([(gx - gh * 0.26, base - gh * 0.63), (gx + gh * 0.26, base - gh * 0.63),
                     (gx + gh * 0.2, base - gh * 0.32), (gx - gh * 0.2, base - gh * 0.32)])    # chest
        giants.ellipse(gx - gh * 0.22, base - gh * 0.3, gh * 0.14, gh * 0.09)           # knees
        giants.ellipse(gx + gh * 0.22, base - gh * 0.3, gh * 0.14, gh * 0.09)
        giants.poly([(gx - gh * 0.36, base - gh * 0.3), (gx + gh * 0.36, base - gh * 0.3), (gx + gh * 0.4, base), (gx - gh * 0.4, base)])
        giants.poly([(gx - gh * 0.48, base - gh * 0.04), (gx + gh * 0.48, base - gh * 0.04), (gx + gh * 0.52, base), (gx - gh * 0.52, base)])
        # solid core from shoulders to lap, so no gaps between the parts catch the rim light
        giants.poly([(gx - gh * 0.24, base - gh * 0.64), (gx + gh * 0.24, base - gh * 0.64), (gx + gh * 0.38, base - gh * 0.28),
                     (gx + gh * 0.4, base), (gx - gh * 0.4, base), (gx - gh * 0.38, base - gh * 0.28)])
    gm = giants.mask()
    far.over(gm, shade(far, C("#6E4A7C"), C("#E8A088"), gm, (-6, 4), 3))
    for base, col, waves, seed in [(680, "#7A4A7A", [(2, 30), (6, 14), (14, 5)], 321),
                                   (740, "#5A3466", [(3, 24), (7, 10), (17, 4)], 322)]:
        line = ridge_line(far.w, base, waves, seed)
        m = below(far, line)
        far.over(m, shade(far, C(col), C("#F2A07A"), m, (0, 6), 2))
    far.over(below(far, np.full(far.w, 790.0), 30), C("#4A2A58"))
    texture(far, 331, 0.05)

    mid = Canvas(*MIDDLE)
    for cx, top, h in [(420, 210, 380), (1250, 300, 300)]:
        stone_face(mid, cx, top, h, C("#6E5A80"), C("#F2B08A"), C("#34264A"), C("#5E7A4A"), 340 + cx, True, haze, 0.12, rim_side=-1)
        # the shoulders sink into the ground
        sh = Shapes(mid.w, mid.h).poly([(cx - h * 0.75, 800), (cx - h * 0.5, top + h * 0.95), (cx + h * 0.5, top + h * 0.95), (cx + h * 0.75, 800)])
        sm = sh.mask()
        mid.over(sm, shade(mid, mix(C("#5A4870"), haze, 0.15), C("#E8A07A"), sm, (-6, 6), 3))
    # broken pillars and a colossal hand
    pillars = Shapes(mid.w, mid.h)
    for x, h, w in [(820, 300, 60), (900, 200, 52), (1620 - 60, 260, 56)]:
        pillars.poly([(x, 660), (x, 660 - h), (x + w * 0.4, 660 - h - 18), (x + w, 660 - h + 10), (x + w, 660)])
    hand = Shapes(mid.w, mid.h)
    for k in range(4):
        hand.taper([(40 + k * 34, 660), (50 + k * 34, 560 - k * 6), (58 + k * 30, 500 - abs(k - 1.5) * 18)], 30, 24)
    hand.ellipse(110, 650, 120, 50)
    pm = np.maximum(pillars.mask(), hand.mask())
    mid.over(pm, shade(mid, mix(C("#6A5480"), haze, 0.12), C("#F2AA82"), pm, (-6, 4), 3))
    ground = ridge_line(mid.w, 650, [(3, 12), (8, 6)], 351)
    gm = below(mid, ground)
    mid.over(gm, shade(mid, C("#3E2E52"), C("#D88A78"), gm, (0, 6), 2))
    texture(mid, 361, 0.07)

    near = Canvas(*NEAR)
    s = Shapes(near.w, near.h)
    for x in range(40, near.w, 260):
        r = rng.uniform(50, 100)
        pts = []
        for i in range(13):
            a = math.pi * i / 12
            rr = r * rng.uniform(0.85, 1.1)
            pts.append((x - math.cos(a) * rr * 1.2, 800 - math.sin(a) * rr * 0.9))
        s.poly(pts)
        grass(s, x - r, x + r, 800 - r * 0.2, rng, 0.2, (10, 24))
    m = s.mask()
    near.over(m, shade(near, near.vertical([(0, "#3A2C4A"), (1, "#22182E")]), C("#E0907A"), m, (-6, 6), 2))
    texture(near, 371, 0.05)

    fgs = []
    for i in range(3):
        cv = Canvas(480, 320)
        s = Shapes(cv.w, cv.h, wrap=False)
        r2 = np.random.default_rng(920 + i)
        for k in range(3):
            x = r2.uniform(60, 420)
            r = r2.uniform(50, 110)
            s.poly([(x - r, 210), (x - r * 0.6, 210 - r), (x + r * 0.3, 210 - r * 1.2), (x + r, 210)])
        grass(s, 0, 480, 205, r2, 0.25, (20, 60))
        s.poly([(0, 200), (480, 200), (480, 320), (0, 320)])
        cv.over(s.mask(), C("#160E20"))
        fgs.append(cv)
    return {"far": far, "middle": mid, "near": near, "fg": fgs, "near_base": "#22182E",
            "terrain": {"surface": "#4A3C5E", "surface_light": "#F0A47E", "soil": "#382C4A", "face": "#221A32",
                         "face_light": "#2E2442", "lip": "#F2AE84", "tuft": "#6A8A4E", "ledge": "#4A3C5E", "ledge_top": "#E8A07E",
                         "kind": "stone", "seed": 3}}


def hollow() -> dict:
    rng = np.random.default_rng(404)
    far = Canvas(*FAR)
    far.over(np.ones((far.h, far.w), np.float32), far.vertical([(0, "#1E0E2C"), (0.4, "#3E1A4E"), (0.68, "#7A2E66"), (1, "#9A3E72")]))
    stars(far, 60, 0, 260, 411, "#E8C8F0")
    # gorge walls
    # distant gorge walls: tall jagged crags on both sides of the tile, haze between them
    for k, (col, seed) in enumerate([("#2E1438", 421), ("#1E0A26", 422)]):
        wall = Shapes(far.w, far.h)
        r2 = np.random.default_rng(seed)
        for cx in (180 + k * 120, 1380 - k * 160):
            pts = [(cx - 260, far.h)]
            y = far.h
            x = cx - 200
            while y > 120 + k * 120:
                y -= r2.uniform(50, 110)
                x += r2.uniform(-10, 40)
                pts.append((x, y))
            pts.append((cx + 40, y - 30))
            y2 = y
            x = cx + 120
            while y2 < far.h:
                y2 += r2.uniform(50, 110)
                x += r2.uniform(-10, 40)
                pts.append((x, y2))
            pts.append((cx + 300, far.h))
            wall.poly(pts)
        wm = wall.mask()
        far.over(wm, shade(far, C(col), C("#B03A7A"), wm, (-6, 6), 2))
    # giant arching thorn vines across the gorge
    v = Shapes(far.w, far.h)
    for k in range(3):
        # smooth periodic arch: same height and slope at both tile edges, so it wraps cleanly
        y0, lift = 600 + k * 50, 280 - k * 70
        path = [(x, y0 - lift * (0.5 - 0.5 * math.cos(2 * math.pi * (x + k * 300) / far.w))) for x in range(0, far.w + 1, 40)]
        thorn_vine(v, path, 26 - k * 4, 26 - k * 4, rng, 22, 46)
    vm = v.mask()
    far.over(vm, shade(far, C("#3A1638"), C("#C2468F"), vm, (0, 6), 2))
    fog = periodic_noise(far.w, far.h, 220, 431, 3, stretch=(3, 1))
    far.over(np.clip((fog - 0.3) * 1.6, 0, 1) * np.clip((far.ys - 420) / 300, 0, 1) * 0.6, C("#A04A86"))
    far.over(below(far, np.full(far.w, 800.0), 40), C("#2A0E2A"))
    texture(far, 441, 0.05)

    mid = Canvas(*MIDDLE)
    v = Shapes(mid.w, mid.h)
    for k in range(9):
        x0 = rng.uniform(0, mid.w)
        h = rng.uniform(250, 520)
        bend = rng.uniform(-200, 200)
        thorn_vine(v, bezier((x0, 820), (x0 + bend * 0.3, 820 - h * 0.6), (x0 + bend, 820 - h), 18), rng.uniform(22, 34), 4, rng, 18, 30)
    for k in range(4):
        y0 = rng.uniform(380, 560)
        x0 = rng.uniform(0, mid.w)
        thorn_vine(v, bezier((x0 - 300, y0 + 120), (x0, y0 - 80), (x0 + 300, y0 + 140), 18), 16, 8, rng, 14, 28)
    vm = v.mask()
    mid.over(vm, shade(mid, C("#44183E"), C("#E060A8"), vm, (-4, 6), 2))
    # pale mist behind the play area, so dark platforms stand out against it
    mist = periodic_noise(mid.w, mid.h, 200, 455, 3, stretch=(3, 1))
    band = np.exp(-((mid.ys - 520.0) / 110.0) ** 2) * np.ones((mid.h, mid.w), np.float32)
    mid.over(band * (0.25 + mist * 0.25), C("#B05A96"))
    ground = ridge_line(mid.w, 660, [(3, 16), (9, 6)], 451)
    gm = below(mid, ground)
    mid.over(gm, shade(mid, C("#22092A"), C("#B03A80"), gm, (0, 6), 2))
    glow_plants(mid, [rng.uniform(0, mid.w) for _ in range(10)], 662, rng, C("#2A0C2E"), "#FFC4F0", "#FF4FB0", 1.0)
    texture(mid, 461, 0.07)

    near = Canvas(*NEAR)
    s = Shapes(near.w, near.h)
    for k in range(6):
        x0 = rng.uniform(0, near.w)
        thorn_vine(s, bezier((x0 - 200, 830), (x0, 730 - rng.uniform(0, 40)), (x0 + 260, 830), 18), 24, 12, rng, 16, 34)
    m = s.mask()
    near.over(m, shade(near, C("#14060F"), C("#9A2E6A"), m, (-3, 5), 2))
    glow_plants(near, [rng.uniform(0, near.w) for _ in range(5)], 790, rng, C("#14060F"), "#E8C8FF", "#B57CFF", 1.3)
    texture(near, 471, 0.05)

    fgs = []
    for i in range(3):
        cv = Canvas(480, 320)
        s = Shapes(cv.w, cv.h, wrap=False)
        r2 = np.random.default_rng(930 + i)
        thorn_vine(s, bezier((0, 240), (240, 40 + r2.uniform(0, 60)), (480, 230), 18), 28, 10, r2, 24, 32)
        s.poly([(0, 200), (480, 200), (480, 320), (0, 320)])
        cv.over(s.mask(), C("#0E040C"))
        fgs.append(cv)
    return {"far": far, "middle": mid, "near": near, "fg": fgs, "near_base": "#1A0A18",
            "terrain": {"surface": "#4E2250", "surface_light": "#E88AC8", "soil": "#3A1A3E", "face": "#2A1430",
                         "face_light": "#3A1E42", "lip": "#E88AC8", "tuft": "#8A5A9A", "ledge": "#3A1A34", "ledge_top": "#C2468F",
                         "kind": "thorn", "seed": 4}}


def source() -> dict:
    rng = np.random.default_rng(505)
    haze = C("#5A4A9A")
    far = Canvas(*FAR)
    far.over(np.ones((far.h, far.w), np.float32), far.vertical([(0, "#100C30"), (0.35, "#2A2160"), (0.65, "#4B3A8E"), (1, "#6A4CA0")]))
    stars(far, 260, 0, 560, 511)
    sky_disc(far, 1060, 250, 62, "#EEF0FF", "#9FA8FF", 220, 0.7)
    craters = Shapes(far.w, far.h).ellipse(1045, 235, 14, 11).ellipse(1078, 268, 9, 8).ellipse(1070, 225, 6, 5)
    far.over(craters.mask() * 0.18, C("#9A9CC8"))
    clouds(far, 37, 7, 260, 520, "#6A5AB0", 0.45, (260, 14), 5)
    for base, col, waves, seed in [(640, "#4A3C86", [(2, 60), (5, 24), (13, 6)], 521),
                                   (720, "#33296A", [(3, 30), (8, 14), (19, 4)], 522)]:
        line = ridge_line(far.w, base, waves, seed)
        m = below(far, line)
        far.over(m, shade(far, C(col), C("#A8B4FF"), m, (6, 6), 2))
    far.over(below(far, np.full(far.w, 790.0), 30), C("#241C4E"))
    texture(far, 531, 0.05)

    mid = Canvas(*MIDDLE)
    # the sacred rock: a great split stone with a face, the last thin fall beside it
    rock = Shapes(mid.w, mid.h).poly([(260, 800), (300, 260), (420, 120), (640, 90), (820, 140), (900, 300), (940, 800)])
    rm = rock.mask()
    mid.over(rm, shade(mid, mid.vertical([(0, "#4A3A7A"), (1, "#2A2050")]), C("#A8B8FF"), rm, (8, 6), 4))
    split = Shapes(mid.w, mid.h).poly([(610, 92), (640, 92), (622, 300), (650, 520), (600, 800), (585, 800), (612, 520), (588, 300)])
    mid.over(split.mask() * rm, C("#140E2E"))
    stone_face(mid, 470, 220, 380, C("#6A58A0"), C("#C8D0FF"), C("#2A2056"), C("#3E7A6A"), 541, True, None, 0.0, rim_side=1)
    waterfall(mid, 760, 200, 760, 22, 40, 551, ("#E8FFFF", "#7FE8E0", "#3EA8B8"), glow="#5FF0E0", alpha=0.95)
    arch_ruin(mid, 1180, 660, 150, 260, 34, C("#4E4284"), C("#B8C4FF"), C("#2A2052"), C("#3E7A6A"), 561, haze, 0.15)
    ground = ridge_line(mid.w, 660, [(3, 14), (9, 6)], 571)
    gm = below(mid, ground)
    mid.over(gm, shade(mid, C("#1E1844"), C("#8A9CFF"), gm, (0, 6), 2))
    glow_plants(mid, [rng.uniform(0, mid.w) for _ in range(8)], 662, rng, C("#1A1440"), "#E0FFF8", "#3FE8D0", 0.9)
    glow_plants(mid, [rng.uniform(0, mid.w) for _ in range(5)], 664, rng, C("#1A1440"), "#FFD8F4", "#E05AD0", 0.8)
    texture(mid, 581, 0.07)

    near = Canvas(*NEAR)
    s = Shapes(near.w, near.h)
    for x in (100, 560, 1000, 1400):
        for k in range(6):
            leaf(s, (x + rng.uniform(-50, 50), 800), rng.uniform(-2.7, -0.45), rng.uniform(110, 200), rng.uniform(16, 28))
    m = s.mask()
    near.over(m, shade(near, C("#130E2C"), C("#6A7CE0"), m, (3, 5), 2))
    glow_plants(near, [rng.uniform(0, near.w) for _ in range(5)], 792, rng, C("#130E2C"), "#E0FFF8", "#3FE8D0", 1.2)
    texture(near, 591, 0.05)

    fgs = []
    for i in range(3):
        cv = Canvas(480, 320)
        s = Shapes(cv.w, cv.h, wrap=False)
        r2 = np.random.default_rng(940 + i)
        for k in range(6):
            leaf(s, (r2.uniform(60, 420), 230), r2.uniform(-2.6, -0.55), r2.uniform(110, 190), r2.uniform(18, 30))
        s.poly([(0, 200), (480, 200), (480, 320), (0, 320)])
        cv.over(s.mask(), C("#0C0820"))
        fgs.append(cv)
    return {"far": far, "middle": mid, "near": near, "fg": fgs, "near_base": "#130E2C",
            "terrain": {"surface": "#3E3478", "surface_light": "#A8C0FF", "soil": "#2E2660", "face": "#1C163C",
                         "face_light": "#2A2252", "lip": "#AEE0FF", "tuft": "#2E6A64", "ledge": "#3A3070", "ledge_top": "#A8C0FF",
                         "kind": "moon", "seed": 5}}


# --- Terrain textures --------------------------------------------------------------------------

def terrain_textures(t: dict) -> dict:
    rng = np.random.default_rng(1000 + t["seed"])
    # top.png: 512x96; rows 0..35 overhang, row 36 is the walkable edge, then the surface fades out.
    top = Canvas(512, 96)
    edge = 36
    band = Shapes(512, 96).poly([(0, edge), (512, edge), (512, 96), (0, 96)])
    bm = band.mask()
    col = top.vertical([(0, t["surface"]), (edge / 95, t["surface"]), ((edge + 14) / 95, t["soil"]), (1, t["face"])])
    noise = periodic_noise(512, 96, 18, 1100 + t["seed"], 3)
    col = col * (0.88 + noise[..., None] * 0.24)
    fade = np.clip((96 - top.ys) / 26, 0, 1) * np.ones((96, 512), np.float32)
    top.over(bm * fade, col)
    hl = Shapes(512, 96).poly([(0, edge), (512, edge), (512, edge + 4), (0, edge + 4)])
    top.over(hl.mask() * 0.9, C(t["surface_light"]))
    tufts = Shapes(512, 96)
    if t["kind"] in ("grass", "moon"):
        grass(tufts, 0, 512, edge + 2, rng, 0.45, (6, 22), 0.4)
    elif t["kind"] == "dry":
        for x0 in range(0, 512, 64):
            if rng.random() < 0.6:
                grass(tufts, x0, x0 + rng.uniform(14, 30), edge + 2, rng, 0.5, (6, 18), 0.5)
    elif t["kind"] == "thorn":
        # soft moss and pale fungus caps: safe ground must not look like the thorn hazards
        grass(tufts, 0, 512, edge + 2, rng, 0.25, (4, 12), 0.3)
        for x0 in range(0, 512, 56):
            tufts.ellipse(x0 + rng.uniform(0, 40), edge - 3, rng.uniform(4, 7), 3)
    else:  # stone: small rubble and moss
        for x0 in range(0, 512, 40):
            tufts.ellipse(x0 + rng.uniform(0, 30), edge, rng.uniform(4, 10), rng.uniform(3, 6))
    top.over(tufts.mask(), C(t["tuft"]))
    # pebbles in the soil
    peb = Shapes(512, 96)
    for _ in range(26):
        peb.ellipse(rng.uniform(0, 512), rng.uniform(edge + 10, 80), rng.uniform(2, 6), rng.uniform(2, 4))
    top.over(peb.mask() * 0.5 * fade, C(t["face_light"]))

    # face.png: 256x256, tiles both ways: layered strata with cracks.
    face = Canvas(256, 256)
    n = periodic_noise_2d(256, 40, 1200 + t["seed"], 4)
    strata = 0.5 + 0.5 * np.sin(face.ys / 256 * 2 * math.pi * 3 + n * 3)
    col = mix(np.broadcast_to(C(t["face"]), (256, 256, 3)), np.broadcast_to(C(t["face_light"]), (256, 256, 3)),
              (strata * 0.5 + n * 0.5)[..., None] * 0.7)
    face.over(np.ones((256, 256), np.float32), col)
    if t["kind"] == "stone":
        blocks = Shapes(256, 256)
        for row in range(4):
            y = row * 64
            blocks.line([(0, y), (256, y)], 2)
            off = 0 if row % 2 == 0 else 64
            for x in range(off, 256 + 64, 128):
                blocks.line([(x, y), (x, y + 64)], 2)
        face.over(blocks.mask() * 0.5, mix(C(t["face"]), np.zeros(3, np.float32), 0.4))
    texture(face, 1300 + t["seed"], 0.06, 50)

    # ledge.png: 512x48 drawn into a 36 px tall strip; top row is the walkable edge.
    ledge = Canvas(512, 48)
    body = Shapes(512, 48)
    if t["kind"] == "grass":
        body.poly([(0, 0), (512, 0), (512, 28), (0, 28)])   # a mossy branch
        for x in range(0, 512, 128):
            body.poly([(x + 20, 26), (x + 60, 46), (x + 70, 26)])
    else:
        pts = [(0, 0), (512, 0), (512, 24)]
        for x in range(512, -1, -32):
            pts.append((x, 24 + rng.uniform(2, 18) * (1 if (x // 32) % 2 else 0.4)))
        pts.append((0, 24))
        body.poly(pts)
    lm = body.mask()
    lcol = ledge.vertical([(0, t["ledge_top"]), (0.15, t["ledge"]), (1, t["face"])])
    ln = periodic_noise(512, 48, 16, 1400 + t["seed"], 2, stretch=(3, 0.6))
    ledge.over(lm, lcol * (0.88 + ln[..., None] * 0.24))
    hl = Shapes(512, 48).poly([(0, 0), (512, 0), (512, 3), (0, 3)])
    ledge.over(hl.mask(), C(t["surface_light"]))
    return {"top": top, "face": face, "ledge": ledge}


# --- Output and preview ------------------------------------------------------------------------

# Near motifs are painted on a base line at y 800; raising them puts that base at screen ~580,
# just behind the ground (screen 540), so they rise above it as a dark band.
NEAR_RAISE = 220


def near_base(cv: Canvas, colour: np.ndarray) -> None:
    """A plain dark band (no lit edge) under the near silhouettes; after raising it starts at
    screen ~555, below the ground line, so it never reads as a ledge across a pit."""
    cv.over(np.clip((cv.ys - 795.0) * 0.5, 0, 1) * np.ones((cv.h, cv.w), np.float32), colour)


def raise_layer(cv: Canvas, rows: int) -> None:
    """Moves the painting up by rows and extends its bottom row down to fill the gap."""
    cv.rgb = np.concatenate([cv.rgb[rows:], np.repeat(cv.rgb[-1:], rows, axis=0)])
    cv.a = np.concatenate([cv.a[rows:], np.repeat(cv.a[-1:], rows, axis=0)])


THEMES = {"forest": forest, "falls": falls, "stone": stone, "hollow": hollow, "source": source}


# Mirrors AssetLibrary.THEME_COLOURS (water deep and surface band, platform lip) for the previews.
PREVIEW_WATER_AND_LIP = {
    "forest": ("#0E3B4A", "#1F8F98", "#B6DC6A"), "falls": ("#1E2448", "#2E6E8E", "#F0904E"),
    "stone": ("#142E44", "#2A7A8E", "#F2AE84"), "hollow": ("#101E36", "#2A5E7A", "#E88AC8"),
    "source": ("#0C2E48", "#1F9AA8", "#AEE0FF"),
}

PREVIEW_CAMERA_X = {"forest": 3333.0, "falls": 3300.0, "stone": 1500.0, "hollow": 2400.0, "source": 214.0}


def preview(theme: str, layers: dict, terrain: dict) -> Image.Image:
    """The layers as the game places them at its reference camera height, over a strip of ground."""
    view = Image.new("RGBA", (1280, 720), (0, 0, 0, 255))
    camera_x = PREVIEW_CAMERA_X[theme]
    factors = {"far": 0.06, "middle": 0.28, "near": 0.55}
    for name in ("far", "middle", "near"):
        img = layers[name].image()
        ox = int(camera_x * factors[name]) % img.width
        strip = Image.new("RGBA", (img.width * 2, img.height))
        strip.paste(img, (0, 0))
        strip.paste(img, (img.width, 0))
        crop = strip.crop((ox, 0, ox + 1280, img.height))
        # Every layer starts above the screen (negative top): skip the rows above y 0.
        view.alpha_composite(crop, (0, 0), (0, -LAYER_TOP[name]))
    # ground: a long block with a gap and a raised step, drawn like terrain.gd
    face = terrain["face"].image()
    top = terrain["top"].image()
    ledge = terrain["ledge"].image()

    def block(x0, y0, x1, y1):
        for yy in range(y0, y1, 256):
            for xx in range(x0, x1, 256):
                tile = face.crop((0, 0, min(256, x1 - xx), min(256, y1 - yy)))
                view.alpha_composite(tile, (xx, yy))
        for xx in range(x0, x1, 512):
            band = top.crop((0, 0, min(512, x1 - xx), min(96, y1 - y0 + 36)))
            view.alpha_composite(band, (xx, y0 - 36))

    block(0, GROUND_SCREEN, 560, 720)
    block(700, GROUND_SCREEN, 1280, 720)
    block(900, GROUND_SCREEN - 110, 1120, 720)
    view.alpha_composite(ledge.resize((200, 36)), (430, 400))
    # water in the gap, as water_pool.gd draws it
    deep, band, lip = PREVIEW_WATER_AND_LIP[theme]
    d = ImageDraw.Draw(view)
    d.rectangle((560, 630, 700, 720), fill=deep)
    d.rectangle((560, 620, 700, 636), fill=band)
    for x0, x1, y in ((0, 560, GROUND_SCREEN), (700, 900, GROUND_SCREEN), (1120, 1280, GROUND_SCREEN), (900, 1120, GROUND_SCREEN - 110)):
        d.line((x0, y + 1, x1, y + 1), fill=lip, width=2)
    fg = layers["fg"][0].image()
    view.alpha_composite(fg.crop((0, 0, 480, 120)), (980, 600))
    return view.convert("RGB")


def main(names: list[str]) -> None:
    (OUT / "previews").mkdir(parents=True, exist_ok=True)
    for name in names:
        layers = THEMES[name]()
        folder = OUT / name
        folder.mkdir(parents=True, exist_ok=True)
        near_base(layers["near"], C(layers["near_base"]))
        raise_layer(layers["near"], NEAR_RAISE)
        for layer in ("far", "middle", "near"):
            layers[layer].image().save(folder / f"{layer}.png", optimize=True)
        for i, cv in enumerate(layers["fg"], 1):
            cv.image().save(folder / f"fg_{i}.png", optimize=True)
        terrain = terrain_textures(layers["terrain"])
        for part, cv in terrain.items():
            cv.image().save(folder / f"{part}.png", optimize=True)
        preview(name, layers, terrain).save(OUT / "previews" / f"{name}.png", optimize=True)
        print("painted", name)


if __name__ == "__main__":
    main(sys.argv[1:] or list(THEMES))
