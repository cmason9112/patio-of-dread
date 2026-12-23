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
    lo = max(0, a.shape[1] - int(b.shape[1] * 0.75))   # it can start anywhere in the last ~75%
    best, best_x = 1e9, a.shape[1] - probe.shape[1]
    for x in range(lo, a.shape[1] - probe.shape[1] + 1):
        d = float(np.mean(np.abs(a[:, x:x + probe.shape[1]] - probe)))
        if d < best:
            best, best_x = d, x
    return best_x * k, best


def join(strip, sec, x):
    """Cut along the seam through the overlap where the two images agree best
    (a lowest-difference path from top to bottom), then feather it, so the
    model's small redraws don't leave ghosted double buildings."""
    from PIL import ImageFilter
    ov = strip.width - x
    out = Image.new('RGB', (x + sec.width, H))
    out.paste(sec, (x, 0))
    if ov <= 0:
        out.paste(strip, (0, 0))
        return out
    a = np.asarray(strip.crop((x, 0, strip.width, H)), dtype=np.float32)
    b = np.asarray(sec.crop((0, 0, ov, H)), dtype=np.float32)
    diff = np.abs(a - b).sum(axis=2)
    # keep the seam away from the very edges of the overlap
    m = max(4, ov // 8)
    diff[:, :m] += 1e6
    diff[:, -m:] += 1e6
    cost = diff.copy()
    for y in range(1, H):
        prev = cost[y - 1]
        left = np.concatenate(([np.inf], prev[:-1]))
        right = np.concatenate((prev[1:], [np.inf]))
        cost[y] += np.minimum(np.minimum(left, prev), right)
    path = np.zeros(H, dtype=int)
    path[-1] = int(np.argmin(cost[-1]))
    for y in range(H - 2, -1, -1):
        c = path[y + 1]
        lo, hi = max(0, c - 1), min(ov, c + 2)
        path[y] = lo + int(np.argmin(cost[y, lo:hi]))
    mask = np.zeros((H, ov), dtype=np.uint8)
    for y in range(H):
        mask[y, :path[y]] = 255      # left of the seam: keep the strip so far
    soft = Image.fromarray(mask).filter(ImageFilter.GaussianBlur(10))
    full = Image.new('L', (x + sec.width, H), 0)
    full.paste(255, (0, 0, x, H))
    full.paste(soft, (x, 0))
    base = Image.new('RGB', (x + sec.width, H))
    base.paste(strip, (0, 0))
    return Image.composite(base, out, full)


def best_fit(strip, sec):
    """The model sometimes redraws the repeated part a little bigger or smaller:
    try a few scales and keep the one that lines up best."""
    best = None
    for k in [0.88, 0.91, 0.94, 0.97, 1.0, 1.03, 1.06, 1.09, 1.12]:
        s2 = sec.resize((round(sec.width * k), round(H * k)), Image.LANCZOS)
        if k > 1.0:
            top = (s2.height - H) // 2
            s2 = s2.crop((0, top, s2.width, top + H))
        elif k < 1.0:
            pad = Image.new('RGB', (s2.width, H))
            pad.paste(s2, (0, (H - s2.height) // 2))
            # a shrunken section leaves empty bands top and bottom: refill them from the unscaled image
            filler = sec.resize((s2.width, H), Image.LANCZOS)
            band = (H - s2.height) // 2
            pad.paste(filler.crop((0, 0, s2.width, band)), (0, 0))
            pad.paste(filler.crop((0, H - band, s2.width, H)), (0, H - band))
            s2 = pad
        x, err = find_overlap(strip, s2)
        if best is None or err < best[2] - 0.3:
            best = (s2, x, err, k)
    return best


def main(name, files):
    strip = load(files[0])
    for f in files[1:]:
        sec, x, err, k = best_fit(strip, load(f))
        print(f'{pathlib.Path(f).name}: scale {k:.2f}, overlaps from x={x} ({strip.width - x}px, match error {err:.1f})')
        strip = join(strip, sec, x)
    print(f'stitched width {strip.width}px at {H}px tall -> fitted to {LEVEL_W}x{H}')
    strip = strip.resize((LEVEL_W, H), Image.LANCZOS)
    out = HERE / 'painted' / 'bg' / f'level_{name}.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    strip.save(out)
    print('saved', out)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
