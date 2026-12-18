"""Shared style (palette, filters) plus David and the Static, as layered SVG."""
import pathlib

INK = '#1c1020'
PAL = {
    'ink': INK, 'skin': '#f3c9a0', 'skin_sh': '#d99f78', 'blush': '#f08a7c',
    'hair': '#d9461b', 'hair_sh': '#a8300f', 'shirt': '#f28a1e', 'shirt_sh': '#c4621a',
    'pants': '#3b3355', 'pants_sh': '#2a2440', 'shoe': '#ece4d6', 'shoe_sh': '#bdb3a3',
    'metal': '#8f8a99', 'beam': '#ffe9a3', 'void': '#170b22', 'void2': '#2e1846',
    'glow': '#fff1b8', 'blond': '#e6c57c', 'blond_sh': '#b8904a', 'blond_hi': '#f6e2a8', 'vest': '#8b8e98', 'vest_sh': '#6a6d77', 'flannel': '#5f6d5c', 'flannel_ln': '#3e4a3d', 'blood': '#b3121f', 'maw': '#2a040b', 'sick': '#e9e4c8', 'eye': '#fff7d6', 'purple': '#6b3fa0', 'teal': '#2f7f7a',
}
def sw(w=6, c=INK):
    return f'stroke="{c}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'
SW = sw()

DEFS = f'''<defs>
<filter id="wobble" x="-10%" y="-10%" width="120%" height="120%">
  <feTurbulence type="fractalNoise" baseFrequency="0.035" numOctaves="2" seed="7"/>
  <feDisplacementMap in="SourceGraphic" scale="3.5"/>
</filter>
<filter id="glow" x="-50%" y="-50%" width="200%" height="200%">
  <feGaussianBlur stdDeviation="6" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge>
</filter>
<filter id="static" x="-20%" y="-20%" width="140%" height="140%">
  <feTurbulence type="fractalNoise" baseFrequency="0.004 0.32" numOctaves="1" seed="3" result="n"/>
  <feColorMatrix in="n" type="matrix" values="0 0 0 0 0.6  0 0 0 0 0.45  0 0 0 0 0.9  0 0 0 1.4 -0.8" result="s"/>
  <feComposite in="s" in2="SourceGraphic" operator="in" result="sc"/>
  <feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="sc"/></feMerge>
</filter>
<linearGradient id="shades" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f05a1e"/><stop offset="1" stop-color="#f2d12e"/></linearGradient>
<radialGradient id="redglow" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#ff2a2a" stop-opacity=".7"/><stop offset="1" stop-color="#ff2a2a" stop-opacity="0"/></radialGradient>
<radialGradient id="beamg" cx="0" cy="0.5" r="1"><stop offset="0" stop-color="{PAL['beam']}" stop-opacity=".55"/><stop offset="1" stop-color="{PAL['beam']}" stop-opacity="0"/></radialGradient>
<radialGradient id="voidglow" cx=".5" cy=".55" r=".6"><stop offset="0" stop-color="{PAL['purple']}" stop-opacity=".55"/><stop offset="1" stop-color="{PAL['purple']}" stop-opacity="0"/></radialGradient>
</defs>'''

# ---------- David: each part is its own named group, so Godot can rig it ----------
def face(expr):
    if expr == 'happy':
        eyes = (f'<ellipse cx="-27" cy="-206" rx="11" ry="15" fill="{INK}"/><ellipse cx="27" cy="-206" rx="11" ry="15" fill="{INK}"/>'
                '<circle cx="-23" cy="-212" r="4" fill="#fff"/><circle cx="31" cy="-212" r="4" fill="#fff"/>')
        brows = f'<path d="M-40 -232 Q-27 -240 -15 -233 M15 -233 Q27 -240 40 -232" fill="none" {sw(5)}/>'
        mouth = (f'<path d="M-20 -180 Q0 -158 20 -180 Z" fill="#7a1e2c" {sw(5)}/>'
                 '<path d="M-9 -170 Q0 -163 9 -170 Q0 -174 -9 -170Z" fill="#e0606a"/>')
    elif expr == 'scared':
        eyes = (f'<ellipse cx="-27" cy="-206" rx="15" ry="19" fill="#fff" {sw(5)}/><ellipse cx="27" cy="-206" rx="15" ry="19" fill="#fff" {sw(5)}/>'
                f'<circle cx="-27" cy="-204" r="4.5" fill="{INK}"/><circle cx="27" cy="-204" r="4.5" fill="{INK}"/>')
        brows = f'<path d="M-42 -236 Q-30 -246 -16 -240 M16 -240 Q30 -246 42 -236" fill="none" {sw(5)}/>'
        mouth = f'<path d="M-18 -172 q4.5 -7 9 0 t9 0 t9 0 t9 0" fill="none" {sw(5)}/>'
    else:  # determined
        eyes = (f'<ellipse cx="-27" cy="-204" rx="11" ry="13" fill="{INK}"/><ellipse cx="27" cy="-204" rx="11" ry="13" fill="{INK}"/>'
                '<circle cx="-23" cy="-209" r="3.5" fill="#fff"/><circle cx="31" cy="-209" r="3.5" fill="#fff"/>')
        brows = f'<path d="M-42 -230 L-15 -222 M15 -222 L42 -230" fill="none" {sw(6)}/>'
        mouth = f'<path d="M-20 -178 Q0 -168 22 -182 Q4 -176 -20 -178Z" fill="#fff" {sw(5)}/>'
    cheeks = f'<ellipse cx="-46" cy="-184" rx="11" ry="7" fill="{PAL["blush"]}" opacity=".7"/><ellipse cx="46" cy="-184" rx="11" ry="7" fill="{PAL["blush"]}" opacity=".7"/>'
    return f'<g id="face_{expr}">{cheeks}{eyes}{brows}{mouth}</g>'

def david_parts(expr='happy'):
    p = {}
    p['leg_l'] = (f'<path d="M-30 -62 L-28 -16 L-10 -16 L-8 -62 Z" fill="{PAL["pants"]}" {SW}/>'
                  f'<path d="M-30 -10 Q-46 -10 -44 2 Q-30 8 -6 4 Q-4 -12 -14 -16 Z" fill="{PAL["shoe"]}" {SW}/>')
    p['leg_r'] = (f'<path d="M8 -62 L10 -16 L28 -16 L30 -62 Z" fill="{PAL["pants_sh"]}" {SW}/>'
                  f'<path d="M30 -10 Q46 -10 44 2 Q30 8 6 4 Q4 -12 14 -16 Z" fill="{PAL["shoe_sh"]}" {SW}/>')
    plaid = lambda x1, y1, x2, y2: f'<path d="M{x1} {y1} L{x2} {y2}" stroke="{PAL["flannel_ln"]}" stroke-width="3"/>'
    p['arm_l'] = (f'<path d="M-40 -126 Q-64 -110 -66 -86 L-50 -82 Q-48 -102 -34 -108 Z" fill="{PAL["flannel"]}" {SW}/>'
                  + plaid(-60, -108, -44, -118) + plaid(-63, -96, -49, -100)
                  + f'<circle cx="-60" cy="-76" r="13" fill="{PAL["skin"]}" {SW}/>')
    # gray puffer vest over a plaid flannel, like the real David
    quilt = ''.join(f'<path d="M-44 {y} Q-22 {y+5} -8 {y+1} M8 {y+1} Q22 {y+5} 44 {y}" fill="none" stroke="{PAL["vest_sh"]}" stroke-width="3.5" stroke-linecap="round"/>' for y in (-118, -100, -82))
    p['torso'] = (f'<path d="M-44 -132 Q-52 -90 -42 -56 L42 -56 Q52 -90 44 -132 Q0 -146 -44 -132 Z" fill="{PAL["vest"]}" {SW}/>'
                  f'<path d="M-46 -76 Q0 -68 46 -76 L42 -59 L-42 -59 Z" fill="{PAL["vest_sh"]}"/>' + quilt +
                  f'<path d="M-16 -138 L0 -112 L16 -138 Z" fill="{PAL["flannel"]}" {sw(4)}/>'
                  f'<path d="M-24 -140 Q-10 -128 -4 -116 M24 -140 Q10 -128 4 -116" fill="none" {sw(5)}/>'
                  f'<path d="M0 -112 L0 -58" stroke="{INK}" stroke-width="4"/><rect x="-4" y="-100" width="8" height="12" rx="2" fill="#c9ccd4" {sw(3)}/>')
    p['flashlight_beam'] = '<path d="M110 -98 L230 -136 L230 -40 L110 -78 Z" fill="url(#beamg)"/>'
    p['arm_r'] = (f'<path d="M40 -126 Q62 -116 70 -96 L56 -88 Q50 -102 34 -108 Z" fill="{PAL["flannel"]}" {SW}/>'
                  + plaid(44, -120, 60, -110) + plaid(50, -100, 64, -104)
                  + f'<rect x="60" y="-100" width="46" height="20" rx="5" fill="{PAL["metal"]}" {SW}/>'
                  f'<rect x="100" y="-104" width="12" height="28" rx="4" fill="{PAL["beam"]}" {SW}/>'
                  f'<circle cx="66" cy="-88" r="13" fill="{PAL["skin"]}" {SW}/>')
    p['ear_l'] = f'<ellipse cx="-76" cy="-200" rx="13" ry="17" fill="{PAL["skin_sh"]}" {SW}/>'
    p['ear_r'] = f'<ellipse cx="76" cy="-200" rx="13" ry="17" fill="{PAL["skin_sh"]}" {SW}/>'
    p['head'] = (f'<path d="M-76 -205 Q-78 -276 0 -280 Q78 -276 76 -205 Q74 -144 0 -140 Q-74 -144 -76 -205 Z" fill="{PAL["skin"]}" {SW}/>'
                 f'<path d="M-70 -180 Q-40 -150 0 -148 Q40 -150 70 -180 Q66 -146 0 -142 Q-66 -146 -70 -180Z" fill="{PAL["skin_sh"]}" opacity=".6"/>')
    p['face'] = face(expr)
    p['hair'] = (f'<path d="M-90 -178 Q-100 -192 -88 -206 Q-98 -258 -62 -286 Q-24 -316 22 -310 Q74 -302 90 -258 Q100 -222 90 -192 Q100 -180 92 -170 '
                 f'Q78 -176 74 -200 Q70 -226 58 -240 L50 -228 Q42 -246 24 -252 L16 -238 Q2 -252 -18 -248 L-26 -234 Q-40 -246 -56 -236 Q-66 -228 -70 -210 Q-74 -192 -76 -186 Q-82 -176 -90 -178 Z" fill="{PAL["blond"]}" {SW}/>'
                 f'<path d="M40 -304 Q46 -284 44 -262 M-58 -270 Q-20 -292 30 -280 M-44 -254 Q-14 -270 18 -262 M62 -282 Q80 -262 82 -226" fill="none" stroke="{PAL["blond_sh"]}" stroke-width="5" stroke-linecap="round"/>'
                 f'<path d="M-30 -292 Q-4 -302 24 -298" fill="none" stroke="{PAL["blond_hi"]}" stroke-width="6" stroke-linecap="round"/>')
    # orange-to-yellow sunglasses with see-through lenses (his signature look)
    p['glasses'] = (f'<path d="M-50 -224 L-8 -224 L-10 -196 Q-12 -188 -20 -188 L-40 -188 Q-49 -188 -50 -196 Z" fill="#c2552a" fill-opacity=".38" stroke="url(#shades)" stroke-width="7" stroke-linejoin="round"/>'
                    f'<path d="M50 -224 L8 -224 L10 -196 Q12 -188 20 -188 L40 -188 Q49 -188 50 -196 Z" fill="#c2552a" fill-opacity=".38" stroke="url(#shades)" stroke-width="7" stroke-linejoin="round"/>'
                    f'<path d="M-8 -220 Q0 -226 8 -220" fill="none" stroke="#f05a1e" stroke-width="7"/>'
                    f'<path d="M-50 -222 L-74 -218 M50 -222 L74 -218" stroke="#f05a1e" stroke-width="7" stroke-linecap="round"/>'
                    f'<path d="M-44 -218 L-34 -218 M16 -218 L26 -218" stroke="#fff" stroke-width="3" stroke-linecap="round" opacity=".7"/>')
    return p

ORDER = ['flashlight_beam', 'leg_l', 'leg_r', 'arm_l', 'torso', 'arm_r', 'ear_l', 'ear_r', 'head', 'face', 'hair']

def david(expr='happy', parts=None):
    p = david_parts(expr)
    return ''.join(f'<g id="{k}">{p[k]}</g>' for k in (parts or ORDER))

def shadow(w=90):
    return f'<ellipse cx="0" cy="4" rx="{w}" ry="12" fill="#000" opacity=".35"/>'

# ---------- The Matinee: one shape at three sizes / power levels ----------
def entity(eyes, power):
    """A gaunt, hooded wraith of static. power 0..1 adds height, claws and eyes."""
    hood = 1 + 0.25 * power
    # jagged hood and ragged, spiky hem
    hem = ''.join(f'L{-150 + i*20 + 10} {36 + (22 if i % 3 == 1 else 8)} L{-150 + (i+1)*20} 0 ' for i in range(15))
    top = -380 * hood
    shape = (f'M150 0 L168 -120 L132 -200 L150 -250 L104 -300 L80 {top + 40} L40 {top - 10} L14 {top + 30} L0 {top - 30} '
             f'L-18 {top + 28} L-44 {top - 6} L-82 {top + 44} L-106 -300 L-152 -250 L-134 -200 L-170 -120 L-150 0 ' + hem.replace('L-150 0 ', '') + 'Z')
    out = [f'<ellipse cx="0" cy="-200" rx="260" ry="260" fill="url(#redglow)" opacity="{0.25 + 0.5*power}"/>',
           f'<g filter="url(#static)"><path d="{shape}" fill="{PAL["void"]}" {sw(6, "#050207")}/></g>',
           # a deeper hollow inside the hood where the face lives
           f'<path d="M-110 -150 Q-120 -300 0 {top + 70} Q120 -300 110 -150 Q0 -110 -110 -150 Z" fill="#050207" opacity=".85"/>']
    if power > 0.5:  # long arms with bony claws, one dangling a strip of film like a noose
        for sgn in (-1, 1):
            out.append(f'<path d="M{sgn*140} -170 Q{sgn*250} -200 {sgn*262} -80 L{sgn*240} -78 Q{sgn*230} -170 {sgn*132} -140 Z" fill="{PAL["void"]}" {sw(6, "#050207")}/>')
            for k, (dx, ln) in enumerate([(-14, 46), (0, 58), (14, 44), (26, 32)]):
                x0 = sgn*(250 + dx*0.4) + dx
                out.append(f'<path d="M{x0} -84 Q{x0 + sgn*4} {-84 + ln*0.6} {x0 - sgn*8} {-84 + ln}" fill="none" stroke="{PAL["sick"]}" stroke-width="5" stroke-linecap="round"/>'
                           f'<path d="M{x0} -84 Q{x0 + sgn*4} {-84 + ln*0.6} {x0 - sgn*8} {-84 + ln}" fill="none" stroke="#050207" stroke-width="9" stroke-linecap="round" opacity=".0"/>')
        out.append(f'<g transform="translate(232 -84) rotate(8)"><rect x="0" y="0" width="34" height="144" fill="{INK}" stroke="#050207" stroke-width="4"/>'
                   + ''.join(f'<rect x="4" y="{8+i*28}" width="6" height="8" fill="{PAL["sick"]}" opacity=".7"/><rect x="24" y="{8+i*28}" width="6" height="8" fill="{PAL["sick"]}" opacity=".7"/><rect x="12" y="{6+i*28}" width="10" height="18" fill="{PAL["blood"]}" opacity=".6"/>' for i in range(5))
                   + '</g>')
    # mismatched eyes: pale, bloodshot, red irises, slit pupils; some half shut
    spots = [(-44, -246, 24, 0), (40, -252, 28, 0), (-88, -206, 14, 1), (90, -210, 16, 0), (-4, -300, 13, 1),
             (-62, -290, 10, 0), (66, -292, 11, 1), (-112, -250, 8, 0), (114, -252, 9, 1)]
    for x, y, r, lid in spots[:eyes]:
        e = (f'<ellipse cx="{x}" cy="{y}" rx="{r*1.15}" ry="{r*0.8}" fill="{PAL["sick"]}" {sw(4, "#050207")}/>'
             f'<path d="M{x - r} {y + 2} l{r*0.4} -3 M{x + r} {y - 1} l-{r*0.35} 2" stroke="{PAL["blood"]}" stroke-width="2"/>'
             f'<circle cx="{x}" cy="{y}" r="{r*0.55}" fill="{PAL["blood"]}"/>'
             f'<ellipse cx="{x}" cy="{y}" rx="{max(1.5, r*0.12)}" ry="{r*0.5}" fill="#050207"/>')
        if lid:
            e += f'<path d="M{x - r*1.2} {y} Q{x} {y - r*1.3} {x + r*1.2} {y} L{x + r*1.2} {y - r} L{x - r*1.2} {y - r} Z" fill="{PAL["void"]}" stroke="#050207" stroke-width="4"/>'
        out.append(f'<g filter="url(#glow)">{e}</g>')
    # a wide maw full of needle teeth
    gw = 60 + 70*power
    mh = 34 + 30*power
    out.append(f'<path d="M{-gw} -164 Q0 {-164 - 18} {gw} -164 Q{gw*0.6} {-164 + mh} 0 {-164 + mh*1.1} Q{-gw*0.6} {-164 + mh} {-gw} -164 Z" fill="{PAL["maw"]}" {sw(5, "#050207")}/>')
    n = 9 + int(5*power)
    up = ''.join(f'M{-gw*0.92 + i*(1.84*gw/n):.1f} {-166 + abs(i - n/2)*1.2:.1f} l{0.92*gw/n:.1f} {14 + 10*power - abs(i - n/2)*1.1:.1f} l{0.92*gw/n:.1f} {-(14 + 10*power - abs(i - n/2)*1.1):.1f} ' for i in range(n))
    lo = ''.join(f'M{-gw*0.7 + i*(1.4*gw/(n-2)):.1f} {-164 + mh*0.95 - abs(i - (n-2)/2)*2.4:.1f} l{0.7*gw/(n-2):.1f} {-(12 + 8*power):.1f} l{0.7*gw/(n-2):.1f} {12 + 8*power:.1f} ' for i in range(n - 2))
    out.append(f'<path d="{up}{lo}" fill="{PAL["sick"]}" stroke="#050207" stroke-width="2" stroke-linejoin="round"/>')
    out.append(f'<path d="M{-gw*0.3} {-164 + mh*0.9} q-3 18 0 30 M{gw*0.25} {-164 + mh} q3 14 0 22" stroke="{PAL["blood"]}" stroke-width="5" stroke-linecap="round" fill="none" opacity="{0.4 + 0.6*power}"/>')
    return ''.join(out)

def svg(w, h, body, vb=None):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{vb or f"0 0 {w} {h}"}">{DEFS}{body}</svg>'

