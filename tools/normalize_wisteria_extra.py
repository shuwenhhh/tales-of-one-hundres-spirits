"""Slice a Gemini sheet of the Wisteria Spirit into 192 px game frames.

Usage: python tools/normalize_wisteria_extra.py reaction

Reads assets/chapter2/wisteria/<sheet>/source.jpg or .png (a grid of poses on flat magenta)
and writes <sheet>-00.png, <sheet>-01.png ... beside it. Every pose gets the
same scale, chosen so her head matches the shipped idle frame, and is placed
with its feet on the shared baseline (y = 182) and its hem centred where the idle frame's hem is. Alpha is binary, as in the other
frames. Needs Pillow.
"""
from pathlib import Path
import sys

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
WISTERIA = ROOT / "assets/chapter2/wisteria"
FRAME = 192
FOOT_Y = 182
# Poses across and down in each sheet.
GRIDS = {"reaction": (3, 2), "walk": (4, 2), "whip": (4, 2), "leap": (4, 2)}
# A walk must not change size or sway from frame to frame: every pose is scaled to the
# first one's height and lined up by its head. Other sheets share one scale and line up by the hem.
STEADY = {"walk"}
# Gemini draws her a little broader than the shipped frames; this matches the head size.
TRIM = 0.92


def keyed(cell: Image.Image) -> Image.Image:
    """Magenta background to transparent, with the mixed fringe pixels removed."""
    rgb = cell.convert("RGB")
    mask = Image.new("L", rgb.size, 255)
    source, out = rgb.load(), mask.load()
    for y in range(rgb.height):
        for x in range(rgb.width):
            r, g, b = source[x, y]
            if g < 110 and r > 150 and b > 150 and r - g > 90 and b - g > 90:
                out[x, y] = 0
    # JPEG blur leaves a pink halo one or two pixels wide around the outline.
    mask = mask.filter(ImageFilter.MinFilter(5))
    result = rgb.convert("RGBA")
    result.putalpha(mask)
    return result


def figure(cell: Image.Image) -> Image.Image:
    """The largest thing in the cell, cropped to its bounding box."""
    alpha = cell.getchannel("A")
    return cell.crop(alpha.getbbox())


def band_centre(image: Image.Image, head: bool = False) -> float:
    """Mean x of the opaque pixels in the lowest fifth of the figure, or in its top fifth."""
    alpha = image.getchannel("A")
    box = alpha.getbbox()
    band = max(1, (box[3] - box[1]) // 5)
    top = box[1] if head else box[3] - band
    pixels = alpha.load()
    xs = [x for y in range(top, top + band) for x in range(box[0], box[2]) if pixels[x, y] > 127]
    return sum(xs) / len(xs)


def main() -> None:
    sheet_name = sys.argv[1]
    folder = WISTERIA / sheet_name
    sheet = Image.open(next(path for path in sorted(folder.glob("source.*")) if path.suffix in (".jpg", ".png")))
    columns, rows = GRIDS[sheet_name]
    cell_w, cell_h = sheet.width // columns, sheet.height // rows
    idle = Image.open(WISTERIA / "single_hand/idle.png").convert("RGBA")
    idle_box = idle.getchannel("A").getbbox()
    idle_height = idle_box[3] - idle_box[1]
    steady = sheet_name in STEADY
    idle_centre = band_centre(idle, steady)
    figures = []
    for index in range(columns * rows):
        left, top = (index % columns) * cell_w, (index // columns) * cell_h
        figures.append(figure(keyed(sheet.crop((left, top, left + cell_w, top + cell_h)))))
    scale = idle_height / figures[0].height * TRIM
    for index, pose in enumerate(figures):
        if steady:
            scale = idle_height * TRIM / pose.height
        size = (max(1, round(pose.width * scale)), max(1, round(pose.height * scale)))
        small = pose.resize(size, Image.NEAREST)
        alpha = small.getchannel("A").point(lambda value: 255 if value >= 140 else 0)
        small.putalpha(alpha)
        frame = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
        frame.paste(small, (0, 0), small)
        shift_x = round(idle_centre - band_centre(frame, steady))
        shift_y = FOOT_Y - frame.getchannel("A").getbbox()[3]
        placed = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
        placed.paste(frame, (shift_x, shift_y), frame)
        # Fully transparent pixels carry no colour, like the other frames.
        clean = Image.new("RGBA", (FRAME, FRAME), (0, 0, 0, 0))
        clean.paste(placed, (0, 0), placed)
        clean.save(folder / ("%s-%02d.png" % (sheet_name, index)))
    print("%s: %d frames, scale %.3f, idle height %d px" % (sheet_name, len(figures), scale, idle_height))


if __name__ == "__main__":
    main()
