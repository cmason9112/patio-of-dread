"""Stitch Chris's level sections into one continuous strip for the game.

    python3 tools/art/stitch_level.py <level name> section_1.png section_2.png section_3.png [...]

e.g. stitch_level.py culdesac level_culdesac_1.png level_culdesac_2.png level_culdesac_3.png

Each section after the first repeats the right quarter of the one before on its
left side (see the prompts). This finds where each new section really overlaps
the strip so far, cross-fades across the overlap and appends the rest. The strip
is then fitted to 3840x720 (three screens) and saved as
tools/art/painted/bg/level_<name>.png, which the game draws in place of the
three separate screens."""
import pathlib, sys
import numpy as np
from PIL import Image

HERE = pathlib.Path(__file__).resolve().parent
H, LEVEL_W = 720, 3840


def load(p):
    im = Image.open(p).convert('RGB')
    return im.resize((round(im.width * H / im.height), H), Image.LANCZOS)


def find_overlap(strip, sec):
    """Best x in strip where sec's left edge lines up, judged on a small grayscale copy."""
    k = 4
    a = np.asarray(strip.convert('L').resize((strip.width // k, H // k)), dtype=np.float32)
    b = np.asarray(sec.convert('L').resize((sec.width // k, H // k)), dtype=np.float32)
    probe = b[:, : max(8, b.shape[1] // 5)]          # the left fifth of the new section
    lo = max(0, a.shape[1] - int(b.shape[1] * 0.45))   # it can only start in the last ~45%
    best, best_x = 1e9, a.shape[1] - probe.shape[1]
    for x in range(lo, a.shape[1] - probe.shape[1] + 1):
        d = float(np.mean(np.abs(a[:, x:x + probe.shape[1]] - probe)))
        if d < best:
            best, best_x = d, x
    return best_x * k, best


def join(strip, sec, x):
    ov = strip.width - x
    out = Image.new('RGB', (x + sec.width, H))
    out.paste(strip, (0, 0))
    out.paste(sec, (x, 0))
    if ov > 0:
        ramp = np.linspace(0, 1, ov, dtype=np.float32)[None, :, None]
        a = np.asarray(strip.crop((x, 0, strip.width, H)), dtype=np.float32)
        b = np.asarray(sec.crop((0, 0, ov, H)), dtype=np.float32)
        out.paste(Image.fromarray((a * (1 - ramp) + b * ramp).astype(np.uint8)), (x, 0))
    return out


def main(name, files):
    strip = load(files[0])
    for f in files[1:]:
        sec = load(f)
        x, err = find_overlap(strip, sec)
        print(f'{pathlib.Path(f).name}: overlaps from x={x} ({strip.width - x}px, match error {err:.1f})')
        strip = join(strip, sec, x)
    print(f'stitched width {strip.width}px at {H}px tall -> fitted to {LEVEL_W}x{H}')
    strip = strip.resize((LEVEL_W, H), Image.LANCZOS)
    out = HERE / 'painted' / 'bg' / f'level_{name}.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    strip.save(out)
    print('saved', out)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
