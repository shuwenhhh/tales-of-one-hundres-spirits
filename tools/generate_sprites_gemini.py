"""Generate extra sprite sheets for the Wisteria Spirit and Xiaoyu with Gemini image models.

Usage:
    python tools/generate_sprites_gemini.py reaction      # one sheet
    python tools/generate_sprites_gemini.py               # every sheet

Each sheet is drawn from the shipped source sheets as identity references and
saved untouched as <folder>/source.jpg or .png. Gemini does not write transparency, so
the sheets are asked for on flat magenta; tools/normalize_wisteria_extra.py and
tools/normalize_xiaoyu_moves.py key that out and slice the game frames.

The key is read like tools/generate_bgm_gemini.py: GEMINI_API_KEY in the
environment or in the git-ignored .env. Results differ on every call.
"""
from pathlib import Path
import argparse
import base64
import json
import os
import sys
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
WISTERIA = ROOT / "assets/chapter2/wisteria"
MODEL = "gemini-3-pro-image"
ENDPOINT = "https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent"
REFERENCES = [WISTERIA / "single_hand/cast_source.png", WISTERIA / "single_hand/move_source.png"]

IDENTITY = (
    "Production animation sprite sheet for an existing 2D pixel-art game. The two input images are the "
    "game's shipped sprite sheets of the Wisteria Spirit: they define her exact identity, proportions, "
    "pixel technique, palette and size. Redraw the SAME adult woman, not chibi: grey-lavender hair in a "
    "low bun with a side-swept lock and three tiny pale blossoms, soft left-facing profile, ivory robe "
    "with wide flowing sleeves, muted pink-lavender layered long skirt, sage green sash, small white "
    "shoes. Her near hand holds only a very short sage-green vine grip, exactly as in the references; "
    "the other hand is empty. No staff, branch, sword or long vine. "
    "Exactly %s full-body poses in a grid of %s columns by %s rows of equal cells, one "
    "pose centred in each cell, all facing LEFT, the same character height, head size and shoe "
    "baseline in every cell, the same scale as the references, generous empty margin around each "
    "figure, nothing crossing a cell edge. Background: perfectly flat pure magenta #FF00FF in every "
    "cell, with no gradient, shadow, ground, grid lines, borders, labels, numbers or text. Crisp "
    "limited-colour pixel clusters with muted purple outlines and restrained 3-4 shade ramps, exactly "
    "like the references; no blur, glow, antialiased painterly shading or smooth vector look. "
    "Preserve identity more strictly than pose novelty. "
)
SEQUENCE = (
    "This sheet is ONE continuous animation drawn frame by frame, like consecutive frames of hand-drawn "
    "animation: each pose differs from the one before it by only a small, even step, so that played in "
    "order at 12 frames per second the motion is smooth with no jump between neighbours. Keep the "
    "head, face, hair ornaments, costume and body size identical from frame to frame; only the "
    "described limbs, sleeves, hair and hem move. "
)

# name: (aspect ratio, prompt). The grid is given in the prompt and in normalize_wisteria_extra.py.
SHEETS = {
    # Frames that the fight was missing entirely: she used to freeze on one drawing.
    "reaction": ("3:2", IDENTITY % ("SIX", "three", "two") + (
        "Poses in reading order. "
        "1: combat ready stance, knees slightly bent, weight low, grip hand held forward at waist "
        "height, free hand at her hip, eyes on her opponent to the left. "
        "2: the same ready stance a moment later while she breathes in: shoulders and chest a little "
        "higher, sleeves and hem drifting slightly; only a subtle difference from pose 1. "
        "3: struck from the left: upper body and head snapped back to the right, shoulders hunched, "
        "eyes shut, sleeves and hair thrown forward to the left by the impact, front foot lifting. "
        "4: stagger after the blow: bent forward at the waist, one step back, free hand raised in "
        "front of her chest to guard, hair loose strands trailing, regaining balance. "
        "5: deep crouch before a leap or on landing: knees bent low, body compressed, skirt pooling "
        "and spreading on the ground, grip hand low beside her, head up and eyes forward. "
        "6: winded after a big move: standing but slumped forward, shoulders dropped, grip hand "
        "hanging low, free hand resting on her chest, head slightly bowed, catching her breath."
    )),
    # The whole whip strike and the whole leap as eight key poses each, in the hand of the
    # reaction and walk sheets, to replace the six cast and four leap frames.
    "whip": ("16:9", IDENTITY % ("EIGHT", "four", "two") + (
        "Do not redesign her: copy her face, hair, flowers and costume from the input images "
        "exactly, and keep her facing LEFT with her nose toward the left edge unless a pose says "
        "otherwise. These are the eight key poses of a strike performed as classical Chinese "
        "dance, in the manner of a water-sleeve (shuixiu) dance: every pose is a graceful, "
        "flowing, balanced dance position with long curved lines through the whole body, soft "
        "rounded arms, fingers in an elegant orchid shape, the head tilted and the waist turned; "
        "never stiff, never a plain throwing motion. Her long wide sleeves are her brush: they "
        "trail and float in sweeping arcs that follow the hands. The near hand holds the short "
        "green grip. Poses in reading order. "
        "1: poised opening stance: weight on the back foot, front foot pointed, the grip hand "
        "curved low in front of her waist, the other hand raised in a soft arc beside her head, "
        "eyes lowered. "
        "2: gathering: she draws both arms in across her body and turns her waist away to the "
        "right, knees softly bent, sleeves wrapping around her. "
        "3: turning: a half turn on the spot so her back is to the viewer, head looking over her "
        "shoulder to the left, both sleeves swirling round her in a circle, skirt flaring. "
        "4: rising: coming out of the turn up onto her toes, the grip arm sweeping up overhead in "
        "a high round arc, sleeve streaming up behind it, body arched in a crescent, the other "
        "arm extended low behind for balance. "
        "5: the cast: the grip arm unfurling forward and down to the left like a ribbon being "
        "thrown, sleeve rippling along it, body leaning after it, back foot lifting. "
        "6: full extension: one long line from her back foot, raised and extended behind her, "
        "through her body to the grip hand reaching far to the left at shoulder height, the other "
        "arm stretched back and up, sleeves and hair streaming. "
        "7: follow-through: she sinks softly onto the front knee, the grip hand floating down, "
        "the sleeve settling in a slow curl, head bowed toward it. "
        "8: closing: rising back toward the opening stance with a small sway, sleeves and hem "
        "still drifting."
    )),
    "leap": ("16:9", IDENTITY % ("EIGHT", "four", "two") + (
        "Do not redesign her: copy her face, hair, flowers and costume from the input images "
        "exactly, and keep her facing LEFT with her nose toward the left edge in every cell. "
        "These are the eight key poses of one graceful, powerful leap, drawn with energy: a deep "
        "anticipation, a fully stretched take-off, a floating apex and a soft landing, her long "
        "skirt, sleeves and hair always lagging behind her body. Draw each pose centred in its "
        "cell regardless of height. Poses in reading order. "
        "1: combat ready stance. "
        "2: anticipation: sinking into a deep crouch, skirt pooling, arms drawn back. "
        "3: take-off: legs driving straight, body stretched long, toes leaving the ground, "
        "sleeves and skirt pulled downward. "
        "4: rising: knees tucking under the billowing skirt, sleeves streaming down. "
        "5: the apex: floating, knees tucked, the grip hand raised overhead ready to strike, "
        "skirt and sleeves spread wide and weightless. "
        "6: descending: legs reaching down, skirt, sleeves and hair streaming upward. "
        "7: landing: a deep soft crouch, one hand toward the ground, skirt and sleeves dropping "
        "around her. "
        "8: rising from the crouch."
    )),
    # A full walk cycle, twice as many drawings as the shipped four steps.
    "walk": ("16:9", IDENTITY % ("EIGHT", "four", "two") + SEQUENCE + (
        "The animation is one complete, looping walk cycle, walking to the LEFT with small graceful "
        "steps, upright posture, grip hand held in front of her waist, free hand at her hip, long "
        "skirt hem and sleeves swaying one beat behind the body. Frames in reading order. "
        "1: contact, near foot forward with the heel touching down, far foot back on its toe. "
        "2: weight coming down onto the near foot, body at its lowest, far foot lifting. "
        "3: passing position, far foot swinging past under the body, body rising. "
        "4: far foot reaching forward, body at its highest, near foot pushing off its toe. "
        "5: contact, far foot forward with the heel touching down, near foot back on its toe. "
        "6: weight coming down onto the far foot, body at its lowest, near foot lifting. "
        "7: passing position, near foot swinging past under the body, body rising. "
        "8: near foot reaching forward, body at its highest, about to return to frame 1."
    )),
}


GIRL = ROOT / "assets/chapter1/pixel/girl"
GIRL_REFERENCES = [ROOT / "assets/characters/source/girl_guard_v1_raw.png", ROOT / "assets/characters/source/girl_walk_v2_raw.png"]
GIRL_IDENTITY = (
    "Production animation sprite sheet for an existing 2D pixel-art action game. The two input images "
    "are the game's shipped sprite strips of the heroine Xiaoyu: they define her exact identity, chibi "
    "proportions (large head, small body, about three heads tall), pixel technique, palette and size. "
    "Redraw the SAME little girl: short black bob hair with a fringe, white long-sleeved blouse under a "
    "dark navy pinafore dress, dark tights, brown shoes, and her dark navy-blue paper umbrella with a "
    "brown wooden handle and thin pale ribs, exactly as in the references. Keep the chibi proportions "
    "in every pose, including crouched, airborne and lying poses. "
    "Exactly EIGHT poses in a grid of four columns by two rows of equal cells, read left to right, "
    "top row first; one pose centred in each cell, the same character size in every cell and the "
    "same scale as the references, generous empty margin, nothing crossing a cell edge and no lines "
    "or borders between cells. Background: perfectly flat pure magenta #FF00FF everywhere, with no "
    "gradient, shadow, ground, labels, numbers or text. Crisp limited-colour pixel clusters with "
    "dark outlines exactly like the references; no blur, glow, motion lines, speed streaks, slash "
    "arcs, dust or effects of any kind. "
    "These are the eight KEY POSES of one action, drawn by a skilled action-game animator: lively, "
    "energetic and exaggerated, never stiff or upright. Give each pose a strong curved line of "
    "action through the whole body; clear anticipation before the action (coiling the opposite "
    "way), a fully stretched extreme at the peak, and follow-through after it. Twist the shoulders "
    "against the hips, bend the knees and shift the weight from foot to foot, tilt and turn the "
    "head with the motion. Her hair and skirt always lag behind the body and swing through after "
    "it stops. Her face shows effort and spirit. She faces RIGHT, as in the references. Frame 1 "
    "is ALWAYS her neutral standing pose, upright, with the closed umbrella lowered at her side. "
)
CLOSED = (
    "IMPORTANT: her umbrella stays CLOSED, folded into a slim rod, in EVERY one of the eight "
    "frames. It never opens; no open canopy appears anywhere on this sheet. "
)
# name: the eight key poses. One 4 x 2 sheet each.
GIRL_SHEETS = {
    "roll": CLOSED + (
        "The action is a quick forward dodge roll along the ground to the right, hugging the closed "
        "umbrella against her chest. "
        "2: dropping into a low crouch, leaning far forward, chin tucked. 3: diving, hands and one "
        "shoulder on the ground, hips high, legs kicking up behind. 4: a tight ball, upside down on "
        "her upper back, knees to her chest, feet pointing up. 5: a tight ball on her back, feet "
        "pointing right, head at the left. 6: a tight ball sitting on her hips, feet coming down, "
        "head coming up. 7: feet planted in a deep squat, body curled forward, hair flung forward "
        "over her face. 8: springing up out of the squat, half standing, leaning forward ready to "
        "run."
    ),
    "jump": CLOSED + (
        "The action is one whole jump, straight up and down. The umbrella is a slim closed rod "
        "gripped in her right hand, pointing down beside her leg, in every frame; it is never "
        "raised above her head. She is the same chibi girl, three heads tall, in every frame. "
        "Draw each pose centred in its cell regardless of height. "
        "2: anticipation: a deep crouch, arms swung back, body coiled like a spring. 3: push-off: "
        "legs driving straight, arms thrown up, whole body stretched long, toes just leaving the "
        "ground. 4: rising: body stretched, one knee starting to lift, hair and skirt pulled "
        "downward. 5: the apex: knees tucked up tight, arms out, hair and skirt floating weightless. "
        "6: falling: legs reaching down, arms up, hair and skirt streaming straight up. 7: landing: "
        "a deep squashed squat absorbing the impact, one hand to the ground, hair and skirt "
        "dropping. 8: rising out of the squat, half standing."
    ),
    "hurt": CLOSED + (
        "The action is her being struck hard from the right, then knocked down; the closed umbrella "
        "stays in her hand. "
        "2: the blow lands: her whole body buckles around the hit, head thrown back to the left, "
        "eyes squeezed shut, mouth open. 3: reeling: chest and head flung far back to the left, "
        "arms thrown forward, one foot off the ground. 4: stumbling backward to the left, off "
        "balance on one heel, arms wheeling. 5: catching herself in a low braced stance, one arm "
        "up, wincing. 6: knocked off her feet: falling backward, feet in the air, body nearly "
        "horizontal, face up. 7: landing on her back, legs kicked up, arms spread. 8: lying flat "
        "on her back on the ground, head at the left, feet at the right, eyes closed, the closed "
        "umbrella on the ground beside her."
    ),
    "slash_a": CLOSED + (
        "The action is a fast, wide horizontal slash to the right with the closed umbrella, swung "
        "like a sword in both hands. "
        "2: anticipation: twisting away, umbrella drawn far back over her left shoulder, weight "
        "sunk onto the back leg, looking at her target over her shoulder. 3: fully coiled, knees "
        "bent deep, about to explode forward. 4: the swing: hips driving round, a long stride "
        "forward, the umbrella sweeping level across in front of her, hair and skirt whipping "
        "behind. 5: full extension: lunged low onto the front leg, arms straight, umbrella pointing "
        "right at chest height, back leg stretched out behind. 6: follow-through: the umbrella "
        "carried on round past her right side, body wrapped up in the turn, hair and skirt swinging "
        "past her. 7: recoiling, drawing the umbrella back, weight shifting back. 8: settling into "
        "a ready stance, knees still bent."
    ),
    "slash_b": CLOSED + (
        "The action is a rising diagonal slash with the closed umbrella, from low at her left hip "
        "up to high above her right shoulder. "
        "2: anticipation: dropping low, knees deeply bent, umbrella tip down near the ground behind "
        "her left hip, body twisted away. 3: fully coiled at the lowest point. 4: the upward "
        "swing: driving up from her legs, the umbrella sweeping forward and up past waist height. "
        "5: full extension: up on her toes, almost leaving the ground, arms straight, umbrella "
        "pointing up and to the right, body stretched in a long arc. 6: follow-through: the "
        "umbrella carried on overhead, back arched, one foot lifted, hair and skirt flying up. 7: "
        "coming back down onto her heels, umbrella lowering in front. 8: settling into a ready "
        "stance, knees still bent."
    ),
    "slash_c": CLOSED + (
        "The action is a heavy overhead chop with the closed umbrella gripped in both hands, the "
        "finishing blow of a combo. "
        "2: anticipation: sinking down, umbrella lowered in front, gathering herself. 3: leaping "
        "up, the umbrella swung straight up overhead, body arched far back like a drawn bow, feet "
        "off the ground. 4: the highest point, umbrella tipped back behind her head, knees tucked. "
        "5: the chop: the umbrella whipping down in front of her, body folding forward, legs "
        "driving down. 6: impact: landed in a wide deep stance, the umbrella tip hitting the "
        "ground in front of her at the right, hair and skirt flung forward. 7: impact held, low "
        "over the umbrella, hair settling. 8: straightening up, lifting the umbrella."
    ),
    "plunge": CLOSED + (
        "The action is a downward plunging strike from the air with the closed umbrella. The third "
        "input image shows the same girl holding her closed umbrella as a slim rod: match that "
        "drawing exactly; on impact the closed umbrella stabs into the ground like a spear and "
        "stays closed. Frame 1 is the neutral standing pose. Draw each pose centred in its cell. "
        "2: in mid-air, knees tucked, swinging the umbrella round in front of her. 3: in mid-air, "
        "the umbrella turned to point straight down below her, both hands on the handle above it, "
        "knees tucked up tight. 4: plunging straight down, body stretched out above the vertical "
        "umbrella, tip leading, hair and skirt streaming straight up. 5: plunging, the same pose "
        "with her legs kicked back and hair fluttering. 6: impact: the umbrella tip driven into "
        "the ground, her body crashing down into a deep crouch on top of it. 7: crouched behind "
        "the planted umbrella, hair and skirt dropping. 8: pulling the umbrella free, rising."
    ),
    "charge": CLOSED + (
        "The action is a charged heavy thrust to the right with the closed umbrella held in both "
        "hands like a spear. "
        "2: stepping into a low wide stance, umbrella brought to her right hip, tip pointing "
        "right. 3: coiled: weight far back on the rear leg, umbrella pulled as far back as she "
        "can, body twisted, eyes fixed on her target. 4: coiled even tighter, trembling, hair and "
        "skirt lifting. 5: the lunge: exploding off the back foot, umbrella driving forward, body "
        "low. 6: full extension: a long low lunge, front knee bent deep, back leg straight, arms "
        "and umbrella one straight line pointing right, hair and skirt streaming back. 7: held at "
        "full extension, hair and skirt catching up and swinging forward. 8: drawing back, "
        "bringing her feet together."
    ),
    # The moves between the moves: standing is never still, and turning round is drawn
    # instead of an instant mirror. (Two attempts at a walk cycle came back off-model; the
    # shipped walk frames stay.)
    "idle": CLOSED + (
        "The action is her standing idle, alive and relaxed, never frozen: a slow looping breath. "
        "Her feet do not move and the closed umbrella rests at her side. The changes are small "
        "but clear in the silhouette. "
        "2: starting to breathe in, shoulders and chest lifting slightly, head tilting up a touch. "
        "3: full breath, standing tallest, hair and skirt hem lifted a little. 4: breathing out, "
        "shoulders dropping, weight settling onto her left leg, hip out. 5: lowest point, knees "
        "soft, head tilted slightly down, eyes closed in a blink. 6: eyes open, glancing to the "
        "right, hair swaying. 7: shifting her weight back to both feet, skirt hem swaying the "
        "other way. 8: almost back in the neutral pose, flowing into frame 1."
    ),
    "run": CLOSED + (
        "The action is a fast, joyful, exaggerated run to the right, like a spirited anime "
        "heroine sprinting. The third input image shows the same girl holding her closed "
        "umbrella as a slim rod: match that drawing exactly. She grips the closed umbrella by "
        "the middle of its shaft in her right fist like a relay baton, level with the ground, "
        "and it pumps forward and back with that arm. Frames 2 to 7 are one complete looping run "
        "cycle of six drawings: body pitched far forward, huge strides with the legs stretched "
        "wide apart, knees driving high, both feet off the ground in the stretched frames, arms "
        "pumping hard and bent at the elbow opposite to the legs, hair and skirt streaming "
        "straight back. "
        "2: right leg reaching far forward, left leg stretched far behind, airborne, left arm "
        "forward. 3: right foot landing under her, body compressing low, left knee folding up "
        "behind. 4: pushing off the right foot, left knee driving high in front, right arm "
        "forward. 5: left leg reaching far forward, right leg stretched far behind, airborne. "
        "6: left foot landing under her, body compressing low, right knee folding up behind. 7: "
        "pushing off the left foot, right knee driving high in front, flowing into frame 2. "
        "8: a skidding stop: both heels dug in ahead of her, body leaning far back, arms flung "
        "out for balance, hair and skirt thrown forward."
    ),
    "walk": CLOSED + (
        "The action is a brisk, bouncy walk to the right. The third input image shows the same "
        "girl holding her closed umbrella as a slim rod: match that drawing exactly. She carries "
        "the closed umbrella by its handle in her right fist, pointing down and back beside her "
        "leg, swinging with that arm. Frames 2 to 7 are one complete looping walk cycle of six "
        "drawings with clear strides and arms swinging opposite to the legs. "
        "2: contact, right foot forward with the heel down, left foot back on its toe, left arm "
        "forward. 3: weight down on the right foot, body at its lowest, left foot lifting behind. "
        "4: passing, left knee swinging forward, body at its highest, hair bouncing up. 5: "
        "contact, left foot forward with the heel down, right foot back on its toe, right arm "
        "forward. 6: weight down on the left foot, body at its lowest, right foot lifting "
        "behind. 7: passing, right knee swinging forward, body at its highest, flowing into "
        "frame 2. 8: stepping off from a standstill: leaning forward, first foot lifting."
    ),
    "turn": CLOSED + (
        "The action is her whipping round on the spot to face the other way, from facing RIGHT to "
        "facing LEFT, then pushing off. Her feet pivot on the same spot. "
        "2: the turn begins: her head snaps toward the viewer first, shoulders starting to follow, "
        "hair still trailing to the left. 3: her body is half turned toward the viewer, three-"
        "quarter view, weight dropping onto bent knees, hair swinging round. 4: facing the viewer "
        "squarely, knees bent, arms out a little, hair and skirt flaring out sideways with the "
        "spin. 5: three-quarter view turned toward the LEFT, hair and skirt still swinging behind "
        "to the right. 6: facing LEFT, leaning into the new direction, hair and skirt overshooting "
        "past her. 7: facing LEFT, settled, hair and skirt swinging back. 8: facing LEFT, pushing "
        "off into a walk, body leaning forward to the left, back foot driving."
    ),
    "spin": (
        "The action is a spinning umbrella attack on the spot: she snaps her umbrella OPEN and "
        "whirls round once, sweeping the open canopy around her at arm length, then closes it. "
        "Her feet pivot on the same spot, her skirt and hair flare outward with the spin. "
        "2: wind-up: knees bent, the closed umbrella drawn far back behind her, body twisted "
        "away. 3: she thrusts the umbrella out to the right and it snaps open, canopy facing "
        "right, seen edge-on. 4: a quarter turn: her body faces the viewer and the open canopy in "
        "front of her is a full round disc showing all its ribs. 5: another quarter turn: she "
        "faces LEFT with the open canopy held out to the LEFT, edge-on. 6: another quarter turn: "
        "her back is to the viewer, the canopy behind her with only its rim showing around her. "
        "7: facing RIGHT again, the open canopy thrust out to the right, leaning into it. 8: the "
        "canopy folding shut as she pulls the umbrella back to her side."
    ),
    "glide": (
        "The action is her opening the umbrella in mid-air and gliding slowly down beneath it. "
        "Frame 1 is the neutral standing pose with the umbrella closed; in every other frame she "
        "is in mid-air. Draw each pose centred in its cell. "
        "2: in mid-air, falling, swinging the closed umbrella up overhead. 3: the canopy bursting "
        "open above her head, her body jolting as it catches the air, legs swinging forward. 4: "
        "hanging from the handle with both hands beneath the fully open canopy, legs swung "
        "forward. 5: legs dangling straight down, canopy tilted slightly forward. 6: legs swung "
        "back, skirt lifting, canopy tilted slightly back. 7: legs dangling straight down, hair "
        "lifting. 8: legs swinging forward again, flowing back into frame 4. In frames 3 to 8 the "
        "umbrella is OPEN above her head like a parachute, canopy up."
    ),
}


EFFECTS = (
    "Sprite sheet of combat visual effects for a 2D pixel-art action game with an East Asian "
    "ink-and-moonlight look. The input image is one of the game's character sheets: match its "
    "pixel-art technique, the size of its pixels and its restrained palette. Draw NO character, "
    "only the effects. Exactly EIGHT effects in a grid of four columns by two rows of equal "
    "cells, one centred in each cell with empty margin, nothing crossing a cell edge, no lines "
    "between cells, no labels or text. Background: pure flat BLACK #000000 everywhere. The "
    "effects are light: white cores shading out through pale icy blue to deep blue, drawn in "
    "crisp pixel clusters with a few hard-edged shade steps, like brush strokes of moonlight; "
    "no soft airbrushed glow, no gradients, no lens flare, no photographic smoke. All sweeps are "
    "drawn for an attack toward the RIGHT. "
    "1: a wide level sword-slash crescent, thick in the middle and tapering to points, opening "
    "to the left. 2: a rising diagonal slash crescent, sweeping from lower left to upper right. "
    "3: a tall overhead chop crescent, curving from the top down to the lower right. 4: a long "
    "straight thrust streak to the right: a lance of light with a bright point and thin trailing "
    "lines. 5: a spinning ring seen at a low angle: a flattened ellipse of swirling strokes "
    "with a gap, like a ribbon whirled around a body. 6: an impact burst: a small bright star "
    "with eight sharp rays and a few flying shards. 7: a ground shockwave seen from the side: a "
    "low wide arc spreading left and right along a flat ground line with small debris. 8: a "
    "puff of kicked-up dust: three or four small rounded pale clouds."
)


FOX_REFERENCE = [ROOT / "assets/chapter3/backgrounds/moon_bamboo_wedding_pixel_v1.png"]
FOX_FLAMES = (
    "Sprite sheet of a magical fire effect for a 2D pixel-art action game. The input image is the "
    "stage it appears in, a bamboo grove at night: match its pixel-art technique and pixel size. "
    "Exactly FOUR frames in a grid of two columns by two rows of equal cells: four consecutive "
    "animation frames of ONE tall, roaring pillar of spirit fire, 'foxfire', standing on the "
    "ground. Each frame fills most of its cell's height, is about half as wide as it is tall, has "
    "a wide flat base at the bottom of the cell and licks up into several curling tongues with "
    "small detached embers above them; the tongues are in different positions in each frame so "
    "the four frames loop as a flickering blaze. Colours: a white-hot core, then bright lilac, "
    "then vivid violet, then deep indigo at the edges, in crisp pixel clusters with hard-edged "
    "shade steps. Dramatic, fierce and beautiful. Background: pure flat BLACK #000000 everywhere; "
    "no ground, no characters, no smoke, no soft glow, no lines between cells, no text."
)


# Depth for the four fights: each chapter's background, plus what belongs close to the
# camera in front of it and what drifts in the air of it.
SCENES = {
    1: (ROOT / "assets/chapter1/backgrounds/rain_town_pixel_v1.png",
        "a gnarled pine bough with needle clusters reaching in from the upper right corner, a rope with two small paper charms and a tassel hanging from the top edge at the right, weathered roof-tile eaves in the upper left corner kept thin, tall wet grass and a mossy boundary stone in the lower left corner, reeds in the lower right corner",
        "cold rain mist in pale grey-violet, and about twenty tiny warm lantern-orange motes"),
    2: (ROOT / "assets/chapter2/wisteria/garden.png",
        "long hanging racemes of wisteria blossom and vine tendrils trailing down from the top edge at the right half and the upper right corner, a twisted wisteria trunk and leaves along the right edge, a few leaves only in the upper left corner, ferns and garden stones in the lower left corner, hanging vine tips in the lower right corner",
        "moonlit garden mist in pale lilac, and about twenty-five tiny drifting wisteria petals in light purple and white"),
    3: (ROOT / "assets/chapter3/backgrounds/moon_bamboo_wedding_pixel_v1.png",
        "thick bamboo stalks with their joints up the right edge and one up the left edge, sprays of bamboo leaves hanging in from the upper right corner and a smaller spray from the upper left corner, a red silk wedding ribbon tied round one stalk, broad dark leaves and a stone in the lower left corner, bamboo shoots in the lower right corner",
        "night mist in deep blue with a faint violet tint, and about twenty tiny foxfire wisps in violet and pale blue"),
    4: (ROOT / "assets/chapter4/rain_market.png",
        "the scalloped edge of a dark red cloth awning along the top edge at the right half, a string of three small round paper lanterns sagging from the upper right corner, a wooden shop post up the right edge, a thin strip of roof eave in the upper left corner, a stack of crates and a clay jar in the lower left corner, a basket in the lower right corner",
        "rainy night haze in dusky blue-violet, and about twenty tiny warm lantern-gold motes and a few falling paper scraps"),
}
SCENE_FRONT = (
    "The input image is the background of one stage of a 2D pixel-art side-view action game. Draw "
    "the FOREGROUND layer that goes in front of it, the same size and shape as the input: things "
    "close to the camera that frame the scene and give it depth. Match the input's pixel-art "
    "technique, pixel size and palette exactly, but make everything much DARKER than the "
    "background, near-silhouette with only a little rim light, because it is close and unlit. "
    "Draw only these: %s. "
    "Keep it all hugging the border: nothing reaches further in than one seventh of the width "
    "from the left or right edge, or one fifth of the height from the top or bottom edge. The "
    "whole middle of the picture stays empty, and so does the top edge across the left half. "
    "Everywhere that is empty is perfectly flat pure magenta #FF00FF. Crisp hard-edged pixel "
    "clusters; no blur, no glow, no soft shadows, no characters, no text."
)
SCENE_AIR = (
    "The input image is the background of one stage of a 2D pixel-art side-view action game. Draw "
    "the ATMOSPHERE layer that floats in front of it, the same size and shape as the input, as "
    "light on pure flat BLACK #000000: %s. The mist lies in thin, broken, horizontal bands "
    "across the lower third of the picture only, densest near the bottom and fading out upward, "
    "with clear black gaps between the bands; the motes are scattered over the whole picture, "
    "each only a few pixels. Nothing else: no scenery, no ground, no characters, no text. Pixel "
    "art with hard-edged shade steps in the input's pixel size; dim and subtle, never bright."
)


# Whole-scene concept paintings to choose a direction from, saved under art_review/concepts.
SCENE_CONCEPT = (
    "The input image is the background of one stage of a 2D pixel-art side-view action game set "
    "in old China. Repaint it as a richer, more beautiful version of the SAME place in the same "
    "pixel-art style: keep the composition, the camera, the flat stone ground strip along the "
    "bottom and the red patterned band under it exactly where they are, and keep the middle of "
    "the picture above the ground open so two characters can fight there. %s Give it clear depth "
    "in layers: a detailed foreground at the left and right edges, a middle ground, and a soft "
    "far distance. Classical Chinese (gufeng) mood, elegant and atmospheric, harmonious colours. "
    "No characters, no people, no animals, no text, no interface, no border."
)
SCENE_CONCEPTS = {
    "1_a": "Add more light and life: several glowing paper lanterns hanging at different depths with warm halos that light the wet stone and the pine bark, lit windows in the distant village, thin rain, drifting mist between the hills, puddles on the stones reflecting the lantern light.",
    "1_b": "Change the mood to a warm lantern-lit rainy evening: strings of red and amber lanterns under the pine and along a roofline, prayer ribbons and wooden wish plaques hanging from the branches, a small shrine with candles at the left, fireflies, soft golden light against the violet rain.",
    "2_a": "Make the wisteria tree the star: much longer, fuller hanging flower clusters at several depths, round ripe glowing fruit and small paper lanterns hanging among them on strings, petals falling, light shafts through the canopy, lanterns by the well and the gate, flower petals scattered on the stones.",
    "2_b": "Change the mood to a moonlit garden: a large pale moon behind the wisteria, the flower clusters glowing softly from within, hanging silk ribbons and wind chimes on the branches, a pond with lotus and reflections behind the ground strip, stone lanterns with warm light, fireflies.",
    "3_a": "Add more light and life: red wedding lanterns hanging on the bamboo at several depths, red silk ribbons tied to the stalks, a brighter moon with a halo and thin clouds, blue foxfire wisps floating among the far bamboo, mist low over the ground, stone lanterns lit along the path.",
    "4_a": "Add more light and life: many more paper lanterns in several sizes and colours strung across at different depths, stalls with lit goods, masks and toys hanging, banners, wet stones reflecting all the lights, steam from a food stall, a bright moon behind thin clouds.",
}


# The opening film: full-screen story illustrations in the hand of the main menu painting.
CG_MENU = ROOT / "assets/ui/xiaoyu_umbrella_menu_v1.png"
CG_STYLE = (
    "A full-screen story illustration for the opening film of a game, 16:9, like a key frame from "
    "a hand-drawn animated film. The FIRST input image is the game's title painting: match its "
    "drawing style exactly (clean anime line art, flat cel shading with woodblock-print texture, "
    "indigo, vermilion and cream palette, Japanese-Chinese ukiyo-e flavour), and its heroine "
    "Xiaoyu exactly wherever she appears: a girl of about twelve with a dark bob haircut, a white "
    "blouse with a bow, a dark blue pinafore dress, carrying a vermilion and indigo oil-paper "
    "umbrella. Old southern Chinese town, a rainy night. %s Cinematic composition with depth, "
    "atmospheric light, rain. Keep the lower sixth of the picture calm and dark enough for a line "
    "of subtitle. No text, no letters, no caption, no logo, no border, no frame, no panel layout."
)
CG_SHOTS = {
    1: ("Wide shot from behind and above: Xiaoyu, small, walks alone with her umbrella along a wet stone road into an old town of tiled roofs and closed shutters; a few townspeople hurry past with their heads down under hats, seeing nothing; far ahead a few faint, strange lights hang in the rain.", []),
    2: ("Close shot of Xiaoyu's face under the rim of her umbrella, looking up and a little to one side, calm and curious; small drifting lights that no one else notices are reflected in her eyes, and a few of them float in the dark air around her.", []),
    3: ("Xiaoyu, seen from behind in the foreground, stands in the rain looking at an old grandmother in a dark hooded cloak who sits at a wooden spinning wheel under a single paper lantern; fine white silk threads rise from the wheel and drift through the rain like smoke. The SECOND input image shows the grandmother's design: keep her cloak, face and proportions, redrawn in the painting's style.", ["assets/chapter1/pixel/granny/pose_0.png"]),
    4: ("A wisteria spirit, a graceful young woman with long lilac hair and blossoms in it and pale flowing robes, sits beside an old stone well under an enormous flowering wisteria, looking down at the still water where a reflection that is not hers lingers; a full moon behind the blossoms; Xiaoyu watches quietly from the garden gate, small, at the edge of the picture. The SECOND input image shows the spirit's design: keep her hair, flowers and costume, redrawn in the painting's style.", ["assets/chapter2/wisteria/reaction/source.jpg"]),
    5: ("On a misty mountain road through tall bamboo hung with red wedding lanterns, a tall slender man in grey-green robes and a white fox mask stands in the way with one hand raised; a red thread runs from his wrist along the ground to Xiaoyu's shoes; small blue foxfires float between the stalks. Xiaoyu faces him from the foreground, seen from behind. The SECOND input image shows the masked man's design: keep his mask, hair and robes, redrawn in the painting's style.", ["assets/chapter3/pixel/qingyan_breath_0.png"]),
    6: ("A night market glowing with paper lanterns of many colours and a stall hung with smiling masks; in the middle a small round paper-lantern spirit, white and soft like a rice dumpling with a little painted face and tiny legs, holds a smiling mask up in front of its own uncertain face; Xiaoyu crouches to its height at the side, holding out a candied-fruit skewer. The SECOND input image shows the little spirit's design: keep its round white body and simple face, redrawn in the painting's style.", ["assets/chapter4/paper_stand.png"]),
    0: ("Wide shot: Xiaoyu arrives in the town with her father and mother. The three walk toward the viewer along a wet stone street of old tiled houses: her father, a tall kind-looking man in a plain coat, carries two suitcases; her mother, in a long coat, holds a paper map and a cloth bundle and looks up at the houses; Xiaoyu walks between and a little behind them under her umbrella, looking off to one side at something the grown-ups have not noticed. A handcart of boxes stands by an open door with warm light.", []),
    7: ("Xiaoyu from behind, in the middle distance, opens her umbrella wide and steps forward into the rain along a road that leads toward four soft lights far apart in the night (one silk-white, one lilac, one fox-fire blue, one warm lantern gold); the wind lifts her hair and the hem of her dress; the upper middle of the picture is open night sky.", []),
}

# What everyone else sees. Each is an edit of a finished shot: the same picture with the
# spirit gone and an ordinary thing in its place, so the film can turn one into the other.
CG_ORDINARY = (
    "Edit the input image, a story illustration. Keep the whole picture exactly as it is: the "
    "same composition, camera, drawing style, colours, rain, the girl with the umbrella and "
    "every building and object in exactly the same place. Change only this: %s Paint the "
    "background that was hidden behind what you remove so that it looks natural. No text."
)
CG_ORDINARY_SHOTS = {
    3: "remove the old grandmother and the drifting white smoke of silk completely. The wooden spinning wheel stays, standing alone under the lantern, and on top of it lies one fresh green mulberry leaf with a single small white silkworm on it.",
    4: "remove the woman with lilac hair sitting by the well completely, and remove the reflection in the water. On the stone rim of the well, where she sat, lies one fallen cluster of lilac wisteria blossoms.",
    5: "remove the masked man standing on the road completely, and remove the blue flames. Where he stood, a white fox mask hangs from a bamboo stalk on a length of red thread, and the red thread trails down along the ground.",
    6: "remove the small round white spirit and the mask it holds completely. Where it stood, an ordinary plain white round paper lantern, unlit, sits on the wet stones.",
}


def api_key() -> str:
    key = os.environ.get("GEMINI_API_KEY", "").strip()
    env_file = ROOT / ".env"
    if not key and env_file.exists():
        for row in env_file.read_text(encoding="utf-8").splitlines():
            name, _, value = row.partition("=")
            if name.strip() == "GEMINI_API_KEY":
                key = value.strip().strip("\"'")
    if not key:
        sys.exit("No GEMINI_API_KEY in the environment or in .env")
    return key


def save(folder: Path, stem: str, image: bytes) -> Path:
    # Gemini usually answers with a JPEG; name the file for what it is.
    folder.mkdir(parents=True, exist_ok=True)
    for stale in folder.glob(stem + ".*g"):
        stale.unlink()
    target = folder / (stem + (".png" if image[1:4] == b"PNG" else ".jpg"))
    target.write_bytes(image)
    print("  saved", target.relative_to(ROOT), "%.1f MB" % (len(image) / 1e6))
    return target


def generate_effects(key: str) -> None:
    style = sorted((GIRL / "slash_a").glob("source.*g"))[:1]
    save(ROOT / "assets/effects/moves", "source", generate(EFFECTS, "16:9", key, style))


def generate_girl(name: str, key: str) -> None:
    # Some sheets are also shown a finished one, where the closed umbrella is drawn the way it should be.
    extra = sorted((GIRL / "slash_a").glob("source.*g"))[:1] if name in ("run", "walk", "plunge") else []
    save(GIRL / name, "source", generate(GIRL_IDENTITY + GIRL_SHEETS[name], "16:9", key, GIRL_REFERENCES + extra))


def generate(prompt: str, aspect: str, key: str, girl=False) -> bytes:
    # The reaction sheet, once it exists, keeps later sheets in the same hand.
    references = REFERENCES + sorted((WISTERIA / "reaction").glob("source.*g"))[:1]
    if len(references) > len(REFERENCES) and not girl:
        prompt += " The third input image is a newer sheet of the same character: match its drawing style, proportions and scale exactly."
    if girl:
        references = girl
    parts = [{"inlineData": {"mimeType": "image/jpeg" if path.suffix == ".jpg" else "image/png", "data": base64.b64encode(path.read_bytes()).decode()}} for path in references]
    parts.append({"text": prompt})
    payload = {
        "contents": [{"role": "user", "parts": parts}],
        "generationConfig": {"responseModalities": ["IMAGE"], "imageConfig": {"aspectRatio": aspect, "imageSize": "2K"}},
    }
    request = urllib.request.Request(
        ENDPOINT % MODEL,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "x-goog-api-key": key},
    )
    try:
        with urllib.request.urlopen(request, timeout=600) as response:
            body = json.load(response)
    except urllib.error.HTTPError as error:
        sys.exit("Gemini API error %s: %s" % (error.code, error.read().decode("utf-8", "replace")[:2000]))
    except urllib.error.URLError:
        # A dropped connection; one more try.
        with urllib.request.urlopen(request, timeout=600) as response:
            body = json.load(response)
    for candidate in body.get("candidates", []):
        for part in candidate.get("content", {}).get("parts", []):
            inline = part.get("inlineData") or part.get("inline_data")
            if inline and inline.get("data"):
                return base64.b64decode(inline["data"])
    sys.exit("No image in the response: " + json.dumps(body)[:2000])


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--wisteria", action="store_true", help="for names both characters have (walk), the Wisteria Spirit's sheet")
    parser.add_argument("sheets", nargs="*", help="sheets to generate (default: all): " + ", ".join(list(SHEETS) + list(GIRL_SHEETS)))
    args = parser.parse_args()
    wisteria = args.wisteria
    unknown = [name for name in args.sheets if name not in SHEETS and name not in GIRL_SHEETS and name not in ("effects", "fox_flames") and not name.startswith("scene_") and not name.startswith("cg_")]
    if unknown:
        parser.error("unknown sheet: " + ", ".join(unknown))
    key = api_key()
    for name in args.sheets or list(SHEETS) + list(GIRL_SHEETS):
        print("Generating", name, "...", flush=True)
        if name == "effects":
            generate_effects(key)
            continue
        if name.startswith("cg_") and name.endswith("a"):
            shot = int(name[3:-1])
            source = sorted((ROOT / "assets/cg").glob("opening_%d_source.*g" % shot))[0]
            save(ROOT / "assets/cg", "opening_%da_source" % shot, generate(CG_ORDINARY % CG_ORDINARY_SHOTS[shot], "16:9", key, [source]))
            continue
        if name.startswith("cg_"):
            shot = int(name[3:])
            text, extra = CG_SHOTS[shot]
            save(ROOT / "assets/cg", "opening_%d_source" % shot, generate(CG_STYLE % text, "16:9", key, [CG_MENU] + [ROOT / path for path in extra]))
            continue
        if name.startswith("scene_concept_"):
            which = name[len("scene_concept_"):]
            save(ROOT / "art_review/concepts", "chapter" + which, generate(SCENE_CONCEPT % SCENE_CONCEPTS[which], "16:9", key, [SCENES[int(which[0])][0]]))
            continue
        if name.startswith("scene_front_") or name.startswith("scene_air_"):
            chapter = int(name.rsplit("_", 1)[1])
            background, close, air = SCENES[chapter]
            front = name.startswith("scene_front_")
            prompt = (SCENE_FRONT % close) if front else (SCENE_AIR % air)
            save(ROOT / "assets/effects/scenes", "%s_%d_source" % ("front" if front else "air", chapter), generate(prompt, "16:9", key, [background]))
            continue
        if name == "fox_flames":
            save(ROOT / "assets/effects/foxfire", "flames_source", generate(FOX_FLAMES, "1:1", key, FOX_REFERENCE))
            continue
        if name in GIRL_SHEETS and not (name in SHEETS and wisteria):
            generate_girl(name, key)
            continue
        girl = False
        aspect, prompt = SHEETS[name]
        image = generate(prompt, aspect, key, girl)
        # Gemini usually answers with a JPEG; name the file for what it is.
        target = (GIRL if girl else WISTERIA) / name / ("source.png" if image[1:4] == b"PNG" else "source.jpg")
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(image)
        print("  saved", target.relative_to(ROOT), "%.1f MB" % (len(image) / 1e6))


if __name__ == "__main__":
    main()
