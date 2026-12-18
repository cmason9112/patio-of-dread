"""Props, pickups, pests, patio pieces and backgrounds in the puppet style.

Every prop is drawn around a local origin at its base (0, 0) in "native" units,
the same units as the characters (a guest is about 320 tall).
"""
import math, random
from style import INK, PAL

def sw(w=6, c=INK):
    return f'stroke="{c}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'
SW = sw()

def shade_ellipse(rx, ry=None, y=4, o=.3):
    return f'<ellipse cx="0" cy="{y}" rx="{rx}" ry="{ry or rx*0.18}" fill="#000" opacity="{o}"/>'

# ------------------------------------------------------------------ pickups
def pile_wood():
    logs = ''
    for i, (x, y, r) in enumerate([(-34, -18, 0), (34, -18, 0), (0, -50, 0), (0, -18, 0)]):
        logs += (f'<g transform="translate({x} {y})"><rect x="-44" y="-15" width="88" height="30" rx="12" fill="#a8703c" {SW}/>'
                 f'<ellipse cx="44" cy="0" rx="10" ry="15" fill="#e2b77a" {sw(5)}/><ellipse cx="44" cy="0" rx="4" ry="6" fill="none" stroke="#b5864a" stroke-width="3"/>'
                 f'<path d="M-30 -6 L10 -6 M-20 6 L20 6" stroke="#7d4f26" stroke-width="3" stroke-linecap="round"/></g>')
    return shade_ellipse(80) + logs

def pumpkin(x=0, y=0, s=1.0, face=False, glow=False):
    body = ''.join(f'<ellipse cx="{dx}" cy="-38" rx="{rx}" ry="38" fill="{c}" {SW}/>' for dx, rx, c in [(-20, 26, '#e06d10'), (20, 26, '#e06d10'), (0, 30, '#f28a1e')])
    stem = f'<path d="M-4 -72 Q-2 -92 10 -98 L16 -90 Q8 -86 8 -72 Z" fill="#5a7a2a" {sw(5)}/>'
    f = ''
    if face:
        fc = '#ffd25a' if glow else INK
        f = (f'<path d="M-24 -50 L-10 -50 L-17 -62 Z M24 -50 L10 -50 L17 -62 Z" fill="{fc}" {sw(3)}/>'
             f'<path d="M-26 -30 L-16 -22 L-8 -30 L0 -22 L8 -30 L16 -22 L26 -30 Q14 -10 0 -10 Q-14 -10 -26 -30 Z" fill="{fc}" {sw(3)}/>')
    return f'<g transform="translate({x} {y}) scale({s})">{body}{stem}{f}</g>'

def pile_pumpkins():
    return shade_ellipse(70) + pumpkin(-30, 0, .8) + pumpkin(34, 2, .7) + pumpkin(0, 10, .95)

def pile_fabric():
    return (shade_ellipse(70) +
            f'<path d="M-64 0 L-56 -40 L56 -40 L64 0 Z" fill="#8a3f78" {SW}/>'
            f'<path d="M-56 -40 L-48 -74 L50 -74 L56 -40 Z" fill="#d977b8" {SW}/>'
            f'<path d="M-48 -74 L-40 -100 L42 -100 L50 -74 Z" fill="#f2f2f2" {SW}/>'
            f'<path d="M-30 -60 L30 -60 M-36 -20 L36 -20" stroke="#fff" stroke-width="4" opacity=".5"/>'
            f'<path d="M-20 -100 L-24 -88 M0 -100 L-4 -88 M20 -100 L16 -88" stroke="#ff6a3d" stroke-width="5" stroke-linecap="round"/>')

def bulb(x, y, c, r=10):
    return (f'<path d="M{x-5} {y+8} L{x+5} {y+8} L{x+4} {y+16} L{x-4} {y+16} Z" fill="#8f8a99" {sw(3)}/>'
            f'<ellipse cx="{x}" cy="{y}" rx="{r*0.8}" ry="{r}" fill="{c}" {sw(4)}/>')

def pile_parts():
    return (shade_ellipse(70) +
            f'<path d="M-58 0 L-58 -56 L58 -56 L58 0 Z" fill="#a0764a" {SW}/>'
            f'<path d="M-58 -56 L-44 -74 L44 -74 L58 -56 Z" fill="#c99a62" {SW}/>'
            + bulb(-26, -86, '#fff1b8') + bulb(4, -92, '#ff8a5a') + bulb(30, -84, '#9ee34a') +
            f'<path d="M-40 -60 Q-70 -110 -30 -120 Q10 -126 20 -104" fill="none" stroke="#3a3a44" stroke-width="5" stroke-linecap="round"/>'
            f'<text x="0" y="-18" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="22" fill="{INK}">PARTS</text>')

def candy_piece(x, y, c, a=0):
    return (f'<g transform="translate({x} {y}) rotate({a})"><path d="M-22 -6 L-12 0 L-22 6 Z M22 -6 L12 0 L22 6 Z" fill="{c}" {sw(3)}/>'
            f'<ellipse cx="0" cy="0" rx="13" ry="9" fill="{c}" {sw(4)}/><path d="M-5 -4 L5 4" stroke="#fff" stroke-width="3" opacity=".7"/></g>')

def candy_corn(x, y, s=1):
    return (f'<g transform="translate({x} {y}) scale({s})"><path d="M-12 0 Q0 4 12 0 L0 -30 Z" fill="#fff6e0" {sw(4)}/>'
            f'<path d="M-12 0 Q0 4 12 0 L8 -10 L-8 -10 Z" fill="#f2c14e"/><path d="M-8 -10 L8 -10 L4 -20 L-4 -20 Z" fill="#f28a1e"/></g>')

def pile_candy():
    return (shade_ellipse(64) +
            f'<path d="M-46 -6 Q-50 -60 -40 -70 L40 -70 Q50 -60 46 -6 Q0 6 -46 -6 Z" fill="#f28a1e" {SW}/>'
            f'<path d="M-40 -70 Q-46 -110 0 -112 Q46 -110 40 -70" fill="none" {sw(6)}/>'
            + pumpkin(0, -6, .0) +
            f'<path d="M-22 -50 L-12 -50 L-17 -58 Z M22 -50 L12 -50 L17 -58 Z" fill="{INK}"/>'
            f'<path d="M-20 -32 Q0 -18 20 -32" fill="none" {sw(5)}/>'
            + candy_piece(-28, -76, '#ff5a7a', -20) + candy_piece(10, -82, '#9ee34a', 15) + candy_piece(30, -72, '#96d0e3', 40)
            + candy_piece(-60, -6, '#c08aff', 10) + candy_corn(58, -2, 1))

def pile_ecto():
    return (shade_ellipse(50) +
            f'<path d="M-36 -10 Q-40 -70 -26 -86 L26 -86 Q40 -70 36 -10 Q0 4 -36 -10 Z" fill="#7cf2a0" fill-opacity=".85" {SW}/>'
            f'<rect x="-30" y="-104" width="60" height="20" rx="5" fill="#8f8a99" {SW}/>'
            f'<circle cx="-10" cy="-40" r="8" fill="#e9ffe8" opacity=".8"/><circle cx="12" cy="-60" r="5" fill="#e9ffe8" opacity=".8"/>'
            f'<path d="M-30 -30 Q0 -20 30 -34" stroke="#2fa860" stroke-width="4" fill="none"/>')

def vhs_tape():
    return (shade_ellipse(56) +
            f'<g transform="rotate(-8)"><rect x="-58" y="-74" width="116" height="70" rx="6" fill="#1c1c22" {SW}/>'
            f'<rect x="-46" y="-66" width="92" height="22" rx="3" fill="#f6e7cf" {sw(3)}/>'
            f'<path d="M-40 -55 L30 -55" stroke="#ff6a3d" stroke-width="5" stroke-linecap="round"/>'
            f'<rect x="-34" y="-38" width="68" height="24" rx="4" fill="#3a3a44" {sw(3)}/>'
            f'<circle cx="-18" cy="-26" r="8" fill="#f6e7cf" {sw(3)}/><circle cx="18" cy="-26" r="8" fill="#f6e7cf" {sw(3)}/></g>'
            f'<path d="M50 -96 l6 -14 l6 14 l14 6 l-14 6 l-6 14 l-6 -14 l-14 -6 Z" fill="#fff1b8" {sw(3)}/>')

# ------------------------------------------------------------------ pests
def feral_inflatable(frame=0):
    sq = [1.0, 0.94][frame]
    wob = [0, 8][frame]
    body = (f'<path d="M-62 0 Q-80 -60 -70 -130 Q-66 -200 0 -206 Q66 -200 70 -130 Q80 -60 62 0 '
            f'Q40 -14 20 0 Q0 -16 -20 0 Q-40 -14 -62 0 Z" fill="#f6f2ff" {SW}/>')
    arms = (f'<path d="M-66 -120 Q-110 -{120 + wob} -118 -{150 + wob} Q-104 -{160 + wob} -90 -{140 + wob} Q-80 -128 -64 -108 Z" fill="#f6f2ff" {SW}/>'
            f'<path d="M66 -120 Q110 -{100 - wob} 122 -{130 - wob} Q108 -{142 - wob} 94 -{122 - wob} Q84 -118 64 -104 Z" fill="#f6f2ff" {SW}/>')
    face = (f'<path d="M-40 -150 L-12 -140 L-14 -124 Q-30 -118 -40 -134 Z" fill="{INK}"/>'
            f'<path d="M40 -150 L12 -140 L14 -124 Q30 -118 40 -134 Z" fill="{INK}"/>'
            f'<circle cx="-24" cy="-132" r="4" fill="#ff2a2a"/><circle cx="24" cy="-132" r="4" fill="#ff2a2a"/>'
            f'<path d="M-30 -96 Q0 -116 30 -96 Q20 -70 0 -68 Q-20 -70 -30 -96 Z" fill="{PAL["maw"]}" {sw(5)}/>'
            f'<path d="M-24 -96 l6 10 l6 -12 l6 12 l6 -12 l6 12 l6 -10" fill="{PAL["sick"]}" stroke="{INK}" stroke-width="2"/>')
    patch = (f'<path d="M30 -60 l16 -4 l-2 14 Z" fill="#8f8a99" {sw(3)}/>'
             f'<path d="M-50 -40 l14 4 M-48 -34 l12 -6" stroke="{INK}" stroke-width="3"/>')
    tether = f'<path d="M0 0 L0 10 M-30 6 L30 6" stroke="{INK}" stroke-width="4"/>'
    return shade_ellipse(64) + f'<g transform="scale(1 {sq}) rotate({(-3, 3)[frame]})">{arms}{body}{face}{patch}</g>' + tether

def lawn_flamingo(frame=0):
    lean = [0, -6][frame]
    pink, pink_sh = '#ff7fbf', '#d24a8a'
    return (shade_ellipse(40) +
            f'<path d="M-6 0 L-4 -70 M8 0 L6 -70" stroke="{INK}" stroke-width="5"/>'
            f'<g transform="rotate({lean} 0 -70)">'
            f'<path d="M-50 -100 Q-60 -150 -10 -150 Q40 -150 46 -110 Q40 -70 0 -70 Q-40 -70 -50 -100 Z" fill="{pink}" {SW}/>'
            f'<path d="M-50 -100 Q-30 -110 -10 -96 Q-30 -86 -50 -100 Z" fill="{pink_sh}"/>'
            f'<path d="M30 -136 Q60 -170 40 -200 Q24 -222 40 -238" fill="none" stroke="{INK}" stroke-width="20" stroke-linecap="round"/>'
            f'<path d="M30 -136 Q60 -170 40 -200 Q24 -222 40 -238" fill="none" stroke="{pink}" stroke-width="10" stroke-linecap="round"/>'
            f'<ellipse cx="48" cy="-244" rx="20" ry="16" fill="{pink}" {SW}/>'
            f'<path d="M62 -248 L92 -236 L84 -224 Q74 -222 64 -234 Z" fill="#f6f2ff" {sw(4)}/><path d="M80 -240 L92 -236 L86 -226 Z" fill="{INK}"/>'
            f'<circle cx="46" cy="-248" r="5" fill="#ff2a2a" {sw(2)}/><path d="M38 -258 L54 -254" stroke="{INK}" stroke-width="4"/></g>')

def beagle(frame=0):
    """Calvin, Black Matt's beagle: chunky, mostly white, tan head with a white blaze,
    a black saddle, a tan rump with a white spot, and droopy ears."""
    leg = [0, 10][frame]
    tan, black, white = "#c98a3e", "#2a2026", "#f7f2ea"
    legs = f'M-44 -30 L-{48 + leg} 0 M-24 -30 L-{20 - leg} 0 M30 -30 L{26 + leg} 0 M48 -30 L{52 - leg} 0'
    return (shade_ellipse(74) +
            f'<path d="{legs}" stroke="{INK}" stroke-width="17" stroke-linecap="round"/>'
            f'<path d="{legs}" stroke="{white}" stroke-width="9" stroke-linecap="round"/>'
            f'<path d="M-68 -58 Q-92 -84 -96 -112" fill="none" stroke="{INK}" stroke-width="16" stroke-linecap="round"/>'
            f'<path d="M-68 -58 Q-92 -84 -96 -112" fill="none" stroke="{white}" stroke-width="8" stroke-linecap="round"/>'
            f'<path d="M-68 -58 Q-78 -70 -82 -80" fill="none" stroke="{tan}" stroke-width="8" stroke-linecap="round"/>'
            f'<path d="M-72 -46 Q-76 -82 -40 -84 L40 -84 Q74 -82 72 -46 Q70 -22 40 -22 L-40 -22 Q-72 -22 -72 -46 Z" fill="{white}" {SW}/>'
            f'<path d="M-70 -50 Q-74 -80 -40 -84 L-16 -84 Q-12 -60 -30 -40 Q-50 -32 -70 -40 Z" fill="{tan}"/>'
            f'<ellipse cx="-44" cy="-62" rx="9" ry="7" fill="{white}"/>'
            f'<path d="M-24 -84 L34 -84 Q46 -76 40 -60 Q20 -46 -10 -50 Q-26 -60 -24 -84 Z" fill="{black}"/>'
            f'<path d="M-72 -46 Q-76 -82 -40 -84 L40 -84 Q74 -82 72 -46 Q70 -22 40 -22 L-40 -22 Q-72 -22 -72 -46 Z" fill="none" {SW}/>'
            # neck and chest (white), then a round tan skull, a long white muzzle with a blaze,
            # a black nose and one long droopy ear hanging over the cheek
            f'<path d="M42 -80 Q52 -98 70 -98 L86 -76 Q76 -58 58 -52 Q46 -56 42 -80 Z" fill="{white}" {SW}/>'
            f'<g transform="translate(-12 14)">'
            f'<ellipse cx="88" cy="-110" rx="31" ry="27" fill="{tan}" {SW}/>'
            f'<path d="M100 -104 Q128 -110 142 -100 Q150 -90 142 -80 Q124 -72 100 -76 Q94 -90 100 -104 Z" fill="#ece8e0" {SW}/>'
            f'<ellipse cx="144" cy="-96" rx="8" ry="7" fill="{INK}"/><circle cx="146" cy="-98" r="2" fill="#fff"/>'
            f'<path d="M140 -82 Q126 -76 114 -80" fill="none" {sw(3)}/>'
            f'<circle cx="104" cy="-112" r="5.5" fill="{INK}"/><circle cx="106" cy="-114" r="2" fill="#fff"/>'
            f'<path d="M96 -122 Q104 -126 112 -121" fill="none" {sw(3)}/>'
            f'<path d="M84 -128 Q64 -126 62 -102 Q60 -76 72 -66 Q86 -66 90 -82 Q92 -108 84 -128 Z" fill="#a8692a" {sw(5)}/>'
            f'<path d="M76 -116 Q70 -98 74 -78" fill="none" stroke="#8a5220" stroke-width="3" stroke-linecap="round"/>'
            f'</g>')

def dog(frame=0):
    """The neighbor's escaped mutt: Calvin's shape in a plain brown coat."""
    out = beagle(frame)
    for old, new in [('#f7f2ea', '#e3b77e'), ('#ece8e0', '#f0d2a4'), ('#2a2026', '#9a5f24'), ('#c98a3e', '#c47a34'),
                     ('#a8692a', '#7a4418')]:
        out = out.replace(old, new)
    return out

# ------------------------------------------------------------------ patio pieces (base at 0,0; a cell is ~200 wide)
def lawn_chair():
    o = '#f28a1e'
    web = ''.join(f'<path d="M-46 {y} L46 {y}" stroke="{o}" stroke-width="9"/>' for y in (-112, -94, -76))
    web2 = ''.join(f'<path d="M{x} -128 L{x} -60" stroke="#fff6e0" stroke-width="6"/>' for x in (-30, -10, 10, 30))
    return (shade_ellipse(70) +
            f'<path d="M-50 0 L-40 -60 M50 0 L40 -60 M-50 -60 L-56 -24 M50 -60 L56 -24" fill="none" stroke="#c9ccd4" stroke-width="7" stroke-linecap="round"/>'
            f'<path d="M-50 0 L-40 -60 M50 0 L40 -60" fill="none" {sw(3)}/>'
            f'<path d="M-50 -60 L-46 -136 L46 -136 L50 -60 Z" fill="#fff6e0" {SW}/>' + web2 + web +
            f'<path d="M-50 -60 L-46 -136 L46 -136 L50 -60 Z" fill="none" {SW}/>'
            f'<path d="M-62 -40 L62 -40 L56 -60 L-56 -60 Z" fill="{o}" {SW}/>'
            f'<path d="M-66 -80 L-56 -80 M56 -80 L66 -80" stroke="#c9ccd4" stroke-width="8" stroke-linecap="round"/>')

def old_couch():
    c, csh = '#7a4a6a', '#5a3050'
    return (shade_ellipse(96) +
            f'<path d="M-86 0 L-80 -14 M86 0 L80 -14" stroke="{INK}" stroke-width="8"/>'
            f'<path d="M-80 -60 Q-84 -130 -60 -134 L60 -134 Q84 -130 80 -60 Z" fill="{csh}" {SW}/>'
            f'<path d="M-74 -96 Q-40 -110 -4 -96 M4 -96 Q40 -110 74 -96" fill="none" stroke="{c}" stroke-width="5"/>'
            f'<path d="M-80 -14 L-80 -64 L80 -64 L80 -14 Z" fill="{c}" {SW}/>'
            f'<path d="M-72 -64 Q-36 -74 0 -64 Q36 -74 72 -64" fill="none" stroke="#9a6a8a" stroke-width="5"/>'
            f'<path d="M0 -64 L0 -14" stroke="{csh}" stroke-width="4"/>'
            f'<rect x="-100" y="-84" width="26" height="72" rx="12" fill="{c}" {SW}/><rect x="74" y="-84" width="26" height="72" rx="12" fill="{c}" {SW}/>'
            f'<path d="M30 -44 l10 6 l-4 8 Z" fill="#f6e7cf" {sw(3)}/>'
            f'<path d="M-40 -120 Q-30 -150 -10 -128 Q0 -140 4 -118" fill="#f2c14e" {sw(4)}/>')

def hay_bale():
    y1, y2 = '#d9b44a', '#b8902e'
    straws = ''.join(f'<path d="M{x} {y} l{d} -8" stroke="{y2}" stroke-width="3" stroke-linecap="round"/>' for x, y, d in
                     [(-60, -20, 6), (-40, -40, -5), (-10, -26, 7), (20, -46, -6), (50, -24, 5), (66, -50, -4), (-66, -56, 6), (-20, -60, 4), (30, -66, -5)])
    return (shade_ellipse(84) +
            f'<path d="M-80 0 L-80 -74 L80 -74 L80 0 Z" fill="{y1}" {SW}/>'
            f'<path d="M-80 -74 L-64 -94 L96 -94 L80 -74 Z" fill="#ecd07a" {SW}/>'
            f'<path d="M80 0 L96 -20 L96 -94 L80 -74 Z" fill="{y2}" {SW}/>' + straws +
            f'<path d="M-40 -94 L-56 -74 L-56 0 M40 -94 L24 -74 L24 0" fill="none" stroke="#8a5a2e" stroke-width="5"/>'
            + pumpkin(40, -90, .45))

def snack_table():
    return (shade_ellipse(84) +
            f'<path d="M-70 0 L-60 -60 M70 0 L60 -60 M-50 0 L-60 -60 M50 0 L60 -60" stroke="{INK}" stroke-width="6" stroke-linecap="round"/>'
            f'<path d="M-84 -60 L84 -60 L74 -80 L-74 -80 Z" fill="#c8955a" {SW}/>'
            f'<path d="M-84 -60 L84 -60 L84 -46 Q60 -36 40 -46 Q20 -36 0 -46 Q-20 -36 -40 -46 Q-60 -36 -84 -46 Z" fill="#f28a1e" {sw(5)}/>'
            f'<path d="M-68 -78 Q-50 -98 -24 -78 Z" fill="#96d0e3" {sw(4)}/>'
            + candy_piece(-50, -88, '#ff5a7a', -15) + candy_piece(-34, -92, '#9ee34a', 20) +
            f'<path d="M6 -78 Q30 -104 54 -78 Z" fill="#f6e7cf" {sw(4)}/>'
            + candy_corn(22, -86, .7) + candy_corn(38, -90, .7) +
            f'<circle cx="68" cy="-96" r="12" fill="#f2c14e" {sw(4)}/><path d="M60 -100 l16 0" stroke="#c4621a" stroke-width="3"/>')

def cider_cauldron():
    steam = ''.join(f'<path d="M{x} -128 Q{x-10} -148 {x} -166 Q{x+10} -184 {x} -200" fill="none" stroke="#f6f2ff" stroke-width="6" stroke-linecap="round" opacity=".6"/>' for x in (-24, 6, 32))
    return (shade_ellipse(80) +
            f'<path d="M-50 0 L-40 -20 M50 0 L40 -20 M0 4 L0 -16" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>'
            f'<path d="M-76 -100 Q-90 -20 0 -14 Q90 -20 76 -100 Z" fill="#2a2430" {SW}/>'
            f'<ellipse cx="0" cy="-104" rx="80" ry="20" fill="#2a2430" {SW}/>'
            f'<ellipse cx="0" cy="-104" rx="66" ry="13" fill="#e8892a" {sw(4)}/>'
            f'<ellipse cx="-20" cy="-106" rx="16" ry="4" fill="#ffc46a"/>'
            f'<path d="M-60 -70 Q-50 -40 -30 -34" fill="none" stroke="#4a4256" stroke-width="5" stroke-linecap="round"/>'
            f'<path d="M30 -110 L66 -160" stroke="#8a5a2e" stroke-width="9" stroke-linecap="round"/><path d="M30 -110 L66 -160" stroke="{INK}" stroke-width="3" opacity=".5"/>'
            + steam)

def jack_o_lantern():
    return shade_ellipse(56) + pumpkin(0, 0, 1.15, face=True, glow=True)

def tombstone():
    return (shade_ellipse(70) +
            f'<path d="M-70 0 Q-60 -12 -40 -8 Q-20 -16 0 -8 Q30 -16 50 -8 Q64 -10 70 0 Z" fill="#3e5a2a" {sw(4)}/>'
            f'<g transform="rotate(-4)"><path d="M-50 -6 L-50 -110 Q-50 -160 0 -162 Q50 -160 50 -110 L50 -6 Z" fill="#8f8a99" {SW}/>'
            f'<path d="M30 -150 Q50 -136 50 -110 L50 -6 L36 -6 L36 -110 Q36 -132 24 -146 Z" fill="#6f6a7a"/>'
            f'<path d="M-50 -6 L-50 -110 Q-50 -160 0 -162 Q50 -160 50 -110 L50 -6 Z" fill="none" {SW}/>'
            f'<text x="-4" y="-96" text-anchor="middle" font-family="Georgia, serif" font-weight="900" font-size="34" fill="#4a4656">RIP</text>'
            f'<path d="M-24 -70 L16 -70 M-20 -54 L8 -54" stroke="#6f6a7a" stroke-width="5" stroke-linecap="round"/>'
            f'<path d="M-50 -40 Q-40 -50 -30 -36 Q-40 -26 -50 -30 Z" fill="#5a7a2a"/>'
            f'<path d="M10 -150 l6 14 l-8 10 l6 12" fill="none" stroke="#4a4656" stroke-width="3"/></g>')

def fog_machine():
    puffs = ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#e6ecf4" opacity=".75"/>' for x, y, r in [(70, -40, 22), (96, -56, 28), (128, -44, 24), (110, -24, 18)])
    return (shade_ellipse(70) + puffs +
            f'<rect x="-60" y="-70" width="110" height="66" rx="8" fill="#3a3f4a" {SW}/>'
            f'<rect x="-60" y="-70" width="110" height="18" rx="6" fill="#4f5664" {sw(4)}/>'
            f'<path d="M50 -48 L76 -48 L76 -32 L50 -32 Z" fill="#8f8a99" {sw(5)}/>'
            f'<circle cx="-36" cy="-30" r="8" fill="#ff2a2a" {sw(3)}/><circle cx="-12" cy="-30" r="8" fill="#9ee34a" {sw(3)}/>'
            f'<path d="M-50 -4 L-50 6 M40 -4 L40 6" stroke="{INK}" stroke-width="6"/>'
            f'<text x="12" y="-24" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="14" fill="#c9ccd4">FOG</text>')

def string_lights():
    cols = ['#fff1b8', '#ff8a5a', '#9ee34a', '#c08aff', '#ff5a7a', '#96d0e3']
    pts = [(-80, -150), (-50, -118), (-20, -132), (10, -112), (40, -128), (70, -110)]
    wire = 'M-84 -158 ' + ' '.join(f'Q{x - 15} {y + 14} {x} {y}' for x, y in pts) + ' L84 -140'
    bulbs = ''.join(f'<g filter="url(#glow)"><ellipse cx="{x}" cy="{y + 14}" rx="8" ry="11" fill="{cols[i]}" {sw(3)}/></g>' for i, (x, y) in enumerate(pts))
    return (shade_ellipse(30, 6) +
            f'<path d="M-84 0 L-84 -170 M84 0 L84 -150" stroke="#6b4a2e" stroke-width="12" stroke-linecap="round"/>'
            f'<path d="M-84 0 L-84 -170 M84 0 L84 -150" stroke="{INK}" stroke-width="3" opacity=".6"/>'
            f'<path d="{wire}" fill="none" stroke="#1c1020" stroke-width="4"/>' + bulbs)

def heat_lamp():
    return (shade_ellipse(50) +
            f'<ellipse cx="0" cy="-6" rx="44" ry="12" fill="#5a5f6a" {SW}/>'
            f'<path d="M-8 -10 L-8 -180 L8 -180 L8 -10 Z" fill="#8f8a99" {sw(5)}/>'
            f'<g filter="url(#glow)"><path d="M-30 -190 L30 -190 L26 -220 L-26 -220 Z" fill="#ff6a2a" {sw(5)}/></g>'
            f'<path d="M-70 -222 Q0 -270 70 -222 Z" fill="#8f8a99" {SW}/>'
            f'<path d="M-24 -200 L24 -200 M-24 -210 L24 -210" stroke="#ffd25a" stroke-width="3"/>')

def generator():
    return (shade_ellipse(84) +
            f'<circle cx="-50" cy="-14" r="16" fill="{INK}"/><circle cx="50" cy="-14" r="16" fill="{INK}"/>'
            f'<circle cx="-50" cy="-14" r="6" fill="#8f8a99"/><circle cx="50" cy="-14" r="6" fill="#8f8a99"/>'
            f'<path d="M-76 -22 L-76 -100 L76 -100 L76 -22 Z" fill="#e3b21e" {SW}/>'
            f'<path d="M-76 -100 L-76 -112 L76 -112 L76 -100" fill="#c0392b" {SW}/>'
            f'<rect x="-56" y="-86" width="70" height="50" rx="6" fill="#3a3f4a" {sw(5)}/>'
            + ''.join(f'<path d="M-50 {y} L8 {y}" stroke="#5a5f6a" stroke-width="4"/>' for y in (-74, -62, -50)) +
            f'<circle cx="44" cy="-62" r="14" fill="#f6e7cf" {sw(4)}/><path d="M44 -62 L52 -70" stroke="{INK}" stroke-width="3"/>'
            f'<path d="M60 -112 L60 -140 L76 -140" fill="none" stroke="#5a5f6a" stroke-width="9" stroke-linecap="round"/>'
            f'<circle cx="86" cy="-150" r="10" fill="#8f8a99" opacity=".6"/><circle cx="100" cy="-170" r="13" fill="#8f8a99" opacity=".4"/>'
            f'<path d="M-10 -34 l8 -14 l-4 0 l6 -12" fill="none" stroke="#e3b21e" stroke-width="3"/>')

def static_shrine():
    noise = ''.join(f'<rect x="{-38 + (i*13)%76}" y="{-124 + (i*7)%52}" width="{6 + i%3*3}" height="3" fill="{["#c9b6d9", "#6b3fa0", "#f6f2ff"][i%3]}"/>' for i in range(26))
    return (shade_ellipse(76) +
            f'<path d="M-60 0 L-50 -40 L50 -40 L60 0 Z" fill="#3a2a48" {SW}/>'
            f'<rect x="-56" y="-142" width="112" height="104" rx="18" fill="#2a2430" {SW}/>'
            f'<rect x="-44" y="-130" width="88" height="66" rx="10" fill="#170b22" {sw(4)}/>' + noise +
            f'<g filter="url(#glow)"><ellipse cx="0" cy="-98" rx="14" ry="10" fill="{PAL["sick"]}" {sw(3)}/><circle cx="0" cy="-98" r="6" fill="{PAL["blood"]}"/><ellipse cx="0" cy="-98" rx="1.6" ry="6" fill="#050207"/></g>'
            f'<path d="M-20 -142 L-40 -176 M20 -142 L40 -176" stroke="{INK}" stroke-width="5" stroke-linecap="round"/>'
            f'<circle cx="-40" cy="-178" r="6" fill="#8f8a99" {sw(3)}/><circle cx="40" cy="-178" r="6" fill="#8f8a99" {sw(3)}/>'
            + ''.join(f'<rect x="{x - 6}" y="-60" width="12" height="22" fill="#f6e7cf" {sw(3)}/><g filter="url(#glow)"><path d="M{x} -62 Q{x - 6} -72 {x} -82 Q{x + 6} -72 {x} -62 Z" fill="#ffd25a"/></g>' for x in (-40, 40)))

BUILDABLES = dict(lawn_chair=lawn_chair, old_couch=old_couch, hay_bale=hay_bale, snack_table=snack_table,
                  cider_cauldron=cider_cauldron, jack_o_lantern=jack_o_lantern, tombstone=tombstone, fog_machine=fog_machine,
                  string_lights=string_lights, heat_lamp=heat_lamp, generator=generator, static_shrine=static_shrine)

# ------------------------------------------------------------------ fire, wood, screen
def fire_pit():
    """A black iron fire bowl on short legs, with cut-outs glowing from the fire inside."""
    legs = ''.join(f'<path d="M{x} -18 L{x + d} 8" stroke="{INK}" stroke-width="12" stroke-linecap="round"/><path d="M{x} -18 L{x + d} 8" stroke="#3a3640" stroke-width="6" stroke-linecap="round"/>'
                   for x, d in [(-62, -14), (62, 14), (0, 0)])
    holes = ''.join(f'<g filter="url(#glow)"><rect x="{x - 4}" y="{-48 + abs(x) * 0.06:.0f}" width="8" height="18" rx="4" fill="#ffb347"/></g>' for x in (-66, -14, 14, 66))
    moons = ''.join(f'<g filter="url(#glow)"><circle cx="{x}" cy="-40" r="7" fill="#ff8a2a"/></g><circle cx="{x + 4}" cy="-42" r="6" fill="#2a2630"/>' for x in (-38, 38))
    logs = (f'<path d="M-50 -58 L40 -78" stroke="{INK}" stroke-width="22" stroke-linecap="round"/><path d="M-50 -58 L40 -78" stroke="#7d4f26" stroke-width="12" stroke-linecap="round"/>'
            f'<path d="M50 -56 L-36 -80" stroke="{INK}" stroke-width="22" stroke-linecap="round"/><path d="M50 -56 L-36 -80" stroke="#8a5a2e" stroke-width="12" stroke-linecap="round"/>')
    return (shade_ellipse(100) + legs +
            f'<ellipse cx="0" cy="-62" rx="96" ry="26" fill="#1c1020"/>'
            f'<ellipse cx="0" cy="-62" rx="84" ry="20" fill="#ff8a2a" opacity=".55"/>' + logs +
            f'<path d="M-96 -62 Q-92 -10 0 -12 Q92 -10 96 -62 Q90 -40 0 -38 Q-90 -40 -96 -62 Z" fill="#2a2630" {SW}/>'
            f'<path d="M-96 -62 Q-92 -10 0 -12 Q92 -10 96 -62" fill="none" {SW}/>'
            + holes + moons +
            f'<path d="M-70 -30 Q0 -20 70 -30" fill="none" stroke="#4a4652" stroke-width="3"/>'
            f'<ellipse cx="0" cy="-62" rx="98" ry="26" fill="none" stroke="#1c1020" stroke-width="10"/>'
            f'<ellipse cx="0" cy="-62" rx="98" ry="26" fill="none" stroke="#56525e" stroke-width="5"/>'
            f'<path d="M-60 -84 Q0 -92 60 -84" fill="none" stroke="#8f8a99" stroke-width="2" opacity=".5"/>')

def flames(frame=0):
    j = [0, 6, -5][frame]
    return (f'<g filter="url(#glow)">'
            f'<path d="M-46 0 Q-60 -60 -24 -96 Q-26 -60 -6 -54 Q-12 -110 {16 + j} -150 Q20 -100 40 -84 Q50 -110 46 -120 Q76 -70 46 0 Z" fill="#ff6a1e" {sw(5)}/>'
            f'<path d="M-26 0 Q-34 -40 -12 -62 Q-8 -40 4 -38 Q2 -76 {20 + j} -100 Q22 -66 34 -54 Q48 -30 30 0 Z" fill="#ffb347"/>'
            f'<path d="M-10 0 Q-14 -24 2 -40 Q6 -24 14 -22 Q24 -10 16 0 Z" fill="#fff1b8"/></g>')

def woodpile():
    logs = ''
    for row, n in enumerate([4, 3, 2]):
        for i in range(n):
            x = (i - (n - 1)/2) * 44; y = -20 - row*34
            logs += (f'<circle cx="{x}" cy="{y}" r="20" fill="#e2b77a" {sw(5)}/><circle cx="{x}" cy="{y}" r="9" fill="none" stroke="#b5864a" stroke-width="3"/>')
    return shade_ellipse(100) + f'<path d="M-100 0 L-100 -40 M100 0 L100 -40" stroke="#6b4a2e" stroke-width="10"/>' + logs + \
        f'<path d="M-104 -100 L104 -100 L96 -118 L-96 -118 Z" fill="#5a4e3e" {sw(5)}/>'

def log_item():
    return (f'<rect x="-40" y="-14" width="80" height="28" rx="12" fill="#a8703c" {SW}/>'
            f'<ellipse cx="40" cy="0" rx="9" ry="14" fill="#e2b77a" {sw(5)}/>')

def screen(width=1600):
    w = width / 2
    return (f'<path d="M{-w - 20} 0 L{-w - 20} -330 M{w + 20} 0 L{w + 20} -330" stroke="#5a4e3e" stroke-width="22" stroke-linecap="round"/>'
            f'<path d="M{-w - 20} 0 L{-w - 20} -330 M{w + 20} 0 L{w + 20} -330" stroke="{INK}" stroke-width="5" opacity=".6"/>'
            f'<path d="M{-w - 30} -330 L{w + 30} -330" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>'
            f'<path d="M{-w} -326 L{w} -326 L{w - 6} -70 Q{w*0.5} -58 0 -66 Q{-w*0.5} -58 {-w + 6} -70 Z" fill="#e8e6f0" {SW}/>'
            + ''.join(f'<circle cx="{x}" cy="-326" r="8" fill="#c9ccd4" {sw(4)}/>' for x in range(int(-w), int(w) + 1, 200)))

def projector():
    return (shade_ellipse(56) +
            f'<path d="M-40 0 L-30 -30 M40 0 L30 -30" stroke="{INK}" stroke-width="7"/>'
            f'<rect x="-54" y="-80" width="100" height="52" rx="10" fill="#3a3f4a" {SW}/>'
            f'<circle cx="-20" cy="-96" r="20" fill="#5a5f6a" {sw(5)}/><circle cx="22" cy="-96" r="20" fill="#5a5f6a" {sw(5)}/>'
            f'<circle cx="-20" cy="-96" r="5" fill="{INK}"/><circle cx="22" cy="-96" r="5" fill="{INK}"/>'
            f'<rect x="-14" y="-70" width="60" height="16" rx="6" fill="#8f8a99" {sw(4)}/>')

# ------------------------------------------------------------------ backgrounds (full 1280x720 frames)
def tree_silhouette(x, y, s, c):
    return (f'<g transform="translate({x} {y}) scale({s})"><path d="M-14 0 L-10 -120 L-60 -200 L-50 -206 L-6 -150 L-4 -240 L-40 -300 L-30 -306 L4 -260 L30 -330 L40 -324 L14 -230 L60 -280 L68 -272 L14 -150 L16 0 Z" fill="{c}"/></g>')

def house_back(x, y, c, roof):
    return (f'<g transform="translate({x} {y})"><path d="M0 0 L0 -150 L130 -230 L260 -150 L260 0 Z" fill="{c}" {sw(5)}/>'
            f'<path d="M-14 -146 L130 -240 L274 -146" fill="none" stroke="{roof}" stroke-width="18" stroke-linejoin="round"/>'
            f'<rect x="40" y="-110" width="50" height="50" fill="#ffd25a" {sw(4)}/><rect x="170" y="-110" width="50" height="50" fill="#3a2a48" {sw(4)}/>'
            f'<path d="M65 -110 L65 -60 M40 -85 L90 -85" stroke="{INK}" stroke-width="4"/></g>')

def bg_culdesac(seed=4, panel=2):
    rnd = random.Random(seed)
    W, H = 1280, 720
    out = [f'<rect width="{W}" height="{H}" fill="#5f8f3e"/>']
    for i in range(0, W, 120):  # mow stripes
        out.append(f'<rect x="{i}" y="0" width="60" height="{H}" fill="#6a9a46" opacity=".6"/>')
    # leaves and grass tufts
    leaf_c = ['#f28a1e', '#c0392b', '#e3b21e', '#a8501e']
    for i in range(90):
        x, y = rnd.uniform(0, 1200), rnd.uniform(130, 700)
        a = rnd.uniform(0, 360)
        out.append(f'<path d="M{x:.0f} {y:.0f} q6 -8 12 0 q-6 8 -12 0 Z" fill="{rnd.choice(leaf_c)}" transform="rotate({a:.0f} {x:.0f} {y:.0f})" opacity=".9"/>')
    for i in range(60):
        x, y = rnd.uniform(0, 1200), rnd.uniform(130, 700)
        out.append(f'<path d="M{x:.0f} {y:.0f} l-4 -12 M{x:.0f} {y:.0f} l0 -15 M{x:.0f} {y:.0f} l5 -11" stroke="#3e6a2a" stroke-width="3" stroke-linecap="round"/>')
    if panel != 2:
        import outings
        out.append(f'<rect x="0" y="70" width="{W}" height="44" fill="#3e6a2a"/>')
        for x in range(-10, W, 46):
            out.append(f'<circle cx="{x}" cy="{100 + rnd.randint(-4, 4)}" r="{28 + rnd.randint(0, 6)}" fill="#4a7a32" {sw(5)}/>')
        out.append(f'<rect x="0" y="660" width="{W}" height="60" fill="#4a4652"/><rect x="0" y="652" width="{W}" height="12" fill="#c9c2b4" {sw(4)}/>')
        out.append(''.join(f'<rect x="{x}" y="688" width="50" height="6" fill="#e8e0a0"/>' for x in range(20, W, 110)))
        return ''.join(out) + outings.culdesac(panel)
    # the cul-de-sac bulb of road in the lower middle, with a sidewalk ring
    out.append(f'<ellipse cx="640" cy="760" rx="380" ry="170" fill="#c9c2b4" {sw(6)}/>')
    out.append(f'<ellipse cx="640" cy="770" rx="340" ry="140" fill="#4a4652" {sw(6)}/>')
    out.append(f'<ellipse cx="640" cy="790" rx="120" ry="50" fill="#5f8f3e" {sw(5)}/>')
    out.append(pumpkin(640, 770, .6, face=True))
    # driveways from the top hedge to the road
    for x in (300, 980):
        out.append(f'<path d="M{x - 40} 110 L{x + 40} 110 L{x + 70 - (x - 640)*0.2} 640 L{x - 70 - (x - 640)*0.2} 640 Z" fill="#b8b0a2" {sw(5)} opacity=".9"/>')
    # top hedge and picket fence, the edge of the neighbors' yards
    out.append(f'<rect x="0" y="70" width="{W}" height="44" fill="#3e6a2a"/>')
    for x in range(-10, W, 46):
        out.append(f'<circle cx="{x}" cy="{100 + rnd.randint(-4, 4)}" r="{28 + rnd.randint(0, 6)}" fill="#4a7a32" {sw(5)}/>')
    # yard decor (scenery only)
    out.append(f'<g transform="translate(120 160) scale(.45)">{tombstone()}</g>')
    out.append(f'<g transform="translate(1120 150) scale(.45)">{tombstone()}</g>')
    out.append(f'<g transform="translate(640 190) scale(.5)"><path d="M-6 0 L-6 -110 M6 0 L6 -110" stroke="{INK}" stroke-width="6"/>'
               f'<rect x="-40" y="-150" width="80" height="44" rx="20" fill="#3f6f8f" {SW}/><path d="M40 -140 L56 -140 L56 -120" fill="none" stroke="#c0392b" stroke-width="8"/></g>')
    # green street sign at the corner, like the hill-town signs up north
    out.append(f'<g transform="translate(860 600)"><path d="M0 0 L0 -120" stroke="#5a5f6a" stroke-width="8"/>'
               f'<rect x="-64" y="-140" width="128" height="30" rx="4" fill="#2f6b3a" {sw(4)}/>'
               f'<text x="0" y="-118" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="18" fill="#f6f2ff">NORTH ST</text></g>')
    # home gate on the right: David's yard, with his mailbox
    out.append(f'<g transform="translate(1186 250)"><path d="M0 0 L0 -50" stroke="#6b4a2e" stroke-width="9"/>'
               f'<path d="M-24 -50 L-24 -76 Q0 -96 24 -76 L24 -50 Z" fill="{INK}" {sw(4)}/>'
               f'<rect x="-20" y="-74" width="40" height="18" rx="3" fill="#f6e7cf"/>'
               f'<text x="0" y="-60" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="15" fill="{INK}">123</text>'
               f'<path d="M24 -70 L34 -70 L34 -84" fill="none" stroke="#c0392b" stroke-width="5"/></g>')
    out.append(f'<rect x="1210" y="70" width="70" height="650" fill="#2b1a3a"/>')
    out.append(f'<rect x="1210" y="70" width="70" height="650" fill="#ff8a1e" opacity=".12"/>')
    for y in range(90, 720, 40):
        out.append(f'<path d="M1214 {y} L1214 {y + 30} L1222 {y + 36} L1230 {y + 30} L1230 {y} Z" fill="#f6e7cf" {sw(4)}/>')
    out.append(f'<rect x="1204" y="330" width="40" height="150" fill="#b8b0a2" {sw(4)}/>')
    out.append(f'<g transform="translate(1248 300) scale(.42)">{jack_o_lantern()}</g><g transform="translate(1248 560) scale(.42)">{jack_o_lantern()}</g>')
    return ''.join(out)

def sky(top, bottom, W=1280, H=720, hid='sky'):
    return (f'<defs><linearGradient id="{hid}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bottom}"/></linearGradient></defs>'
            f'<rect width="{W}" height="{H}" fill="url(#{hid})"/>')

def bg_backyard(night=True, seed=9):
    """The backyard behind the patio, with no deck (the deck is drawn per cell)."""
    rnd = random.Random(seed)
    W, H = 1280, 720
    if night:
        out = [sky('#0d0716', '#2a1640')]
        out += [f'<circle cx="{rnd.uniform(0, W):.0f}" cy="{rnd.uniform(0, 230):.0f}" r="{rnd.choice([1.2, 1.6, 2.2])}" fill="#f6f2ff" opacity="{rnd.uniform(.4, 1):.2f}"/>' for _ in range(90)]
        out.append(f'<g filter="url(#glow)"><circle cx="1130" cy="96" r="46" fill="#f6efd2"/></g><circle cx="1146" cy="86" r="10" fill="#dcd2b0"/><circle cx="1114" cy="110" r="7" fill="#dcd2b0"/>')
        hill, grass, tree, fence = '#1a1228', '#1d2a1c', '#0c0812', '#2a2036'
    else:
        out = [sky('#3a1f5a', '#f28a4a', hid='dusk')]
        out.append(f'<g filter="url(#glow)"><circle cx="1050" cy="250" r="60" fill="#ffd27a"/></g>')
        hill, grass, tree, fence = '#5a2f4a', '#4a5a2e', '#2a1426', '#7a4a3a'
    out.append(f'<path d="M0 260 Q200 200 420 240 Q700 180 960 236 Q1140 200 1280 230 L1280 720 L0 720 Z" fill="{hill}"/>')
    # the statehouse's gold dome peeking over the far hill (the town stays unnamed)
    dome = '#c9a23a' if night else '#f2c14e'
    out.append(f'<g transform="translate(900 252) scale(.6)" opacity="{0.75 if night else 0.95}"><rect x="-46" y="-30" width="92" height="30" fill="{hill}"/>'
               f'<path d="M-30 -30 Q-30 -76 0 -80 Q30 -76 30 -30 Z" fill="{dome}" {sw(3)}/><path d="M0 -80 L0 -96" stroke="{dome}" stroke-width="4"/>'
               f'<circle cx="0" cy="-100" r="5" fill="{dome}"/></g>')
    for x in [40, 180, 340, 860, 1000, 1210]:
        out.append(tree_silhouette(x, 300, rnd.uniform(.7, 1.0), tree))
    out.append(f'<rect x="0" y="270" width="{W}" height="450" fill="{grass}"/>')
    for x in range(0, W, 34):  # back fence
        out.append(f'<path d="M{x} 300 L{x} 246 L{x + 14} 236 L{x + 28} 246 L{x + 28} 300 Z" fill="{fence}" {sw(3)}/>')
    for i in range(70):
        x, y = rnd.uniform(0, W), rnd.uniform(310, 710)
        out.append(f'<path d="M{x:.0f} {y:.0f} l-4 -12 M{x:.0f} {y:.0f} l0 -15 M{x:.0f} {y:.0f} l5 -11" stroke="{"#2e3e2a" if night else "#6a7a3e"}" stroke-width="3" stroke-linecap="round"/>')
    return ''.join(out)

def deck_tile(variant=0):
    """One 200x200 patio cell of flagstone pavers, seen from a slight tilt."""
    r = random.Random(11 + variant)
    grout = '#2a2630'
    tones = [['#8f8a99', '#9a948f', '#857f8c', '#a39c95'], ['#948e88', '#8a8592', '#a09a94', '#7f7a86']][variant % 2]
    # three bands of stones with jittered splits, so the cells read as random flagstone
    y1, y2 = 62 + r.randint(-10, 10), 132 + r.randint(-10, 10)
    sy = y1
    cells = []
    for (top, bot, n) in [(0, y1, 2 + variant), (y1, y2, 3 - variant), (y2, 200, 2)]:
        xs = [0] + sorted(r.randint(30, 170) for _ in range(n - 1)) + [200]
        if n == 3:
            xs = [0, 60 + r.randint(-12, 12), 135 + r.randint(-12, 12), 200]
        elif n == 2:
            xs = [0, 100 + r.randint(-30, 30), 200]
        cells += [(xs[i], top, xs[i + 1], bot) for i in range(len(xs) - 1)]
    out = f'<rect x="0" y="0" width="200" height="200" fill="{grout}"/>'
    for i, (x0, y0, x1, y1) in enumerate(cells):
        g = 7
        j = lambda: r.randint(-4, 4)
        pts = [(x0 + g + j(), y0 + g + j()), ((x0 + x1) / 2 + j(), y0 + g + j() - 2), (x1 - g + j(), y0 + g + j()),
               (x1 - g + j(), (y0 + y1) / 2 + j()), (x1 - g + j(), y1 - g + j()), ((x0 + x1) / 2 + j(), y1 - g + j() + 2),
               (x0 + g + j(), y1 - g + j()), (x0 + g + j() - 2, (y0 + y1) / 2 + j())]
        d = 'M' + ' L'.join(f'{px:.0f} {py:.0f}' for px, py in pts) + ' Z'
        out += f'<path d="{d}" fill="{tones[r.randint(0, 3)]}" {sw(3, "#1c1020")}/>'
        # a lighter top edge and a few speckles so it reads as stone
        out += f'<path d="M{pts[0][0]:.0f} {pts[0][1] + 4:.0f} L{pts[2][0]:.0f} {pts[2][1] + 4:.0f}" stroke="#c9c3cc" stroke-width="3" opacity=".45"/>'
        for _ in range(3):
            cx, cy = r.uniform(x0 + 12, x1 - 12), r.uniform(y0 + 12, y1 - 12)
            out += f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r.uniform(1.5, 3.5):.1f}" fill="#6f6a7a" opacity=".6"/>'
        if r.random() < 0.5:
            cx, cy = r.uniform(x0 + 12, max(x0 + 13, x1 - 34)), r.uniform(y0 + 12, max(y0 + 13, y1 - 12))
            out += f'<path d="M{cx:.0f} {cy:.0f} l10 6 l8 -4 l12 8" fill="none" stroke="#5f5a68" stroke-width="2"/>'
    # moss in the grout now and then
    for _ in range(3):
        out += f'<circle cx="{r.uniform(0, 200):.0f}" cy="{r.choice([sy, r.uniform(0, 200)]):.0f}" r="{r.uniform(3, 6):.0f}" fill="#4a6a2a" opacity=".7"/>'
    return out
