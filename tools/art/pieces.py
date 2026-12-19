"""Patio pieces that unlock in the later weeks of October (same style as props.py)."""
from style import INK, PAL
from props import sw, SW, shade_ellipse, pumpkin


def scarecrow_decor():
    straw = ''.join(f'<path d="M{x} {y} l{d} 14" stroke="#d9b44a" stroke-width="4" stroke-linecap="round"/>'
                    for x, y, d in [(-74, -150, -6), (-66, -148, 2), (74, -150, 6), (66, -148, -2), (-12, -40, -4), (0, -40, 0), (12, -40, 4)])
    return (shade_ellipse(60) +
            f'<path d="M0 0 L0 -250" stroke="#6b4a2e" stroke-width="14" stroke-linecap="round"/>'
            f'<path d="M0 0 L0 -250" stroke="{INK}" stroke-width="3" opacity=".6"/>'
            f'<path d="M-76 -160 L76 -160" stroke="#6b4a2e" stroke-width="12" stroke-linecap="round"/>'
            + straw +
            f'<path d="M-70 -170 L70 -170 L60 -146 L30 -150 L36 -60 L-36 -60 L-30 -150 L-60 -146 Z" fill="#5f6d5c" {SW}/>'
            f'<path d="M-30 -150 L36 -60 M30 -150 L-36 -60" stroke="#3e4a3d" stroke-width="4"/>'
            f'<rect x="-12" y="-130" width="16" height="16" fill="#c0392b" {sw(3)}/>'
            f'<circle cx="0" cy="-200" r="32" fill="#e6c57c" {SW}/>'
            f'<path d="M-14 -208 l8 8 m0 -8 l-8 8 M8 -208 l8 8 m0 -8 l-8 8" stroke="{INK}" stroke-width="4" stroke-linecap="round"/>'
            f'<path d="M-14 -186 Q-6 -180 0 -186 Q6 -180 14 -186" fill="none" stroke="{INK}" stroke-width="3"/>'
            f'<path d="M-50 -222 L50 -222 L30 -232 L20 -262 L-20 -262 L-30 -232 Z" fill="#4a3a2a" {SW}/>'
            f'<path d="M-34 -230 L34 -230" stroke="#c4621a" stroke-width="6"/>'
            f'<path d="M30 -250 l18 -10 l-6 14 Z" fill="{INK}"/>')


def pumpkin_throne():
    return (shade_ellipse(90) +
            pumpkin(-56, -150, .9) + pumpkin(56, -150, .9) + pumpkin(0, -176, 1.1) +
            f'<path d="M-76 -10 L-76 -70 L76 -70 L76 -10 Z" fill="#c4621a" {SW}/>'
            f'<path d="M-82 -70 Q-84 -100 -60 -100 L60 -100 Q84 -100 82 -70 Z" fill="#7a2a4a" {SW}/>'
            f'<path d="M-60 -92 Q0 -104 60 -92" fill="none" stroke="#9a4a6a" stroke-width="5"/>'
            + pumpkin(-80, 0, .75) + pumpkin(80, 0, .75) +
            f'<path d="M-24 -40 L-14 -54 L-4 -40 L6 -54 L16 -40 L24 -54" fill="none" stroke="#f2c14e" stroke-width="5" stroke-linejoin="round"/>'
            f'<path d="M-16 -250 L-10 -228 L0 -244 L10 -228 L16 -250 L14 -222 L-14 -222 Z" fill="#f2c14e" {sw(4)}/>')


def popcorn_machine():
    kernels = ''.join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff6e0" {sw(2)}/>' for x, y, r in
                      [(-30, -80, 9), (-14, -76, 8), (2, -82, 9), (18, -78, 8), (32, -84, 8), (-22, -94, 8), (-6, -98, 9), (12, -96, 8),
                       (26, -102, 8), (-12, -116, 8), (6, -112, 9), (-26, -124, 7), (18, -128, 8), (0, -140, 7), (-8, -160, 7), (22, -150, 6)])
    return (shade_ellipse(74) +
            f'<path d="M-50 0 L-44 -20 M50 0 L44 -20" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>'
            f'<rect x="-60" y="-66" width="120" height="48" rx="6" fill="#c0392b" {SW}/>'
            f'<text x="0" y="-34" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="20" fill="#fff1b8">POPCORN</text>'
            f'<rect x="-56" y="-176" width="112" height="110" fill="#96d0e3" opacity=".35"/>' + kernels +
            f'<rect x="-56" y="-176" width="112" height="110" fill="none" {SW}/>'
            f'<path d="M-56 -176 L56 -66" stroke="#fff" stroke-width="4" opacity=".35"/>'
            f'<path d="M-66 -176 L0 -214 L66 -176 Z" fill="#c0392b" {SW}/>'
            f'<path d="M-40 -186 L40 -186" stroke="#f2c14e" stroke-width="6"/>'
            f'<g filter="url(#glow)"><circle cx="0" cy="-218" r="9" fill="#f2c14e" {sw(3)}/></g>')


def neon_sign():
    return (shade_ellipse(60) +
            f'<path d="M-50 0 L-50 -110 M50 0 L50 -110" stroke="#4a4256" stroke-width="8" stroke-linecap="round"/>'
            f'<rect x="-92" y="-196" width="184" height="94" rx="12" fill="#170b22" {SW}/>'
            f'<g filter="url(#glow)">'
            f'<text x="0" y="-158" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="30" fill="none" stroke="#ff5aa0" stroke-width="3">OPEN</text>'
            f'<text x="0" y="-122" text-anchor="middle" font-family="Trebuchet MS, sans-serif" font-weight="900" font-size="22" fill="none" stroke="#5ae0ff" stroke-width="2.5">ALL NIGHT</text>'
            f'<path d="M-76 -110 Q-60 -124 -44 -110" fill="none" stroke="#9ee34a" stroke-width="3"/>'
            f'</g>'
            f'<path d="M40 0 Q60 -10 70 4" fill="none" stroke="{INK}" stroke-width="3"/>')


def coffin_couch():
    wood, wsh = '#4a2e2a', '#33201c'
    return (shade_ellipse(104) +
            f'<path d="M-90 0 L-86 -14 M90 0 L86 -14" stroke="{INK}" stroke-width="8"/>'
            f'<path d="M-96 -60 L-70 -150 L70 -150 L96 -60 Z" fill="{wood}" {SW}/>'
            f'<path d="M-80 -70 L-60 -136 L60 -136 L80 -70 Z" fill="#8a1a2a" {sw(4)}/>'
            + ''.join(f'<circle cx="{x}" cy="{y}" r="3" fill="#5a0a1a"/>' for x in (-40, 0, 40) for y in (-120, -90)) +
            f'<path d="M-96 -14 L-96 -66 L96 -66 L96 -14 Z" fill="{wsh}" {SW}/>'
            f'<path d="M-88 -60 Q0 -76 88 -60 L88 -40 Q0 -54 -88 -40 Z" fill="#a8243a" {sw(4)}/>'
            f'<path d="M-6 -146 L6 -146 M0 -152 L0 -132" stroke="#c9ccd4" stroke-width="4" stroke-linecap="round"/>'
            f'<rect x="-110" y="-88" width="22" height="74" rx="6" fill="{wood}" {SW}/><rect x="88" y="-88" width="22" height="74" rx="6" fill="{wood}" {SW}/>'
            f'<path d="M-70 -30 L70 -30" stroke="#c9ccd4" stroke-width="3" opacity=".5"/>')


def static_antenna():
    noise = ''.join(f'<rect x="{-30 + (i*11)%60}" y="{-62 + (i*5)%30}" width="{5 + i%3*3}" height="3" fill="{["#c9b6d9", "#6b3fa0", "#f6f2ff"][i%3]}"/>' for i in range(16))
    return (shade_ellipse(64) +
            f'<path d="M-50 0 L-30 -40 L30 -40 L50 0 Z" fill="#3a2a48" {SW}/>'
            f'<rect x="-40" y="-80" width="80" height="44" rx="8" fill="#2a2430" {SW}/>'
            f'<rect x="-32" y="-72" width="64" height="30" rx="4" fill="#170b22" {sw(3)}/>' + noise +
            f'<path d="M0 -80 L0 -250" stroke="#8f8a99" stroke-width="8" stroke-linecap="round"/>'
            f'<path d="M0 -80 L0 -250" stroke="{INK}" stroke-width="2"/>'
            + ''.join(f'<path d="M{-w} {y} L{w} {y}" stroke="#8f8a99" stroke-width="5" stroke-linecap="round"/>' for w, y in [(56, -120), (44, -160), (32, -196), (20, -226)]) +
            f'<path d="M-56 -120 L0 -250 L56 -120" fill="none" stroke="{INK}" stroke-width="2" opacity=".6"/>'
            f'<g filter="url(#glow)"><circle cx="0" cy="-256" r="10" fill="{PAL["purple"]}" {sw(3)}/><circle cx="0" cy="-256" r="4" fill="#f6f2ff"/>'
            f'<path d="M-26 -270 Q-36 -256 -26 -242 M26 -270 Q36 -256 26 -242 M-40 -280 Q-56 -256 -40 -232 M40 -280 Q56 -256 40 -232" fill="none" stroke="#c08aff" stroke-width="3" stroke-linecap="round"/></g>')


PIECES = dict(scarecrow=scarecrow_decor, pumpkin_throne=pumpkin_throne, popcorn_machine=popcorn_machine,
              neon_sign=neon_sign, coffin_couch=coffin_couch, static_antenna=static_antenna)
