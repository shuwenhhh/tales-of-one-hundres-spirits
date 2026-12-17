"""Draw the close-up dialogue portraits of the spirits of chapters two to four with Gemini.

Usage:
    python tools/generate_portraits_gemini.py 2 3 4     # draw (one call each) and slice
    python tools/generate_portraits_gemini.py --slice 3 # slice an existing source again

Chapter one already has assets/chapter1/story_dialogue/portraits.png: a 3x2 atlas
of 512 pixel cells, Xiaoyu above and the grandmother below, each calm, shaken
and afterwards. This makes the matching 3x1 row for each later spirit, saved as
assets/chapterN/story_dialogue/portraits.png, with Gemini's untouched answer
beside it as source.jpg or .png. The sheet is asked for on flat magenta, which
is keyed out here. The key is read as in tools/generate_sprites_gemini.py.
"""
from pathlib import Path
import argparse
import sys

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_sprites_gemini import ROOT, api_key, generate, save

CELL = 512
STYLE = ROOT / "assets/chapter1/story_dialogue/portraits.png"

COMMON = (
    "Dialogue portrait sheet for an existing 2D pixel-art game. The FIRST input image is the game's shipped "
    "portrait sheet of two other characters: it defines the drawing style only: large clean pixel-art "
    "full-body figures, crisp dark outlines, restrained 3-4 shade ramps, muted night palette, soft warm "
    "light from the front, gentle storybook mood. Do not draw those two characters. %s "
    "Draw exactly THREE full-body portraits of this one character side by side in a single row of three "
    "equal columns, one figure centred in each column, the same size, proportions, costume and feet "
    "baseline in all three, each turned three-quarters to face LEFT, with a generous empty margin around "
    "each figure and nothing crossing a column edge. Only the expression and the pose of the arms and "
    "head change between the three. Background: perfectly flat pure magenta #FF00FF everywhere, with no "
    "gradient, glow, shadow, ground, borders, labels, numbers or text. No magenta or hot pink on the "
    "figure itself. Crisp pixel clusters like the first image; no blur, no painterly shading, no smooth "
    "vector look. Preserve the character's identity more strictly than pose novelty. "
)

# chapter: (reference images, who she or he is, the three portraits, target height in the 512 cell)
SPIRITS = {
    2: (
        [ROOT / "assets/chapter2/wisteria/single_hand/cast_source.png"],
        "The SECOND input image is the shipped sprite sheet of the character to draw, the Wisteria Spirit: "
        "an adult woman, not chibi, grey-lavender hair in a low bun with a side-swept lock and three tiny "
        "pale blossoms, ivory robe with wide flowing sleeves, muted pink-lavender layered long skirt, sage "
        "green sash, small white shoes. Her hands are empty. Redraw the SAME woman larger and more detailed.",
        "Left: calm and distant, hands folded inside her sleeves at her waist, eyes lowered, a faint polite "
        "smile. Middle: grief breaking through, one sleeve raised across her chest as if guarding something, "
        "brows drawn, eyes wide and wet, lips parted, loose hair lifting. Right: afterwards, at peace and "
        "tired, both hands held open before her as if letting petals go, eyes closed, a small true smile, "
        "one tear on her cheek.",
        492,
    ),
    3: (
        [ROOT / "assets/chapter3/concepts/qingyan_masked_v1.png"],
        "The SECOND input image is the approved design of the character to draw, Qingyan: a slim young man "
        "with messy grey-brown hair who always wears a white fox mask with a fixed painted smile and red "
        "markings tied with a red cord, a pale grey-green inner robe, a dark teal sleeveless outer layer, a "
        "dark red sash, loose trousers and dark cloth shoes. He has no fox ears and no tail. The mask never "
        "comes off and its painted face never changes: his feelings show only in his posture, the tilt of "
        "his head and his hands. Redraw the SAME man in the pixel style of the first image.",
        "Left: composed and a little mocking, arms folded into his sleeves, head tilted, weight on one leg. "
        "Middle: blocking the road, one arm thrown out sideways with a small violet foxfire flame hovering "
        "over the open palm, shoulders squared, leaning forward. Right: afterwards, sheepish, one hand "
        "rubbing the back of his head so the mask sits slightly crooked, shoulders dropped, the other hand "
        "holding out a small white wine cup.",
        492,
    ),
    4: (
        [],
        "The SECOND input image shows, enlarged, the tiny shipped sprites of the character to draw, the "
        "Paper Lantern Spirit: a small childlike spirit whose whole head is a big round cream-white paper "
        "lantern with one curved brown seam and a tuft of grey paper tassel on top, simple ink-drawn dot "
        "eyes and mouth painted on the paper, and a very small body in a dark indigo patterned tunic with "
        "white mitten hands and tiny dark feet. Redraw the SAME spirit larger and more detailed, keeping "
        "the huge round paper head, the seam, the tassel and the tiny body.",
        "Left: the painted happy face, dot eyes and a small curved smile, mitten hands held politely "
        "together. Middle: the painted angry face, slanted brows and a zigzag mouth, the paper slightly "
        "crumpled, small fists raised. Right: afterwards, the sad true face, drooping eyes, a small "
        "downturned mouth and one blue tear, holding a stick of red candied hawthorn in both hands.",
        330,
    ),
}


def folder(chapter: int) -> Path:
    return ROOT / ("assets/chapter%d/story_dialogue" % chapter)


def paper_reference() -> Path:
    """The paper spirit's sprites are 68 pixels wide: enlarge them so they can be read."""
    target = folder(4) / "reference.png"
    target.parent.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGB", (4 * 440, 520), (58, 56, 84))
    for index, name in enumerate(["paper_stand", "paper_sad", "paper_tuck", "paper_roll"]):
        sprite = Image.open(ROOT / "assets/chapter4" / (name + ".png")).convert("RGBA")
        sprite = sprite.resize((sprite.width * 6, sprite.height * 6), Image.NEAREST)
        sheet.paste(sprite, (index * 440 + (440 - sprite.width) // 2, 500 - sprite.height), sprite)
    sheet.save(target)
    return target


def keyed(image: Image.Image) -> Image.Image:
    """Magenta background to transparent, with the mixed fringe pixels removed."""
    rgb = np.asarray(image.convert("RGB")).astype(int)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    background = (g < 120) & (r > 140) & (b > 140) & (r - g > 80) & (b - g > 80)
    mask = Image.fromarray(np.where(background, 0, 255).astype(np.uint8), "L").filter(ImageFilter.MinFilter(5))
    result = image.convert("RGBA")
    result.putalpha(mask)
    return result


def runs(filled, gap: int) -> list:
    """Stretches of filled rows or columns, joined across gaps narrower than gap."""
    found = []
    for index in np.flatnonzero(filled):
        if found and index - found[-1][1] < gap:
            found[-1][1] = index + 1
        else:
            found.append([index, index + 1])
    return [tuple(int(v) for v in run) for run in found]


def slice_sheet(chapter: int) -> None:
    sources = sorted(folder(chapter).glob("source.*g"))
    if not sources:
        sys.exit("No source sheet for chapter %d" % chapter)
    sheet = keyed(Image.open(sources[0]))
    height = SPIRITS[chapter][3]
    solid = np.asarray(sheet.getchannel("A")) > 40
    # Gemini sometimes answers with two rows of the same three: keep the top one.
    rows = runs(solid.any(axis=1), 24)
    top, bottom = max(rows[:1] + [r for r in rows if r[1] - r[0] > sheet.height * 0.2][:1], key=lambda r: r[1] - r[0])
    # The figures are found by the empty columns between them, not by equal thirds:
    # an outstretched arm may reach past its third of the sheet.
    columns = runs(solid[top:bottom].any(axis=0), 10)
    while len(columns) > 3:
        # A flame over a palm, or a stray speck, belongs to its nearest neighbour.
        small = min(range(len(columns)), key=lambda i: columns[i][1] - columns[i][0])
        near = small - 1 if small > 0 and (small == len(columns) - 1 or columns[small][0] - columns[small - 1][1] <= columns[small + 1][0] - columns[small][1]) else small + 1
        low, high = sorted((small, near))
        columns[low:high + 1] = [(columns[low][0], columns[high][1])]
    if len(columns) != 3:
        sys.exit("Chapter %d: found %d figures, not three" % (chapter, len(columns)))
    figures = []
    for left, right in columns:
        cell = sheet.crop((left, top, right, bottom))
        figures.append(cell.crop(cell.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()))
    # One scale for all three, from the tallest, so she does not change size between lines.
    scale = min(height / max(f.height for f in figures), (CELL - 8) / max(f.width for f in figures))
    atlas = Image.new("RGBA", (CELL * 3, CELL), (0, 0, 0, 0))
    for index, figure in enumerate(figures):
        size = (max(1, round(figure.width * scale)), max(1, round(figure.height * scale)))
        figure = figure.resize(size, Image.LANCZOS)
        atlas.alpha_composite(figure, (index * CELL + (CELL - size[0]) // 2, CELL - 6 - size[1]))
    target = folder(chapter) / "portraits.png"
    atlas.save(target)
    print("  sliced", target.relative_to(ROOT), [f.size for f in figures], "scale %.3f" % scale)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--slice", action="store_true", help="only slice the existing source sheets")
    parser.add_argument("chapters", nargs="+", type=int, choices=sorted(SPIRITS))
    args = parser.parse_args()
    key = "" if args.slice else api_key()
    for chapter in args.chapters:
        references, who, poses, _ = SPIRITS[chapter]
        if not args.slice:
            if chapter == 4:
                references = [paper_reference()]
            print("chapter %d: asking Gemini" % chapter)
            save(folder(chapter), "source", generate(COMMON % who + poses, "3:2", key, [STYLE] + references))
        slice_sheet(chapter)


if __name__ == "__main__":
    main()
