"""Weeks two to four: the Pumpkin Patch, Old Town and the Hollow Woods.
Backgrounds, their pests (two frames each) and the boss props, in the puppet style."""
import math, random
from style import INK, PAL
from props import sw, SW, shade_ellipse, pumpkin, tombstone, jack_o_lantern
import outings

W, H, TOP, EXIT_X = 1280, 720, 70, 1210


def home_gate(rnd):
    """David's way home on the right edge, the same in every zone."""
    out = [f'<rect x="{EXIT_X}" y="{TOP}" width="70" height="{H - TOP}" fill="#2b1a3a"/>',
           f'<rect x="{EXIT_X}" y="{TOP}" width="70" height="{H - TOP}" fill="#ff8a1e" opacity=".12"/>']
    for y in range(90, 720, 40):
        out.append(f'<path d="M1214 {y} L1214 {y + 30} L1222 {y + 36} L1230 {y + 30} L1230 {y} Z" fill="#f6e7cf" {sw(4)}/>')
    out.append(f'<rect x="1204" y="330" width="40" height="150" fill="#b8b0a2" {sw(4)}/>')
    out.append(f'<g transform="translate(1248 300) scale(.42)">{jack_o_lantern()}</g><g transform="translate(1248 560) scale(.42)">{jack_o_lantern()}</g>')
    return ''.join(out)


def leaves(rnd, n, cols, area=(0, 130, 1200, 700)):
    out = []
    for _ in range(n):
        x, y = rnd.uniform(area[0], area[2]), rnd.uniform(area[1], area[3])
        out.append(f'<path d="M{x:.0f} {y:.0f} q6 -8 12 0 q-6 8 -12 0 Z" fill="{rnd.choice(cols)}" transform="rotate({rnd.uniform(0, 360):.0f} {x:.0f} {y:.0f})" opacity=".9"/>')
    return ''.join(out)


def tufts(rnd, n, c):
    out = []
    for _ in range(n):
        x, y = rnd.uniform(0, 1200), rnd.uniform(130, 700)
        out.append(f'<path d="M{x:.0f} {y:.0f} l-4 -12 M{x:.0f} {y:.0f} l0 -15 M{x:.0f} {y:.0f} l5 -11" stroke="{c}" stroke-width="3" stroke-linecap="round"/>')
    return ''.join(out)


# ------------------------------------------------------------------ backgrounds
def bg_pumpkin_patch(seed=11, panel=2):
    rnd = random.Random(seed)
    out = [f'<rect width="{W}" height="{H}" fill="#8a6a2e"/>']
    for i, y in enumerate(range(150, 720, 70)):  # furrows
        out.append(f'<path d="M0 {y} Q640 {y + 14} 1210 {y}" fill="none" stroke="#6f5222" stroke-width="22" stroke-linecap="round"/>')
        out.append(f'<path d="M0 {y - 12} Q640 {y + 2} 1210 {y - 12}" fill="none" stroke="#a07c3a" stroke-width="6" opacity=".6"/>')
    out.append(tufts(rnd, 50, '#5a6a2a'))
    # vines with small pumpkins along the furrows (scenery only)
    for y in range(150, 720, 140):
        pts = ' '.join(f'Q{x + 30} {y + (12 if (x // 60) % 2 else -12)} {x + 60} {y}' for x in range(0, 1140, 60))
        out.append(f'<path d="M0 {y} {pts}" fill="none" stroke="#4e6a22" stroke-width="5"/>')
        for x in range(40, 1180, rnd.choice([180, 220, 260])):
            out.append(f'<ellipse cx="{x + rnd.uniform(-20, 20):.0f}" cy="{y + 4}" rx="14" ry="8" fill="#5e7a2a" {sw(2)}/>')  # leaves only
    # cornstalk wall along the top, a barn roof peeking over it
    if panel == 2:
        out.append(f'<path d="M780 112 L860 40 L940 112 Z" fill="#a8322a" {sw(5)}/>')
    for x in range(-10, W, 26):
        h = rnd.uniform(60, 90)
        out.append(f'<path d="M{x} 130 L{x + 4} {130 - h}" stroke="#c9a04a" stroke-width="8" stroke-linecap="round"/>'
                   f'<path d="M{x + 3} {130 - h * .6} q-18 -6 -24 6 M{x + 3} {130 - h * .4} q18 -8 24 4" fill="none" stroke="#b8902e" stroke-width="5" stroke-linecap="round"/>')
    out.append(leaves(rnd, 40, ['#f28a1e', '#c0392b', '#e3b21e']))
    if panel != 2:
        return ''.join(out) + outings.pumpkin_patch(panel)
    # hay wagon and a farm-stand sign
    out.append(f'<g transform="translate(140 620)"><rect x="-70" y="-50" width="140" height="40" fill="#a8703c" {SW}/>'
               f'<path d="M-66 -50 Q-40 -86 0 -80 Q40 -90 66 -50 Z" fill="#d9b44a" {SW}/>'
               f'<circle cx="-44" cy="-6" r="16" fill="#5a4e3e" {SW}/><circle cx="44" cy="-6" r="16" fill="#5a4e3e" {SW}/></g>')
    out.append(f'<g transform="translate(1110 260)"><path d="M0 0 L0 -60" stroke="#6b4a2e" stroke-width="8"/>'
               f'<rect x="-60" y="-104" width="120" height="48" rx="4" fill="#f6e7cf" {sw(4)}/>'
               f'<text x="0" y="-74" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="16" fill="#a8322a">PICK YOUR</text>'
               f'<text x="0" y="-58" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="14" fill="{INK}">OWN</text></g>')
    out.append(home_gate(rnd))
    return ''.join(out)


def bg_old_town(seed=12, panel=2):
    rnd = random.Random(seed)
    out = [f'<rect width="{W}" height="{H}" fill="#6a6470"/>']
    # brick street
    for row, y in enumerate(range(150, 720, 22)):
        off = 0 if row % 2 else 24
        for x in range(-24 + off, 1210, 48):
            c = rnd.choice(['#8a4a3a', '#7a4034', '#94523e', '#82463a'])
            out.append(f'<rect x="{x}" y="{y}" width="46" height="20" rx="3" fill="{c}"/>')
    out.append(f'<rect x="0" y="150" width="1210" height="570" fill="#3a2030" opacity=".18"/>')
    # sidewalk and shop fronts along the top
    out.append(f'<rect x="0" y="122" width="1210" height="30" fill="#b8b0a2" {sw(4)}/>')
    if panel != 2:
        out.append(f'<rect x="0" y="690" width="1210" height="30" fill="#2f4f7a"/>'
                   + ''.join(f'<path d="M{x} 690 L{x} 660 M{x} 668 L{x + 40} 668" stroke="#5a5f6a" stroke-width="6"/>' for x in range(0, 1210, 40)))
        out.append(leaves(rnd, 30, ['#f28a1e', '#c0392b', '#e3b21e']))
        return ''.join(out) + outings.old_town(panel)
    shops = [('VIDEO', '#c0392b', '#ff5a7a'), ('BOOKS', '#2f6b3a', '#f6e7cf'), ('DINER', '#2f5fb8', '#fff1b8'),
             ('GIFTS', '#6b3fa0', '#9ee34a'), ('HARDWARE', '#a8703c', '#f6e7cf'), ('COFFEE', '#3a2a22', '#ffb347')]
    for i, (name, c, neon) in enumerate(shops):
        x = i * 202
        out.append(f'<rect x="{x}" y="{TOP}" width="198" height="54" fill="{c}" {sw(5)}/>'
                   f'<rect x="{x + 12}" y="{TOP + 8}" width="80" height="40" fill="#2a2430" {sw(3)}/>'
                   f'<rect x="{x + 104}" y="{TOP + 4}" width="84" height="22" rx="4" fill="#1c1020"/>'
                   f'<text x="{x + 146}" y="{TOP + 21}" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="14" fill="{neon}">{name}</text>'
                   f'<path d="M{x} {TOP + 54} L{x + 198} {TOP + 54} L{x + 186} {TOP + 64} L{x + 12} {TOP + 64} Z" fill="{neon}" opacity=".8" {sw(3)}/>')
    # lamp posts and a little river bridge rail at the bottom
    for x in (260, 620, 980):
        out.append(f'<g transform="translate({x} 200)"><path d="M0 0 L0 -60" stroke="#2a2430" stroke-width="7"/>'
                   f'<circle cx="0" cy="-66" r="11" fill="#fff1b8" {sw(4)}/></g>')
    out.append(f'<rect x="0" y="690" width="1210" height="30" fill="#2f4f7a"/>'
               + ''.join(f'<path d="M{x} 690 L{x} 660 M{x} 668 L{x + 40} 668" stroke="#5a5f6a" stroke-width="6"/>' for x in range(0, 1210, 40)))
    out.append(leaves(rnd, 30, ['#f28a1e', '#c0392b', '#e3b21e']))
    out.append(home_gate(rnd))
    return ''.join(out)


def bg_hollow_woods(seed=13, panel=2):
    rnd = random.Random(seed)
    out = [f'<rect width="{W}" height="{H}" fill="#2a3a30"/>']
    for _ in range(26):  # moss patches
        x, y, r = rnd.uniform(0, 1200), rnd.uniform(140, 700), rnd.uniform(30, 80)
        out.append(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r:.0f}" ry="{r * .45:.0f}" fill="#34483a" opacity=".8"/>')
    out.append(tufts(rnd, 60, '#3e5a44'))
    out.append(leaves(rnd, 50, ['#a8501e', '#7a3a1a', '#c0392b', '#6a5a2a']))
    # a crooked path of flagstones
    for i in range(14):
        x = 60 + i * 82; y = 420 + math.sin(i * 0.8) * 90
        out.append(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="30" ry="14" fill="#6a6a6a" {sw(3)}/>')
    # trees along the top edge, roots and trunks
    for x in range(-20, 1210, 90):
        out.append(f'<path d="M{x} 150 Q{x + 6} 110 {x + 2} {TOP} L{x + 34} {TOP} Q{x + 30} 110 {x + 40} 150 Q{x + 20} 140 {x} 150 Z" fill="#1c1418" {sw(4)}/>')
    out.append(f'<rect x="0" y="{TOP}" width="1210" height="24" fill="#142018"/>')
    if panel != 2:
        for y in (300, 520):
            out.append(f'<ellipse cx="640" cy="{y}" rx="700" ry="40" fill="#c9d8d0" opacity=".08"/>')
        return ''.join(out) + outings.hollow_woods(panel)
    # old graves and an iron fence corner (scenery)
    for x, y in [(160, 230), (420, 600), (1000, 640), (760, 200)]:
        out.append(f'<g transform="translate({x} {y}) scale(.4)">{tombstone()}</g>')
    out.append(''.join(f'<path d="M{x} 700 L{x} 650 L{x + 4} 640 L{x + 8} 650 L{x + 8} 700" fill="#1c1418"/>' for x in range(820, 1200, 22))
               + f'<path d="M816 660 L1204 660" stroke="#1c1418" stroke-width="6"/>')
    # fog bands
    for y in (300, 520):
        out.append(f'<ellipse cx="640" cy="{y}" rx="700" ry="40" fill="#c9d8d0" opacity=".08"/>')
    out.append(home_gate(rnd))
    return ''.join(out)


# ------------------------------------------------------------------ pests (base at 0,0; two frames)
def crow(frame=0):
    up = [-40, 10][frame]
    return (shade_ellipse(40) +
            f'<g transform="translate(0 -60)">'
            f'<path d="M-10 -10 Q-60 {up} -90 {up + 10} Q-60 {up + 20} -10 6 Z" fill="#2a2026" {SW}/>'
            f'<path d="M10 -10 Q60 {up} 90 {up + 10} Q60 {up + 20} 10 6 Z" fill="#2a2026" {SW}/>'
            f'<ellipse cx="0" cy="0" rx="30" ry="22" fill="#2a2026" {SW}/>'
            f'<circle cx="22" cy="-18" r="16" fill="#2a2026" {SW}/>'
            f'<path d="M34 -20 L58 -14 L34 -10 Z" fill="#e3b21e" {sw(3)}/>'
            f'<circle cx="26" cy="-22" r="4" fill="#ff2a2a"/></g>')


def gourdling(frame=0):
    hop = [0, -14][frame]
    return (shade_ellipse(50) + f'<g transform="translate(0 {hop})">' + pumpkin(0, 0, .95) +
            f'<path d="M-22 -50 L-8 -44 L-20 -38 Z M22 -50 L8 -44 L20 -38 Z" fill="#fff1b8" {sw(3)}/>'
            f'<path d="M-24 -26 L-14 -18 L-6 -26 L2 -18 L10 -26 L18 -18 L24 -26 Q12 -8 0 -8 Q-12 -8 -24 -26 Z" fill="#fff1b8" {sw(3)}/>'
            f'<path d="M-30 -2 L-38 10 M30 -2 L38 10" stroke="#4e6a22" stroke-width="6" stroke-linecap="round"/></g>')


def vhs_bat(frame=0):
    up = [-30, 16][frame]
    return (shade_ellipse(34) + f'<g transform="translate(0 -70)">'
            f'<path d="M-30 -6 Q-70 {up} -100 {up + 4} L-84 {up + 18} L-70 {up + 8} L-56 {up + 22} Q-40 8 -30 8 Z" fill="#2a2430" {SW}/>'
            f'<path d="M30 -6 Q70 {up} 100 {up + 4} L84 {up + 18} L70 {up + 8} L56 {up + 22} Q40 8 30 8 Z" fill="#2a2430" {SW}/>'
            f'<rect x="-36" y="-20" width="72" height="42" rx="5" fill="#1c1c22" {SW}/>'
            f'<rect x="-28" y="-14" width="56" height="12" rx="2" fill="#f6e7cf"/>'
            f'<circle cx="-14" cy="10" r="7" fill="#ff2a2a" {sw(3)}/><circle cx="14" cy="10" r="7" fill="#ff2a2a" {sw(3)}/>'
            f'<path d="M-30 22 Q-34 40 -20 50 M28 22 Q36 44 20 54" fill="none" stroke="#3a3a44" stroke-width="4"/></g>')


def mannequin(frame=0):
    lean = [-4, 4][frame]
    skin = '#e8dcc8'
    return (shade_ellipse(44) +
            f'<path d="M-30 0 L0 -20 L30 0" fill="none" stroke="{INK}" stroke-width="8"/><path d="M0 -20 L0 -70" stroke="{INK}" stroke-width="8"/>'
            f'<g transform="rotate({lean} 0 -70)">'
            f'<path d="M-36 -70 Q-44 -150 -34 -180 L34 -180 Q44 -150 36 -70 Z" fill="#c0392b" {SW}/>'
            f'<path d="M-34 -178 L-60 -110 M34 -178 L62 -120" stroke="{skin}" stroke-width="14" stroke-linecap="round"/>'
            f'<path d="M-34 -178 L-60 -110 M34 -178 L62 -120" stroke="{INK}" stroke-width="3" opacity=".4"/>'
            f'<ellipse cx="0" cy="-214" rx="30" ry="36" fill="{skin}" {SW}/>'
            f'<path d="M-16 -220 L-6 -216 M6 -216 L16 -220" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>'
            f'<path d="M-10 -196 Q0 -204 10 -196" fill="none" {sw(3)}/></g>')


def wisp(frame=0):
    r = [26, 32][frame]
    return (f'<g filter="url(#glow)"><path d="M0 -40 Q{-r} -70 0 {-100 - r} Q{r} -70 0 -40 Z" fill="#7cf2a0" opacity=".85" {sw(4, "#1c4030")}/>'
            f'<circle cx="0" cy="-76" r="{r * .55}" fill="#e9ffe8"/></g>'
            f'<circle cx="-7" cy="-80" r="3" fill="#1c4030"/><circle cx="7" cy="-80" r="3" fill="#1c4030"/>')


def grabbing_hand(frame=0):
    curl = [0, 14][frame]
    c = '#8a9a7a'
    return (f'<ellipse cx="0" cy="0" rx="50" ry="14" fill="#3a2a22" {sw(4)}/>'
            f'<path d="M-18 0 L-16 -50 L16 -50 L18 0 Z" fill="{c}" {SW}/>'
            + ''.join(f'<path d="M{x} -50 Q{x + dx} {-90 + curl} {x + dx * 2} {-100 + curl * 1.5}" fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>'
                      f'<path d="M{x} -50 Q{x + dx} {-90 + curl} {x + dx * 2} {-100 + curl * 1.5}" fill="none" stroke="{c}" stroke-width="8" stroke-linecap="round"/>'
                      for x, dx in [(-14, -8), (-5, -2), (5, 2), (14, 8)]) +
            f'<path d="M-18 -40 Q-40 -50 -44 -70" fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>'
            f'<path d="M-18 -40 Q-40 -50 -44 -70" fill="none" stroke="{c}" stroke-width="8" stroke-linecap="round"/>')


PESTS = dict(crow=crow, gourdling=gourdling, vhs_bat=vhs_bat, mannequin=mannequin, wisp=wisp, grabbing_hand=grabbing_hand)


# ------------------------------------------------------------------ boss props
def scarecrow(king=False):
    """A decoy scarecrow; the Gourd King is the same shape with a jack-o'-lantern head and a crown."""
    out = [shade_ellipse(60),
           f'<path d="M0 0 L0 -200 M-90 -150 L90 -150" stroke="#6b4a2e" stroke-width="12" stroke-linecap="round"/>',
           f'<path d="M-80 -160 L80 -160 L60 -60 L-60 -60 Z" fill="{"#6b3fa0" if king else "#5f6d5c"}" {SW}/>',
           f'<path d="M-60 -60 L-50 -40 L-40 -60 L-28 -36 L-16 -60 L0 -34 L16 -60 L28 -38 L40 -60 L52 -40 L60 -60" fill="#d9b44a" {sw(4)}/>',
           f'<path d="M-80 -160 L-96 -140 L-86 -134 L-100 -120 M80 -160 L96 -140 L86 -134 L100 -120" fill="none" stroke="#d9b44a" stroke-width="6" stroke-linecap="round"/>']
    if king:
        out.append(f'<g transform="translate(0 -170) scale(.9)">{jack_o_lantern()}</g>')
        out.append(f'<path d="M-34 -268 L-34 -298 L-18 -282 L0 -304 L18 -282 L34 -298 L34 -268 Z" fill="#e3b21e" {SW}/>')
    else:
        out.append(f'<path d="M-36 -170 Q-40 -236 0 -238 Q40 -236 36 -170 Q0 -160 -36 -170 Z" fill="#e8d9b0" {SW}/>'
                   f'<path d="M-20 -210 l12 8 M-8 -210 l-12 8 M8 -210 l12 8 M20 -210 l-12 8" stroke="{INK}" stroke-width="4"/>'
                   f'<path d="M-16 -186 L16 -186" stroke="{INK}" stroke-width="4" stroke-dasharray="4 4"/>'
                   f'<path d="M-52 -232 L52 -232 L30 -250 Q0 -290 -30 -250 Z" fill="#6b4a2e" {SW}/>')
    return ''.join(out)


def rewinder():
    """Be Kind, Rewind: a haunted tape rewinder the size of a fridge, with a tape-slot mouth."""
    return (shade_ellipse(110) +
            f'<path d="M-100 0 L-100 -220 Q-100 -240 -80 -240 L80 -240 Q100 -240 100 -220 L100 0 Z" fill="#2a2430" {SW}/>'
            f'<rect x="-84" y="-226" width="168" height="80" rx="10" fill="#1c1c22" {sw(4)}/>'
            f'<g filter="url(#glow)"><ellipse cx="-40" cy="-188" rx="22" ry="16" fill="{PAL["sick"]}" {sw(3)}/><circle cx="-40" cy="-188" r="9" fill="{PAL["blood"]}"/>'
            f'<ellipse cx="40" cy="-188" rx="22" ry="16" fill="{PAL["sick"]}" {sw(3)}/><circle cx="40" cy="-188" r="9" fill="{PAL["blood"]}"/></g>'
            f'<rect x="-70" y="-120" width="140" height="36" rx="6" fill="#050207" {sw(4)}/>'
            + ''.join(f'<path d="M{x} -120 l7 14 l7 -14" fill="{PAL["sick"]}" stroke="{INK}" stroke-width="2"/>' for x in range(-66, 66, 14)) +
            f'<circle cx="-50" cy="-50" r="22" fill="#5a5f6a" {sw(4)}/><circle cx="50" cy="-50" r="22" fill="#5a5f6a" {sw(4)}/>'
            f'<path d="M-50 -66 L-50 -34 M-66 -50 L-34 -50 M50 -66 L50 -34 M34 -50 L66 -50" stroke="{INK}" stroke-width="4"/>'
            f'<text x="0" y="-14" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="18" fill="#ff5a7a">◀◀ REWIND</text>')


def grave_mound():
    return (f'<ellipse cx="0" cy="-10" rx="70" ry="26" fill="#3a2a22" {SW}/>'
            f'<path d="M-50 -18 Q0 -40 50 -18" fill="none" stroke="#5a4232" stroke-width="5"/>'
            f'<g transform="translate(0 -24) scale(.42)">{tombstone()}</g>')


def flaming_pumpkin():
    return (pumpkin(0, 0, .6, face=True, glow=True) +
            f'<g filter="url(#glow)"><path d="M-16 -50 Q-20 -80 0 -96 Q20 -80 16 -50 Z" fill="#ff6a1e" {sw(3)}/></g>')


GROUNDSKEEPER = dict(n='Groundskeeper', genre='Classic', hair_style='beanie', hat='#4a5a3a', hat_dark='#33402a',
                     hair=('#cfccd4', '#9e9aa8', '#eeedf2'), beard='short_pepper', outfit='collared', c='#3e5a44', c2='#d8d0c0',
                     eyes='calm', mouth='calm', brow='#9e9aa8', pants='#3a3028', tall=20, wide=1.1, prop='lantern')
