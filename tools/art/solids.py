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

PAINTED.update({
    'bg/culdesac_b': {'top': 215, 'sx': 1.0, 'solids': [   # the park
        ['e', 113, 470, 8, 5], ['r', 455, 285, 160, 18], ['r', 720, 318, 170, 22],
        ['r', 335, 500, 182, 80], ['r', 755, 500, 330, 80], ['r', 0, 515, 115, 65],
        ['r', 1000, 0, 280, 352], ['r', 1080, 408, 110, 172], ['r', 1190, 460, 90, 120]]},
    'bg/culdesac': {'top': 228, 'sx': 1.0, 'solids': [     # the cul-de-sac, home gate on the right
        ['e', 1000, 322, 8, 5], ['e', 850, 228, 46, 14], ['r', 1030, 200, 250, 170], ['r', 0, 450, 110, 90]]},
    'bg/pumpkin_patch_a': {'top': 292, 'sx': 1.0, 'solids': [   # the farm entrance
        ['e', 840, 305, 90, 18], ['r', 1195, 240, 85, 130], ['e', 65, 468, 40, 12], ['r', 0, 612, 1280, 108],
        ['r', 0, 560, 140, 160], ['r', 1150, 560, 130, 160]]},
    'bg/pumpkin_patch_b': {'top': 292, 'sx': 1.0, 'solids': [   # the barn and the field
        ['r', 0, 548, 260, 172], ['r', 1000, 570, 280, 150]]},
    'bg/pumpkin_patch': {'top': 292, 'sx': 1.0, 'solids': [     # the corn's edge, home on the right
        ['e', 990, 320, 40, 14]] + _fence([(1010, 232), (1060, 300), (1120, 390), (1180, 470)])
        + [['r', 1060, 200, 220, 120], ['e', 1090, 545, 52, 16], ['r', 0, 600, 120, 120], ['r', 1150, 600, 130, 120]]},
    'bg/old_town_a': {'top': 336, 'sx': 1.0, 'solids': [        # main street and the town hall
        ['e', 60, 360, 7, 5], ['e', 763, 362, 7, 5], ['e', 1090, 362, 7, 5], ['e', 325, 572, 7, 5], ['e', 1120, 572, 7, 5],
        ['e', 275, 572, 15, 7], ['r', 0, 592, 1280, 128]]},
    'bg/old_town_b': {'top': 300, 'sx': 1.0, 'solids': [        # the theater block and the bandstand
        ['e', 108, 348, 7, 5], ['e', 640, 348, 7, 5], ['e', 1057, 348, 7, 5], ['e', 135, 546, 7, 5], ['e', 640, 546, 7, 5],
        ['r', 0, 578, 750, 142]] + _fence([(745, 585), (820, 650), (890, 712)])
        + [['r', 975, 505, 225, 160], ['r', 1200, 480, 80, 240]]},
    'bg/old_town': {'top': 245, 'sx': 1.0, 'solids': [          # the shop row, home on the right
        ['e', 90, 296, 7, 5], ['e', 1092, 294, 7, 5], ['e', 142, 552, 7, 5], ['e', 1195, 552, 7, 5], ['r', 0, 575, 1280, 145]]},
    'bg/hollow_woods_a': {'top': 290, 'sx': 1.0, 'solids': [    # the trailhead
        ['e', 100, 342, 62, 16], ['e', 440, 304, 62, 16], ['e', 940, 302, 56, 16], ['e', 205, 350, 10, 6],
        ['r', 960, 0, 320, 382], ['r', 0, 652, 1280, 68]]},
    'bg/hollow_woods_b': {'top': 212, 'sx': 1.0, 'solids': [    # the creek: only the footbridge crosses it
        ['r', 395, 190, 118, 200], ['r', 395, 500, 190, 220], ['e', 655, 272, 85, 20], ['e', 760, 290, 22, 9],
        ['r', 1060, 200, 160, 140], ['r', 0, 300, 70, 40], ['r', 0, 625, 1280, 95]]},
    'bg/arena_be_kind_rewind': {'top': 215, 'sx': 1.0, 'solids': [
        ['r', 0, 340, 105, 380], ['r', 1170, 330, 110, 390], ['r', 100, 690, 1180, 30], ['e', 1040, 600, 40, 14]]},
})

# whole-level strips (3840x720), stitched from Chris's sections by stitch_level.py
LEVELS = {
    'bg/level_culdesac': {'top': 300, 'floor': 404, 'sx': 1.0, 'solids': [
        ['r', 0, 300, 2725, 84],              # porches, picket fences and hedges along the sidewalk
        ['r', 2540, 280, 190, 45],            # the last porch and its steps
        ['e', 3010, 292, 80, 14],             # the shrubs and maple by the back fence
        ['e', 3612, 296, 7, 5],               # mailbox 123
        ['r', 3780, 240, 60, 90],             # hedge right of the home gate
        # the low stone wall along the street, with gaps to the sidewalk
        ['r', 0, 578, 705, 44], ['r', 908, 578, 965, 44], ['r', 2078, 578, 917, 44], ['r', 2995, 540, 60, 82],
        ['r', 3700, 545, 140, 77],
    ]},
    'bg/level_pumpkin_patch': {'top': 300, 'floor': 392, 'sx': 1.0, 'solids': [
        ['r', 0, 290, 290, 60], ['r', 500, 290, 300, 65],      # the farm arch's stone posts, hay and pumpkins
        ['e', 960, 345, 155, 28],                                # the red tractor
        ['r', 1360, 290, 190, 65], ['r', 1570, 290, 140, 55],   # hay stack and fence by the barn
        ['e', 1770, 325, 90, 25], ['r', 2150, 290, 110, 32],    # hay by the barn door, the crate
        ['r', 2480, 290, 210, 65], ['r', 2690, 290, 290, 55],   # hay stacks along the corn
        ['r', 3040, 290, 460, 80],                               # the farm stand
        # the split-rail fence along the bottom, with gaps
        ['r', 0, 615, 500, 105], ['r', 1010, 620, 630, 100], ['r', 2140, 615, 640, 105], ['r', 3300, 600, 540, 120],
    ]},
    'bg/level_old_town': {'top': 384, 'floor': 412, 'sx': 1.0, 'solids': [
        ['e', 2075, 386, 10, 6], ['e', 2530, 386, 10, 6], ['e', 2632, 390, 10, 6],   # lamp posts at the church square
        ['r', 0, 598, 3125, 122],             # the iron railing above the river
        ['r', 3125, 648, 715, 72],            # the river wall past the railing's end
    ]},
    'bg/level_hollow_woods': {'top': 300, 'floor': 405, 'sx': 1.0, 'solids': [
        ['r', 0, 300, 330, 90],               # the trailhead fence and signpost
        ['e', 700, 380, 90, 18],              # stump with a jack-o'-lantern
        ['r', 1100, 300, 580, 95],            # the rock ledge, its steps and pumpkins
        ['e', 1810, 375, 130, 18],            # the big oak's roots
        ['r', 2090, 300, 330, 95],            # stump and the old well
        ['r', 2540, 300, 300, 90],            # tree and rocks
        ['e', 3140, 382, 80, 16],             # stump with a jack-o'-lantern
        ['r', 3200, 300, 330, 45],            # gravestones and their wall
        ['r', 3725, 280, 115, 90],            # stone wall right of the lantern gate
        # the mossy fieldstone wall along the bottom, with gaps
        ['r', 0, 565, 700, 155], ['r', 1100, 610, 580, 110], ['r', 2270, 605, 350, 115],
        ['r', 2860, 610, 980, 110], ['r', 3500, 565, 340, 60],
    ]},
}

# closed-in boss arenas (Chris's paintings, 1280x720). "entry" is where David steps in
# through the left gate; walking past "exit" (an x in the right gate) heads home.
ARENAS = {
    'bg/arena_black_matt': {'top': 245, 'sx': 1.0, 'entry': [210, 400], 'exit': 1160, 'solids': [
        ['e', 668, 250, 25, 10], ['e', 1015, 247, 32, 10],            # pumpkins by the porch and garage
        ['r', 0, 250, 120, 240], ['r', 1180, 250, 100, 250],          # the yards beyond the two gates
        ['e', 1118, 372, 8, 5],                                         # basketball pole
        ['r', 0, 595, 1280, 125],                                       # the hedge and wall along the bottom
    ] + _fence([(245, 250), (200, 310)]) + _fence([(115, 480), (55, 595)])
      + _fence([(1050, 250), (1085, 300)]) + _fence([(1180, 480), (1235, 595)])},
    'bg/arena_gourd_king': {'top': 240, 'sx': 1.0, 'entry': [235, 380], 'exit': 1110, 'solids': [
        ['r', 440, 180, 400, 95],                                       # the hay-bale throne
        ['e', 220, 540, 90, 30], ['e', 350, 580, 80, 25], ['e', 960, 580, 90, 25], ['e', 1090, 535, 90, 30],   # hay rolls
        ['r', 0, 200, 110, 300], ['r', 1170, 200, 110, 300],          # the corn beyond the two gates
        ['r', 0, 450, 100, 150], ['r', 0, 590, 1280, 130],            # corn along the bottom
    ] + _fence([(300, 240), (215, 300)]) + _fence([(150, 460), (100, 590)])
      + _fence([(980, 240), (1065, 300)]) + _fence([(1145, 455), (1200, 590)])},
    'bg/arena_be_kind_rewind': {'top': 290, 'sx': 1.0, 'entry': [215, 420], 'exit': 1170, 'solids': [
        ['r', 0, 280, 95, 340],                                         # beyond the shut left gate
        ['r', 1205, 250, 75, 250],                                      # the street beyond the right gate
        ['r', 0, 615, 1280, 105],                                       # the chain-link fence and wall along the bottom
    ] + _fence([(255, 290), (160, 352), (100, 470), (40, 615)])         # left wall, the shut gate in the middle
      + _fence([(1025, 290), (1118, 352)]) + _fence([(1178, 480), (1240, 615)])},
    'bg/arena_groundskeeper': {'top': 280, 'sx': 1.0, 'entry': [205, 400], 'exit': 1150, 'solids': [
        ['r', 530, 240, 240, 62],                                       # the mausoleum steps
        ['e', 290, 325, 45, 12], ['e', 990, 325, 45, 12],             # stumps with jack-o'-lanterns
        ['r', 0, 250, 110, 260], ['r', 1180, 250, 100, 260],          # beyond the two gates
        ['r', 0, 620, 1280, 100],                                       # the stone wall along the bottom
    ] + _fence([(240, 250), (185, 330)]) + _fence([(125, 470), (60, 600)])
      + _fence([(1045, 250), (1100, 320)]) + _fence([(1165, 470), (1230, 600)])},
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
