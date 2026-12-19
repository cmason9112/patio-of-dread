"""Renders every game sprite from the SVG sources into assets/art/ with a manifest.

Run from the repository root:  python3 tools/art/build.py
Needs Python 3 with Pillow, and Node with Playwright (Chromium) for the SVG render.

Characters are split into puppet parts (legs, arms, torso, head...) that share one
origin at the feet, so Godot can pose them. The manifest records, for every image,
its offset from that origin and, for puppet parts, the joint (pivot) they turn around.
"""
import json, pathlib, subprocess, sys, tempfile

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import style, guests, echoes, props, zones, scenes, pieces, arenas, solids, random
from style import DEFS

ROOT = HERE.parent.parent
OUT = ROOT / 'assets' / 'art'
CHAR_SCALE = 0.36
PROP_SCALE = 0.42

jobs = []      # what the browser renders
manifest = {'characters': {}, 'sprites': {}, 'scale': {'character': CHAR_SCALE, 'prop': PROP_SCALE}}


def page(body, box, scale, hide_except=None, extra_defs=''):
    x0, y0, w, h = box
    css = ''
    if hide_except is not None:
        sel = ', '.join(f'#{i}, #{i} *' for i in hide_except)
        css = f'<style>svg * {{ visibility: hidden; }} {sel} {{ visibility: visible; }}</style>'
    W, H = round(w * scale), round(h * scale)
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="{x0} {y0} {w} {h}">'
           f'{DEFS}{guests.PATTERNS}{extra_defs}{body}</svg>')
    return f'<!doctype html><html><head>{css}<style>html,body{{margin:0;background:transparent}}</style></head><body>{svg}</body></html>', W, H


def add(name, body, box, scale, hide_except=None, wobble=True, crop=True):
    b = f'<g filter="url(#wobble)">{body}</g>' if wobble else body
    html, W, H = page(b, box, scale, hide_except)
    out = OUT / f'{name}.png'
    out.parent.mkdir(parents=True, exist_ok=True)
    jobs.append({'html': html, 'w': W, 'h': H, 'out': str(out), 'name': name, 'box': box, 'scale': scale, 'crop': crop})
    return name


CHAR_BOX = (-210, -440, 420, 490)

# ---------------------------------------------------------------- characters
def joints(L=0, w=1.0, s=CHAR_SCALE):
    j = {'leg_l': (-19, -62 - L), 'leg_r': (19, -62 - L), 'arm_l': (-38 * w, -122 - L), 'arm_r': (38 * w, -122 - L),
         'torso': (0, -60 - L), 'head': (0, -140 - L), 'back': (0, -140 - L)}
    return {k: [round(x * s, 1), round(y * s, 1)] for k, (x, y) in j.items()}


def character(cid, body, parts, L=0, w=1.0, follow=None):
    entry = {'parts': [], 'pivots': joints(L, w), 'height': round((310 + L) * CHAR_SCALE)}
    for pname, ids in parts:
        add(f'characters/{cid}/{pname}', body, CHAR_BOX, CHAR_SCALE, ids)
        entry['parts'].append({'name': pname, 'follow': (follow or {}).get(pname, pname)})
    manifest['characters'][cid] = entry


david_body = style.david('happy')
character('david', david_body, [('leg_l', ['leg_l']), ('leg_r', ['leg_r']), ('arm_l', ['arm_l']), ('torso', ['torso']),
                                ('arm_r', ['arm_r']), ('head', ['ear_l', 'ear_r', 'head', 'face', 'hair'])])
add('characters/david/head_scared', style.david('scared'), CHAR_BOX, CHAR_SCALE, ['ear_l', 'ear_r', 'head', 'face', 'hair'])

for g in guests.GUESTS + [guests.KAREN, guests.MATT, zones.GROUNDSKEEPER]:
    cid = g['n'].lower()
    pr, where = guests.prop(g.get('prop', ''))
    parts = [('leg_l', ['leg_l']), ('leg_r', ['leg_r'])]
    if g.get('hood') or g['hair_style'] in ('long', 'shoulder', 'bob'):
        parts.append(('back', ['hood_back', 'hair_back']))
    parts += [('arm_l', ['arm_l']), ('torso', ['torso', 'bib'])]
    follow = {'back': 'head'}
    if pr and where != 'front':
        parts.append(('prop', ['prop']))
        follow['prop'] = 'torso' if where == 'chest' else 'arm_r'
    parts.append(('arm_r', ['arm_r']))
    if pr and where == 'front':
        parts.append(('prop', ['prop']))
        follow['prop'] = 'arm_l'
    parts.append(('head', ['head']))
    character(cid, guests.guest(g), parts, g.get('tall', 0), g.get('wide', 1.0), follow)

# ---------------------------------------------------------------- the Static and its Villain Echoes
add('static/static_day1', style.entity(2, 0.0), (-300, -560, 600, 620), 0.5, wobble=False)
add('static/static_day31', style.entity(9, 1.0), (-300, -560, 600, 620), 0.5, wobble=False)
add('echoes/static', style.entity(5, 0.4), (-300, -560, 600, 620), 0.5, wobble=False)
for n, f in echoes.ECHOES:
    add('echoes/' + n.lower().replace(' ', '_').replace('-', '_'), f(), (-300, -480, 600, 560), 0.5, wobble=False)

# ---------------------------------------------------------------- pickups, pests, critters
for k, f in [('wood', props.pile_wood), ('pumpkins', props.pile_pumpkins), ('fabric', props.pile_fabric),
             ('parts', props.pile_parts), ('candy', props.pile_candy), ('ecto', props.pile_ecto), ('tape', props.vhs_tape)]:
    add(f'pickups/{k}', f(), (-130, -160, 260, 190), CHAR_SCALE)
for fr in (0, 1):
    add(f'pests/feral_inflatable_{fr}', props.feral_inflatable(fr), (-160, -260, 320, 290), CHAR_SCALE)
    add(f'pests/lawn_flamingo_{fr}', props.lawn_flamingo(fr), (-120, -290, 240, 320), CHAR_SCALE)
    add(f'pests/dog_{fr}', props.dog(fr), (-130, -170, 290, 200), CHAR_SCALE)
    add(f'pests/beagle_{fr}', props.beagle(fr), (-130, -170, 290, 200), CHAR_SCALE)

for k, f in zones.PESTS.items():
    for fr in (0, 1):
        add(f'pests/{k}_{fr}', f(fr), (-160, -260, 320, 290), CHAR_SCALE)

# ---------------------------------------------------------------- boss props
add('bosses/scarecrow', zones.scarecrow(False), (-130, -320, 260, 350), CHAR_SCALE)
add('bosses/gourd_king', zones.scarecrow(True), (-130, -330, 260, 360), CHAR_SCALE)
add('bosses/rewinder', zones.rewinder(), (-150, -270, 300, 300), CHAR_SCALE)
add('bosses/grave_mound', zones.grave_mound(), (-100, -120, 200, 140), CHAR_SCALE)
add('bosses/flaming_pumpkin', zones.flaming_pumpkin(), (-80, -110, 160, 130), CHAR_SCALE)

# ---------------------------------------------------------------- patio pieces
for k, f in {**props.BUILDABLES, **pieces.PIECES}.items():
    add(f'patio/{k}', f(), (-140, -300, 280, 330), PROP_SCALE)
add('patio/fire_pit', props.fire_pit(), (-130, -90, 260, 120), PROP_SCALE)
for fr in range(3):
    add(f'patio/flames_{fr}', props.flames(fr), (-100, -190, 200, 210), PROP_SCALE, wobble=False)
add('patio/woodpile', props.woodpile(), (-130, -150, 260, 180), PROP_SCALE)
add('patio/log', props.log_item(), (-60, -30, 130, 60), PROP_SCALE)
add('patio/screen', props.screen(1600), (-860, -360, 1720, 380), PROP_SCALE)
add('patio/projector', props.projector(), (-80, -130, 160, 150), PROP_SCALE)
for v in (0, 1):
    add(f'patio/deck_{v}', props.deck_tile(v), (0, 0, 200, 200), PROP_SCALE, wobble=False, crop=False)

# ---------------------------------------------------------------- backgrounds (full frames, no crop)
add('bg/culdesac', props.bg_culdesac(), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
add('bg/backyard_night', props.bg_backyard(True), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
add('bg/pumpkin_patch', zones.bg_pumpkin_patch(), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
# outings are three screens wide: two lead-in screens with their own landmarks
# (tools/art/outings.py), then the zone's original screen with the HOME gate
for name, f in [('culdesac', props.bg_culdesac), ('pumpkin_patch', zones.bg_pumpkin_patch),
                ('old_town', zones.bg_old_town), ('hollow_woods', zones.bg_hollow_woods)]:
    for k, seed, panel in (('a', 101, 0), ('b', 202, 1)):
        add(f'bg/{name}_{k}', f'<g transform="scale({1280 / 1200:.4f} 1)">{f(seed=seed, panel=panel)}</g>', (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
add('bg/old_town', zones.bg_old_town(), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
add('bg/hollow_woods', zones.bg_hollow_woods(), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
# boss arenas: the third screen of a boss day, one place per boss
for bid, f in arenas.ARENAS.items():
    add(f'bg/arena_{bid}', f(), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)
# landmarks the outings scatter in a new layout every day
for k, (f, box) in arenas.LANDMARKS.items():
    add(f'landmarks/{k}', f(), box, 0.5)
add('bg/backyard_dusk', props.bg_backyard(False), (0, 0, 1280, 720), 1.0, wobble=False, crop=False)


# ---------------------------------------------------------------- movie sets for the night screen
for k, f in scenes.SCENES.items():
    add(f'scenes/{k}', f(random.Random(k)), (0, 0, 1600, 240), 0.5, wobble=False, crop=False)


# ---------------------------------------------------------------- collision footprints
# (written after the arenas are drawn: the cemetery's stones are placed at random)
(ROOT / 'data' / 'solids.json').write_text(json.dumps({**solids.PANELS, **arenas.ARENA_SOLIDS, **{k: v for k, v in {**solids.PAINTED, **solids.LEVELS, **solids.ARENAS}.items() if (HERE / 'painted' / (k + '.png')).exists()}}, indent=1))


# ---------------------------------------------------------------- render + crop
def render():
    from PIL import Image
    with tempfile.TemporaryDirectory() as td:
        jf = pathlib.Path(td) / 'jobs.json'
        jf.write_text(json.dumps([{k: j[k] for k in ('html', 'w', 'h', 'out')} for j in jobs]))
        subprocess.run(['node', str(HERE / 'render.js'), str(jf)], check=True)
    for j in jobs:
        im = Image.open(j['out']).convert('RGBA')
        x0, y0, _, _ = j['box']
        s = j['scale']
        ox, oy = x0 * s, y0 * s
        if j['crop']:
            bb = im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
            if bb is None:
                bb = (0, 0, 1, 1)
            bb = (max(0, bb[0] - 2), max(0, bb[1] - 2), min(im.width, bb[2] + 2), min(im.height, bb[3] + 2))
            im = im.crop(bb)
            ox += bb[0]; oy += bb[1]
        im.save(j['out'])
        manifest['sprites'][j['name']] = {'offset': [round(ox, 1), round(oy, 1)], 'size': [im.width, im.height]}
    painted = use_painted()
    (OUT / 'manifest.json').write_text(json.dumps(manifest, indent=1))
    print(f'rendered {len(jobs)} images into {OUT}, {painted} painted images swapped in')


def use_painted():
    """Illustrated art in tools/art/painted/ replaces the code-drawn image of the same name
    (painted/bg/culdesac_a.png -> bg/culdesac_a). Backgrounds are fitted to 1280x720."""
    from PIL import Image
    n = 0
    for f in sorted((HERE / 'painted').rglob('*.png')):
        name = f.relative_to(HERE / 'painted').with_suffix('').as_posix()
        im = Image.open(f).convert('RGBA')
        if name.startswith('bg/level_'):
            im = im.resize((3840, 720), Image.LANCZOS)   # a whole level: three screens wide
        elif name.startswith(('bg/', 'overlay/')):
            im = im.resize((1280, 720), Image.LANCZOS)
        out = OUT / f'{name}.png'
        out.parent.mkdir(parents=True, exist_ok=True)
        im.save(out)
        flat = name.startswith(('bg/', 'overlay/', 'patio/deck_'))
        # sprites stand on their base, a little above the bottom (the painted contact shadow and leaves)
        foot = 0.97 if name.startswith('characters/') else 0.92
        manifest['sprites'][name] = {'offset': [0.0, 0.0] if flat else [round(-im.width / 2, 1), round(-im.height * foot, 1)], 'size': [im.width, im.height]}
        n += 1
    return n


if __name__ == '__main__':
    render()
