"""Slice the Gemini flames for chapter three's wave of foxfire.

Usage: python tools/normalize_foxfire.py

Reads assets/effects/foxfire/flames_source.jpg or .png: four flame frames,
2 x 2, light on black. Writes flame_0.png ... flame_3.png, where brightness
becomes stepped opacity so the flames sit on any background.
Needs Pillow and numpy.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "assets/effects/foxfire"
FLAME_SCALE = 0.15
# Gemini rules thin lines between the cells; this much of each cell's edge is dropped.
CELL_TRIM = 0.03
ALPHA_STEPS = 5


def source(stem: str) -> Image.Image:
    return Image.open(next(path for path in sorted(FOLDER.glob(stem + ".*")) if path.suffix in (".jpg", ".png"))).convert("RGB")


def main() -> None:
    sheet = source("flames_source")
    cell = sheet.width // 2
    trim = round(cell * CELL_TRIM)
    size = (0, 0)
    for index in range(4):
        left, top = (index % 2) * cell, (index // 2) * cell
        frame = sheet.crop((left + trim, top + trim, left + cell - trim, top + cell - trim))
        size = (round(frame.width * FLAME_SCALE), round(frame.height * FLAME_SCALE))
        rgb = np.asarray(frame.resize(size, Image.BOX)).astype(float) / 255.0
        light = rgb.max(axis=2)
        light = np.where(light < 0.14, 0.0, light)
        alpha = np.ceil(np.minimum(1.0, light * 1.6) * ALPHA_STEPS) / ALPHA_STEPS
        colour = np.where(light[..., None] > 0.0, rgb / np.maximum(light[..., None], 1e-6), 0.0)
        Image.fromarray((np.dstack([colour, alpha]) * 255).round().astype(np.uint8), "RGBA").save(FOLDER / ("flame_%d.png" % index))
    print("foxfire: 4 flames of %d x %d" % size)


if __name__ == "__main__":
    main()
