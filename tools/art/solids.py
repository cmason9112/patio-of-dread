"""Collision footprints for everything painted into the backgrounds.

Each background gets a list of solids at the base of its buildings and props,
in that image's own SVG coordinates: ["e", cx, cy, rx, ry] is an ellipse,
["r", x, y, w, h] a rectangle. "top" is where the walkable ground starts (the
row of houses, hedges or shop fronts along the top edge). The game scales the
lead-in screens (_a, _b) the same way the art does. Signs get a tall
footprint so nothing is dropped behind the sign board. build.py writes all of it
to data/solids.json, together with the arena solids from arenas.py."""

# footprints for painted backgrounds (tools/art/painted/), in 1280x720 game pixels ("sx": 1)
def _fence(pts, step=18, r=13):
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(1, int(((x1 - x0) ** 2 + (y1 - y0) ** 2) ** .5 / step))
        out += [['e', round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n), r, 7] for k in range(n + 1)]
    return out


_S = 1280 / 1344  # Chris's images come in at 1344x756
PAINTED = {
    'bg/culdesac_a': {'top': 352, 'sx': 1.0, 'solids': [
        ['r', 267, 380, 177, 144],           # bus shelter (its roof too, so nothing lands on it)
        ['e', 249, 503, 16, 8],              # trash can
        ['e', 464, 586, 6, 4],               # bus stop sign
        ['e', 919, 419, 32, 12],             # the maple's trunk
        ['r', 990, 270, 290, 250],           # the fenced side yard
    ]},
    'bg/hollow_woods': {'top': 226, 'sx': 1.0, 'solids': [
        ['e', 105, 320, 55, 16], ['e', 240, 300, 62, 18],   # tree and jack-o'-lanterns, left
        ['e', 938, 250, 44, 12], ['e', 981, 314, 24, 9],    # tree and pumpkin, right
        ['r', 1000, 0, 280, 270],                            # behind the iron fence, top right
    ] + _fence([(int(1100 * _S), int(355 * _S)), (int(1062 * _S), int(240 * _S))])
      + _fence([(int(1158 * _S), int(470 * _S)), (int(1185 * _S), int(575 * _S)), (int(1060 * _S), int(625 * _S)),
                (int(860 * _S), int(690 * _S)), (int(650 * _S), int(760 * _S))])
      + [['r', 1150, 560, 130, 160], ['r', 880, 660, 400, 60]]},   # the corner outside the fence
}

PANELS = {
    'bg/culdesac_a': {'top': 236, 'solids': [
        ['r', 44, 214, 252, 32], ['r', 804, 214, 252, 32], ['e', 400, 250, 62, 14],
        ['e', 620, 272, 22, 8], ['e', 1080, 270, 52, 10], ['r', 172, 600, 16, 78]]},
    'bg/culdesac_b': {'top': 200, 'solids': [
        ['e', 60, 272, 9, 6], ['e', 220, 272, 9, 6], ['r', 360, 262, 130, 14],
        ['e', 700, 272, 22, 8], ['e', 1000, 272, 8, 6], ['r', 552, 620, 16, 78]]},
    'bg/culdesac': {'top': 200, 'solids': [['r', 852, 526, 16, 78], ['e', 640, 188, 10, 6]]},
    'bg/pumpkin_patch_a': {'top': 200, 'solids': [
        ['e', 110, 220, 10, 6], ['e', 290, 220, 10, 6], ['r', 490, 200, 140, 34],
        ['e', 920, 202, 105, 16], ['e', 1060, 205, 70, 12]]},
    'bg/pumpkin_patch_b': {'top': 200, 'solids': [
        ['r', 80, 90, 300, 124], ['r', 600, 190, 240, 32], ['e', 1000, 636, 34, 10],
        ['e', 1080, 636, 34, 10], ['e', 1000, 218, 10, 6]]},
    'bg/pumpkin_patch': {'top': 200, 'solids': []},
    'bg/old_town_a': {'top': 200, 'solids': [
        ['r', 405, 262, 400, 58], ['e', 160, 198, 8, 6], ['e', 1060, 198, 8, 6], ['r', 0, 688, 1210, 40]]},
    'bg/old_town_b': {'top': 200, 'solids': [['e', 900, 640, 112, 28], ['r', 0, 688, 1210, 40]]},
    'bg/old_town': {'top': 200, 'solids': [
        ['e', 260, 198, 8, 6], ['e', 620, 198, 8, 6], ['e', 980, 198, 8, 6], ['r', 0, 688, 1210, 40]]},
    'bg/hollow_woods_a': {'top': 200, 'solids': [
        ['e', 180, 230, 20, 8], ['r', 600, 214, 330, 34], ['e', 1060, 220, 24, 8]]},
    'bg/hollow_woods_b': {'top': 200, 'solids': [
        # the creek is water: only the footbridge crosses it
        ['r', 500, 70, 150, 310], ['r', 470, 420, 190, 300],
        ['e', 1000, 236, 82, 18], ['e', 200, 236, 62, 16]]},
    'bg/hollow_woods': {'top': 200, 'solids': [
        ['e', 160, 228, 26, 8], ['e', 420, 598, 26, 8], ['e', 1000, 638, 26, 8], ['e', 760, 198, 26, 8],
        ['r', 816, 652, 390, 60]]},
}
