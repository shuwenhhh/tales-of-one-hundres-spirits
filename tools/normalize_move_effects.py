"""Slice the Gemini sheet of move effects into game sprites.

Usage: python tools/normalize_move_effects.py

Reads assets/effects/moves/source.jpg or .png: eight effects, 4 x 2, drawn as
light on flat black. Writes fx_00.png ... fx_07.png beside it: level slash,
rising slash, overhead chop, thrust streak, spin ring, impact burst, ground
shockwave, dust puff. Brightness becomes opacity, so the sprites sit on any
background with ordinary blending; opacity is stepped to a few levels to keep
hard pixel edges. Every effect keeps the sheet's scale, set so the
effects suit Xiaoyu's 65 px frames, and stays centred in its canvas.
Needs Pillow and numpy.
"""
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT / "assets/effects/moves"
COLUMNS, ROWS = 4, 2
# Sheet pixels to game pixels: large enough for a slash crescent to span her reach.
SCALE = 0.25
ALPHA_STEPS = 5


def main() -> None:
    sheet = Image.open(next(path for path in sorted(FOLDER.glob("source.*")) if path.suffix in (".jpg", ".png"))).convert("RGB")
    cell_w, cell_h = sheet.width // COLUMNS, sheet.height // ROWS
    size = (round(cell_w * SCALE), round(cell_h * SCALE))
    for index in range(COLUMNS * ROWS):
        left, top = (index % COLUMNS) * cell_w, (index // COLUMNS) * cell_h
        cell = sheet.crop((left, top, left + cell_w, top + cell_h)).resize(size, Image.BOX)
        rgb = np.asarray(cell).astype(float) / 255.0
        light = rgb.max(axis=2)
        # Near-black is JPEG noise, not effect.
        light = np.where(light < 0.12, 0.0, light)
        alpha = np.ceil(light * ALPHA_STEPS) / ALPHA_STEPS
        colour = np.where(light[..., None] > 0.0, rgb / np.maximum(light[..., None], 1e-6), 0.0)
        out = np.dstack([colour, alpha])
        Image.fromarray((out * 255).round().astype(np.uint8), "RGBA").save(FOLDER / ("fx_%02d.png" % index))
    print("move effects: 8 sprites of %d x %d" % size)


if __name__ == "__main__":
    main()
