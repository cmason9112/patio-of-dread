"""Movie sets for the patio screen: one wide backdrop per genre.

Each is 1600 x 240 so the night screen can pan across it. They are flat,
layered silhouettes over a colored sky, so the actors drawn on top (dark
silhouettes) read clearly at the screen's small size."""
import math, random

INK = '#120a18'


def sky(top, bottom, gid):
    return (f'<defs><linearGradient id="{gid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/>'
            f'<stop offset="1" stop-color="{bottom}"/></linearGradient></defs>'
            f'<rect x="0" y="0" width="1600" height="240" fill="url(#{gid})"/>')


def moon(x, y, r, c='#f6efd8', glow=.25):
    return (f'<circle cx="{x}" cy="{y}" r="{r * 1.8}" fill="{c}" opacity="{glow * .5}"/>'
            f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>')


def stars(rnd, n, c='#ffffff'):
    return ''.join(f'<circle cx="{rnd.uniform(0, 1600):.0f}" cy="{rnd.uniform(0, 120):.0f}" r="{rnd.uniform(.8, 2.2):.1f}" fill="{c}" opacity="{rnd.uniform(.4, .9):.2f}"/>' for _ in range(n))


def hills(rnd, y, amp, c, seg=8):
    pts = [f'0,{y}']
    for i in range(seg + 1):
        pts.append(f'{i * 1600 / seg:.0f},{y - rnd.uniform(0, amp):.0f}')
    return f'<path d="M0 240 L{" L".join(pts)} L1600 240 Z" fill="{c}"/>'


def pine(x, y, h, c):
    w = h * .38
    return f'<path d="M{x} {y - h} L{x + w} {y} L{x - w} {y} Z M{x - 3} {y} L{x + 3} {y} L{x + 3} {y + 8} L{x - 3} {y + 8} Z" fill="{c}"/>'


def dead_tree(x, y, h, c):
    return (f'<path d="M{x} {y} L{x + 4} {y - h} M{x + 3} {y - h * .55} L{x + 30} {y - h * .85} M{x + 2} {y - h * .4} L{x - 26} {y - h * .7} '
            f'M{x + 18} {y - h * .72} L{x + 34} {y - h * .66} M{x - 14} {y - h * .58} L{x - 30} {y - h * .52}" stroke="{c}" stroke-width="6" stroke-linecap="round" fill="none"/>')


def house(x, y, w, h, c, lit='#ffd36a', windows=2, roof=True):
    out = f'<rect x="{x}" y="{y - h}" width="{w}" height="{h}" fill="{c}"/>'
    if roof:
        out += f'<path d="M{x - 10} {y - h} L{x + w / 2} {y - h - h * .6} L{x + w + 10} {y - h} Z" fill="{c}"/>'
    for i in range(windows):
        wx = x + w * (i + 1) / (windows + 1) - 7
        out += f'<rect x="{wx:.0f}" y="{y - h * .7:.0f}" width="14" height="16" fill="{lit}"/>'
    return out


def ground(y, c):
    return f'<rect x="0" y="{y}" width="1600" height="{240 - y}" fill="{c}"/>'


def scene_slasher(rnd):
    """Summer camp at night: a lake, cabins, pines, a big moon."""
    out = [sky('#2a0f1a', '#7a2a2a', 'sk_sl'), stars(rnd, 50), moon(1180, 70, 44, '#ffe2c8')]
    out.append(hills(rnd, 150, 30, '#3a1420'))
    out.append(f'<rect x="0" y="160" width="1600" height="30" fill="#5a1e28"/>')
    out.append(''.join(f'<path d="M{x} 172 l40 0" stroke="#ffb8a0" stroke-width="2" opacity=".4"/>' for x in range(1100, 1300, 50)))
    for x in range(-20, 1620, 44):
        out.append(pine(x + rnd.uniform(-10, 10), 166, rnd.uniform(50, 90), '#1e0a12'))
    out.append(ground(190, '#1a0810'))
    out.append(house(300, 200, 90, 40, '#140610', '#ffb347', 1))
    out.append(house(820, 200, 110, 46, '#140610', '#ffb347', 2))
    out.append(f'<text x="560" y="184" font-family="Trebuchet MS" font-weight="900" font-size="16" fill="#ff8a6a" opacity=".7">CAMP LAKEVIEW</text>')
    return ''.join(out)


def scene_classic(rnd):
    """A castle on a crag in a storm, with bats."""
    out = [sky('#1a1430', '#4a4060', 'sk_cl'), stars(rnd, 30), moon(380, 64, 36, '#e8e4f0')]
    out.append('<path d="M1000 10 L985 60 L1000 60 L980 120" stroke="#fffbe0" stroke-width="4" fill="none" opacity=".8"/>')
    out.append(hills(rnd, 170, 40, '#2a2240'))
    out.append('<path d="M1080 240 L1120 120 L1180 110 L1240 140 L1300 240 Z" fill="#161026"/>')
    c = '#161026'
    out.append(f'<rect x="1130" y="60" width="120" height="60" fill="{c}"/><rect x="1110" y="30" width="30" height="90" fill="{c}"/><rect x="1240" y="20" width="30" height="100" fill="{c}"/>')
    out.append(f'<path d="M1106 30 L1125 4 L1144 30 Z M1236 20 L1255 -8 L1274 20 Z" fill="{c}"/>')
    out.append(''.join(f'<rect x="{x}" y="{y}" width="8" height="12" fill="#ffd36a"/>' for x, y in [(1150, 80), (1190, 80), (1120, 50), (1250, 44)]))
    for i in range(7):
        x, y = rnd.uniform(200, 1500), rnd.uniform(20, 110)
        out.append(f'<path d="M{x} {y} q8 -8 16 0 q8 -8 16 0 q-8 2 -16 8 q-8 -6 -16 -8 Z" fill="{INK}"/>')
    out.append(ground(200, '#120c1e'))
    for x in range(0, 1600, 160):
        out.append(dead_tree(x + rnd.uniform(0, 60), 204, rnd.uniform(50, 80), '#120c1e'))
    return ''.join(out)


def scene_creature(rnd):
    """A swamp under a purple moon; something with eyes in the water."""
    out = [sky('#1a0f2e', '#5a3a7a', 'sk_cr'), stars(rnd, 40), moon(800, 60, 40, '#e8d0ff')]
    out.append(hills(rnd, 160, 30, '#24153a'))
    out.append(f'<rect x="0" y="170" width="1600" height="70" fill="#2a1a44"/>')
    out.append(''.join(f'<path d="M{x} {rnd.uniform(178, 230):.0f} l{rnd.uniform(30, 70):.0f} 0" stroke="#b890e0" stroke-width="2" opacity=".35"/>' for x in range(0, 1600, 60)))
    for x in range(0, 1600, 18):
        h = rnd.uniform(20, 60)
        out.append(f'<path d="M{x} 200 Q{x + 4} {200 - h * .6} {x + rnd.uniform(-6, 6):.0f} {200 - h:.0f}" stroke="#120a1e" stroke-width="4" fill="none"/>')
    for x in (260, 1340):
        out.append(f'<path d="M{x - 60} 240 Q{x - 20} 120 {x} 40 Q{x + 30} 120 {x + 70} 240 Z" fill="#120a1e"/>'
                   f'<path d="M{x} 70 Q{x - 80} 60 {x - 130} 90 M{x} 80 Q{x + 90} 60 {x + 140} 100" stroke="#120a1e" stroke-width="10" fill="none"/>')
    out.append('<g><circle cx="560" cy="196" r="5" fill="#ffe066"/><circle cx="576" cy="196" r="5" fill="#ffe066"/></g>')
    out.append(ground(214, '#120a1e'))
    return ''.join(out)


def scene_supernatural(rnd):
    """A crooked house on a hill in teal fog."""
    out = [sky('#0c1e24', '#2a5a5a', 'sk_su'), stars(rnd, 40, '#c8fff6'), moon(1340, 56, 30, '#d8fff6')]
    out.append(hills(rnd, 180, 30, '#14302f'))
    out.append('<path d="M500 240 Q700 110 900 240 Z" fill="#0e2221"/>')
    c = '#0a1817'
    out.append(f'<path d="M620 150 L640 70 L700 40 L760 70 L780 150 Z" fill="{c}"/><rect x="740" y="30" width="16" height="40" fill="{c}"/>')
    out.append(''.join(f'<rect x="{x}" y="{y}" width="14" height="18" fill="#8affe8"/>' for x, y in [(660, 90), (720, 90), (690, 118)]))
    for x in (180, 420, 1060, 1300):
        out.append(dead_tree(x, 214, rnd.uniform(60, 100), c))
    out.append(ground(210, c))
    for i in range(5):
        out.append(f'<ellipse cx="{rnd.uniform(0, 1600):.0f}" cy="{rnd.uniform(190, 225):.0f}" rx="{rnd.uniform(160, 300):.0f}" ry="14" fill="#8affe8" opacity=".12"/>')
    for x in range(80, 1600, 260):
        out.append(f'<path d="M{x} 216 L{x} 196 Q{x + 10} 186 {x + 20} 196 L{x + 20} 216 Z" fill="#14302f"/>')
    return ''.join(out)


def scene_comedy(rnd):
    """A suburban street at night, porch lights on, a streetlamp."""
    out = [sky('#14203a', '#3a5a3a', 'sk_co'), stars(rnd, 35), moon(240, 60, 30, '#f0ffd8')]
    c = '#0e1a18'
    x = 0
    while x < 1600:
        w = rnd.uniform(110, 160)
        out.append(house(x + 20, 196, w, rnd.uniform(50, 70), c, rnd.choice(['#ffd36a', '#b0ff7a', '#ffd36a']), 2))
        x += w + rnd.uniform(40, 80)
    out.append(ground(196, '#1a2a1a'))
    out.append(f'<rect x="0" y="210" width="1600" height="30" fill="#2a2a30"/>')
    out.append(''.join(f'<rect x="{x}" y="223" width="40" height="4" fill="#d8d8a0" opacity=".6"/>' for x in range(20, 1600, 90)))
    for x in (520, 1220):
        out.append(f'<rect x="{x}" y="110" width="6" height="100" fill="{c}"/><rect x="{x - 4}" y="104" width="26" height="8" fill="{c}"/>'
                   f'<path d="M{x + 18} 112 L{x - 20} 210 L{x + 60} 210 Z" fill="#fff4b0" opacity=".12"/>')
    return ''.join(out)


def scene_family(rnd):
    """A pumpkin patch at sunset with a scarecrow and a farmhouse."""
    out = [sky('#3a1a4a', '#ff9a4a', 'sk_fa'), moon(1100, 80, 34, '#ffe8a0', .35)]
    out.append(hills(rnd, 160, 30, '#6a2a3a'))
    out.append(house(1300, 186, 120, 60, '#3a1420', '#ffd36a', 2))
    out.append(ground(180, '#4a1e24'))
    for i in range(40):
        x, y = rnd.uniform(0, 1600), rnd.uniform(188, 236)
        r = rnd.uniform(7, 13)
        out.append(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r * 1.2:.0f}" ry="{r:.0f}" fill="#ff8a1e"/><rect x="{x - 1:.0f}" y="{y - r - 4:.0f}" width="3" height="5" fill="#3a5a20"/>')
    out.append('<path d="M420 230 L420 130 M380 150 L460 150" stroke="#2a0f18" stroke-width="7"/><circle cx="420" cy="122" r="14" fill="#2a0f18"/>'
               '<path d="M396 112 L444 112 L430 96 L410 96 Z" fill="#2a0f18"/>')
    out.append(''.join(f'<path d="M{x} 120 q6 -6 12 0 q6 -6 12 0" stroke="#2a0f18" stroke-width="3" fill="none"/>' for x in (700, 760, 900)))
    return ''.join(out)


SCENES = dict(slasher=scene_slasher, classic=scene_classic, creature=scene_creature,
              supernatural=scene_supernatural, comedy=scene_comedy, family=scene_family)
