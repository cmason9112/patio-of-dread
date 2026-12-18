"""Collision footprints for everything painted into the backgrounds.

Each background gets a list of solids at the base of its buildings and props,
in that image's own SVG coordinates: ["e", cx, cy, rx, ry] is an ellipse,
["r", x, y, w, h] a rectangle. "top" is where the walkable ground starts (the
row of houses, hedges or shop fronts along the top edge). The game scales the
lead-in screens (_a, _b) the same way the art does. Signs get a tall
footprint so nothing is dropped behind the sign board. build.py writes all of it
to data/solids.json, together with the arena solids from arenas.py."""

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
