"""Prepare the opening film's illustrations.

Usage: python tools/normalize_cg.py

Reads assets/cg/opening_<n>_source (.jpg or .png) and writes opening_<n>.jpg,
1600 pixels wide. Gemini often leaves a dark band above or below the picture;
those rows are cut away, so the pictures end up with slightly different shapes
and the film fills the screen with each one. opening_<n>a is the same shot as
everyone else sees it, cut on the same rows as opening_<n>.
Needs Pillow and numpy.
"""
from pathlib import Path

import numpy as np
from PIL import Image

FOLDER = Path(__file__).resolve().parents[1] / "assets/cg"
WIDTH = 1600


def main() -> None:
    for path in sorted(FOLDER.glob("opening_*_source.*g")):
        image = Image.open(path).convert("RGB")
        # A picture named with an "a" is an edit of the plain-numbered one: the two are
        # dissolved into each other, so both are cut on the same rows.
        twin = path.stem.replace("_source", "")
        if twin.endswith("a"):
            original = sorted(FOLDER.glob(twin[:-1] + "_source.*g"))[0]
            pixels = np.asarray(Image.open(original).convert("RGB").resize(image.size)).astype(float)
        else:
            pixels = np.asarray(image).astype(float)
        light = pixels.mean(axis=2)
        # A band row is dark and flat from edge to edge.
        band = (light.mean(axis=1) < 30.0) & (light.std(axis=1) < 9.0)
        top = 0
        while top < len(band) // 3 and band[top]:
            top += 1
        bottom = len(band)
        while bottom > len(band) * 2 // 3 and band[bottom - 1]:
            bottom -= 1
        image = image.crop((0, top + 4, image.width, bottom - 4))
        image = image.resize((WIDTH, round(WIDTH * image.height / image.width)), Image.LANCZOS)
        target = FOLDER / (path.stem.replace("_source", "") + ".jpg")
        image.save(target, quality=90)
        print(target.name, image.size, "cut", top, len(band) - bottom)


if __name__ == "__main__":
    main()
