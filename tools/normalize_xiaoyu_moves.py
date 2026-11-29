"""Slice Xiaoyu's Gemini action sheets into game frames.

Usage: python tools/normalize_xiaoyu_moves.py [move ...]

Each move is one sheet of eight key poses (4 x 2 on flat magenta):
assets/chapter1/pixel/girl/<move>/source.jpg or .png. Writes <move>_00.png ...
<move>_07.png beside it: 128 x 128 canvases with the foot anchor at (64, 120),
facing right. Gemini draws each sheet at its own size and with slightly
different proportions, so a sheet is first scaled by its standing pose (always
the first) and then corrected until her hair covers the same area as in the
shipped frames: head size is what the eye catches when frames alternate. Every
move goes through the project's pixelize_sprites pipeline with one 32-colour
palette per move. Needs Pillow, numpy and scipy.
"""
from pathlib import Path
import sys

import numpy as np
from PIL import Image, ImageFilter, ImageOps
from scipy import ndimage

from pixelize_sprites import build_palette, downscale, finish

ROOT = Path(__file__).resolve().parents[1]
GIRL = ROOT / "assets/chapter1/pixel/girl"
CANVAS = (128, 128)
ANCHOR = (64, 120)
STANDING_HEIGHT = 65.0
# Pixels of black hair in a finished frame; her standing and walking frames have about 450 to 650.
HAIR_AREA = 560.0
COLUMNS, ROWS = 4, 2
# head: centre each pose on her hair, so a swinging umbrella does not drag her sideways.
# box: centre the whole silhouette, for poses where her head travels.
# mirror: poses Gemini drew facing the wrong way.
# by_height: scale by the standing pose alone, for the moves that alternate with the shipped
# standing and walking frames, where a change of height would show.
# trim: extra scale where the hair measurement leaves her too large or small.
MOVES = {
    "roll": {"centre": "box"},
    # Gemini drew the fifth spin pose facing right; mirrored, it is the left-facing quarter turn.
    "spin": {"centre": "head", "mirror": [4]},
    "jump": {"centre": "head"},
    "hurt": {"centre": "box", "trim": 0.8},
    "slash_a": {"centre": "head"},
    "slash_b": {"centre": "head"},
    "slash_c": {"centre": "head"},
    "plunge": {"centre": "head"},
    "charge": {"centre": "head"},
    "glide": {"centre": "box"},
    "idle": {"centre": "head", "by_height": True},
    "turn": {"centre": "head", "by_height": True},
    "run": {"centre": "head", "by_height": True},
    "walk": {"centre": "head", "by_height": True},
}


def keyed(cell: Image.Image) -> Image.Image:
    """Magenta background to transparent, with the mixed fringe pixels removed."""
    rgb = np.asarray(cell.convert("RGB")).astype(int)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    background = (g < 110) & (r > 150) & (b > 150) & (r - g > 90) & (b - g > 90)
    mask = Image.fromarray(np.where(background, 0, 255).astype(np.uint8), "L").filter(ImageFilter.MinFilter(5))
    result = cell.convert("RGBA")
    result.putalpha(mask)
    return result


def figures(sheet: Image.Image) -> list:
    """The eight poses, cut out by silhouette rather than by cell.

    A lunging pose reaches past the edge of its cell, so cropping cells would
    slice the umbrella off and leave its tip in the neighbouring frame. Each
    cell instead takes the largest connected shape centred in it, whole, plus
    any small detached bits that sit inside that shape's bounds.
    """
    pixels = np.array(keyed(sheet))
    solid = pixels[..., 3] > 128
    labels, count = ndimage.label(solid)
    areas = ndimage.sum(solid, labels, range(1, count + 1))
    centres = ndimage.center_of_mass(solid, labels, range(1, count + 1))
    boxes = ndimage.find_objects(labels)
    cell_w, cell_h = sheet.width / COLUMNS, sheet.height / ROWS
    result = []
    for index in range(COLUMNS * ROWS):
        column, row = index % COLUMNS, index // COLUMNS
        inside = [k for k in range(count) if int(centres[k][1] // cell_w) == column and int(centres[k][0] // cell_h) == row]
        body = max(inside, key=lambda k: areas[k])
        box = boxes[body]
        keep = [body] + [k for k in inside if k != body and areas[k] > areas[body] * 0.004
                         and box[0].start <= centres[k][0] < box[0].stop and box[1].start <= centres[k][1] < box[1].stop]
        cut = pixels[box].copy()
        cut[~np.isin(labels[box], [k + 1 for k in keep])] = 0
        result.append(Image.fromarray(cut, "RGBA"))
    return result


def head_centre(pose: Image.Image) -> float:
    """Centre of her black hair in the top part of the pose."""
    pixels = np.asarray(pose)
    top = max(1, round(pose.height * 0.4))
    dark = (pixels[:top, :, 3] > 128) & (pixels[:top, :, :3].max(axis=2) < 60)
    xs = np.where(dark.sum(axis=0) > 3)[0]
    return (xs.min() + xs.max() + 1) / 2 if len(xs) else pose.width / 2


def hair_area(pose: Image.Image, scale: float) -> float:
    """Area of her hair, the largest black patch, at the given scale."""
    pixels = np.asarray(pose).astype(int)
    dark = (pixels[..., 3] > 128) & (pixels[..., :3].max(axis=2) < 70)
    labels, count = ndimage.label(dark)
    if count == 0:
        return HAIR_AREA
    return float(ndimage.sum(dark, labels, range(1, count + 1)).max()) * scale * scale


def sheet_scale(poses: list) -> float:
    """Start from the standing pose at its shipped height, then correct by head size.

    The hair is measured across the whole sheet, because in any one pose it may
    touch the dark umbrella; the correction is limited so one bad sheet cannot run away.
    """
    rough = STANDING_HEIGHT / poses[0].height
    area = float(np.median([hair_area(pose, rough) for pose in poses]))
    return rough * min(1.35, max(0.85, (HAIR_AREA / area) ** 0.5))


def main() -> None:
    for move in sys.argv[1:] or MOVES:
        settings = MOVES[move]
        sheet = Image.open(next(path for path in sorted((GIRL / move).glob("source.*")) if path.suffix in (".jpg", ".png")))
        poses = [ImageOps.mirror(pose) if index in settings.get("mirror", []) else pose for index, pose in enumerate(figures(sheet))]
        scale = STANDING_HEIGHT / poses[0].height if settings.get("by_height") else sheet_scale(poses) * settings.get("trim", 1.0)
        samples = [downscale(pose, (max(1, round(pose.width * scale)), max(1, round(pose.height * scale)))) for pose in poses]
        palette = build_palette(samples, 32)
        for index, (pose, (rgb, mask)) in enumerate(zip(poses, samples)):
            sprite = finish(rgb, mask, palette)
            centre = head_centre(pose) * scale if settings["centre"] == "head" else sprite.width / 2
            canvas = Image.new("RGBA", CANVAS)
            left = max(0, min(CANVAS[0] - sprite.width, round(ANCHOR[0] - centre)))
            canvas.alpha_composite(sprite, (left, max(0, ANCHOR[1] - sprite.height)))
            canvas.save(GIRL / move / ("%s_%02d.png" % (move, index)))
        print("%s: 8 frames, scale %.4f" % (move, scale))


if __name__ == "__main__":
    main()
