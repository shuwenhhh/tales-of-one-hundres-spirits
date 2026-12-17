"""Turn the Gemini mist layers into overlays the game can draw over each chapter's stage.

Usage: python tools/normalize_scene_layers.py

Reads assets/effects/scenes/air_<n>_source (.jpg or .png) for chapters 1 to 4
and writes air_<n>.png, 960 x 540: mist and motes painted as light on black,
whose brightness becomes stepped opacity. Where a sheet came back with scenery
copied into its upper part, that part is cut off.
Needs Pillow and numpy.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "assets/effects/scenes"
SIZE = (960, 540)
# Atmosphere sheets that came back with scenery in their upper part: rows above this fraction are dropped.
AIR_TOP = {1: 0.64, 4: 0.6}


def source(stem: str) -> Image.Image:
    return Image.open(next(path for path in sorted(FOLDER.glob(stem + ".*")) if path.suffix in (".jpg", ".png"))).convert("RGB")


def air(chapter: int) -> None:
    rgb = np.asarray(source("air_%d_source" % chapter).resize(SIZE, Image.BOX)).astype(float) / 255.0
    light = rgb.max(axis=2)
    light[light < 0.1] = 0.0
    if chapter in AIR_TOP:
        light[: round(SIZE[1] * AIR_TOP[chapter])] = 0.0
    alpha = np.ceil(np.minimum(1.0, light) * 6.0) / 6.0
    colour = np.where(light[..., None] > 0.0, rgb / np.maximum(light[..., None], 1e-6), 0.0)
    Image.fromarray((np.dstack([colour, alpha]) * 255).round().astype(np.uint8), "RGBA").save(FOLDER / ("air_%d.png" % chapter))


def main() -> None:
    for chapter in (1, 2, 3, 4):
        air(chapter)
    print("scene layers: 4 chapters, %d x %d" % SIZE)


if __name__ == "__main__":
    main()
