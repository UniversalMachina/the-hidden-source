"""Trace-driven silent preview of the platformer levels (animation MOCKUP, not gameplay footage).

Motion (heroine feet, chosen drawing, camera, parallax holders, foreground silhouettes, moving
slabs, enemies, effects, springs/checkpoints/gates/goal state, health) comes from headless Godot
runs recorded by tests/record_platformer_trace.gd (one trace per level). This script only draws
those recorded states with Pillow, approximating the Godot drawing scripts:

  world/parallax_backdrop.gd   far z-30 (+ dark base), middle z-20, optional near z-15
  world/level_goal.gd          source rock z-5 / exit arch z2
  world/terrain.gd             solids + one-way ledges z0 (theme tint)
  actors/moving_platform.gd    slabs z1
  actors/thorn_husk.gd         husk / elder z2
  world/checkpoint.gd, ability_spring.gd, thorn_gate.gd   z3
  world/thorn_hazard.gd, sprout.gd                       z4
  world/water_pool.gd          z5
  actors/heroine.gd + drawing_animator.gd   sprite z10 (atlas contract from the trace)
  fx/water_fx.gd               z20
  world/foliage_placeholder.gd foreground silhouettes z40 (Godot PCG32 reproduced)
  ui/hud.gd + game.gd          drops, title card, ability hint, level fades

HUD timing that the trace does not store is reconstructed from the trace events and the game's
constants (title 3.2 s at level start, hint 3.5 s after an "ability" event, 0.45 s fades, respawn
fade). Level subtitles are read from data/levels/*.gd (read only) because the trace omits them.

Usage:
  python tools/art/render_source_level_preview.py                       # all trace_level_*.json in --out
  python tools/art/render_source_level_preview.py --trace T1 --trace T2 --out DIR
  python tools/art/render_source_level_preview.py --trace T --stills 1,600,1200   # PNG stills only

Silent output only: every ffmpeg call uses -an. Nothing is opened or played.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import subprocess
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FFMPEG = r"C:\ffmpeg\bin\ffmpeg"
FFPROBE = r"C:\ffmpeg\bin\ffprobe"
W, H = 1280, 720
VIEW = np.array([W, H], dtype=float)
CLEAR = (0x30, 0x21, 0x2F, 255)
SS = 2  # supersampling factor for procedural shapes
LABEL = "Trace-driven mockup \u2014 motion from headless Godot, pixels drawn externally \u00b7 TEMP art"
FONT_PATH = ROOT / "assets/fonts/Nunito.ttf"
FPS = 60

FACE = (0x1E, 0x14, 0x26)
LIP = (0xE5, 0x8A, 0x45)
RIM = (0x5A, 0x2C, 0x3E)
LEDGE = (0x2A, 0x1A, 0x30)
WATER = (0x7F, 0xF0, 0xE2)
FOAM = (0xE8, 0xFF, 0xFB)
FADE_RGB = (0.08, 0.04, 0.09)

# Game constants mirrored from scripts (used to reconstruct HUD state the trace omits).
TITLE_TIME = 3.2          # hud.gd
HINT_TIME = 3.5           # hud.gd
FADE_TICKS = 27           # game.gd FADE_TIME 0.45 s
RESPAWN_TICKS = 27        # heroine.gd RESPAWN_DELAY 0.45 s
GIFT_TICKS = 108          # level.gd GIFT_TIME 1.8 s (sprouts appear when the goal activates)
HINTS = {"sword": "X / J \u2014 water sword", "dash": "C / Shift \u2014 water dash", "leap": "V / L \u2014 water leap"}
FOREGROUND_FACTOR = 1.25


def hexc(value: str, a: float = 1.0) -> tuple:
    value = value.lstrip("#")
    return (int(value[0:2], 16), int(value[2:4], 16), int(value[4:6], 16), int(round(255 * max(0.0, min(1.0, a)))))


def rgba(rgb, a: float = 1.0) -> tuple:
    if all(isinstance(c, float) for c in rgb):
        rgb = tuple(int(round(max(0.0, min(1.0, c)) * 255)) for c in rgb)
    return (int(rgb[0]), int(rgb[1]), int(rgb[2]), int(round(255 * max(0.0, min(1.0, a)))))


def tinted(rgb, tint) -> tuple:
    return tuple(int(round(max(0, min(255, c * t)))) for c, t in zip(rgb, tint[:3])) + (255,)


def smoothstep(a: float, b: float, x: float) -> float:
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3.0 - 2.0 * t)


def paste_rgba(dst: Image.Image, src: Image.Image, x: int, y: int) -> None:
    """alpha_composite with clipping (dest may be partly off-canvas)."""
    sx0, sy0 = max(0, -x), max(0, -y)
    sx1, sy1 = min(src.width, dst.width - x), min(src.height, dst.height - y)
    if sx1 <= sx0 or sy1 <= sy0:
        return
    dst.alpha_composite(src, (x + sx0, y + sy0), (sx0, sy0, sx1, sy1))


def shift_premul(src: Image.Image, ox: float, oy: float, size=(W, H)) -> Image.Image:
    """Sample src (RGBa) so that output pixel (x, y) = src(x + ox, y + oy), bilinear, premultiplied."""
    pm = src if src.mode == "RGBa" else src.convert("RGBa")
    out = pm.transform(size, Image.Transform.AFFINE, (1, 0, ox, 0, 1, oy), Image.Resampling.BILINEAR)
    return out.convert("RGBA")


def multiply_rgba(img: Image.Image, mod) -> Image.Image:
    if all(abs(m - 1.0) < 1e-6 for m in mod):
        return img
    arr = np.asarray(img.convert("RGBA")).astype(np.float32)
    arr *= np.array(mod, dtype=np.float32)
    return Image.fromarray(np.clip(arr + 0.5, 0, 255).astype(np.uint8), "RGBA")


class PCG32:
    """Godot 4 RandomNumberGenerator (pcg32 + RandomPCG::randf with CLZ32)."""
    MASK = (1 << 64) - 1

    def __init__(self, seed: int, inc: int = 1442695040888963407):
        self.state = 0
        self.inc = ((inc << 1) | 1) & self.MASK
        self.randi()
        self.state = (self.state + (seed & self.MASK)) & self.MASK
        self.randi()

    def randi(self) -> int:
        old = self.state
        self.state = (old * 6364136223846793005 + self.inc) & self.MASK
        xs = (((old >> 18) ^ old) >> 27) & 0xFFFFFFFF
        rot = old >> 59
        return ((xs >> rot) | (xs << ((-rot) & 31))) & 0xFFFFFFFF

    def randf(self) -> float:
        proto = self.randi()
        if proto == 0:
            return 0.0
        clz = 32 - proto.bit_length()
        return float(np.float32(math.ldexp(float(np.float32(self.randi() | 1)), -32 - clz)))

    def randf_range(self, a: float, b: float) -> float:
        return self.randf() * (b - a) + a


class Shapes:
    """Supersampled procedural drawing in screen space (world coords - camera origin)."""

    def __init__(self, origin, size=(W, H)):
        self.ox, self.oy = float(origin[0]), float(origin[1])
        self.size = size
        self.img = None
        self.draw = None

    def _ensure(self):
        if self.img is None:
            self.img = Image.new("RGBA", (self.size[0] * SS, self.size[1] * SS), (0, 0, 0, 0))
            self.draw = ImageDraw.Draw(self.img)

    def _paint(self, color, bbox, fn):
        """Opaque primitives draw directly; translucent ones are drawn on a scratch tile and
        alpha-composited ("over"), because ImageDraw does not composite alpha onto RGBA."""
        self._ensure()
        if color[3] >= 255:
            fn(self.draw, 0, 0)
            return
        x0 = max(0, int(math.floor(bbox[0])) - 2)
        y0 = max(0, int(math.floor(bbox[1])) - 2)
        x1 = min(self.size[0] * SS, int(math.ceil(bbox[2])) + 3)
        y1 = min(self.size[1] * SS, int(math.ceil(bbox[3])) + 3)
        if x1 <= x0 or y1 <= y0:
            return
        tile = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))
        fn(ImageDraw.Draw(tile), x0, y0)
        self.img.alpha_composite(tile, (x0, y0))

    def p(self, x, y):
        return ((x - self.ox) * SS, (y - self.oy) * SS)

    def visible(self, x0, y0, x1, y1, pad=0):
        return not (x1 - self.ox < -pad or x0 - self.ox > self.size[0] + pad or y1 - self.oy < -pad
                    or y0 - self.oy > self.size[1] + pad)

    @staticmethod
    def _bbox(pts, pad=0.0):
        xs = [q[0] for q in pts]
        ys = [q[1] for q in pts]
        return (min(xs) - pad, min(ys) - pad, max(xs) + pad, max(ys) + pad)

    def polygon(self, pts, fill):
        if fill[3] <= 0:
            return
        sp = [self.p(*q) for q in pts]
        self._paint(fill, self._bbox(sp), lambda d, ox, oy: d.polygon([(x - ox, y - oy) for x, y in sp], fill=fill))

    def polyline(self, pts, color, width):
        if color[3] <= 0:
            return
        sp = [self.p(*q) for q in pts]
        wpx = max(1, int(round(width * SS)))
        self._paint(color, self._bbox(sp, wpx), lambda d, ox, oy: d.line([(x - ox, y - oy) for x, y in sp], fill=color,
                                                                          width=wpx, joint="curve"))

    def line(self, a, b, color, width):
        self.polyline([a, b], color, width)

    def rect(self, x, y, w, h, fill):
        if fill[3] <= 0 or w <= 0 or h <= 0:
            return
        x0, y0 = self.p(x, y)
        x1, y1 = self.p(x + w, y + h)
        x0, y0 = max(x0, -4.0), max(y0, -4.0)
        x1, y1 = min(x1, self.size[0] * SS + 4.0), min(y1, self.size[1] * SS + 4.0)
        if x1 <= x0 or y1 <= y0:
            return
        self._paint(fill, (x0, y0, x1, y1), lambda d, ox, oy: d.rectangle([x0 - ox, y0 - oy, max(x0, x1 - 1) - ox, max(y0, y1 - 1) - oy], fill=fill))

    def circle(self, c, r, fill):
        if fill[3] <= 0 or r <= 0:
            return
        x, y = self.p(*c)
        b = (x - r * SS, y - r * SS, x + r * SS, y + r * SS)
        self._paint(fill, b, lambda d, ox, oy: d.ellipse([b[0] - ox, b[1] - oy, b[2] - ox, b[3] - oy], fill=fill))

    def ring(self, c, r, color, width):
        if color[3] <= 0 or r <= 0:
            return
        x, y = self.p(*c)
        hw = width * SS / 2
        b = (x - r * SS - hw, y - r * SS - hw, x + r * SS + hw, y + r * SS + hw)
        self._paint(color, b, lambda d, ox, oy: d.ellipse([b[0] - ox, b[1] - oy, b[2] - ox, b[3] - oy], outline=color,
                                                          width=max(1, int(round(width * SS)))))

    def result(self):
        return None if self.img is None else self.img.reduce(SS)

    def composite_onto(self, frame: Image.Image):
        if self.img is not None:
            frame.alpha_composite(self.img.reduce(SS))


def level_subtitle(number: int) -> str:
    """The trace omits the subtitle; read it (read only) from the level data script."""
    for path in sorted((ROOT / "data/levels").glob(f"level_{number:02d}_*.gd")):
        m = re.search(r'"subtitle"\s*:\s*"([^"]*)"', path.read_text(encoding="utf-8"))
        if m:
            return m.group(1)
    return ""


class Renderer:
    def __init__(self, trace: dict):
        self.trace = trace
        st = trace["static"]
        self.st = st
        self.frames = trace["frames"]
        self.number = int(st["level"])
        self.title = str(st.get("title", ""))
        self.subtitle = level_subtitle(self.number)
        self.font_cache = {}
        # ---- parallax strips: tiles laid out in holder space, modulated, pre-scaled once.
        self.layers = []
        for info in sorted(st["layers"], key=lambda l: l["z"]):
            tex = Image.open(ROOT / info["texture"]).convert("RGBA")
            size = (int(round(info["size"][0])), int(round(info["size"][1])))
            mod = info.get("modulate", [1, 1, 1, 1])
            scaled = multiply_rgba(tex.resize(size, Image.Resampling.BILINEAR), mod)
            flipped = scaled.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            xs = [t["x"] for t in info["tiles"]]
            x0 = min(min(xs), -W)
            right = max(xs) + size[0]
            height = size[1] + (896 if info["name"] == "far" else 0)
            strip = Image.new("RGBA", (int(round(right - x0)), height), (0, 0, 0, 0))
            if info["name"] == "far":  # ColorRect base under the far layer (parallax_backdrop.gd)
                base = tinted(FACE, mod)
                ImageDraw.Draw(strip).rectangle([int(-W - x0), size[1] - 4, int(-W - x0 + len(xs) * size[0]) - 1, height - 1],
                                                fill=base)
            for t in info["tiles"]:
                paste_rgba(strip, flipped if t["flip"] else scaled, int(round(t["x"] - x0)), 0)
            self.layers.append((strip.convert("RGBa"), x0))
        # ---- heroine atlas (contract named by the trace).
        contract = json.loads((ROOT / st["contract"]).read_text(encoding="utf-8"))
        self.contract = contract
        atlas = Image.open(ROOT / contract["atlas"].replace("res://", "")).convert("RGBA")
        cw, ch = contract["cell_size"]
        cols = int(contract["columns"])
        self.cell_w, self.cell_h = cw, ch
        self.pivot = contract["pivot"]
        self.hero_scale = float(contract["display_scale"])
        self.cells = []
        for row in range(int(round(atlas.height / ch))):
            for col in range(cols):
                cell = atlas.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch)).convert("RGBa")
                self.cells.append((cell, cell.transpose(Image.Transpose.FLIP_LEFT_RIGHT)))
        # ---- foreground silhouettes (placeholder fronds, one per foreground x, seed = index).
        self.leaves = []
        n_leaves = len(self.frames[0]["leaves"]) if self.frames else 0
        if st.get("foreground_kind") == "placeholder":
            for i in range(n_leaves):
                self.leaves.append(self._build_frond(i))
        # ---- terrain over the union of all camera views.
        cams = np.array([f["camera"] for f in self.frames], dtype=float)
        pad = 96
        self.tx0 = int(math.floor(cams[:, 0].min() - W / 2 - pad))
        self.ty0 = int(math.floor(cams[:, 1].min() - H / 2 - pad))
        self.tx1 = int(math.ceil(cams[:, 0].max() + W / 2 + pad))
        self.ty1 = int(math.ceil(cams[:, 1].max() + H / 2 + pad))
        self.terrain = self._build_terrain().convert("RGBa")
        # ---- reconstructed HUD/event timeline.
        self.ability_ticks = [(e["tick"], e["detail"]) for e in trace["events"] if e["event"] == "ability"]
        self.respawn_ticks = [e["tick"] for e in trace["events"] if e["event"] == "respawn"]
        restored = [e["tick"] for e in trace["events"] if e["event"] == "restored"]
        self.goal_active_tick = restored[0] + GIFT_TICKS if restored else None
        self.finished_index = None   # first frame after the level stopped ticking (exit walk done)
        for i in range(1, len(self.frames)):
            if self.frames[i]["tick"] == self.frames[i - 1]["tick"]:
                self.finished_index = i
                break
        self.sprouts = []
        if self.goal_active_tick is not None:
            by_tick = {f["tick"]: f for f in self.frames}
            fr = by_tick.get(self.goal_active_tick)
            if fr:
                self.sprouts = [tuple(e["p"]) for e in fr["enemies"] if e["state"] in ("dead", "dying")]

    def font(self, size: int) -> ImageFont.FreeTypeFont:
        if size not in self.font_cache:
            self.font_cache[size] = ImageFont.truetype(str(FONT_PATH), size)
        return self.font_cache[size]

    # ------------------------------------------------------------------ static builds
    def _build_frond(self, seed_value: int):
        """foliage_placeholder.gd with the same RNG sequence; returns (RGBa image, local offset)."""
        ox, oy, w, h = -260, -40, 960, 380
        s = Shapes((ox, oy), (w, h))
        rng = PCG32(7919 + seed_value * 104729)
        colour = rgba((0.09, 0.05, 0.10), 0.96)
        count = 5 + rng.randi() % 3
        for _ in range(count):
            root = (rng.randf_range(0, 420), 200.0)
            length = rng.randf_range(110, 190)
            angle = rng.randf_range(-2.4, -0.7)
            tip = (root[0] + math.cos(angle) * length, root[1] + math.sin(angle) * length)
            bend = ((root[0] + tip[0]) * 0.5 + rng.randf_range(-30, 30), (root[1] + tip[1]) * 0.5 + rng.randf_range(-10, 20))
            dx, dy = tip[0] - root[0], tip[1] - root[1]
            ln = math.hypot(dx, dy) or 1.0
            nx, ny = dy / ln, -dx / ln   # Vector2.orthogonal() = (y, -x)
            pts, left = [], []
            for step in range(11):
                t = step / 10.0
                a = (root[0] + (bend[0] - root[0]) * t, root[1] + (bend[1] - root[1]) * t)
                b = (bend[0] + (tip[0] - bend[0]) * t, bend[1] + (tip[1] - bend[1]) * t)
                p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
                width = 16.0 * math.sin(t * math.pi) + 2.0
                pts.append((p[0] + nx * width, p[1] + ny * width))
                left.append((p[0] - nx * width, p[1] - ny * width))
            s.polygon(pts + left[::-1], colour)
        s.rect(-20, 196, 480, 120, colour)
        return s.result().convert("RGBa"), (ox, oy)

    def _build_terrain(self) -> Image.Image:
        st = self.st
        tstyle = st["terrain"]
        tint = tstyle.get("tint", [1, 1, 1, 1])
        top = multiply_rgba(Image.open(ROOT / tstyle["texture"]).convert("RGBA"), tint)
        gw, gh = top.size
        source_top, source_edge, scale = float(tstyle["source_top"]), float(tstyle["source_edge"]), float(tstyle["scale"])
        X0, Y0 = self.tx0, self.ty0
        img = Image.new("RGBA", (self.tx1 - X0, self.ty1 - Y0), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)

        def box(x, y, w, h):
            return [int(round(x - X0)), int(round(y - Y0)), int(round(x - X0 + w)) - 1, int(round(y - Y0 + h)) - 1]

        def visible(x, y, w, h):
            return x + w > X0 and x < self.tx1 and y + h > Y0 and y < self.ty1

        def put_region(src_box, dest_x, dest_y, dest_w, dest_h):
            dw, dh = int(round(dest_w)), int(round(dest_h))
            if dw <= 0 or dh <= 0:
                return
            src_box = (max(0.0, src_box[0]), max(0.0, src_box[1]), min(float(gw), src_box[2]), min(float(gh), src_box[3]))
            if src_box[2] <= src_box[0] or src_box[3] <= src_box[1]:
                return
            piece = top.resize((dw, dh), Image.Resampling.BILINEAR, box=src_box)
            paste_rgba(img, piece, int(round(dest_x - X0)), int(round(dest_y - Y0)))

        face_col, lip_col = tinted(FACE, tint), tinted(LIP, tint)
        source_h = gh - source_top
        for (x, y, w, h) in st["solids"]:
            if not visible(x, y - 40, w, h + 40):
                continue
            # Clamp huge blocks to the drawn area (pure fill outside does not matter).
            cy0, cy1 = max(y, Y0 - 50), min(y + h, self.ty1 + 50)
            d.rectangle(box(x, cy0, w, cy1 - cy0), fill=face_col)
            tile_w = gw * scale
            band_top = y - (source_edge - source_top) * scale
            visible_h = min(source_h * scale, y + h - band_top)
            cx, tile = x, 0
            while cx < x + w - 0.01:
                width = min(tile_w, x + w - cx)
                src_w = width / scale
                src_x = math.fmod(cx * 0.37 + tile * 611.0, max(1.0, gw - src_w))
                if src_x < 0:
                    src_x += max(1.0, gw - src_w)
                put_region((src_x, source_top, src_x + src_w, source_top + visible_h / scale), cx, band_top, width, visible_h)
                cx += width
                tile += 1
            d.rectangle(box(x, y, w, 2), fill=lip_col)
            d.rectangle(box(x, cy0, 2, cy1 - cy0), fill=RIM + (255,))
            d.rectangle(box(x + w - 2, cy0, 2, cy1 - cy0), fill=RIM + (255,))
        for (x, y, w, h) in st["one_way"]:
            if not visible(x, y, w, h + 40):
                continue
            d.rectangle(box(x, y, w, h + 10), fill=tinted(LEDGE, tint))
            sx = math.fmod(x, gw * 0.5)
            if sx < 0:
                sx += gw * 0.5
            put_region((sx, source_edge, sx + w / scale, source_edge + h / scale), x, y, w, h)
            d.rectangle(box(x, y, w, 2), fill=lip_col)
            by = y + h + 10
            cxm = x + w / 2
            d.polygon([(x + 8 - X0, by - Y0), (x + w - 8 - X0, by - Y0), (cxm + 24 - X0, by + 22 - Y0),
                       (cxm - 24 - X0, by + 22 - Y0)], fill=FACE + (255,))
        return img

    # ------------------------------------------------------------------ per-object drawing
    def draw_goal_source(self, s: Shapes, phase: float, active: bool, t: float):
        sx, sy = self.st["goal"]["position"]
        if not s.visible(sx - 270, sy - 320, sx + 270, sy + 10, 20):
            return
        o = lambda x, y: (sx + x, sy + y)
        outline = [(-190, 0), (-170, -150), (-120, -260), (-40, -300), (-8, -230), (10, -232), (50, -310), (130, -270),
                   (175, -160), (200, 0)]
        s.polygon([o(*q) for q in outline], hexc("231629"))
        s.polyline([o(*q) for q in outline], hexc("C2552C"), 3)
        s.line(o(-8, -230), o(0, 0), hexc("120A16"), 10)
        if active:
            flow = phase
            bottom = -230.0 + 230.0 * min(1.0, flow * 1.6)
            s.line(o(0, -232), o(0, bottom), hexc("7FF0E2"), 8)
            s.line(o(-3, -232), o(-3, bottom), hexc("D6FFF8"), 2)
            pool = max(0.0, min(1.0, flow * 1.6 - 0.6))
            if pool > 0.0:
                s.rect(sx - 260 * pool, sy - 10, 520 * pool, 10, hexc("2BB3B1"))
                s.line(o(-260 * pool, -10), o(260 * pool, -10), hexc("A8FFF3"), 2)
            s.circle(o(0, -240), 60.0 * flow, rgba((0.5, 1.0, 0.95), 0.15 * flow))
        else:
            pulse = 0.5 + 0.5 * math.sin(t * 2.0)
            s.circle(o(0, -238), 6.0 + pulse * 3.0, rgba((0.5, 0.95, 0.9), 0.35 + 0.3 * pulse))

    def draw_goal_exit(self, s: Shapes, t: float):
        px, py = self.st["goal"]["position"]
        if not s.visible(px - 110, py - 210, px + 110, py + 5, 20):
            return
        o = lambda x, y: (px + x, py + y)
        stone, rim = hexc("231629"), hexc("C2552C")
        for side in (-1.0, 1.0):
            pillar = [o(side * 70 - 18, 0), o(side * 70 - 14, -170), o(side * 70 + 14, -176), o(side * 70 + 18, 0)]
            s.polygon(pillar, stone)
            s.polyline(pillar, rim, 2)
        s.rect(px - 96, py - 196, 192, 26, stone)
        s.line(o(-96, -196), o(96, -196), rim, 2)
        glow = 0.6 + 0.4 * math.sin(t * 2.0)
        s.rect(px - 52, py - 170, 104, 170, rgba((0.45, 0.95, 0.9), 0.10 + 0.08 * glow))
        for i in range(4):
            tt = math.fmod(t * 0.5 + i / 4.0, 1.0)
            s.circle(o(-30 + i * 20, -20 - tt * 140), 3.0 * (1.0 - tt) + 1.0, rgba((0.6, 1.0, 0.95), 0.7 * (1.0 - tt)))

    def draw_platform(self, s: Shapes, at, size):
        x, y = at
        w, h = size
        if not s.visible(x, y, x + w, y + h + 30, 10):
            return
        s.rect(x, y, w, h + 8, hexc("2A1A30"))
        s.line((x, y + 1), (x + w, y + 1), hexc("E58A45"), 2)
        s.line((x + 6, y + h * 0.6), (x + w - 6, y + h * 0.6), hexc("4A2A40"), 2)
        s.polygon([(x + 10, y + h + 8), (x + w - 10, y + h + 8), (x + w * 0.5 + 18, y + h + 26), (x + w * 0.5 - 18, y + h + 26)],
                  hexc("1E1426"))

    def draw_husk(self, s: Shapes, e: dict, variant: str, size):
        if not e["visible"] or e["state"] == "dead":
            return
        px, py = e["p"]
        sw, sh = size
        if not s.visible(px - sw - 40, py - sh - 40, px + sw + 40, py + 5, 20):
            return
        state, st, direction = e["state"], e["t"], e["dir"]
        squash, lean, alpha, flash = 1.0, 0.0, 1.0, False
        if state == "windup":
            squash = 0.82 - 0.06 * math.sin(st * 40.0)
            lean = -8.0 * direction * sw / 46.0
        elif state == "lunge":
            squash, lean = 1.08, 12.0 * direction * sw / 46.0
        elif state == "recover":
            squash = 0.92
        elif state == "stagger":
            flash = int(st * 30.0) % 2 == 0
        elif state == "dying":
            alpha = 1.0 - st / 0.45
            squash = 1.0 - st
        h = sh * squash
        w = sw * (2.0 - squash) * 0.5
        body = hexc("E9E2C8" if flash else "1E1424", alpha)
        rim = hexc("C2552C" if variant == "husk" else "E07A3A", alpha)
        o = lambda x, y: (px + x, py + y)
        pts = [(-w - 4, 0), (-w, -h * 0.55), (-w * 0.55 + lean * 0.5, -h * 0.9), (lean, -h), (w * 0.55 + lean * 0.5, -h * 0.9),
               (w, -h * 0.55), (w + 4, 0)]
        s.polygon([o(*q) for q in pts], body)
        s.polyline([o(*q) for q in pts], rim, 2)
        spikes = 5 if variant == "husk" else 9
        for i in range(spikes):
            x = -w + (2.0 * w) * (i + 0.5) / spikes + lean * 0.6
            base_y = -h * (0.62 + 0.25 * math.sin(i * 1.7))
            sgn = 1.0 if x + 0.01 > 0 else -1.0
            s.line(o(x, base_y), o(x + 6.0 * sgn, base_y - 16.0 * sh / 52.0), rim, 2)
        eye = hexc("FFE08A" if state == "windup" else "F2A93B", alpha)
        ex = direction * w * 0.35 + lean
        ew = 7.0 * sw / 46.0
        s.line(o(ex - ew, -h * 0.62), o(ex + ew, -h * 0.58), eye, 3)
        if state == "windup":
            s.circle(o(ex, -h * 0.6), (10.0 + 4.0 * math.sin(st * 30.0)) * sw / 46.0, rgba((1.0, 0.75, 0.3), 0.25))

    def draw_checkpoint(self, s: Shapes, at, active: bool, t: float):
        px, py = at
        if not s.visible(px - 40, py - 120, px + 40, py + 5, 20):
            return
        o = lambda x, y: (px + x, py + y)
        pts = [(-16, 0), (-12, -70), (0, -82), (12, -70), (16, 0)]
        s.polygon([o(*q) for q in pts], hexc("2B1C33"))
        s.polyline([o(*q) for q in pts], hexc("7A3B3E"), 2)
        if active:
            glow = 0.75 + 0.25 * math.sin(t * 3.0)
            s.circle(o(0, -96), 16.0 * glow, rgba((0.45, 0.95, 0.9), 0.25))
            s.circle(o(0, -96), 7.0, hexc("8FF2E6"))
        else:
            s.circle(o(0, -96), 5.0, hexc("5A3A44"))

    def draw_spring(self, s: Shapes, at, taken: bool, t: float):
        px, py = at
        if not s.visible(px - 40, py - 100, px + 40, py + 5, 20):
            return
        o = lambda x, y: (px + x, py + y)
        s.polygon([o(-36, 0), o(-28, -22), o(28, -22), o(36, 0)], hexc("2B1C33"))
        s.line(o(-28, -22), o(28, -22), hexc("E58A45"), 2)
        if taken:
            s.line(o(-22, -24), o(22, -24), hexc("3A8E93"), 3)
            return
        pulse = 0.5 + 0.5 * math.sin(t * 3.4)
        s.line(o(-22, -24), o(22, -24), hexc("7FF0E2"), 3)
        for i in range(3):
            tt = math.fmod(t * 0.8 + i / 3.0, 1.0)
            x = (i - 1.0) * 10.0
            s.circle(o(x, -26.0 - tt * 54.0), 4.0 * (1.0 - tt) + 1.0, rgba((0.55, 0.98, 0.92), 0.85 * (1.0 - tt)))
        s.circle(o(0, -40), 22.0 + pulse * 6.0, rgba((0.4, 0.95, 0.9), 0.12))

    def draw_gate(self, s: Shapes, rect, phase: float):
        x, y, w, h = rect
        if not s.visible(x - 40, y - 30, x + w + 40, y + h + 20, 20):
            return
        alpha = 1.0 - phase
        if alpha <= 0.0:
            return
        thorn = rgba((0.13, 0.07, 0.13), alpha)
        rim = rgba((0.76, 0.33, 0.17), alpha)
        shrink = 1.0 - phase * 0.6
        cxm = x + w / 2
        count = int(h / 28.0)
        for i in range(count):
            yy = y + h - h * (i + 0.5) / count * shrink
            if not s.visible(cxm - 40, yy - 30, cxm + 40, yy + 20, 10):
                continue
            cx = cxm + math.sin(i * 2.1) * 8.0
            pts = [(cx - 30, yy + 14), (cx, yy - 22), (cx + 30, yy + 14)]
            s.polygon(pts, thorn)
            s.polyline(pts, rim, 2)
        s.rect(x + 14, y + h - h * shrink, w - 28, h * shrink, thorn)

    def draw_thorns(self, s: Shapes, rect):
        x, y, w, h = rect
        if not s.visible(x, y, x + w, y + h, 10):
            return
        s.rect(x, y + h - 8, w, 8, hexc("1A0F1E"))
        count = max(1, int(w / 18.0))
        width = w / count
        for i in range(count):
            xx = x + width * i
            tip = (xx + width * 0.5 + math.sin(i * 1.3) * 3.0, y + abs(math.sin(i * 2.7)) * h * 0.35)
            s.polygon([(xx, y + h), tip, (xx + width, y + h)], hexc("2A1626"))
            s.line((xx + width * 0.5, y + h - 4), tip, hexc("C2552C"), 1.5)

    def draw_sprout(self, s: Shapes, at, age: float):
        px, py = at
        if not s.visible(px - 20, py - 40, px + 20, py + 5, 10):
            return
        grow = smoothstep(0.0, 1.5, min(age, 2.0))
        if grow <= 0.0:
            return
        stem = (px, py - 28.0 * grow)
        s.line((px, py), stem, hexc("3E7A5A"), 3)
        for side in (-1.0, 1.0):
            s.polygon([stem, (stem[0] + side * 14.0 * grow, stem[1] - 6.0 * grow), (stem[0] + side * 6.0 * grow, stem[1] + 4.0 * grow)],
                      hexc("5FBF8A"))
        s.circle(stem, 3.0 * grow, hexc("7FF0E2"))

    def draw_pool(self, s: Shapes, rect, t: float):
        x, y, w, h = rect
        if not s.visible(x, y - 10, x + w, y + h, 10):
            return
        s.rect(x, y + 10, w, h - 10, hexc("0E3B4A"))
        s.rect(x, y, w, 16, hexc("1F8F98"))
        steps = int(w / 12.0) + 1
        pts = []
        for i in range(steps + 1):
            px = x + w * i / steps
            pts.append((px, y + 2.0 + math.sin(t * 2.4 + px * 0.05) * 2.0))
        s.polyline(pts, hexc("6FE3D6"), 2)

    def draw_fx(self, s: Shapes, e: dict):
        kind, (px, py), d, t = e["kind"], e["p"], e["dir"], e["t"]
        if kind == "gift":
            tx, ty = e.get("target", e["p"])
            k = smoothstep(0.0, 1.0, t)
            pos = (px + (tx - px) * k, py + (ty - py) * k - math.sin(t * math.pi) * 80.0)
            s.circle(pos, 9.0, rgba(WATER, 1.0 - t * 0.5))
            s.circle(pos, 18.0, rgba(WATER, 0.2))
            return
        if not s.visible(px - 160, py - 200, px + 160, py + 120):
            return
        if kind == "slash":
            radius = 46.0 + 10.0 * t
            start = -1.2 if d > 0.0 else math.pi - 1.2
            pts = []
            for i in range(13):
                a = start + 2.4 * i / 12.0
                pts.append((px + math.cos(a) * radius - d * 18.0, py + math.sin(a) * radius))
            s.polyline(pts, rgba(WATER, 1.0 - t), 10.0 * (1.0 - t) + 2.0)
            s.polyline(pts, rgba(FOAM, 0.9 * (1.0 - t)), 3)
        elif kind == "hit":
            for i in range(8):
                a = math.tau * i / 8.0
                c, sn = math.cos(a), math.sin(a)
                r0, r1 = 10.0 * (1.0 + t * 3.0), 24.0 * (1.0 + t * 2.0)
                s.line((px + c * r0, py + sn * r0), (px + c * r1, py + sn * r1), rgba(FOAM, 1.0 - t), 3)
        elif kind == "dash":
            for i in range(5):
                y = py - 24.0 + i * 12.0
                length = 90.0 * (1.0 - t) + 20.0
                s.line((px - d * 10.0, y), (px - d * length, y), rgba(WATER, 0.8 * (1.0 - t)), 4)
        elif kind in ("dash_end", "footstep", "jump", "land"):
            count = 6 if kind == "land" else 4
            for i in range(count):
                sv = (i / (count - 1)) * 2.0 - 1.0
                drop = (px + sv * 26.0 * (0.5 + t), py - 18.0 * math.sin(t * math.pi) - 4.0)
                s.circle(drop, 3.5 * (1.0 - t) + 1.0, rgba(WATER, 0.85 * (1.0 - t)))
        elif kind == "leap":
            height = 150.0 * math.sin(min(1.0, t * 1.6) * math.pi * 0.5)
            width = 26.0 * (1.0 - t * 0.6)
            s.rect(px - width * 0.5, py - height + 40.0, width, height, rgba(WATER, 0.6 * (1.0 - t)))
            for i in range(6):
                a = -math.pi * 0.5 + (i - 2.5) * 0.35
                s.circle((px + math.cos(a) * 60.0 * t, py + math.sin(a) * 60.0 * t + 30), 4.0 * (1.0 - t) + 1.0,
                         rgba(FOAM, 1.0 - t))
        elif kind == "hurt":
            s.circle((px, py), 30.0 * (0.5 + t), rgba((1.0, 0.55, 0.4), 0.4 * (1.0 - t)))
        elif kind in ("vanish", "respawn", "restore_touch"):
            s.ring((px, py), 20.0 + 50.0 * t, rgba(WATER, 1.0 - t), 3)
        elif kind in ("spring", "checkpoint"):
            s.ring((px, py), 16.0 + 70.0 * t, rgba(WATER, 0.9 * (1.0 - t)), 4)
            s.circle((px, py), 30.0 * (1.0 - t), rgba(WATER, 0.2 * (1.0 - t)))

    def draw_hero(self, frame: Image.Image, hero: dict, origin: np.ndarray):
        if hero["alpha"] <= 0.0:
            return
        cell, cell_flipped = self.cells[int(hero["cell"])]
        src = cell_flipped if hero["flip"] else cell
        sc = self.hero_scale
        # drawing_animator: offset = (-(cw - px) if flip else -px, -py), scaled about the feet.
        off_x = -(self.cell_w - self.pivot[0]) if hero["flip"] else -self.pivot[0]
        tlx = hero["p"][0] - origin[0] + off_x * sc
        tly = hero["p"][1] - origin[1] - self.pivot[1] * sc
        ix, iy = math.floor(tlx), math.floor(tly)
        fx, fy = tlx - ix, tly - iy
        size = (int(math.ceil(self.cell_w * sc)) + 2, int(math.ceil(self.cell_h * sc)) + 2)
        img = src.transform(size, Image.Transform.AFFINE, (1 / sc, 0, -fx / sc, 0, 1 / sc, -fy / sc),
                            Image.Resampling.BILINEAR).convert("RGBA")
        if hero["alpha"] < 1.0:
            a = np.asarray(img).copy()
            a[..., 3] = (a[..., 3].astype(np.float32) * hero["alpha"] + 0.5).astype(np.uint8)
            img = Image.fromarray(a, "RGBA")
        paste_rgba(frame, img, ix, iy)

    def draw_leaves(self, frame: Image.Image, leaves, origin: np.ndarray):
        for i, (x, y) in enumerate(leaves):
            if i >= len(self.leaves):
                break
            img, (lx, ly) = self.leaves[i]
            tlx, tly = x + lx - origin[0], y + ly - origin[1]
            if tlx > W or tly > H or tlx + img.width < 0 or tly + img.height < 0:
                continue
            ix, iy = math.floor(tlx), math.floor(tly)
            fx, fy = tlx - ix, tly - iy
            moved = img.transform((img.width + 1, img.height + 1), Image.Transform.AFFINE, (1, 0, -fx, 0, 1, -fy),
                                  Image.Resampling.BILINEAR).convert("RGBA")
            paste_rgba(frame, moved, ix, iy)

    # ------------------------------------------------------------------ HUD (reconstructed timeline)
    def hud_state(self, index: int, fade_out_start: int | None) -> dict:
        fr = self.frames[index]
        tick = fr["tick"]
        frame_no = index + 1   # game _process frames since the level loaded
        fade = max(0.0, 1.0 - frame_no / FADE_TICKS)
        for rt in self.respawn_ticks:
            if rt - RESPAWN_TICKS <= tick < rt:
                fade = max(fade, (tick - (rt - RESPAWN_TICKS)) / RESPAWN_TICKS * 0.85)
            elif rt <= tick < rt + FADE_TICKS:
                fade = max(fade, 0.85 - (tick - rt) / FADE_TICKS)
        if fade_out_start is not None and index >= fade_out_start:
            fade = max(fade, min(1.0, (index - fade_out_start + 1) / FADE_TICKS))
        hint, hint_time = "", 0.0
        for at, ability in self.ability_ticks:
            remaining = HINT_TIME - (tick - at) / FPS
            if tick >= at and remaining > 0.0:
                hint, hint_time = HINTS.get(ability, ability), remaining
        title_time = max(0.0, TITLE_TIME - frame_no / FPS)
        return {"health": fr.get("health", 3), "fade": fade, "hint": hint, "hint_time": hint_time, "title_time": title_time}

    @staticmethod
    def envelope(remaining, total, fade_in, fade_out):
        return max(0.0, min(1.0, (total - remaining) / fade_in)) * max(0.0, min(1.0, remaining / fade_out))

    def centered(self, layer: Image.Image, text: str, y: float, size: int, colour):
        if not text or colour[3] <= 0:
            return
        f = self.font(size)
        ImageDraw.Draw(layer).text(((W - f.getlength(text)) * 0.5, y), text, font=f, anchor="ls", fill=colour)

    def draw_hud(self, frame: Image.Image, hud: dict):
        s = Shapes(np.zeros(2))
        health = int(hud["health"])
        for i in range(3):
            cx, cy = 36 + i * 30, 36
            shape = [(cx, cy - 13), (cx + 8, cy - 1), (cx + 6, cy + 7), (cx, cy + 10), (cx - 6, cy + 7), (cx - 8, cy - 1)]
            s.polygon(shape, hexc("7FF0E2") if i < health else rgba((0.2, 0.12, 0.2), 0.7))
            s.polyline(shape + [shape[0]], rgba((0.95, 0.85, 0.7), 0.6), 1.5)
        s.composite_onto(frame)
        text = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        drew = False
        if hud["title_time"] > 0.0:
            a = self.envelope(hud["title_time"], TITLE_TIME, 0.6, 0.9)
            self.centered(text, self.title, 250, 40, rgba((0.98, 0.92, 0.80), a))
            self.centered(text, self.subtitle, 292, 20, rgba((0.85, 1.0, 0.97), a * 0.85))
            drew = True
        if hud["hint_time"] > 0.0 and hud["hint"]:
            a = self.envelope(hud["hint_time"], HINT_TIME, 0.3, 0.5)
            self.centered(text, hud["hint"], 120, 22, rgba((0.97, 0.9, 0.78), a))
            drew = True
        if drew:
            frame.alpha_composite(text)
        if hud["fade"] > 0.0:
            frame.alpha_composite(Image.new("RGBA", (W, H), rgba(FADE_RGB, hud["fade"])))

    # ------------------------------------------------------------------ frame
    def render(self, index: int, fade_out_start: int | None = None) -> Image.Image:
        fr = self.frames[index]
        st = self.st
        cam = np.array(fr["camera"], dtype=float)
        origin = cam - VIEW * 0.5
        t = fr["tick"] / FPS
        frame = Image.new("RGBA", (W, H), CLEAR)
        for (strip, x0), (hx, hy) in zip(self.layers, fr["layers"]):
            # screen = holder + local - origin  ->  local = screen + origin - holder; strip x = local - x0
            frame.alpha_composite(shift_premul(strip, origin[0] - hx - x0, origin[1] - hy))
        goal_kind = st["goal"]["kind"]
        goal_phase = float(fr.get("goal", 0.0))
        goal_active = self.goal_active_tick is not None and fr["tick"] >= self.goal_active_tick
        if goal_kind == "source":  # z -5
            below = Shapes(origin)
            self.draw_goal_source(below, goal_phase, goal_active, t)
            below.composite_onto(frame)
        frame.alpha_composite(shift_premul(self.terrain, origin[0] - self.tx0, origin[1] - self.ty0))  # z0
        mid = Shapes(origin)
        for at, size in zip(fr["platforms"], st["platform_sizes"]):  # z1
            self.draw_platform(mid, at, size)
        if goal_kind != "source":  # z2 exit arch (tree order before husks)
            self.draw_goal_exit(mid, t)
        for e, kind, size in zip(fr["enemies"], st["enemy_kinds"], st["enemy_sizes"]):  # z2
            self.draw_husk(mid, e, kind, size)
        for at, active in zip(st["checkpoints"], fr["checkpoints"]):  # z3
            self.draw_checkpoint(mid, at, active, t)
        for at, taken in zip(st["springs"], fr["springs"]):
            self.draw_spring(mid, at, taken, t)
        for rect, phase in zip(st["gates"], fr["gates"]):
            self.draw_gate(mid, rect, phase)
        for rect in st["thorns"]:  # z4
            self.draw_thorns(mid, rect)
        if self.goal_active_tick is not None:
            for at in self.sprouts:
                self.draw_sprout(mid, at, (fr["tick"] - self.goal_active_tick) / FPS)
        for rect in st["water"]:  # z5
            self.draw_pool(mid, rect, t)
        mid.composite_onto(frame)
        self.draw_hero(frame, fr["hero"], origin)  # z10
        top = Shapes(origin)  # z20
        for e in fr["fx"]:
            self.draw_fx(top, e)
        top.composite_onto(frame)
        self.draw_leaves(frame, fr["leaves"], origin)  # z40
        self.draw_hud(frame, self.hud_state(index, fade_out_start))
        return frame

    def segment_range(self) -> tuple[int, int | None]:
        """Frames shown in the full-game cut: all frames up to the moment the level stopped ticking,
        plus the game's 0.45 s fade-out. Frames after that are frozen duplicates (the recorder keeps
        sampling after level_finished), so they are trimmed. Returns (end_exclusive, fade_start)."""
        if self.finished_index is None:
            return len(self.frames), None
        end = min(len(self.frames), self.finished_index + FADE_TICKS)
        return end, self.finished_index


def font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONT_PATH), size)


def label(img: Image.Image, size: int = 14) -> Image.Image:
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    f = font(size)
    tw = f.getlength(LABEL)
    x, y = img.width - tw - 12, img.height - 10
    d.text((x + 1, y + 1), LABEL, font=f, anchor="ls", fill=(0, 0, 0, 90))
    d.text((x, y), LABEL, font=f, anchor="ls", fill=(255, 255, 255, 153))
    out = img.copy()
    out.alpha_composite(layer)
    return out


def title_card(number: int, total: int, title: str, frames: int) -> list:
    """Brief between-level card on the game's fade colour (outside the traced motion)."""
    base = rgba(FADE_RGB, 1.0)
    out = []
    for i in range(frames):
        a = min(1.0, i / 10.0) * min(1.0, (frames - 1 - i) / 10.0)
        img = Image.new("RGBA", (W, H), base)
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        for text, y, size, col in ((f"Level {number} of {total}", 330, 22, (0.85, 1.0, 0.97)), (title, 380, 34, (0.98, 0.92, 0.80))):
            f = font(size)
            d.text(((W - f.getlength(text)) * 0.5, y), text, font=f, anchor="ls", fill=rgba(col, a * 0.9))
        img.alpha_composite(layer)
        out.append(label(img))
    return out


def ffmpeg_writer(path: Path) -> subprocess.Popen:
    cmd = [FFMPEG, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
           "-i", "-", "-an", "-c:v", "libx264", "-preset", "medium", "-crf", "20", "-pix_fmt", "yuv420p", "-r", str(FPS),
           "-g", "120", "-movflags", "+faststart", str(path)]
    return subprocess.Popen(cmd, stdin=subprocess.PIPE)


def render_segment(job: dict) -> dict:
    """Worker: title card + one level's trace, written to its own MP4 segment."""
    trace = json.loads(Path(job["trace"]).read_text(encoding="utf-8"))
    r = Renderer(trace)
    end, fade_start = r.segment_range()
    start = time.time()
    proc = ffmpeg_writer(Path(job["out"]))
    card = title_card(r.number, job["total"], r.title, job["card_frames"]) if job["card_frames"] else []
    for img in card:
        proc.stdin.write(img.convert("RGB").tobytes())
    for i in range(end):
        proc.stdin.write(label(r.render(i, fade_start)).convert("RGB").tobytes())
        if i % 600 == 0:
            print(f"  level {r.number}: frame {i}/{end}  {time.time() - start:.0f}s", flush=True)
    proc.stdin.close()
    if proc.wait() != 0:
        raise RuntimeError(f"ffmpeg failed for {job['out']}")
    return {"level": r.number, "title": r.title, "trace": job["trace"], "trace_frames": len(trace["frames"]),
            "card_frames": len(card), "level_frames": end, "fade_out_start_frame": fade_start,
            "trimmed_frozen_tail_frames": len(trace["frames"]) - end, "render_seconds": round(time.time() - start, 1),
            "events": trace["events"]}


def highlight_window(trace: dict, win: int = 600) -> tuple[int, float]:
    """Pick a ~10 s window that shows the most different abilities (dash / leap / sword), then the
    most ability frames. Returns (start frame, score)."""
    frames = trace["frames"]
    clips = [f["hero"]["clip"] for f in frames]
    best = (0, -1.0)
    for s0 in range(0, max(1, len(frames) - win), 30):
        seg = clips[s0:s0 + win]
        kinds = {c for c in seg if c in ("dash", "leap", "attack")}
        score = 1000.0 * len(kinds) + sum(c in ("dash", "leap", "attack") for c in seg)
        if score > best[1]:
            best = (s0, score)
    return best


def pick_still(r: Renderer) -> int:
    """One characteristic still per level: the ability its spring grants, the restoration for the
    source level, otherwise a sword hit."""
    frames = r.frames
    end, _ = r.segment_range()
    if r.goal_active_tick is not None:
        for i, f in enumerate(frames):
            if f["tick"] >= r.goal_active_tick + 90:
                return i
    gained = [a for _, a in r.ability_ticks]
    want = {"dash": "dash", "leap": "leap"}.get(gained[0] if gained else "", "attack")
    if want != "attack":
        idx = [i for i, f in enumerate(frames[:end]) if f["hero"]["clip"] == want]
        if idx:
            return idx[len(idx) // 2]
    for i, f in enumerate(frames[:end]):
        if f["hero"]["clip"] == "attack" and any(e["state"] in ("stagger", "dying") for e in f["enemies"]):
            return i
    return end // 2


def contact_sheet(traces: list, out: Path) -> list:
    tw, th = 640, 360
    cols = min(3, len(traces))
    rows = math.ceil(len(traces) / cols)
    sheet = Image.new("RGB", (cols * tw + (cols + 1) * 8, rows * (th + 28) + 8 + 32), (24, 18, 26))
    d = ImageDraw.Draw(sheet)
    d.text((8, 24), "Trace-driven mockup (motion: headless Godot; pixels: external renderer; TEMP art) - one still per level",
           font=font(17), anchor="ls", fill=(230, 220, 205))
    picks = []
    for n, path in enumerate(traces):
        r = Renderer(json.loads(Path(path).read_text(encoding="utf-8")))
        i = pick_still(r)
        img = label(r.render(i)).convert("RGB")
        img.save(out.parent / "stills" / f"level_{r.number}_still.png")
        img = img.resize((tw, th), Image.Resampling.LANCZOS)
        x = 8 + (n % cols) * (tw + 8)
        y = 32 + (n // cols) * (th + 28)
        sheet.paste(img, (x, y))
        hero = r.frames[i]["hero"]
        d.text((x, y + th + 20), f"Level {r.number}: {r.title}   tick {r.frames[i]['tick']}  [{hero['clip']} cell {hero['cell']}]",
               font=font(15), anchor="ls", fill=(230, 220, 205))
        picks.append({"level": r.number, "tick": r.frames[i]["tick"], "clip": hero["clip"]})
    sheet.save(out, quality=90)
    return picks


def ffprobe(path: Path) -> dict:
    res = subprocess.run([FFPROBE, "-v", "error", "-count_frames", "-show_entries",
                          "stream=index,codec_type,codec_name,width,height,pix_fmt,r_frame_rate,avg_frame_rate,nb_read_frames,duration",
                          "-show_entries", "format=duration,size", "-of", "json", str(path)],
                         capture_output=True, text=True, check=True)
    return json.loads(res.stdout)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def rel(p: Path) -> str:
    p = Path(p).resolve()
    return str(p.relative_to(ROOT)).replace("\\", "/") if p.is_relative_to(ROOT) else str(p)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--trace", action="append", help="trace JSON (repeat for several levels, in play order)")
    ap.add_argument("--out", default=str(ROOT / "build/source-level-preview"))
    ap.add_argument("--stills", help="comma-separated frame indices: write PNG stills for the (first) trace and exit")
    ap.add_argument("--card-seconds", type=float, default=1.0, help="between-level card length (0 disables)")
    ap.add_argument("--gif-seconds", type=float, default=10.0)
    ap.add_argument("--gif-width", type=int, default=480)
    ap.add_argument("--gif-colors", type=int, default=128)
    ap.add_argument("--jobs", type=int, default=5)
    ap.add_argument("--reuse-segments", action="store_true", help="skip rendering segments that already exist")
    args = ap.parse_args()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    traces = args.trace or sorted((str(p) for p in out.glob("trace_level_*.json")),
                                  key=lambda s: int(re.search(r"trace_level_(\d+)", s).group(1)))
    if not traces:
        print("no traces", file=sys.stderr)
        return 1
    (out / "stills").mkdir(exist_ok=True)
    if args.stills:
        r = Renderer(json.loads(Path(traces[0]).read_text(encoding="utf-8")))
        end, fade = r.segment_range()
        for idx in (int(v) for v in args.stills.split(",")):
            idx = max(0, min(len(r.frames) - 1, idx))
            path = out / "stills" / f"level_{r.number}_f{idx:05d}.png"
            label(r.render(idx, fade)).convert("RGB").save(path)
            print(path)
        return 0

    seg_dir = out / "segments"
    seg_dir.mkdir(exist_ok=True)
    card_frames = int(round(args.card_seconds * FPS))
    jobs = []
    for path in traces:
        number = int(json.loads(Path(path).read_text(encoding="utf-8"))["static"]["level"])
        jobs.append({"trace": str(Path(path).resolve()), "out": str(seg_dir / f"level_{number}.mp4"), "total": 5,
                     "card_frames": card_frames, "number": number})
    start = time.time()
    results = {}
    todo = [j for j in jobs if not (args.reuse_segments and Path(j["out"]).exists())]
    with ProcessPoolExecutor(max_workers=max(1, min(args.jobs, len(todo) or 1))) as pool:
        for res in pool.map(render_segment, todo):
            results[res["level"]] = res
            print(f"segment level {res['level']} done: {res['level_frames']} frames", flush=True)
    print("contact sheet ...", flush=True)
    picks = contact_sheet(traces, out / "contact-sheet.jpg")

    # Concatenate segments (identical encoder settings, so stream copy is exact).
    concat_list = seg_dir / "concat.txt"
    concat_list.write_text("".join(f"file '{Path(j['out']).name}'\n" for j in jobs), encoding="utf-8")
    full = out / "full-game-preview.mp4"
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", str(concat_list), "-an", "-c", "copy",
                    "-movflags", "+faststart", str(full)], check=True)

    # Highlight GIF: busiest ~10 s window across the shown levels.
    best = None
    for j in jobs:
        s0, score = highlight_window(json.loads(Path(j["trace"]).read_text(encoding="utf-8")))
        if best is None or score > best[0]:
            best = (score, j, s0)
    _, gj, gs0 = best
    gif_path = out / "highlight.gif"
    ss = (card_frames + gs0) / FPS
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-ss", f"{ss:.3f}", "-t", str(args.gif_seconds), "-i", gj["out"], "-an",
                    "-filter_complex",
                    f"fps=30,scale={args.gif_width}:-2:flags=lanczos,split[a][b];"
                    f"[a]palettegen=max_colors={args.gif_colors}:stats_mode=full[p];"
                    "[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle",
                    "-loop", "0", str(gif_path)], check=True)

    level_info = []
    for j in jobs:
        res = results.get(j["number"])
        if res is None:  # reused segment: probe it
            trace = json.loads(Path(j["trace"]).read_text(encoding="utf-8"))
            r = Renderer(trace)
            end, fade_start = r.segment_range()
            probe = ffprobe(Path(j["out"]))
            res = {"level": j["number"], "title": r.title, "trace": j["trace"], "trace_frames": len(trace["frames"]),
                   "card_frames": card_frames, "level_frames": end, "fade_out_start_frame": fade_start,
                   "trimmed_frozen_tail_frames": len(trace["frames"]) - end, "events": trace["events"],
                   "reused_segment": True, "segment_frames_ffprobe": int(probe["streams"][0]["nb_read_frames"])}
        res = dict(res)
        res["trace"] = rel(Path(res["trace"]))
        res["trace_sha256"] = sha256(Path(j["trace"]))
        res["segment"] = rel(Path(j["out"]))
        res["duration_s"] = round((int(res.get("card_frames", 0)) + int(res.get("level_frames", 0))) / FPS, 3)
        level_info.append(res)
    total_frames = sum(int(x.get("card_frames", 0)) + int(x.get("level_frames", 0)) for x in level_info if "level_frames" in x)
    report = {
        "kind": "trace-driven animation mockup (not engine-rendered gameplay footage)",
        "label": LABEL,
        "fps": FPS,
        "levels_included": [x["level"] for x in level_info],
        "levels": level_info,
        "timing_note": "One video frame per recorded 60 Hz physics tick; motion timing inside each level is unaltered. "
                       "Only the frozen post-finish tail (duplicate frames recorded after the level stops ticking) is cut, "
                       "replaced by the game's 0.45 s fade-out; a 1 s card precedes each level.",
        "hud_reconstruction": "Title/subtitle (3.2 s), ability hints (3.5 s), level fades and respawn fade are reconstructed from "
                              "trace events + game constants; subtitles read from data/levels/*.gd.",
        "expected_total_frames": total_frames or None,
        "highlight_gif": {"level": gj["number"], "start_s_in_segment": round(ss, 3), "seconds": args.gif_seconds, "fps": 30,
                          "width": args.gif_width, "colors": args.gif_colors},
        "contact_sheet_stills": picks,
        "wall_seconds": round(time.time() - start, 1),
        "outputs": {},
    }
    for p in (full, gif_path, out / "contact-sheet.jpg"):
        entry = {"path": rel(p), "bytes": p.stat().st_size, "sha256": sha256(p)}
        if p.suffix in (".mp4", ".gif"):
            probe = ffprobe(p)
            entry["ffprobe"] = probe
            entry["audio_streams"] = sum(1 for s in probe.get("streams", []) if s.get("codec_type") == "audio")
            entry["duration_s"] = float(probe.get("format", {}).get("duration", 0.0))
            v = [s for s in probe.get("streams", []) if s.get("codec_type") == "video"]
            if v:
                entry["video_frames"] = int(v[0].get("nb_read_frames", 0))
        report["outputs"][p.name] = entry
    report["silent_confirmed"] = all(v.get("audio_streams", 0) == 0 for v in report["outputs"].values())
    (out / "render_report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({k: {kk: v.get(kk) for kk in ("bytes", "duration_s", "video_frames", "audio_streams")}
                      for k, v in report["outputs"].items()}, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
