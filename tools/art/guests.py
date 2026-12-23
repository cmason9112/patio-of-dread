"""Layered guest characters in the same puppet style as David."""
from style import SW, INK, PAL, svg

def sw(w=6, c=INK):
    return f'stroke="{c}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'


SKIN = {'light': ('#f3c9a0', '#d99f78'), 'fair': ('#f6d2b4', '#dcab8a'), 'tan': ('#e8b48a', '#c98c63')}
GENRE = {'Family': '#96d0e3', 'Slasher': '#ff6a3d', 'Comedy': '#9ee34a', 'Classic': '#f6e7cf'}

PATTERNS = '''<defs>
<pattern id="chk_green" width="14" height="14" patternUnits="userSpaceOnUse"><rect width="14" height="14" fill="#e9edd8"/><rect width="14" height="5" fill="#9aae6a" opacity=".7"/><rect width="5" height="14" fill="#9aae6a" opacity=".7"/></pattern>
<pattern id="chk_blue" width="16" height="16" patternUnits="userSpaceOnUse"><rect width="16" height="16" fill="#8fbfd6"/><rect width="16" height="5" fill="#3f6f8f" opacity=".6"/><rect width="5" height="16" fill="#3f6f8f" opacity=".6"/></pattern>
<linearGradient id="tort" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#e4572e"/><stop offset=".3" stop-color="#5a3a2a"/><stop offset=".6" stop-color="#2f7f9a"/><stop offset="1" stop-color="#c33b5a"/></linearGradient>
</defs>'''

# ---------------- hair ----------------
def hair_back(style, c, sh):
    if style == 'long':
        end = -96
    elif style == 'shoulder':
        end = -126
    elif style == 'bob':
        end = -158
    else:
        return ''
    waves = ''.join(f'Q{-100 + i*25 + 12} {end + (14 if i % 2 else -2)} {-100 + (i+1)*25} {end} ' for i in range(8))
    return (f'<path d="M-90 -232 Q-108 -180 -100 {end} {waves}Q108 -180 90 -232 Q60 -302 0 -302 Q-60 -302 -90 -232 Z" fill="{sh}" {SW}/>')

def hair_front(style, c, sh, hi, g=None):
    g = g or {}
    if style in ('short', 'gray_sides'):
        out = (f'<path d="M-78 -206 Q-88 -262 -50 -286 Q0 -310 52 -286 Q88 -262 78 -206 Q72 -238 46 -246 L36 -236 Q18 -250 -2 -246 L-12 -236 Q-34 -250 -54 -240 Q-72 -230 -78 -206 Z" fill="{c}" {SW}/>'
               f'<path d="M-40 -278 Q0 -294 40 -280" fill="none" stroke="{hi}" stroke-width="6" stroke-linecap="round"/>')
        if style == 'gray_sides':
            out += (f'<path d="M-78 -206 Q-82 -226 -72 -238 Q-66 -222 -68 -200 Z" fill="#c9c6cf" {sw(4)}/>'
                    f'<path d="M78 -206 Q82 -226 72 -238 Q66 -222 68 -200 Z" fill="#c9c6cf" {sw(4)}/>')
        return out
    if style == 'messy':
        return (f'<path d="M-78 -206 Q-90 -264 -50 -288 L-40 -306 L-24 -292 Q0 -316 22 -296 L40 -310 L48 -288 Q88 -262 78 -206 Q72 -238 46 -246 L36 -234 Q18 -250 -2 -246 L-14 -234 Q-34 -250 -54 -240 Q-72 -230 -78 -206 Z" fill="{c}" {SW}/>'
                f'<path d="M-36 -280 Q0 -296 36 -282" fill="none" stroke="{hi}" stroke-width="6" stroke-linecap="round"/>')
    if style == 'shaggy':
        return (f'<path d="M-92 -168 Q-104 -200 -94 -238 Q-90 -290 -40 -302 Q0 -318 46 -300 Q94 -286 96 -238 Q106 -200 92 -168 Q86 -182 80 -170 Q74 -188 76 -208 Q66 -240 40 -246 Q22 -236 6 -250 Q-18 -236 -40 -246 Q-66 -240 -76 -208 Q-74 -188 -80 -170 Q-86 -182 -92 -168 Z" fill="{c}" {SW}/>'
                f'<path d="M-60 -280 Q-30 -296 0 -290 M20 -296 Q56 -294 74 -262 M-82 -230 Q-88 -204 -84 -184 M84 -230 Q90 -204 86 -184" fill="none" stroke="{sh}" stroke-width="5" stroke-linecap="round"/>'
                f'<path d="M-30 -294 Q0 -304 30 -298" fill="none" stroke="{hi}" stroke-width="6" stroke-linecap="round"/>')
    if style in ('long', 'shoulder'):
        return (f'<path d="M-86 -196 Q-94 -270 -40 -296 Q0 -308 40 -296 Q94 -270 86 -196 Q80 -232 58 -252 Q30 -264 6 -270 Q0 -262 -6 -270 Q-30 -264 -58 -252 Q-80 -232 -86 -196 Z" fill="{c}" {SW}/>'
                f'<path d="M-40 -284 Q-60 -270 -72 -244 M40 -284 Q60 -270 72 -244" fill="none" stroke="{sh}" stroke-width="5" stroke-linecap="round"/>'
                f'<path d="M-30 -294 Q-14 -300 -4 -298 M8 -298 Q20 -300 34 -292" fill="none" stroke="{hi}" stroke-width="6" stroke-linecap="round"/>')
    if style == 'bob':  # side-swept fringe
        return (f'<path d="M-86 -196 Q-96 -262 -58 -290 Q-20 -314 24 -306 Q76 -298 90 -256 Q98 -224 86 -196 Q80 -224 64 -240 Q40 -256 0 -254 Q-30 -250 -52 -232 Q-66 -220 -72 -204 Q-78 -200 -86 -196 Z" fill="{c}" {SW}/>'
                f'<path d="M50 -290 Q10 -280 -40 -258 M70 -270 Q30 -262 -10 -248" fill="none" stroke="{sh}" stroke-width="5" stroke-linecap="round"/>'
                f'<path d="M-30 -294 Q0 -304 30 -298" fill="none" stroke="{hi}" stroke-width="6" stroke-linecap="round"/>')
    if style in ('cap', 'beanie'):
        sides = (f'<path d="M-78 -206 Q-84 -236 -70 -246 L70 -246 Q84 -236 78 -206 Q72 -222 62 -226 L-62 -226 Q-72 -222 -78 -206 Z" fill="{c}" {SW}/>')
        if g.get('gray_sides'):
            sides += (f'<path d="M-78 -206 Q-80 -222 -72 -232 L-64 -226 Q-70 -218 -70 -204 Z" fill="#c9c6cf" {sw(3)}/>'
                      f'<path d="M78 -206 Q80 -222 72 -232 L64 -226 Q70 -218 70 -204 Z" fill="#c9c6cf" {sw(3)}/>')
        hc = g.get('hat', '#4a4c55'); hd = g.get('hat_dark', '#33353d')
        if style == 'beanie':
            return (sides + f'<path d="M-84 -224 Q-86 -310 0 -314 Q86 -310 84 -224 Z" fill="{hc}" {SW}/>'
                    + ''.join(f'<path d="M{x} -232 Q{x*0.9} -280 {x*0.5} -304" fill="none" stroke="{hd}" stroke-width="3.5"/>' for x in (-60, -36, -12, 12, 36, 60))
                    + f'<path d="M-88 -246 Q0 -262 88 -246 L86 -218 Q0 -232 -86 -218 Z" fill="{hd}" {SW}/>')
        logo = ''
        if g.get('logo'):
            logo = (f'<text x="0" y="-252" text-anchor="middle" font-family="Georgia, serif" font-weight="900" font-size="38" '
                    f'fill="{g.get("logo_color", "#f6e7cf")}" stroke="{INK}" stroke-width="2">{g["logo"]}</text>')
        return (sides + f'<path d="M-82 -232 Q-80 -304 0 -308 Q80 -304 82 -232 Z" fill="{hc}" {SW}/>'
                f'<path d="M-44 -296 Q-30 -260 -34 -236 M44 -296 Q30 -260 34 -236" fill="none" stroke="{hd}" stroke-width="4"/>'
                f'<circle cx="0" cy="-306" r="7" fill="{hc}" {sw(4)}/>' + logo +
                f'<path d="M-84 -234 Q0 -252 84 -234 Q74 -208 0 -210 Q-74 -208 -84 -234 Z" fill="{hd}" {SW}/>')
    return ''

# ---------------- beards ----------------
def jaw_beard(fill, mus, flecks='', low=-128):
    return (f'<path d="M-78 -214 Q-82 -150 0 {low} Q82 -150 78 -214 L70 -212 Q66 -178 42 -164 Q26 -158 22 -170 Q0 -162 -22 -170 Q-26 -158 -42 -164 Q-66 -178 -70 -212 Z" fill="{fill}" {sw(3.5)}/>'
            + flecks +
            f'<path d="M-28 -182 Q0 -194 28 -182 Q20 -176 0 -179 Q-20 -176 -28 -182 Z" fill="{mus}" {sw(3)}/>')

def beard(kind):
    if kind == 'chris':  # salt-and-pepper, trimmed, gray mostly at the chin
        fl = (f'<path d="M-24 -142 Q0 -126 24 -142 Q14 -130 0 -124 Q-14 -130 -24 -142 Z" fill="#b9b5ae"/>'
              + ''.join(f'<circle cx="{x}" cy="{y}" r="2.4" fill="#cfcac3"/>' for x, y in [(-54, -168), (-40, -156), (50, -166), (38, -154), (-62, -186), (62, -186)]))
        return jaw_beard('#5f544c', '#4a3c32', fl, low=-118)
    if kind == 'short_blond':
        return jaw_beard('#d2ad5e', '#b8913f', low=-136)
    if kind == 'short_pepper':
        fl = ''.join(f'<circle cx="{x}" cy="{y}" r="2.3" fill="#d2cfca"/>' for x, y in [(-56, -170), (-36, -156), (-12, -146), (14, -148), (38, -158), (58, -172), (0, -140)])
        return jaw_beard('#5e5a58', '#4a4442', fl, low=-134)
    return ''

# ---------------- faces ----------------
def gface(mouth='smile', eyes='round', brow='#3a2a20', lashes=False):
    if eyes == 'angry':
        e = (f'<ellipse cx="-27" cy="-204" rx="11" ry="11" fill="{INK}"/><ellipse cx="27" cy="-204" rx="11" ry="11" fill="{INK}"/>'
             f'<circle cx="-24" cy="-207" r="3" fill="#fff"/><circle cx="30" cy="-207" r="3" fill="#fff"/>')
        if lashes:
            e += f'<path d="M-38 -212 l-8 -5 M38 -212 l8 -5" {sw(3.5)}/>'
        b = f'<path d="M-44 -230 L-12 -218 M12 -218 L44 -230" fill="none" stroke="{brow}" stroke-width="7" stroke-linecap="round"/>'
        m = f'<path d="M-20 -170 Q0 -186 20 -170" fill="none" {sw(6)}/>'
        cheeks = f'<ellipse cx="-48" cy="-184" rx="11" ry="7" fill="#e0505a" opacity=".55"/><ellipse cx="48" cy="-184" rx="11" ry="7" fill="#e0505a" opacity=".55"/>'
        return cheeks + e + b + m
    if eyes == 'calm':
        e = (f'<ellipse cx="-27" cy="-204" rx="11" ry="12" fill="{INK}"/><ellipse cx="27" cy="-204" rx="11" ry="12" fill="{INK}"/>'
             f'<circle cx="-23" cy="-207" r="3.5" fill="#fff"/><circle cx="31" cy="-207" r="3.5" fill="#fff"/>'
             f'<path d="M-40 -210 Q-27 -218 -14 -210 M14 -210 Q27 -218 40 -210" fill="none" {sw(5)}/>')
    else:
        e = (f'<ellipse cx="-27" cy="-206" rx="11" ry="15" fill="{INK}"/><ellipse cx="27" cy="-206" rx="11" ry="15" fill="{INK}"/>'
             '<circle cx="-23" cy="-212" r="4" fill="#fff"/><circle cx="31" cy="-212" r="4" fill="#fff"/>')
    if lashes:
        e += f'<path d="M-38 -216 l-8 -6 M-34 -220 l-5 -8 M38 -216 l8 -6 M34 -220 l5 -8" {sw(3.5)}/>'
    b = f'<path d="M-42 -234 Q-28 -242 -14 -235 M14 -235 Q28 -242 42 -234" fill="none" stroke="{brow}" stroke-width="6" stroke-linecap="round"/>'
    if mouth == 'grin':
        m = (f'<path d="M-28 -182 Q0 -150 28 -182 Z" fill="#7a1e2c" {sw(5)}/>'
             f'<path d="M-25 -180 Q0 -172 25 -180 L22 -173 Q0 -166 -22 -173 Z" fill="#fff"/>')
    elif mouth == 'calm':
        m = f'<path d="M-14 -176 Q4 -168 18 -180" fill="none" {sw(5)}/>'
    else:
        m = (f'<path d="M-20 -180 Q0 -158 20 -180 Z" fill="#7a1e2c" {sw(5)}/>'
             '<path d="M-9 -170 Q0 -163 9 -170 Q0 -174 -9 -170Z" fill="#e0606a"/>')
    cheeks = f'<ellipse cx="-48" cy="-184" rx="11" ry="7" fill="{PAL["blush"]}" opacity=".65"/><ellipse cx="48" cy="-184" rx="11" ry="7" fill="{PAL["blush"]}" opacity=".65"/>'
    return cheeks + e + b + m

# ---------------- outfits ----------------
def torso(kind, c, c2):
    base = f'<path d="M-44 -132 Q-52 -90 -42 -56 L42 -56 Q52 -90 44 -132 Q0 -146 -44 -132 Z" fill="{c}" {SW}/>'
    shade = f'<path d="M-46 -76 Q0 -68 46 -76 L42 -59 L-42 -59 Z" fill="#000" opacity=".18"/>'
    if kind == 'hoodie':
        return (base + shade + f'<path d="M-42 -136 Q0 -114 42 -136 Q30 -152 0 -150 Q-30 -152 -42 -136 Z" fill="{c2}" {sw(5)}/>'
                f'<path d="M-26 -90 L26 -90 L32 -64 L-32 -64 Z" fill="{c2}" {sw(4)}/>'
                f'<path d="M-10 -126 L-12 -100 M10 -126 L12 -100" stroke="#d9d4cc" stroke-width="4" stroke-linecap="round"/>')
    if kind == 'tshirt':
        return base + shade + f'<path d="M-18 -140 Q0 -124 18 -140" fill="none" {sw(5)}/>'
    if kind == 'quarterzip':
        return (base + shade + f'<path d="M-14 -140 L0 -122 L14 -140 Z" fill="#f2f2f2" {sw(4)}/>'
                f'<path d="M-30 -142 L-22 -124 L0 -120 L22 -124 L30 -142 Q0 -150 -30 -142 Z" fill="{c}" {sw(5)}/>'
                f'<path d="M0 -122 L0 -96" stroke="{INK}" stroke-width="4"/><rect x="-4" y="-104" width="8" height="12" rx="2" fill="#c9ccd4" {sw(3)}/>')
    if kind == 'collared':
        return (base + shade + f'<path d="M-12 -140 L0 -118 L12 -140 Z" fill="{c2}" {sw(4)}/>'
                f'<path d="M-30 -142 L-10 -138 L0 -118 L-22 -124 Z M30 -142 L10 -138 L0 -118 L22 -124 Z" fill="{c}" {sw(4)}/>'
                + ''.join(f'<circle cx="0" cy="{y}" r="3" fill="#f4efe6" {sw(2)}/>' for y in (-104, -86, -68)))
    if kind == 'sweater':
        return (base + shade + f'<path d="M-20 -140 Q0 -124 20 -140" fill="none" {sw(5)}/>'
                f'<path d="M-43 -70 L43 -70 L42 -56 L-42 -56 Z" fill="{c2}" {sw(4)}/>'
                + ''.join(f'<path d="M{x} -69 L{x} -58" stroke="{INK}" stroke-width="2" opacity=".5"/>' for x in range(-36, 40, 8)))
    return base

def arms(kind, c, skin, flip_r=False):
    short = kind == 'tshirt'
    fl = f'fill="{c}"'
    if short:
        al = (f'<path d="M-40 -126 Q-64 -110 -66 -86 L-50 -82 Q-48 -102 -34 -108 Z" fill="{skin}" {SW}/>'
              f'<path d="M-40 -128 Q-58 -118 -62 -104 L-46 -100 Q-44 -112 -34 -114 Z" {fl} {SW}/>')
        ar = (f'<path d="M40 -126 Q62 -116 70 -96 L56 -88 Q50 -102 34 -108 Z" fill="{skin}" {SW}/>'
              f'<path d="M40 -128 Q58 -120 64 -106 L50 -100 Q46 -112 34 -114 Z" {fl} {SW}/>')
    else:
        al = f'<path d="M-40 -126 Q-64 -110 -66 -86 L-50 -82 Q-48 -102 -34 -108 Z" {fl} {SW}/>'
        ar = f'<path d="M40 -126 Q62 -116 70 -96 L56 -88 Q50 -102 34 -108 Z" {fl} {SW}/>'
    hl = f'<circle cx="-60" cy="-76" r="13" fill="{skin}" {SW}/>'
    hr = f'<circle cx="66" cy="-88" r="13" fill="{skin}" {SW}/>'
    return al + hl, ar, hr

# ---------------- props ----------------
def prop(kind):
    if kind == 'bat':
        return (f'<path d="M60 -84 L72 -92 L132 -262 Q138 -282 122 -284 Q106 -284 104 -264 Z" fill="#c8955a" {SW}/>'
                f'<path d="M112 -250 Q118 -270 126 -272" fill="none" stroke="#e8c08a" stroke-width="5" stroke-linecap="round"/>'
                f'<ellipse cx="62" cy="-80" rx="12" ry="7" fill="#8a5a2e" {sw(4)}/>', 'behind')
    if kind == 'soccer':
        pent = lambda x, y, r: 'M' + ' L'.join(f'{x + r*__import__("math").cos(a):.1f} {y + r*__import__("math").sin(a):.1f}' for a in [(-90 + 72*i) * 3.14159/180 for i in range(5)]) + 'Z'
        return (f'<circle cx="-78" cy="-50" r="30" fill="#f7f4ee" {SW}/>'
                f'<path d="{pent(-78, -50, 11)}" fill="{INK}"/>'
                f'<path d="{pent(-104, -58, 7)} {pent(-60, -76, 7)} {pent(-56, -32, 7)} {pent(-94, -26, 7)}" fill="{INK}"/>', 'front')
    if kind == 'torch':
        return (f'<path d="M62 -86 L70 -92 L124 -214 L116 -218 Z" fill="#8a5a2e" {sw(5)}/>'
                f'<ellipse cx="121" cy="-222" rx="13" ry="10" fill="#f6efe2" {sw(4)}/>'
                f'<g filter="url(#glow)"><path d="M121 -234 Q100 -260 116 -292 Q118 -270 132 -266 Q140 -250 121 -234 Z" fill="#ff8a1e" {sw(4)}/>'
                f'<path d="M121 -238 Q112 -254 120 -270 Q124 -256 130 -252 Q132 -244 121 -238 Z" fill="#ffe066"/></g>', 'behind')
    if kind == 'phone':
        return (f'<g transform="rotate(-12 -62 -96)"><rect x="-76" y="-130" width="30" height="50" rx="6" fill="{INK}" {sw(4)}/>'
                f'<rect x="-71" y="-124" width="20" height="34" rx="3" fill="#96d0e3"/></g>', 'front')
    if kind == 'lantern':
        return (f'<path d="M66 -86 L70 -120" stroke="{INK}" stroke-width="5"/>'
                f'<path d="M56 -120 Q70 -138 84 -120" fill="none" stroke="{INK}" stroke-width="5"/>'
                f'<rect x="50" y="-120" width="40" height="52" rx="8" fill="#3a3a40" {sw(4)}/>'
                f'<g filter="url(#glow)"><rect x="57" y="-112" width="26" height="36" rx="5" fill="#ffd36a"/></g>'
                f'<path d="M50 -94 L90 -94" stroke="{INK}" stroke-width="3"/>', 'behind')
    if kind == 'medal':
        return (f'<path d="M-30 -136 L0 -96 L30 -136" fill="none" stroke="#2f4fd8" stroke-width="9" stroke-linejoin="round"/>'
                f'<circle cx="0" cy="-90" r="12" fill="#e8c14a" {sw(4)}/><circle cx="0" cy="-90" r="5" fill="#c79a2a"/>', 'chest')
    return ('', 'front')

def earrings():
    return (f'<circle cx="-80" cy="-176" r="10" fill="none" stroke="#e1b64a" stroke-width="4"/>'
            f'<circle cx="80" cy="-176" r="10" fill="none" stroke="#e1b64a" stroke-width="4"/>')

def glasses():
    return (f'<rect x="-48" y="-222" width="40" height="30" rx="10" fill="#ffffff" fill-opacity=".15" stroke="url(#tort)" stroke-width="6"/>'
            f'<rect x="8" y="-222" width="40" height="30" rx="10" fill="#ffffff" fill-opacity=".15" stroke="url(#tort)" stroke-width="6"/>'
            f'<path d="M-8 -210 Q0 -216 8 -210" fill="none" stroke="#5a3a2a" stroke-width="5"/>')

def hood_back(c):
    return f'<path d="M-100 -200 Q-104 -300 0 -310 Q104 -300 100 -200 Q96 -150 60 -130 L-60 -130 Q-96 -150 -100 -200 Z" fill="{c}" {SW}/>'

def hood_front(c, c2):
    ring = ('M-100 -206 Q-102 -300 0 -310 Q102 -300 100 -206 Q98 -150 0 -132 Q-98 -150 -100 -206 Z '
            'M-72 -208 Q-74 -272 0 -278 Q74 -272 72 -208 Q70 -152 0 -146 Q-70 -152 -72 -208 Z')
    return (f'<path d="{ring}" fill="{c}" fill-rule="evenodd" {SW}/>'
            f'<path d="M-72 -208 Q-74 -272 0 -278 Q74 -272 72 -208" fill="none" stroke="{c2}" stroke-width="5" transform="translate(0 -5) scale(1.06 1.03)"/>')

# ---------------- assembly ----------------
def guest(g):
    skin, skin_sh = SKIN[g.get('skin', 'light')]
    L = g.get('tall', 0); w = g.get('wide', 1.0)
    hc, hs, hh = g['hair']
    pants = g.get('pants', PAL['pants'])
    parts = {}
    parts['leg_l'] = (f'<path d="M-30 {-62 - L} L-28 -16 L-10 -16 L-8 {-62 - L} Z" fill="{pants}" {SW}/>'
                      f'<path d="M-30 -10 Q-46 -10 -44 2 Q-30 8 -6 4 Q-4 -12 -14 -16 Z" fill="{g.get("shoe", PAL["shoe"])}" {SW}/>')
    parts['leg_r'] = (f'<path d="M8 {-62 - L} L10 -16 L28 -16 L30 {-62 - L} Z" fill="{pants}" {SW}/><path d="M8 {-62 - L} L10 -16 L28 -16 L30 {-62 - L} Z" fill="#000" opacity=".15"/>'
                      f'<path d="M30 -10 Q46 -10 44 2 Q30 8 6 4 Q4 -12 14 -16 Z" fill="{g.get("shoe", PAL["shoe"])}" {SW}/>')
    if g.get('shorts'):
        sc = g['shorts']
        parts['leg_l'] = (f'<path d="M-28 {-62 - L} L-26 -16 L-12 -16 L-10 {-62 - L} Z" fill="{skin}" {SW}/>'
                          f'<path d="M-34 {-64 - L} L-34 {-28 - L} L-6 {-28 - L} L-4 {-64 - L} Z" fill="{sc}" {SW}/>'
                          f'<path d="M-26 -22 L-12 -22" stroke="#fff" stroke-width="5"/>'
                          f'<path d="M-30 -10 Q-46 -10 -44 2 Q-30 8 -6 4 Q-4 -12 -14 -16 Z" fill="{g["shoe"]}" {SW}/><path d="M-42 0 Q-26 6 -8 2" stroke="#fff" stroke-width="4" fill="none"/>')
        parts['leg_r'] = (f'<path d="M10 {-62 - L} L12 -16 L26 -16 L28 {-62 - L} Z" fill="{skin}" {SW}/>'
                          f'<path d="M4 {-64 - L} L6 {-28 - L} L34 {-28 - L} L34 {-64 - L} Z" fill="{sc}" {SW}/>'
                          f'<path d="M12 -22 L26 -22" stroke="#fff" stroke-width="5"/>'
                          f'<path d="M30 -10 Q46 -10 44 2 Q30 8 6 4 Q4 -12 14 -16 Z" fill="{g["shoe"]}" {SW}/><path d="M42 0 Q26 6 8 2" stroke="#fff" stroke-width="4" fill="none"/>')
    al, ar, hr = arms(g['outfit'], g['c'], skin)
    pr, where = prop(g.get('prop', ''))
    up = []
    up.append(f'<g id="hair_back">{hair_back(g["hair_style"], hc, hs)}</g>')
    hoodb = f'<g id="hood_back">{hood_back(g["c"])}</g>' if g.get('hood') else ''
    up.append(f'<g id="arm_l">{al}</g>')
    up.append(f'<g id="torso">{torso(g["outfit"], g["c"], g.get("c2", g["c"]))}</g>')
    if g.get('bib'):
        up.append(f'<g id="bib"><rect x="-24" y="-112" width="48" height="34" rx="4" fill="#f7f4ee" {sw(4)}/>'
                  f'<circle cx="-18" cy="-106" r="2" fill="{INK}"/><circle cx="18" cy="-106" r="2" fill="{INK}"/>'
                  f'<text x="0" y="-86" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="20" fill="{INK}">{g["bib"]}</text></g>')
    if where == 'chest':
        up.append(f'<g id="prop">{pr}</g>')
    if where == 'behind':
        up.append(f'<g id="prop">{pr}</g>')
    up.append(f'<g id="arm_r">{ar}{hr}</g>')
    if where == 'front':
        up.append(f'<g id="prop">{pr}</g>')
    head = [f'<ellipse cx="-76" cy="-200" rx="13" ry="17" fill="{skin_sh}" {SW}/><ellipse cx="76" cy="-200" rx="13" ry="17" fill="{skin_sh}" {SW}/>',
            f'<path d="M-76 -205 Q-78 -276 0 -280 Q78 -276 76 -205 Q74 -144 0 -140 Q-74 -144 -76 -205 Z" fill="{skin}" {SW}/>'
            f'<path d="M-70 -180 Q-40 -150 0 -148 Q40 -150 70 -180 Q66 -146 0 -142 Q-66 -146 -70 -180Z" fill="{skin_sh}" opacity=".6"/>']
    if g.get('earrings'):
        head.append(earrings())
    head.append(beard(g.get('beard', '')))
    head.append(gface(g.get('mouth', 'smile'), g.get('eyes', 'round'), g.get('brow', hs), g.get('lashes', False)))
    if g.get('glasses'):
        head.append(glasses())
    head.append(hair_front(g['hair_style'], hc, hs, hh, g))
    if g.get('headband'):
        head.append(f'<path d="M-80 -240 Q0 -262 80 -240 L80 -224 Q0 -246 -80 -224 Z" fill="{g["headband"]}" {sw(4)}/>')
    if g.get('hood'):
        head.append(hood_front(g['c'], g.get('c2', g['c'])))
    upper = (f'<g transform="translate(0 {-L})">{hoodb}<g transform="scale({w} 1)">{"".join(up)}</g>'
             f'<g id="head">{"".join(head)}</g></g>')
    return f'<g id="leg_l">{parts["leg_l"]}</g><g id="leg_r">{parts["leg_r"]}</g>{upper}'

KAREN = dict(n='Karen', genre='Classic', hair_style='bob', hair=('#e6c57c', '#b8904a', '#f6e2a8'), outfit='quarterzip', c='#d24a8a', eyes='angry', lashes=True, brow='#9c7c46', earrings=True, prop='phone', pants='#3a3a44')

# Black Matt, the Cul-de-sac boss: a lanky teen in a blue hoodie and black sweatpants
MATT = dict(n='Matt', genre='Slasher', hood=True, hair_style='shaggy', hair=('#a2734a', '#76502e', '#c89a6a'), outfit='hoodie', c='#2f5fb8', c2='#22468a', pants='#1c1c22', shoe='#2a2a30', eyes='calm', mouth='calm', brow='#76502e', tall=24, wide=0.92, skin='fair')

BLOND = ('#e6c57c', '#b8904a', '#f6e2a8')
GUESTS = [
    dict(n='Terry', genre='Family', hair_style='bob', hair=('#cfccd4', '#9e9aa8', '#eeedf2'), outfit='sweater', c='#e8552a', c2='#b83c1a', lashes=True, brow='#8a8694', tall=-6, note='Often with Gary'),
    dict(n='Gary', genre='Slasher', hair_style='beanie', hat='#3f6f8f', hat_dark='#2c5069', hair=('#e3c06a', '#b38f3e', '#f5e0a0'), beard='short_blond', outfit='collared', c='url(#chk_blue)', c2='#f4efe6', tall=44, wide=1.14, brow='#a9853c', pants='#5a4e3e', note='Tall · often with Terry'),
    dict(n='Jesse', genre='Comedy', hair_style='cap', hat='#6b1a2a', hat_dark='#4a0f1c', logo='E', gray_sides=True, hair=('#3d3330', '#251d1a', '#6a5e58'), beard='short_pepper', outfit='quarterzip', c='#8d8d92', mouth='grin', brow='#251d1a', pants='#262a3a'),
    dict(n='Chris', genre='Classic', hair_style='cap', hair=('#4a3628', '#2e2018', '#6a5040'), beard='chris', outfit='hoodie', c='#26262c', c2='#1a1a1f', eyes='calm', mouth='calm', brow='#4a3628', wide=1.1, pants='#3a3a44'),
    dict(n='James', genre='Family', hair_style='short', hair=('#7a4a2e', '#55311d', '#a06a44'), outfit='hoodie', c='#7fd13a', c2='#5fae22', hood=True, prop='soccer'),
    dict(n='Asa', genre='Slasher', hair_style='messy', hair=('#3a2a22', '#22170f', '#5c463a'), outfit='tshirt', c='#2f6b3a', tall=34, mouth='grin', shorts='#1e2a4a', shoe='#ff5a2a', headband='#ff5a2a', bib='31', note='Tall · Runner'),
    dict(n='Katie', genre='Comedy', hair_style='shoulder', hair=('#5a3a28', '#3e2618', '#80583e'), outfit='collared', c='#f7d9d6', c2='#f7d9d6', glasses=True, earrings=True, lashes=True, tall=30, brow='#3e2618'),
    dict(n='Jackson', genre='Classic', hair_style='shaggy', hair=('#a87a4e', '#7a5530', '#cfa577'), outfit='hoodie', c='#23305a', c2='#18213f', hood=True, eyes='calm', mouth='calm', prop='bat', pants='#1f1f26', skin='fair', tall=10),
    dict(n='Ellen', genre='Family', hair_style='long', hair=('#b08658', '#86623a', '#d4ae80'), outfit='sweater', c='#f28a1e', c2='#c4621a', lashes=True, prop='torch', note='Firebug'),
    dict(n='Jill', genre='Slasher', hair_style='shoulder', hair=('#c9a46a', '#9c7c46', '#e4c792'), outfit='tshirt', c='#7fd13a', lashes=True),
    dict(n='Phillip', genre='Comedy', hair_style='short', hair=('#e6c57c', '#b8904a', '#f6e2a8'), outfit='tshirt', c='#9a1424', brow='#a07a3a'),
    dict(n='Peter', genre='Classic', hair_style='messy', hair=('#6a4a30', '#46301c', '#8e6a4a'), outfit='collared', c='url(#chk_green)', c2='#ffffff', mouth='grin', skin='tan', pants='#4a4a52'),
]

