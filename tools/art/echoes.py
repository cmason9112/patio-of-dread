"""Villain Echo silhouettes: the Static's static shaped into film-villain archetypes."""
from style import INK, PAL, svg

V, E = PAL['void'], '#050207'
def sw(w=6, c=E):
    return f'stroke="{c}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'

def body(d):
    return f'<g filter="url(#static)"><path d="{d}" fill="{V}" {sw()}/></g>'

def eye(x, y, r, lid=False):
    e = (f'<ellipse cx="{x}" cy="{y}" rx="{r*1.15}" ry="{r*0.8}" fill="{PAL["sick"]}" {sw(4)}/>'
         f'<circle cx="{x}" cy="{y}" r="{r*0.55}" fill="{PAL["blood"]}"/>'
         f'<ellipse cx="{x}" cy="{y}" rx="{max(1.5, r*0.12)}" ry="{r*0.5}" fill="{E}"/>')
    if lid:
        e += f'<path d="M{x - r*1.2} {y} Q{x} {y - r*1.3} {x + r*1.2} {y} L{x + r*1.2} {y - r} L{x - r*1.2} {y - r} Z" fill="{V}" stroke="{E}" stroke-width="4"/>'
    return f'<g filter="url(#glow)">{e}</g>'

def maw(cx, cy, gw, mh, n=9):
    up = ''.join(f'M{cx - gw*0.92 + i*(1.84*gw/n):.1f} {cy - 2:.1f} l{0.92*gw/n:.1f} {mh*0.45:.1f} l{0.92*gw/n:.1f} {-mh*0.45:.1f} ' for i in range(n))
    lo = ''.join(f'M{cx - gw*0.7 + i*(1.4*gw/(n-2)):.1f} {cy + mh*0.95:.1f} l{0.7*gw/(n-2):.1f} {-mh*0.4:.1f} l{0.7*gw/(n-2):.1f} {mh*0.4:.1f} ' for i in range(n - 2))
    return (f'<path d="M{cx - gw} {cy} Q{cx} {cy - 12} {cx + gw} {cy} Q{cx + gw*0.6} {cy + mh} {cx} {cy + mh*1.1} Q{cx - gw*0.6} {cy + mh} {cx - gw} {cy} Z" fill="{PAL["maw"]}" {sw(4)}/>'
            f'<path d="{up}{lo}" fill="{PAL["sick"]}" stroke="{E}" stroke-width="2" stroke-linejoin="round"/>')

def glow(r=230, cy=-200):
    return f'<ellipse cx="0" cy="{cy}" rx="{r}" ry="{r}" fill="url(#redglow)" opacity=".7"/>'

def slasher():
    d = ('M-120 0 L-130 -150 Q-128 -230 -70 -250 L-46 -262 Q-62 -300 -60 -330 Q-56 -392 0 -396 Q56 -392 60 -330 Q62 -300 46 -262 '
         'L70 -250 Q100 -240 116 -220 L170 -300 L188 -290 L140 -196 Q132 -170 130 -150 L120 0 '
         'L100 30 L80 0 L60 34 L40 0 L20 30 L0 0 L-20 34 L-40 0 L-60 30 L-80 0 L-100 34 Z')
    mask = (f'<path d="M-44 -340 Q-46 -386 0 -388 Q46 -386 44 -340 Q42 -284 0 -276 Q-42 -284 -44 -340 Z" fill="{PAL["sick"]}" {sw(5)}/>'
            f'<path d="M-32 -340 L-8 -334 L-30 -330 Z M32 -340 L8 -334 L30 -330 Z" fill="{E}"/>'
            f'<path d="M-14 -298 Q0 -304 14 -298" stroke="{E}" stroke-width="3" fill="none"/>')
    knife = (f'<path d="M176 -298 L230 -420 Q238 -436 244 -420 L196 -292 Z" fill="#c9ccd4" {sw(4)}/>'
             f'<path d="M168 -304 L200 -290" stroke="{E}" stroke-width="10" stroke-linecap="round"/>')
    eyes = (f'<g filter="url(#glow)"><circle cx="-20" cy="-335" r="3.5" fill="{PAL["blood"]}"/><circle cx="20" cy="-335" r="3.5" fill="{PAL["blood"]}"/></g>')
    return glow() + knife + body(d) + mask + eyes + eye(-80, -190, 12, True) + eye(88, -170, 10)

def stalker():
    d = ('M-80 0 L-90 -120 Q-100 -200 -60 -250 Q-80 -300 -50 -340 L-70 -360 L-40 -356 L-36 -384 L-14 -362 L0 -392 L16 -362 L36 -386 L40 -356 L72 -364 L52 -338 '
         'Q84 -296 64 -250 Q90 -220 120 -230 L186 -200 L180 -180 L118 -200 Q100 -196 92 -170 L84 0 '
         'L64 26 L48 0 L30 30 L12 0 L-6 28 L-24 0 L-42 30 L-60 0 Z')
    arm_l = f'<path d="M-64 -230 Q-140 -200 -170 -140 L-152 -130 Q-124 -180 -70 -196 Z" fill="{V}" {sw()}/>'
    blades_l = ''.join(f'<path d="M-160 -138 Q{-200 - k*6} {-110 + k*12} {-230 - k*4} {-60 + k*22}" fill="none" stroke="{PAL["sick"]}" stroke-width="5" stroke-linecap="round"/>' for k in range(4))
    blades_r = ''.join(f'<path d="M184 -190 Q{226 + k*4} {-200 + k*14} {262 + k*2} {-170 + k*24}" fill="none" stroke="{PAL["sick"]}" stroke-width="5" stroke-linecap="round"/>' for k in range(4))
    return glow() + arm_l + body(d) + blades_l + blades_r + eye(-24, -300, 14) + eye(22, -304, 17, True) + maw(0, -262, 44, 30)

def doll():
    d = ('M-60 0 L-80 -90 Q-70 -130 -40 -140 Q-90 -160 -92 -220 Q-92 -290 0 -294 Q92 -290 92 -220 Q90 -160 40 -140 Q70 -130 80 -90 L60 0 '
         'L40 16 L20 0 L0 16 L-20 0 L-40 16 Z')
    tails = (f'<path d="M-86 -250 Q-140 -250 -150 -190 Q-146 -150 -128 -140 Q-132 -190 -92 -220 Z" fill="{V}" {sw()}/>'
             f'<path d="M86 -250 Q140 -250 150 -190 Q146 -150 128 -140 Q132 -190 92 -220 Z" fill="{V}" {sw()}/>'
             f'<path d="M-96 -252 l-14 -12 l4 22 Z M96 -252 l14 -12 l-4 22 Z" fill="{PAL["blood"]}" {sw(3)}/>')
    face = (f'<circle cx="-34" cy="-226" r="15" fill="{PAL["blood"]}" {sw(4)}/><circle cx="34" cy="-226" r="15" fill="{PAL["blood"]}" {sw(4)}/>'
            + ''.join(f'<circle cx="{x}" cy="{y}" r="2.5" fill="{E}"/>' for x, y in [(-38, -230), (-30, -222), (30, -230), (38, -222)])
            + maw(0, -186, 46, 26, 8)
            + ''.join(f'<path d="M{x} -196 l0 -10 M{x} -172 l0 10" stroke="{PAL["sick"]}" stroke-width="3"/>' for x in (-40, 40)))
    knife = f'<path d="M70 -70 L120 -160 Q126 -170 130 -160 L86 -64 Z" fill="#c9ccd4" {sw(4)}/>'
    return glow(180, -140) + tails + knife + body(d) + face

def count():
    d = ('M-60 0 L-200 -40 L-170 -90 L-220 -120 L-170 -170 L-200 -230 L-120 -250 L-100 -330 L-60 -280 Q-56 -320 -40 -340 '
         'L-20 -352 L0 -330 L20 -352 L40 -340 Q56 -320 60 -280 L100 -330 L120 -250 L200 -230 L170 -170 L220 -120 L170 -90 L200 -40 L60 0 '
         'L40 20 L20 0 L0 22 L-20 0 L-40 20 Z')
    face = (f'<path d="M-40 -270 Q-44 -330 0 -334 Q44 -330 40 -270 Q36 -226 0 -214 Q-36 -226 -40 -270 Z" fill="#100818" {sw(4)}/>'
            f'<path d="M-16 -238 Q0 -230 16 -238" fill="none" stroke="{PAL["blood"]}" stroke-width="4"/>'
            f'<path d="M-10 -237 l4 16 l4 -15 M6 -235 l4 15 l4 -16" fill="{PAL["sick"]}" stroke="{E}" stroke-width="2"/>')
    return glow() + body(d) + face + eye(-18, -280, 10) + eye(18, -280, 10) + eye(-130, -200, 9, True) + eye(130, -200, 9)

def beast():
    d = ('M-110 0 L-130 -60 L-150 -50 L-140 -110 L-160 -140 L-120 -170 Q-120 -230 -70 -260 L-90 -330 L-40 -290 Q-20 -296 0 -294 '
         'Q20 -296 40 -290 L90 -330 L70 -260 Q100 -244 110 -220 L150 -200 Q160 -180 140 -170 L118 -176 L130 -120 L160 -110 L140 -60 L120 -60 L110 0 '
         'L88 24 L70 0 L50 26 L30 0 L10 26 L-10 0 L-30 26 L-50 0 L-70 24 L-90 0 Z')
    snout = f'<path d="M-12 -226 L12 -226 L0 -212 Z" fill="{E}"/>'
    claws = ''.join(f'<path d="M{x} -60 l{dx} 34" stroke="{PAL["sick"]}" stroke-width="6" stroke-linecap="round"/>' for x, dx in [(-150, -10), (-140, -4), (-130, 2), (150, 10), (140, 4), (130, -2)])
    return glow() + body(d) + claws + snout + maw(0, -200, 52, 30, 10) + eye(-34, -246, 14) + eye(34, -246, 14) + eye(-80, -150, 8, True) + eye(84, -146, 9)

ECHOES = [('MASKED SLASHER', slasher), ('LONG-FINGERED STALKER', stalker), ('KILLER DOLL', doll), ('THE COUNT', count), ('THE BEAST', beast)]
