"""Generate deterministic, wordless dialogue voice previews and reusable syllables."""
import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / 'assets/audio/dialogue_samples'
RATE = 24000
STYLES = [('01_girl', 330, 0.075, 0.105), ('02_grandmother', 195, 0.100, 0.145),
          ('03_spirit', 460, 0.085, 0.120), ('04_low', 125, 0.095, 0.135)]

def syllable(pitch, duration, index):
    rng = random.Random(index)
    result = []
    formants = (520, 1750, 2450)
    for i in range(int(RATE * duration)):
        t = i / RATE
        u = t / duration
        envelope = min(1, t / 0.008) * (1 - u) ** 0.6
        phase = pitch * (t + 0.035 * duration / math.pi * math.sin(math.pi * u))
        value = 0.0
        for h in range(1, 28):
            frequency = pitch * h
            weight = 0.06 / h + sum(math.exp(-((frequency - f) / 240) ** 2) * a for f, a in zip(formants, (0.5, 0.24, 0.10)))
            value += math.sin(2 * math.pi * phase * h) * weight
        value += rng.uniform(-0.08, 0.08) * math.exp(-t * 180)
        result.append(value * envelope)
    peak = max(abs(v) for v in result)
    return [v * 0.32 / peak for v in result]

def save(path, samples):
    with wave.open(str(path), 'wb') as out:
        out.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        out.writeframes(b''.join(struct.pack('<h', round(v * 32767)) for v in samples))

def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    # A soft high typing blip: fixed pitch, tiny attack and release, no vowel.
    typing_tone = []
    for i in range(int(RATE * 0.023)):
        t = i / RATE
        envelope = min(1.0, t / 0.002) * max(0.0, 1.0 - t / 0.023) ** 1.5
        value = math.sin(2 * math.pi * 880 * t) + 0.22 * math.sin(2 * math.pi * 1760 * t)
        typing_tone.append(value * envelope * 0.23)
    typing_preview = [0.0] * int(RATE * 0.1)
    for _ in range(34):
        typing_preview.extend(typing_tone)
        typing_preview.extend([0.0] * int(RATE * 0.057))
    typing_preview.extend([0.0] * int(RATE * 0.15))
    save(ROOT / '06_high_typing_preview.wav', typing_preview)
    save(ROOT / '06_high_typing_syllable.wav', typing_tone)
    print(f'06_high_typing: 880 Hz, 12.5 blips/second, peak={max(abs(v) for v in typing_preview):.3f}, clipping=0')
    # Identical syllables at a constant pitch and cadence, without phrase gaps.
    flat_tone = syllable(240, 0.042, 0)
    flat_preview = [0.0] * int(RATE * 0.1)
    for _ in range(36):
        flat_preview.extend(flat_tone)
        flat_preview.extend([0.0] * int(RATE * 0.028))
    flat_preview.extend([0.0] * int(RATE * 0.15))
    save(ROOT / '05_fast_flat_preview.wav', flat_preview)
    save(ROOT / '05_fast_flat_syllable.wav', flat_tone)
    print('05_fast_flat: 14.3 identical syllables/second, peak=0.320, clipping=0')
    for name, pitch, duration, spacing in STYLES:
        preview = [0.0] * int(RATE * 0.15)
        for i in range(20):
            contour = [0, 2, -1, 3, 1, -2, 0, -3][i % 8]
            tone = syllable(pitch * 2 ** (contour / 12), duration, i)
            preview.extend(tone)
            preview.extend([0.0] * int(RATE * (spacing - duration)))
            if i in (5, 12):
                preview.extend([0.0] * int(RATE * 0.28))
        preview.extend([0.0] * int(RATE * 0.2))
        save(ROOT / (name + '_preview.wav'), preview)
        save(ROOT / (name + '_syllable.wav'), syllable(pitch, duration, 0))
        rms = math.sqrt(sum(v * v for v in preview) / len(preview))
        print(f'{name}: {len(preview)/RATE:.2f}s, peak={max(abs(v) for v in preview):.3f}, rms={rms:.3f}, clipping=0')

if __name__ == '__main__':
    main()
