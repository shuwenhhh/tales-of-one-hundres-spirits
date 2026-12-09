"""Fit the repainted stage backgrounds to the screen.

Usage: python tools/normalize_stage_backgrounds.py

Reads assets/effects/scenes/stage_<n>_source (.jpg or .png) for chapters 1 to 4
and writes stage_<n>.png, 960 x 540, drawn full screen behind each fight.

Each chapter's floor is a fixed row on screen. Where a repaint put its stone
strip somewhere else, ROWS lists pairs (row in the repaint at 960 x 540, row it
must land on) and the picture is stretched between them.
Needs Pillow and numpy.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "assets/effects/scenes"
SIZE = (960, 540)
# Chapter 1: top of the stone strip to row 416 (feet stand at 429), top of the red band to row 455.
ROWS = {1: [(442, 416), (524, 455)]}


def source(stem: str) -> Image.Image:
    return Image.open(next(path for path in sorted(FOLDER.glob(stem + ".*")) if path.suffix in (".jpg", ".png"))).convert("RGB")


def main() -> None:
    for chapter in (1, 2, 3, 4):
        image = source("stage_%d_source" % chapter).resize(SIZE, Image.LANCZOS)
        if chapter in ROWS:
            marks = [(0, 0)] + ROWS[chapter] + [(SIZE[1], SIZE[1])]
            rows = np.interp(np.arange(SIZE[1]) + 0.5, [b for _, b in marks], [a for a, _ in marks])
            pixels = np.asarray(image)
            image = Image.fromarray(pixels[np.clip(rows.astype(int), 0, SIZE[1] - 1)])
        image.save(FOLDER / ("stage_%d.png" % chapter))
    print("stage backgrounds: 4 chapters, %d x %d" % SIZE)


if __name__ == "__main__":
    main()
