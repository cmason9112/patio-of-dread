"""Landmarks for the first two screens of each outing, so the three screens
of a zone never repeat. Screen 3 (the one with the HOME gate) keeps the
zone's original layout. Everything here is scenery: it sits mostly along the
top edge and in corners so it never hides piles or pests."""
from style import INK
from props import sw, SW, pumpkin, tombstone, jack_o_lantern, hay_bale

TOP = 70
FONT = 'font-family="Trebuchet MS, sans-serif" font-weight="900"'


def sign(x, y, text, bg='#2f6b3a', fg='#f6f2ff', w=150, post=110):
    return (f'<g transform="translate({x} {y})"><path d="M0 0 L0 -{post}" stroke="#5a5f6a" stroke-width="8"/>'
            f'<rect x="{-w / 2}" y="-{post + 22}" width="{w}" height="30" rx="4" fill="{bg}" {sw(4)}/>'
            f'<text x="0" y="-{post}" text-anchor="middle" {FONT} font-size="17" fill="{fg}">{text}</text></g>')


def big_tree(x, y, s=1.0, leaf=('#d9622a', '#c0392b', '#e3b21e')):
    blobs = ''.join(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{c}" {sw(5)}/>'
                    for (cx, cy, r), c in zip([(-60, -170, 60), (50, -180, 64), (-10, -230, 70), (0, -150, 56)], leaf * 2))
    return (f'<g transform="translate({x} {y}) scale({s})"><ellipse cx="0" cy="4" rx="80" ry="16" fill="#000" opacity=".2"/>'
            f'<path d="M-18 0 L-12 -130 L12 -130 L18 0 Z" fill="#6b4a2e" {SW}/>{blobs}</g>')


def house_front(x, y, wall, roof, door='#7a2a2a', w=220):
    h = 110
    return (f'<g transform="translate({x} {y})"><rect x="0" y="-{h}" width="{w}" height="{h}" fill="{wall}" {SW}/>'
            f'<path d="M-16 -{h} L{w / 2} -{h + 70} L{w + 16} -{h} Z" fill="{roof}" {SW}/>'
            f'<rect x="{w / 2 - 20}" y="-60" width="40" height="60" fill="{door}" {sw(4)}/>'
            f'<rect x="24" y="-84" width="44" height="38" fill="#ffd25a" {sw(4)}/><rect x="{w - 68}" y="-84" width="44" height="38" fill="#ffd25a" {sw(4)}/>'
            f'<path d="M46 -84 L46 -46 M24 -65 L68 -65 M{w - 46} -84 L{w - 46} -46 M{w - 68} -65 L{w - 24} -65" stroke="{INK}" stroke-width="3"/></g>')


# ------------------------------------------------------------------ Cul-de-sac
def culdesac(panel):
    return f'<g transform="translate(0 34)">{_culdesac(panel)}</g>'


def _culdesac(panel):
    if panel == 0:
        # the street corner by the bus stop: a porch with a giant inflatable, a maple, a sign
        return (house_front(60, TOP + 140, '#e8d9b0', '#7a3a2a') + house_front(820, TOP + 140, '#b8d0e0', '#3a4a6a', '#2a4a3a')
                + f'<g transform="translate(400 {TOP + 150})"><path d="M-60 0 Q-70 -150 0 -170 Q70 -150 60 0 Z" fill="#f28a1e" {SW}/>'
                f'<path d="M-24 -110 L-8 -96 L-30 -90 Z M24 -110 L8 -96 L30 -90 Z" fill="{INK}"/><path d="M-26 -60 Q0 -40 26 -60" fill="none" stroke="{INK}" stroke-width="6"/>'
                f'<path d="M0 -170 L0 -186" stroke="#3a6a2a" stroke-width="8"/></g>'
                + big_tree(620, TOP + 170, 0.9)
                + f'<g transform="translate(1080 {TOP + 170})"><rect x="-50" y="-90" width="100" height="90" fill="#2a4a5a" opacity=".85" {sw(4)}/>'
                f'<rect x="-44" y="-30" width="88" height="10" fill="#6b4a2e" {sw(3)}/><text x="0" y="-62" text-anchor="middle" {FONT} font-size="16" fill="#f6f2ff">BUS</text></g>'
                + sign(180, 640, 'MAPLE ST'))
    # the little park: swings, a slide, a hoop on a driveway, a hay-bale photo spot
    return (f'<g transform="translate(140 {TOP + 170})"><path d="M-80 0 L-50 -140 L50 -140 L80 0" fill="none" stroke="#c0392b" stroke-width="10" stroke-linejoin="round"/>'
            f'<path d="M-30 -140 L-30 -40 M-6 -140 L-6 -40 M20 -140 L20 -40 M44 -140 L44 -40" stroke="#5a5f6a" stroke-width="3"/>'
            f'<rect x="-40" y="-42" width="44" height="8" fill="{INK}"/><rect x="10" y="-42" width="44" height="8" fill="{INK}"/></g>'
            f'<g transform="translate(420 {TOP + 170})"><path d="M-60 0 L-40 -110 L-20 -110 L-40 0" fill="#2f5fb8" {sw(4)}/>'
            f'<path d="M-20 -110 Q30 -80 70 0 L44 0 Q14 -60 -28 -86 Z" fill="#e3b21e" {sw(4)}/></g>'
            + big_tree(700, TOP + 170, 1.0, ('#c0392b', '#a8501e', '#e3b21e'))
            + f'<g transform="translate(1000 {TOP + 170})"><path d="M0 0 L0 -150" stroke="#5a5f6a" stroke-width="8"/>'
            f'<rect x="-36" y="-180" width="72" height="44" fill="#f6f2ff" {sw(4)}/><path d="M-14 -146 L14 -146 L10 -126 L-10 -126 Z" fill="none" stroke="#ff6a3a" stroke-width="4"/></g>'
            + ''.join(f'<g transform="translate({x} 650) scale(.5)">{hay_bale()}</g>' for x in (880, 960))
            + f'<g transform="translate(920 610) scale(.45)">{jack_o_lantern()}</g>'
            + sign(560, 660, 'NORTH PARK', '#6b3fa0'))


# ------------------------------------------------------------------ Pumpkin Patch
def pumpkin_patch(panel):
    if panel == 0:
        # the entrance: an arch, a parked tractor, stacked hay
        return (f'<g transform="translate(200 {TOP + 150})"><path d="M-90 0 L-90 -120 Q0 -170 90 -120 L90 0" fill="none" stroke="#6b4a2e" stroke-width="14"/>'
                f'<rect x="-80" y="-150" width="160" height="34" rx="6" fill="#f6e7cf" {sw(4)}/>'
                f'<text x="0" y="-126" text-anchor="middle" {FONT} font-size="16" fill="#a8322a">PATCH ENTRANCE</text></g>'
                + f'<g transform="translate(560 {TOP + 160})"><rect x="-70" y="-70" width="110" height="50" rx="8" fill="#c0392b" {SW}/>'
                f'<rect x="10" y="-110" width="50" height="50" fill="#c0392b" {SW}/><rect x="18" y="-102" width="34" height="26" fill="#96d0e3" {sw(3)}/>'
                f'<circle cx="40" cy="-16" r="30" fill="#2a2430" {SW}/><circle cx="40" cy="-16" r="12" fill="#e3b21e"/>'
                f'<circle cx="-50" cy="-10" r="18" fill="#2a2430" {SW}/><path d="M-80 -60 L-80 -90" stroke="#5a5f6a" stroke-width="8"/></g>'
                + ''.join(f'<g transform="translate({x} {y}) scale(.6)">{hay_bale()}</g>' for x, y in [(880, 250), (960, 250), (920, 210)])
                + ''.join(pumpkin(x, 260, .5, face=(x == 1060)) for x in (1020, 1060, 1100)))
    # the corn maze, a barn front and apple barrels
    return (f'<rect x="80" y="{TOP + 20}" width="300" height="120" fill="#c9a04a" {sw(5)}/>'
            + ''.join(f'<path d="M{x} {TOP + 140} L{x + 3} {TOP + 30}" stroke="#a8802e" stroke-width="6" stroke-linecap="round"/>' for x in range(90, 380, 14))
            + f'<rect x="200" y="{TOP + 70}" width="60" height="70" fill="#5a4222" {sw(4)}/>'
            + f'<rect x="170" y="{TOP + 20}" width="120" height="30" rx="4" fill="#f6e7cf" {sw(4)}/><text x="230" y="{TOP + 41}" text-anchor="middle" {FONT} font-size="16" fill="{INK}">CORN MAZE</text>'
            + f'<g transform="translate(720 {TOP + 150})"><path d="M-120 0 L-120 -100 L0 -170 L120 -100 L120 0 Z" fill="#a8322a" {SW}/>'
            f'<rect x="-50" y="-90" width="100" height="90" fill="#6a1f1a" {sw(4)}/><path d="M-50 -90 L50 0 M50 -90 L-50 0" stroke="#f6e7cf" stroke-width="6"/>'
            f'<path d="M-120 -100 L0 -170 L120 -100" fill="none" stroke="#f6e7cf" stroke-width="8"/></g>'
            + ''.join(f'<g transform="translate({x} 640)"><path d="M-30 0 L-34 -50 L34 -50 L30 0 Z" fill="#8a5a2e" {sw(4)}/>'
                      + ''.join(f'<circle cx="{dx}" cy="-54" r="10" fill="#c0392b" {sw(2)}/>' for dx in (-18, 0, 18)) + '</g>' for x in (1000, 1080))
            + f'<g transform="translate(1000 {TOP + 150}) scale(.8)"><path d="M0 0 L0 -200 M-90 -150 L90 -150" stroke="#6b4a2e" stroke-width="12" stroke-linecap="round"/>'
            f'<path d="M-70 -160 L70 -160 L50 -70 L-50 -70 Z" fill="#5f6d5c" {SW}/><circle cx="0" cy="-200" r="34" fill="#e8d9b0" {SW}/>'
            f'<path d="M-52 -222 L52 -222 L30 -240 Q0 -276 -30 -240 Z" fill="#6b4a2e" {SW}/></g>')


# ------------------------------------------------------------------ Old Town
def _shop_row(shops):
    out = []
    for i, (name, c, neon) in enumerate(shops):
        x = i * 202
        out.append(f'<rect x="{x}" y="{TOP}" width="198" height="54" fill="{c}" {sw(5)}/>'
                   f'<rect x="{x + 12}" y="{TOP + 8}" width="80" height="40" fill="#2a2430" {sw(3)}/>'
                   f'<rect x="{x + 104}" y="{TOP + 4}" width="84" height="22" rx="4" fill="#1c1020"/>'
                   f'<text x="{x + 146}" y="{TOP + 21}" text-anchor="middle" {FONT} font-size="13" fill="{neon}">{name}</text>'
                   f'<path d="M{x} {TOP + 54} L{x + 198} {TOP + 54} L{x + 186} {TOP + 64} L{x + 12} {TOP + 64} Z" fill="{neon}" opacity=".8" {sw(3)}/>')
    return ''.join(out)


def old_town(panel):
    if panel == 0:
        # the statehouse lawn: a gold dome over the town hall, a bank, the post office
        return (_shop_row([('BANK', '#5a5f6a', '#f6e7cf'), ('POST OFFICE', '#2f4f7a', '#f6e7cf'), ('SHOES', '#8a3a5a', '#f6e7cf'),
                           ('HOTEL', '#3a2a22', '#ffd36a'), ('LIBRARY', '#6a3a2a', '#ffd36a'), ('PHARMACY', '#2f6b3a', '#9ee34a')])
                + f'<g transform="translate(605 {TOP + 250})"><rect x="-200" y="-60" width="400" height="60" fill="#e8dcc8" {SW}/>'
                + ''.join(f'<rect x="{x}" y="-56" width="14" height="56" fill="#f6f2ea" {sw(3)}/>' for x in range(-180, 190, 40))
                + f'<path d="M-200 -60 L0 -100 L200 -60 Z" fill="#d8ccb8" {SW}/>'
                f'<path d="M-50 -100 Q-50 -170 0 -176 Q50 -170 50 -100 Z" fill="#e3b21e" {SW}/><path d="M0 -176 L0 -196" stroke="{INK}" stroke-width="5"/>'
                f'<text x="0" y="-70" text-anchor="middle" {FONT} font-size="15" fill="{INK}">TOWN HALL</text></g>'
                + ''.join(f'<g transform="translate({x} 200)"><path d="M0 0 L0 -60" stroke="#2a2430" stroke-width="7"/><circle cx="0" cy="-66" r="11" fill="#fff1b8" {sw(4)}/></g>' for x in (160, 1060)))
    # the theater block: a marquee, a bandstand in the square
    return (_shop_row([('RECORDS', '#2a2430', '#c08aff'), ('PIZZA', '#c0392b', '#ffd36a'), ('', '#3a1a3a', '#3a1a3a'),
                       ('', '#3a1a3a', '#3a1a3a'), ('BAKERY', '#e8a0b8', '#1c1020'), ('ARCADE', '#1c2a5a', '#6fe0d0')])
            + f'<g transform="translate(605 {TOP + 64})"><rect x="-190" y="-64" width="380" height="64" fill="#3a1a3a" {SW}/>'
            f'<rect x="-170" y="-58" width="340" height="34" fill="#f6e7cf" {sw(4)}/>'
            + ''.join(f'<circle cx="{x}" cy="-60" r="4" fill="#ffd36a"/><circle cx="{x}" cy="-22" r="4" fill="#ffd36a"/>' for x in range(-164, 170, 20))
            + f'<text x="0" y="-35" text-anchor="middle" {FONT} font-size="17" fill="#a8322a">HALL-OWEEN FEST TONITE</text></g>'
            + f'<g transform="translate(900 640)"><ellipse cx="0" cy="0" rx="110" ry="26" fill="#b8b0a2" {SW}/>'
            + ''.join(f'<path d="M{x} 0 L{x} -80" stroke="#f6f2ea" stroke-width="7"/>' for x in (-90, -30, 30, 90))
            + f'<path d="M-110 -80 L0 -130 L110 -80 Z" fill="#2f6b3a" {SW}/></g>')


# ------------------------------------------------------------------ Hollow Woods
def hollow_woods(panel):
    if panel == 0:
        # the trailhead: a carved sign, a fallen log, a fairy ring of mushrooms
        ring = ''.join(f'<g transform="translate({300 + 70 * __import__("math").cos(a / 8 * 6.283):.0f} {560 + 26 * __import__("math").sin(a / 8 * 6.283):.0f})">'
                       f'<path d="M-4 0 L-4 -10 L4 -10 L4 0 Z" fill="#e8dcc8"/><path d="M-12 -10 Q0 -26 12 -10 Z" fill="#c0392b" {sw(2)}/></g>' for a in range(8))
        return (f'<g transform="translate(180 {TOP + 160})"><path d="M-6 0 L-6 -90 M6 0 L6 -90" stroke="#4a3020" stroke-width="10"/>'
                f'<rect x="-100" y="-130" width="200" height="50" rx="10" fill="#6b4a2e" {SW}/>'
                f'<text x="0" y="-98" text-anchor="middle" {FONT} font-size="16" fill="#e8d9b0">HOLLOW WOODS TRAIL</text></g>'
                + f'<g transform="translate(760 {TOP + 170})"><rect x="-160" y="-36" width="320" height="40" rx="20" fill="#4a3020" {SW}/>'
                f'<ellipse cx="160" cy="-16" rx="18" ry="20" fill="#8a6a4a" {sw(4)}/><ellipse cx="160" cy="-16" rx="8" ry="9" fill="#4a3020"/></g>'
                + ring
                + f'<g transform="translate(1060 {TOP + 150})"><path d="M-12 0 L-12 -110 M12 0 L12 -110" stroke="#1c1418" stroke-width="8"/>'
                f'<rect x="-40" y="-90" width="80" height="50" fill="#2a1a14" {sw(4)}/><text x="0" y="-58" text-anchor="middle" {FONT} font-size="12" fill="#a8e0a0">NO TRESPASS</text></g>')
    # the creek: a footbridge across the water, a huge hollow tree with eyes in it
    return (f'<path d="M520 {TOP} Q560 300 500 460 Q460 600 540 720 L640 720 Q560 600 600 460 Q660 300 620 {TOP} Z" fill="#2f4f5a" {SW}/>'
            + ''.join(f'<path d="M{540 + i * 6} {200 + i * 90} q20 -6 40 0" stroke="#8ad0d8" stroke-width="3" fill="none" opacity=".6"/>' for i in range(5))
            + f'<g transform="translate(570 400)"><rect x="-90" y="-20" width="180" height="40" fill="#8a5a2e" {SW}/>'
            + ''.join(f'<path d="M{x} -20 L{x} 20" stroke="{INK}" stroke-width="3"/>' for x in range(-70, 90, 20))
            + f'<path d="M-90 -20 L-90 -50 M90 -20 L90 -50 M-90 -44 L90 -44" stroke="#6b4a2e" stroke-width="6"/></g>'
            + f'<g transform="translate(1000 {TOP + 170})"><path d="M-80 0 Q-60 -120 -90 -180 L90 -180 Q60 -120 80 0 Z" fill="#2a1a14" {SW}/>'
            f'<ellipse cx="0" cy="-90" rx="30" ry="44" fill="#0a0608" {sw(4)}/><circle cx="-10" cy="-96" r="5" fill="#ffe066"/><circle cx="10" cy="-96" r="5" fill="#ffe066"/></g>'
            + f'<g transform="translate(200 {TOP + 170})"><path d="M-60 0 Q-40 -120 -70 -170 L70 -170 Q40 -120 60 0 Z" fill="#1c1418" {SW}/></g>')
