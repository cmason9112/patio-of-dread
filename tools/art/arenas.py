"""Boss arenas and the outing landmarks that move around from day to day.

Arenas replace the third screen of an outing on a boss day: each boss gets
its own place to fight in. Landmarks are free-standing props (base at 0,0)
that the game scatters across an outing with a fresh layout every day."""
import math, random
from style import INK
from props import sw, SW, shade_ellipse, pumpkin, tombstone, jack_o_lantern, hay_bale
from zones import home_gate, leaves, tufts
from outings import FONT, big_tree

W, H, TOP = 1280, 720, 70
# collision footprints of each arena's painted props (see solids.py)
ARENA_SOLIDS = {
    'bg/arena_black_matt': {'top': 200, 'solids': [['e', 250, 194, 10, 6], ['r', 1024, 168, 112, 30]]},
    'bg/arena_gourd_king': {'top': 172, 'solids': [['r', 500, 140, 220, 40], ['e', 330, 178, 8, 6], ['e', 890, 178, 8, 6], ['e', 150, 178, 8, 6]]},
    'bg/arena_be_kind_rewind': {'top': 240, 'solids': [['r', 38, 286, 64, 16], ['e', 330, 248, 9, 6], ['e', 900, 248, 9, 6], ['e', 1110, 696, 42, 8]]},
    'bg/arena_groundskeeper': {'top': 172, 'solids': [['r', 480, 168, 260, 34], ['e', 200, 188, 12, 6], ['e', 420, 198, 7, 5], ['e', 800, 198, 7, 5], ['r', 882, 180, 100, 40]]},
}


# ------------------------------------------------------------------ landmarks
def mailbox():
    return (shade_ellipse(40) + f'<path d="M0 0 L0 -90" stroke="#6b4a2e" stroke-width="12"/>'
            f'<path d="M-40 -90 L-40 -126 Q0 -156 40 -126 L40 -90 Z" fill="#2f5fb8" {SW}/>'
            f'<path d="M40 -120 L58 -120 L58 -142" fill="none" stroke="#c0392b" stroke-width="7"/>'
            f'<path d="M-40 -126 Q0 -156 40 -126" fill="none" stroke="#5a8ad8" stroke-width="5"/>')


def trash_cans():
    def can(x, c):
        return (f'<g transform="translate({x} 0)"><path d="M-34 0 L-40 -96 L40 -96 L34 0 Z" fill="{c}" {SW}/>'
                f'<path d="M-46 -96 L46 -96 L42 -110 L-42 -110 Z" fill="{c}" {SW}/>'
                f'<path d="M-14 -110 Q0 -124 14 -110" fill="none" {SW}/>'
                + ''.join(f'<path d="M{dx} -88 L{dx * .9:.0f} -8" stroke="{INK}" stroke-width="3" opacity=".4"/>' for dx in (-20, 0, 20)) + '</g>')
    return shade_ellipse(90) + can(-42, '#5a5f6a') + can(44, '#2f6b3a') + pumpkin(90, 0, .35)


def parked_car():
    return (shade_ellipse(200, 26) +
            f'<path d="M-190 -30 L-190 -80 Q-180 -96 -120 -100 L-80 -150 L80 -150 L130 -100 Q190 -96 196 -70 L196 -30 Z" fill="#8a3a5a" {SW}/>'
            f'<path d="M-68 -140 L-110 -100 L-6 -100 L-6 -140 Z M8 -140 L8 -100 L112 -100 L72 -140 Z" fill="#96d0e3" {sw(4)}/>'
            f'<circle cx="-110" cy="-26" r="34" fill="#2a2430" {SW}/><circle cx="-110" cy="-26" r="13" fill="#b8b0a2"/>'
            f'<circle cx="120" cy="-26" r="34" fill="#2a2430" {SW}/><circle cx="120" cy="-26" r="13" fill="#b8b0a2"/>'
            f'<rect x="180" y="-80" width="16" height="14" fill="#ffd25a" {sw(3)}/>'
            f'<path d="M-40 -150 L40 -150 L30 -164 L-30 -164 Z" fill="#6b4a2e" {sw(4)}/>'  # a roof rack with a pumpkin
            + pumpkin(0, -164, .45))


def leaf_pile():
    rnd = random.Random(5)
    out = [shade_ellipse(120, 22), f'<path d="M-120 0 Q-100 -70 -20 -84 Q60 -96 110 -40 Q130 -10 120 0 Z" fill="#c0562a" {SW}/>']
    for _ in range(40):
        x, y = rnd.uniform(-100, 100), rnd.uniform(-80, -6)
        out.append(f'<path d="M{x:.0f} {y:.0f} q8 -10 16 0 q-8 10 -16 0 Z" fill="{rnd.choice(["#f28a1e", "#e3b21e", "#c0392b", "#a8501e"])}" {sw(2)}/>')
    out.append(f'<path d="M80 -10 L150 -110" stroke="#6b4a2e" stroke-width="8" stroke-linecap="round"/>'
               + ''.join(f'<path d="M150 -110 L{150 + dx} -140" stroke="#5a5f6a" stroke-width="4"/>' for dx in (-16, -6, 4, 14)))
    return ''.join(out)


def giant_pumpkin():
    return (shade_ellipse(140, 24) + pumpkin(0, 0, 2.4)
            + f'<rect x="-50" y="-30" width="100" height="34" rx="4" fill="#f6e7cf" {sw(4)}/>'
            f'<text x="0" y="-6" text-anchor="middle" {FONT} font-size="20" fill="#a8322a">1ST PRIZE</text>')


def wheelbarrow():
    return (shade_ellipse(110, 18) + f'<path d="M-110 -40 L-80 -90 L90 -90 L60 -30 Z" fill="#c0392b" {SW}/>'
            f'<path d="M60 -30 L150 -80 M-60 -30 L-70 0 M-20 -30 L-10 0" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>'
            f'<circle cx="-40" cy="-20" r="22" fill="#2a2430" {SW}/>'
            + pumpkin(-40, -88, .55) + pumpkin(20, -92, .5) + pumpkin(-6, -118, .45))


def bench():
    return (shade_ellipse(120, 18) +
            f'<path d="M-100 0 L-96 -44 M100 0 L96 -44 M-80 0 L-86 -44 M80 0 L86 -44" stroke="{INK}" stroke-width="8"/>'
            + ''.join(f'<rect x="-110" y="{y}" width="220" height="14" rx="4" fill="#8a5a2e" {sw(4)}/>' for y in (-58, -90, -116))
            + f'<path d="M-100 -58 L-100 -126 M100 -58 L100 -126" stroke="{INK}" stroke-width="8"/>')


def lamp_post():
    return (shade_ellipse(40) + f'<path d="M0 0 L0 -220" stroke="#2a2430" stroke-width="12"/>'
            f'<path d="M-20 0 L20 0 L12 -20 L-12 -20 Z" fill="#2a2430" {sw(3)}/>'
            f'<circle cx="0" cy="-236" r="22" fill="#fff1b8" {SW}/><circle cx="0" cy="-236" r="44" fill="#fff1b8" opacity=".18"/>'
            f'<path d="M-24 -214 L24 -214" stroke="{INK}" stroke-width="6"/>'
            f'<rect x="8" y="-190" width="44" height="60" fill="#c0392b" {sw(4)}/><path d="M18 -172 l24 0 M18 -158 l18 0" stroke="#f6e7cf" stroke-width="4"/>')


def news_box():
    return (shade_ellipse(40) + f'<path d="M-24 0 L-24 -40 M24 0 L24 -40" stroke="{INK}" stroke-width="7"/>'
            f'<rect x="-36" y="-110" width="72" height="72" rx="4" fill="#2f5fb8" {SW}/>'
            f'<rect x="-26" y="-100" width="52" height="30" fill="#e8e4d8" {sw(3)}/>'
            f'<text x="0" y="-80" text-anchor="middle" {FONT} font-size="11" fill="{INK}">BOO!</text>')


def stump():
    return (shade_ellipse(70) + f'<path d="M-60 0 Q-70 -10 -54 -14 L-50 -80 L50 -80 L54 -14 Q70 -10 60 0 Z" fill="#6b4a2e" {SW}/>'
            f'<ellipse cx="0" cy="-80" rx="50" ry="16" fill="#c8a070" {SW}/>'
            f'<ellipse cx="0" cy="-80" rx="30" ry="9" fill="none" stroke="#8a6a4a" stroke-width="3"/><ellipse cx="0" cy="-80" rx="12" ry="4" fill="none" stroke="#8a6a4a" stroke-width="3"/>'
            f'<path d="M-30 -10 L-36 -6 L-30 -20 Z" fill="#c0392b"/>'
            + ''.join(f'<g transform="translate({x} -4)"><path d="M-4 0 L-4 -12 L4 -12 L4 0 Z" fill="#e8dcc8"/><path d="M-14 -12 Q0 -30 14 -12 Z" fill="#c0392b" {sw(2)}/></g>' for x in (44, 70)))


def boulder():
    return (shade_ellipse(100, 20) + f'<path d="M-100 0 Q-110 -60 -50 -96 Q20 -120 80 -80 Q110 -40 100 0 Z" fill="#7a7684" {SW}/>'
            f'<path d="M-50 -96 Q-30 -60 -60 -20 M40 -100 Q60 -60 30 -30" fill="none" stroke="#5a5664" stroke-width="5"/>'
            f'<path d="M-80 -20 Q-60 -40 -40 -16" fill="#5a7a3a"/>')


def dead_tree():
    return (f'<ellipse cx="0" cy="4" rx="70" ry="14" fill="#000" opacity=".25"/>'
            f'<path d="M-20 0 L-12 -150 L-70 -230 L-58 -236 L-6 -180 L-4 -280 L-46 -330 L-34 -336 L4 -296 L30 -350 L42 -342 L14 -260 L66 -300 L74 -290 L14 -180 L20 0 Z" fill="#2a1c22" {SW}/>'
            f'<path d="M-70 -230 Q-80 -200 -74 -180" fill="none" stroke="{INK}" stroke-width="2"/>'
            f'<path d="M66 -300 L66 -270" stroke="#c9c2b4" stroke-width="2"/><circle cx="66" cy="-262" r="10" fill="#f28a1e" {sw(3)}/>')


def old_well():
    return (shade_ellipse(90, 18) + f'<path d="M-70 0 L-70 -70 L70 -70 L70 0 Z" fill="#8f8a99" {SW}/>'
            + ''.join(f'<path d="M{x} {y} l36 0" stroke="#6f6a7a" stroke-width="4"/>' for x in (-60, -10, 30) for y in (-20, -48))
            + f'<ellipse cx="0" cy="-70" rx="70" ry="16" fill="#1c1418" {SW}/>'
            f'<path d="M-60 -70 L-60 -180 M60 -70 L60 -180" stroke="#4a3020" stroke-width="10"/>'
            f'<path d="M-90 -170 L0 -230 L90 -170 Z" fill="#6a3a2a" {SW}/>'
            f'<path d="M0 -180 L0 -110" stroke="{INK}" stroke-width="3"/><rect x="-14" y="-110" width="28" height="22" fill="#6b4a2e" {sw(3)}/>')


LANDMARKS = {
    'mailbox': (mailbox, (-80, -170, 160, 190)), 'trash_cans': (trash_cans, (-110, -140, 240, 160)),
    'parked_car': (parked_car, (-220, -200, 440, 230)), 'leaf_pile': (leaf_pile, (-140, -160, 310, 180)),
    'giant_pumpkin': (giant_pumpkin, (-160, -220, 320, 250)), 'wheelbarrow': (wheelbarrow, (-130, -150, 300, 180)),
    'bench': (bench, (-130, -140, 260, 160)), 'lamp_post': (lamp_post, (-60, -290, 130, 310)),
    'news_box': (news_box, (-50, -130, 100, 150)), 'stump': (stump, (-80, -110, 170, 130)),
    'boulder': (boulder, (-120, -130, 240, 150)), 'dead_tree': (dead_tree, (-90, -360, 190, 380)),
    'old_well': (old_well, (-100, -240, 200, 260)),
}


# ------------------------------------------------------------------ arenas
def _arena_ring(cx, cy, rx, ry, c, o=.35):
    return (f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="none" stroke="{c}" stroke-width="10" stroke-dasharray="30 22" opacity="{o}"/>')


def arena_black_matt():
    """Black Matt's driveway at the top of the hill: his house, his garage, Calvin's doghouse."""
    rnd = random.Random(31)
    out = [f'<rect width="{W}" height="{H}" fill="#4a7a32"/>']
    out.append(leaves(rnd, 50, ['#f28a1e', '#c0392b', '#e3b21e'], (0, 130, 1200, 700)))
    # a wide asphalt driveway that opens into a turnaround
    out.append(f'<path d="M380 150 L860 150 L1000 720 L240 720 Z" fill="#3e3a46" {sw(6)}/>')
    out.append(f'<ellipse cx="620" cy="470" rx="430" ry="190" fill="#3e3a46"/>')
    out.append(f'<path d="M190 470 A430 190 0 0 1 1050 470" fill="none" {sw(6)}/>')
    for i in range(8):  # oil stains and cracks
        x, y = rnd.uniform(340, 900), rnd.uniform(260, 660)
        out.append(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{rnd.uniform(16, 40):.0f}" ry="{rnd.uniform(6, 14):.0f}" fill="#2a2632" opacity=".7"/>')
    out.append(f'<path d="M420 560 l40 -20 l20 30 l50 -10 M760 300 l-30 40 l30 20" fill="none" stroke="#2a2632" stroke-width="4"/>')
    # chalk drawings: a hopscotch and a paw print
    out.append(''.join(f'<rect x="{300 + i * 36}" y="600" width="34" height="34" fill="none" stroke="#f6f2ff" stroke-width="3" opacity=".6"/>' for i in range(5)))
    out.append(f'<g transform="translate(820 600)" fill="#f6f2ff" opacity=".6"><ellipse cx="0" cy="0" rx="18" ry="14"/>'
               + ''.join(f'<circle cx="{dx}" cy="{dy}" r="7"/>' for dx, dy in [(-18, -20), (-6, -28), (6, -28), (18, -20)]) + '</g>')
    out.append(_arena_ring(620, 450, 330, 140, '#c08aff'))
    # the house across the top: dark windows, a porch light, the garage door half open
    out.append(f'<rect x="0" y="0" width="{W}" height="{TOP + 110}" fill="#1c2a3a"/>')
    mark = len(out)
    out.append(f'<rect x="60" y="20" width="1100" height="130" fill="#2a2430" {SW}/>')
    out.append(f'<path d="M40 24 L610 -40 L1180 24 Z" fill="#1c1020" {SW}/>')
    out.append(f'<rect x="440" y="40" width="360" height="110" fill="#5a5f6a" {SW}/>')
    out.append(''.join(f'<path d="M444 {y} L796 {y}" stroke="{INK}" stroke-width="3"/>' for y in range(62, 110, 22)))
    out.append(f'<rect x="444" y="110" width="352" height="40" fill="#120a18"/>')
    out.append(''.join(f'<circle cx="{x}" cy="132" r="5" fill="#ff3a3a"/>' for x in (560, 590)))  # eyes in the garage
    for x in (120, 280, 900, 1040):
        out.append(f'<rect x="{x}" y="50" width="70" height="56" fill="#120a18" {sw(4)}/><path d="M{x + 35} 50 L{x + 35} 106 M{x} 78 L{x + 70} 78" stroke="{INK}" stroke-width="4"/>')
    out.append(f'<rect x="1040" y="50" width="70" height="56" fill="#3a6aff" opacity=".35"/>')  # a TV glow
    out.append(f'<circle cx="400" cy="70" r="10" fill="#fff1b8" {sw(3)}/><circle cx="400" cy="70" r="28" fill="#fff1b8" opacity=".2"/>')
    out[mark:] = ['<g transform="translate(0 34)">' + ''.join(out[mark:]) + '</g>']
    # basketball hoop at the left edge of the driveway, Calvin's doghouse on the right lawn
    out.append(f'<g transform="translate(250 196)"><path d="M0 0 L0 -150" stroke="#5a5f6a" stroke-width="10"/>'
               f'<rect x="-50" y="-200" width="100" height="64" fill="#f6f2ff" {sw(4)}/><rect x="-20" y="-178" width="40" height="28" fill="none" stroke="#c0392b" stroke-width="4"/>'
               f'<ellipse cx="0" cy="-140" rx="24" ry="6" fill="none" stroke="#ff6a3a" stroke-width="5"/>'
               f'<path d="M-22 -140 L-14 -110 L14 -110 L22 -140" fill="none" stroke="#f6f2ff" stroke-width="2"/></g>')
    out.append(f'<g transform="translate(1080 196) scale(.8)"><path d="M-70 0 L-70 -80 L0 -130 L70 -80 L70 0 Z" fill="#a8322a" {SW}/>'
               f'<path d="M-80 -76 L0 -136 L80 -76" fill="none" stroke="#3a1a1a" stroke-width="12" stroke-linejoin="round"/>'
               f'<path d="M-26 0 L-26 -46 Q0 -70 26 -46 L26 0 Z" fill="#120a18" {sw(4)}/>'
               f'<rect x="-40" y="-110" width="80" height="22" rx="4" fill="#f6e7cf" {sw(3)}/>'
               f'<text x="0" y="-93" text-anchor="middle" {FONT} font-size="15" fill="{INK}">CALVIN</text>'
               f'<ellipse cx="60" cy="6" rx="22" ry="8" fill="#c0392b" {sw(3)}/></g>')
    out.append(f'<g transform="translate(60 690) scale(.4)">{jack_o_lantern()}</g>')
    out.append(home_gate(rnd))
    return ''.join(out)


def arena_gourd_king():
    """The heart of the corn maze: a trampled clearing ringed with corn, the King's hay-bale throne."""
    rnd = random.Random(32)
    out = [f'<rect width="{W}" height="{H}" fill="#b0893e"/>']
    # trampled straw in rings around the middle
    for r in range(520, 60, -70):
        out.append(f'<ellipse cx="610" cy="430" rx="{r}" ry="{r * .46:.0f}" fill="{"#c49a48" if (r // 70) % 2 else "#a88038"}" opacity=".7"/>')
    for _ in range(140):
        x, y = rnd.uniform(0, 1200), rnd.uniform(150, 710)
        a = rnd.uniform(0, 180)
        out.append(f'<path d="M{x:.0f} {y:.0f} l14 0" stroke="#e0c070" stroke-width="3" transform="rotate({a:.0f} {x:.0f} {y:.0f})" opacity=".8"/>')
    out.append(_arena_ring(610, 430, 330, 150, '#ff8a1e', .45))
    # a crop circle-ish glyph burned into the straw
    out.append(f'<circle cx="610" cy="430" r="46" fill="none" stroke="#7a5a22" stroke-width="8" opacity=".6" transform="scale(1 .46) translate(0 505)"/>')
    # corn walls: across the top and down both sides
    def stalk(x, y, h):
        return (f'<path d="M{x} {y} L{x + 4} {y - h}" stroke="#c9a04a" stroke-width="9" stroke-linecap="round"/>'
                f'<path d="M{x + 3} {y - h * .6} q-22 -6 -30 8 M{x + 3} {y - h * .4} q22 -10 30 4" fill="none" stroke="#a8802e" stroke-width="5" stroke-linecap="round"/>'
                f'<ellipse cx="{x + 8}" cy="{y - h * .7:.0f}" rx="5" ry="12" fill="#e3b21e" {sw(2)}/>')
    out.append(f'<rect x="0" y="0" width="{W}" height="150" fill="#6f5222"/>')
    for x in range(-10, W, 22):
        out.append(stalk(x, 150, rnd.uniform(110, 150)))
    for y in range(190, 730, 34):
        out.append(stalk(rnd.uniform(-10, 30), y, rnd.uniform(70, 100)))
    # the throne: stacked bales with gourds, a crooked crown on a pole
    out.append(f'<g transform="translate(610 176) scale(.62)">'
               + ''.join(f'<g transform="translate({x} {y}) scale(.7)">{hay_bale()}</g>' for x, y in [(-120, 0), (0, 0), (120, 0), (-60, -50), (60, -50)])
               + f'<path d="M0 -110 L0 -200" stroke="#6b4a2e" stroke-width="10"/>'
               f'<path d="M-40 -200 L-40 -240 L-20 -220 L0 -250 L20 -220 L40 -240 L40 -200 Z" fill="#e3b21e" {SW}/></g>')
    for x in (330, 890):  # lantern poles
        out.append(f'<g transform="translate({x} 180)"><path d="M0 0 L0 -100 L30 -100" fill="none" stroke="#4a3020" stroke-width="8"/>'
                   f'<g transform="translate(30 -72) scale(.35)">{jack_o_lantern()}</g></g>')
    out.append(pumpkin(70, 700, .5, face=True) + pumpkin(1140, 700, .4))
    out.append(f'<g transform="translate(150 180) scale(.8)"><path d="M0 0 L0 -100" stroke="#6b4a2e" stroke-width="8"/>'
               f'<rect x="-70" y="-130" width="140" height="34" rx="4" fill="#f6e7cf" {sw(4)}/>'
               f'<text x="0" y="-106" text-anchor="middle" {FONT} font-size="15" fill="#a8322a">NO WAY OUT</text></g>')
    # the corn wall on the right is cut through by the way home
    for y in range(190, 730, 34):
        out.append(stalk(1180 + rnd.uniform(-6, 6), y, rnd.uniform(60, 90)))
    out.append(home_gate(rnd))
    return ''.join(out)


def arena_be_kind_rewind():
    """The parking lot of the old video store, closed for years, still lit."""
    rnd = random.Random(33)
    out = [f'<rect width="{W}" height="{H}" fill="#3a3842"/>']
    for _ in range(60):
        x, y = rnd.uniform(0, 1200), rnd.uniform(170, 710)
        out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{rnd.uniform(1, 3):.1f}" fill="#4e4c58"/>')
    # parking lines, a faded handicap spot, a manhole
    for x in range(120, 1180, 150):
        out.append(f'<path d="M{x} 200 L{x - 20} 330" stroke="#e8e0a0" stroke-width="7" opacity=".7"/>')
        out.append(f'<path d="M{x} 540 L{x - 20} 680" stroke="#e8e0a0" stroke-width="7" opacity=".7"/>')
    out.append(f'<path d="M0 430 L1210 430" stroke="#e8e0a0" stroke-width="5" stroke-dasharray="40 30" opacity=".5"/>')
    out.append(f'<ellipse cx="900" cy="470" rx="44" ry="16" fill="#2a2830" {sw(4)}/>')
    out.append(_arena_ring(610, 440, 320, 140, '#ff5a7a', .4))
    # the storefront across the top (pushed down so the HUD doesn't hide the sign)
    out.append(f'<rect x="0" y="0" width="{W}" height="236" fill="#1c1428"/>')
    mark = len(out)
    out.append(f'<rect x="80" y="40" width="1060" height="150" fill="#2f2a4a" {SW}/>')
    out.append(f'<rect x="80" y="150" width="1060" height="40" fill="#241f38"/>')
    for x in (130, 380, 760, 960):
        out.append(f'<rect x="{x}" y="92" width="150" height="92" fill="#120a18" {sw(4)}/>'
                   f'<rect x="{x + 8}" y="100" width="40" height="56" fill="#c0392b" opacity=".7"/><rect x="{x + 56}" y="100" width="40" height="56" fill="#2f5fb8" opacity=".7"/>'
                   f'<rect x="{x + 104}" y="100" width="38" height="56" fill="#e3b21e" opacity=".6"/>')
    out.append(f'<rect x="560" y="96" width="140" height="94" fill="#120a18" {sw(4)}/><path d="M630 96 L630 190" stroke="{INK}" stroke-width="4"/>'
               f'<rect x="572" y="110" width="50" height="22" fill="#f6e7cf"/><text x="597" y="126" text-anchor="middle" {FONT} font-size="11" fill="#a8322a">CLOSED</text>')
    # the big sign, with a few dead bulbs
    out.append(f'<rect x="360" y="20" width="540" height="64" rx="10" fill="#120a18" {SW}/>')
    out.append(f'<text x="630" y="66" text-anchor="middle" {FONT} font-size="40" fill="#ff5a7a" filter="url(#glow)">REWIND VIDEO</text>')
    out.append(''.join(f'<circle cx="{x}" cy="30" r="5" fill="{"#ffd36a" if i % 4 else "#3a3040"}"/><circle cx="{x}" cy="76" r="5" fill="{"#ffd36a" if (i + 2) % 5 else "#3a3040"}"/>'
                       for i, x in enumerate(range(376, 890, 24))))
    out.append(f'<path d="M80 190 L1140 190" {SW}/>')
    out[mark:] = ['<g transform="translate(0 46)">' + ''.join(out[mark:]) + '</g>']
    # the return box and a shopping cart, tapes all over the lot
    out.append(f'<g transform="translate(70 300) scale(.8)"><rect x="-40" y="-110" width="80" height="110" rx="6" fill="#2f5fb8" {SW}/>'
               f'<rect x="-28" y="-90" width="56" height="12" fill="{INK}"/><text x="0" y="-50" text-anchor="middle" {FONT} font-size="13" fill="#f6f2ff">RETURNS</text></g>')
    out.append(f'<g transform="translate(1110 700) scale(.7)"><path d="M-60 -80 L60 -80 L48 -20 L-46 -20 Z" fill="none" stroke="#b8b0a2" stroke-width="6"/>'
               + ''.join(f'<path d="M{x} -80 L{x * .8:.0f} -20" stroke="#b8b0a2" stroke-width="3"/>' for x in (-30, 0, 30))
               + f'<path d="M60 -80 L80 -100" stroke="#b8b0a2" stroke-width="6"/><circle cx="-36" cy="-6" r="10" fill="#2a2430"/><circle cx="36" cy="-6" r="10" fill="#2a2430"/></g>')
    for _ in range(9):
        x, y, a = rnd.uniform(120, 1100), rnd.uniform(230, 700), rnd.uniform(-40, 40)
        out.append(f'<g transform="translate({x:.0f} {y:.0f}) rotate({a:.0f})"><rect x="-18" y="-10" width="36" height="20" rx="2" fill="#1c1020"/>'
                   f'<rect x="-12" y="-6" width="24" height="8" fill="#f6e7cf"/></g>')
        out.append(f'<path d="M{x:.0f} {y:.0f} q30 {rnd.uniform(-30, 30):.0f} {rnd.uniform(40, 90):.0f} {rnd.uniform(-10, 30):.0f}" fill="none" stroke="#5a4a3a" stroke-width="2"/>')
    for x in (330, 900):  # tall lot lights, along the storefront
        out.append(f'<g transform="translate({x} 250)"><path d="M0 0 L0 -200 L30 -200" fill="none" stroke="#2a2430" stroke-width="9"/>'
                   f'<rect x="20" y="-210" width="40" height="14" fill="#fff1b8" {sw(3)}/><path d="M40 -196 L-40 0 L120 0 Z" fill="#fff1b8" opacity=".07"/></g>')
    out.append(home_gate(rnd))
    return ''.join(out)


def arena_groundskeeper():
    """The old cemetery past the woods: rows of stones, a mausoleum, an open grave."""
    rnd = random.Random(34)
    out = [f'<rect width="{W}" height="{H}" fill="#2e3a32"/>']
    for _ in range(30):
        x, y, r = rnd.uniform(0, 1200), rnd.uniform(150, 700), rnd.uniform(30, 90)
        out.append(f'<ellipse cx="{x:.0f}" cy="{y:.0f}" rx="{r:.0f}" ry="{r * .4:.0f}" fill="#36463a" opacity=".8"/>')
    out.append(tufts(rnd, 70, '#3e5a44'))
    # a gravel clearing in the middle with a cross of paths
    out.append(f'<ellipse cx="610" cy="440" rx="380" ry="170" fill="#5a5660" {sw(5)}/>')
    out.append(f'<path d="M610 150 L610 720 M0 440 L1210 440" stroke="#5a5660" stroke-width="60"/>')
    for _ in range(120):
        x, y = rnd.uniform(240, 980), rnd.uniform(290, 600)
        out.append(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="2" fill="#6e6a76"/>')
    out.append(_arena_ring(610, 440, 320, 140, '#96d0e3', .35))
    # the mausoleum at the top, an iron fence along the back
    out.append(f'<rect x="0" y="0" width="{W}" height="160" fill="#141c18"/>')
    out.append(''.join(f'<path d="M{x} 160 L{x} 90 L{x + 4} 78 L{x + 8} 90 L{x + 8} 160" fill="#0c0a0e"/>' for x in range(0, W, 24))
               + f'<path d="M0 104 L{W} 104 M0 148 L{W} 148" stroke="#0c0a0e" stroke-width="6"/>')
    out.append(f'<g transform="translate(610 200)"><rect x="-130" y="-120" width="260" height="120" fill="#8f8a99" {SW}/>'
               f'<path d="M-150 -120 L0 -180 L150 -120 Z" fill="#6f6a7a" {SW}/>'
               + ''.join(f'<rect x="{x}" y="-110" width="18" height="110" fill="#a8a2b2" {sw(3)}/>' for x in (-120, -80, 62, 102))
               + f'<path d="M-40 0 L-40 -80 Q0 -110 40 -80 L40 0 Z" fill="#120a18" {sw(5)}/>'
               f'<text x="0" y="-130" text-anchor="middle" font-family="Georgia, serif" font-weight="900" font-size="20" fill="#3a3646">REST</text></g>')
    # rows of stones on both sides, some tilted
    for x0 in (90, 900):
        for row, y in enumerate((280, 400, 540, 660)):
            for k in range(3):
                x = x0 + k * 100 + (row % 2) * 30 + rnd.uniform(-10, 10)
                if 150 < x < 1080:
                    continue
                out.append(f'<g transform="translate({x:.0f} {y}) scale(.36) rotate({rnd.uniform(-8, 8):.0f})">{tombstone()}</g>')
                ARENA_SOLIDS['bg/arena_groundskeeper']['solids'].append(['e', round(x), y - 2, 24, 8])
    # an open grave with a shovel stuck in the pile, a dead tree, lanterns
    out.append(f'<g transform="translate(930 200) scale(.8)"><rect x="-60" y="-24" width="120" height="44" fill="#120a18" {sw(4)}/>'
               f'<path d="M70 20 Q100 -40 150 20 Z" fill="#4a3424" {sw(4)}/><path d="M120 -10 L130 -80" stroke="#6b4a2e" stroke-width="6"/>'
               f'<path d="M122 -10 L112 8 L132 14 L134 -6 Z" fill="#8f8a99" {sw(3)}/></g>')
    out.append(f'<g transform="translate(200 190) scale(.7)"><path d="M-14 0 L-10 -120 L-60 -200 L-50 -206 L-6 -150 L-4 -240 L-40 -300 L-30 -306 L4 -260 L30 -330 L40 -324 L14 -230 L60 -280 L68 -272 L14 -150 L16 0 Z" fill="#1c1418" {sw(4)}/></g>')
    for x, y in ((420, 200), (800, 200)):
        out.append(f'<g transform="translate({x} {y})"><path d="M0 0 L0 -50" stroke="#2a2430" stroke-width="5"/>'
                   f'<rect x="-10" y="-70" width="20" height="22" fill="#fff1b8" {sw(3)}/><circle cx="0" cy="-60" r="26" fill="#fff1b8" opacity=".15"/></g>')
    for y in (330, 560):
        out.append(f'<ellipse cx="640" cy="{y}" rx="720" ry="44" fill="#c9d8d0" opacity=".09"/>')
    out.append(home_gate(rnd))
    return ''.join(out)


ARENAS = {'black_matt': arena_black_matt, 'gourd_king': arena_gourd_king,
          'be_kind_rewind': arena_be_kind_rewind, 'groundskeeper': arena_groundskeeper}
