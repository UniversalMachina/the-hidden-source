"""Build the TEMPORARY heroine timing atlas from the CC0 rgsdev prototype character.

This is not heroine artwork. It is a recoloured timing stand-in so the controller,
exposure timing, pivots and events can be tested before the final whole-body
drawings exist. Source: assets/references/rgsdev-character-prototype/source.zip (CC0).

    python tools/art/prepare_temp_heroine.py
"""
from __future__ import annotations

import hashlib
import io
import json
import zipfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/references/rgsdev-character-prototype/source.zip"
OUT = ROOT / "assets/art/temp/heroine_timing"
BASE = "Animated Prototype Character/Base Character/"
CROP = (96, 96, 416, 416)  # identical crop for every drawing: shared canvas, shared pivot
CELL = 320
COLUMNS = 8
FILL = (0x2E, 0x35, 0x5C)  # heroine navy
LINE = (0xF0, 0xC6, 0x97)  # heroine ivory, keeps the stand-in readable on plum

# Clip -> list of (source drawing, exposures in 1/12 s). Order is playback order.
CLIPS = {
    "idle": {"loop": True, "frames": [("idle", 1, 3), ("idle", 2, 3), ("idle", 3, 3), ("idle", 4, 3)]},
    "run": {
        "loop": True,
        "mode": "distance",
        "stride_px": 200.0,
        "frames": [("run", i, 1) for i in range(1, 9)],
        "events": [{"frame": 0, "name": "footstep"}, {"frame": 4, "name": "footstep"}],
    },
    "jump": {"loop": False, "frames": [("jump", 4, 2), ("jump", 5, 1)], "events": [{"frame": 0, "name": "takeoff"}]},
    "fall": {"loop": True, "frames": [("jump", 7, 2), ("jump", 3, 2)]},
    "land": {"loop": False, "frames": [("jump", 8, 1), ("jump", 1, 1)], "events": [{"frame": 0, "name": "land"}]},
    "attack": {
        "loop": False,
        "frames": [("attack", 3, 1), ("attack", 5, 1), ("attack", 6, 1), ("attack", 7, 1), ("attack", 9, 1)],
        "events": [
            {"frame": 1, "name": "sword_impact"},
            {"frame": 3, "name": "sword_recovery"},
        ],
        "gameplay": {"active_frames": [1, 2], "cancel_frame": 3},
    },
    "dash": {"loop": False, "frames": [("run", 4, 1), ("run", 8, 2)], "events": [{"frame": 0, "name": "dash_burst"}]},
    "leap": {"loop": False, "frames": [("jump", 2, 2), ("jump", 5, 1)], "events": [{"frame": 0, "name": "leap_burst"}]},
    "hurt": {"loop": False, "frames": [("hit", 1, 1), ("hit", 2, 1), ("hit", 3, 1)]},
    "restore": {"loop": False, "frames": [("jump", 1, 2), ("idle", 1, 1)], "events": [{"frame": 0, "name": "restore_touch"}]},
}


def recolour(image: Image.Image) -> Image.Image:
    image = image.convert("RGBA")
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = pixels[x, y]
            if a == 0:
                # Transparent texels carry the line colour so filtering never pulls in white.
                pixels[x, y] = (*LINE, 0)
                continue
            t = (r + g + b) / 765.0  # 1 = light body fill, 0 = dark outline
            colour = tuple(round(LINE[i] + (FILL[i] - LINE[i]) * t) for i in range(3))
            pixels[x, y] = (*colour, a)
    return image


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    archive = zipfile.ZipFile(SOURCE)
    cells: list[tuple[str, int]] = []
    clips: dict = {}
    for name, definition in CLIPS.items():
        frames = []
        for group, index, exposures in definition["frames"]:
            key = (group, index)
            if key not in cells:
                cells.append(key)
            frames.append({"cell": cells.index(key), "exposures": exposures, "source": f"{group} ({index}).png"})
        clip = {k: v for k, v in definition.items() if k != "frames"}
        clip["frames"] = frames
        clips[name] = clip
    rows = (len(cells) + COLUMNS - 1) // COLUMNS
    atlas = Image.new("RGBA", (COLUMNS * CELL, rows * CELL), (*LINE, 0))
    for i, (group, index) in enumerate(cells):
        drawing = Image.open(io.BytesIO(archive.read(f"{BASE}{group} ({index}).png"))).crop(CROP)
        atlas.alpha_composite(recolour(drawing), ((i % COLUMNS) * CELL, (i // COLUMNS) * CELL))
    atlas_path = OUT / "atlas.png"
    atlas.save(atlas_path)
    contract = {
        "schema": "heroine_animation_contract/1",
        "status": "TEMPORARY_TIMING_REFERENCE",
        "notice": "Recoloured CC0 rgsdev prototype drawings. Replace with approved heroine drawings; keep clip names, exposures and events.",
        "license": "CC0 1.0 (rgsdev, Character Prototype Animated). See assets/references/rgsdev-character-prototype/License.txt",
        "atlas": "res://assets/art/temp/heroine_timing/atlas.png",
        "atlas_sha256": hashlib.sha256(atlas_path.read_bytes()).hexdigest(),
        "cell_size": [CELL, CELL],
        "columns": COLUMNS,
        "pivot": [160, 264],
        "pivot_meaning": "ground contact under the body centre; identical in every cell",
        "facing": "right",
        "display_scale": 0.56,
        "drawing_rate": 12,
        "source_crop": list(CROP),
        "clips": clips,
    }
    (OUT / "animations.json").write_text(json.dumps(contract, indent=2) + "\n", encoding="utf-8")
    print(f"atlas {atlas.size}, {len(cells)} drawings, {len(clips)} clips")


if __name__ == "__main__":
    main()
