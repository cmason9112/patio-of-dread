"""Builds every sound in assets/audio/ as Ogg Vorbis.

Three sources, all free to ship:
  * music/   Chris's Suno tracks (WAV in, Ogg out). Pass their folder with --music.
  * sfx/     picks from the CC0 "SFX Kit by Wyzowl", as packaged on npm in
             @fastmotion/sfx. Pass its sounds/ folder with --kit
             (get it with:  npm pack @fastmotion/sfx && tar xzf fastmotion-sfx-*.tgz).
  * the rest (ambience loops, dogs, crows, screams, Karen, chatter, footsteps)
             is synthesized here from scratch, so it's ours outright.

Run:  python3 tools/audio/build_audio.py [--kit <sfx-kit sounds dir>] [--music <dir of WAVs>]
Needs Python 3 with numpy, and ffmpeg with libvorbis.
"""
import argparse, json, pathlib, subprocess, tempfile, wave
import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
OUT = ROOT / 'assets' / 'audio'
SR = 44100
rng = np.random.default_rng(31)

# ------------------------------------------------------------------ CC0 kit picks
KIT = {
    'swing': 'swishes-and-zips/swish-medium',
    'swing_big': 'whooshes/whoosh-fast-hard',
    'hit': 'impacts/impact-medium-firm',
    'hurt': 'impacts/impact-heavy-hard',
    'pest_pop': 'appear-and-vanish/appear-poof',
    'pickup': 'pops/pop-small-bubble',
    'pickup_big': 'pops/pop-large-bubble',
    'favor': 'shimmers/shimmer-medium-sparkle',
    'chat': 'shimmers/shimmer-short-soft',
    'gift': 'celebration/celebration-popper',
    'restock': 'foley/foley-wood-touch',
    'log': 'foley/foley-wood-slide',
    'candle': 'appear-and-vanish/appear-materialise',
    'yum': 'pops/pop-medium-in',
    'click': 'interface/click-button-soft',
    'build': 'interface/click-latch-firm',
    'unbuild': 'interface/click-toggle-off-medium',
    'glitch': 'digital/digital-glitch-clear',
    'tv_fixed': 'digital/digital-power-up',
    'static_surge': 'digital/digital-interference',
    'wisp_catch': 'digital/digital-blip-clear',
    'doorbell': 'everyday-props/props-doorbell',
    'tp': 'swishes-and-zips/zip-out-hard',
    'scare_hit': 'cinematic-hits/cinematic-slam-big',
    'boss_appear': 'cinematic-hits/cinematic-thunder-big',
    'boss_phase': 'booms-and-bass/boom-hit-strong',
    'boss_down': 'booms-and-bass/boom-drop-strong',
    'toll_pass': 'logo-stings/sting-warm-long',
    'toll_fail': 'risers-and-fallers/faller-2s-strong',
    'power_rise': 'risers-and-fallers/riser-2s-soft',
    'sting_rising': 'booms-and-bass/bass-sub-drop-long',
    'sting_stirring': 'logo-stings/sting-airy-long',
    'sting_lights_out': 'digital/digital-power-down',
    'dodge': 'swishes-and-zips/zip-in-soft',
}

# ------------------------------------------------------------------ synth helpers
def t_of(sec):
    return np.arange(int(sec * SR)) / SR

def env(n, a=0.01, r=0.1):
    e = np.ones(n)
    na, nr = max(1, int(a * SR)), max(1, int(r * SR))
    e[:na] = np.linspace(0, 1, na)
    e[-nr:] *= np.linspace(1, 0, nr)
    return e

def lp_fast(x, cut, passes=2):
    # cascaded one-pole low-pass
    a = np.exp(-2 * np.pi * cut / SR)
    for _ in range(passes):
        y = np.empty_like(x)
        acc = 0.0
        for i in range(len(x)):
            acc = (1 - a) * x[i] + a * acc
            y[i] = acc
        x = y
    return x

def highpass(x, cut):
    return x - lp_fast(x, cut, 1)

def band(x, lo, hi):
    return lp_fast(highpass(x, lo), hi, 1)

def noise(n):
    return rng.standard_normal(n)

def saw(freq, t):
    ph = np.cumsum(freq / SR) if np.ndim(freq) else freq * t
    return 2 * (ph % 1.0) - 1

def place(buf, snd, at):
    i = int(at * SR) % len(buf)
    end = min(len(buf), i + len(snd))
    buf[i:end] += snd[:end - i]
    rest = len(snd) - (end - i)
    if rest > 0:                      # wrap so loops stay seamless
        buf[:rest] += snd[end - i:]

def seamless(x, xf=0.5):
    """Blend the tail into the head so the buffer loops without a seam."""
    n = int(xf * SR)
    head, tail = x[:n].copy(), x[-n:]
    w = np.linspace(0, 1, n)
    x = x[:-n].copy()
    x[:n] = head * w + tail * (1 - w)
    return x

def norm(x, peak=0.89):
    m = np.max(np.abs(x)) or 1.0
    return x * (peak / m)

# ------------------------------------------------------------------ creatures and voices
def chirp(freq=4600, pulses=3):
    out = []
    for _ in range(pulses):
        t = t_of(0.028)
        out.append(np.sin(2 * np.pi * freq * t) * np.sin(np.pi * t / t[-1]) ** 2)
        out.append(np.zeros(int(0.012 * SR)))
    return np.concatenate(out)

def caw():
    t = t_of(0.34)
    f = 640 - 260 * (t / t[-1]) + 30 * np.sin(2 * np.pi * 34 * t)
    s = saw(f, t) * 0.6 + noise(len(t)) * 0.35
    s = band(s, 500, 2400)
    return norm(s * env(len(t), 0.015, 0.16) * (1 + 0.5 * np.sin(2 * np.pi * 22 * t)))

def bark():
    t = t_of(0.16)
    f = 520 - 240 * (t / t[-1])
    s = saw(f, t) * 0.7 + noise(len(t)) * 0.5
    s = band(s, 250, 2600)
    one = s * env(len(t), 0.004, 0.09)
    gap = np.zeros(int(0.09 * SR))
    two = one * 0.85
    return norm(np.concatenate([one, gap, two]))

def hoot():
    t = t_of(0.5)
    f = 380 + 25 * np.sin(np.pi * t / t[-1])
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.1 * noise(len(t))
    return norm(lp_fast(s, 900, 1) * env(len(t), 0.08, 0.25))

def scream():
    t = t_of(1.0)
    k = t / t[-1]
    f = 620 + 520 * np.minimum(1, k * 4) - 200 * k + 22 * np.sin(2 * np.pi * 6.5 * t)
    s = saw(f, t) * 0.7 + noise(len(t)) * 0.25
    s = band(s, 600, 3600)
    return norm(s * env(len(t), 0.03, 0.5))

def karen():
    parts = []
    for f0, f1, d in [(250, 240, 0.16), (230, 330, 0.32)]:  # "ex-CUSE me?"
        t = t_of(d)
        f = np.linspace(f0, f1, len(t))
        s = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * 0.6 + saw(f, t) * 0.4
        s = band(s, 400, 2400)
        parts += [s * env(len(t), 0.01, 0.06), np.zeros(int(0.04 * SR))]
    return norm(np.concatenate(parts))

def footstep(pitch=1.0):
    t = t_of(0.07)
    s = lp_fast(noise(len(t)), 500 * pitch, 2) + 0.4 * np.sin(2 * np.pi * 90 * pitch * t)
    return norm(s * np.exp(-t * 55), 0.7)

def crackle_pop():
    n = int(rng.uniform(0.004, 0.02) * SR)
    s = highpass(noise(n), 1500)
    return s * np.exp(-np.arange(n) / (n / 4)) * rng.uniform(0.3, 1.0)

def voice_babble(sec, f0):
    t = t_of(sec)
    syl = np.clip(np.sin(2 * np.pi * rng.uniform(3.5, 5.5) * t + rng.uniform(0, 6)), 0, 1) ** 1.5
    phrase = (np.sin(2 * np.pi * 0.25 * t + rng.uniform(0, 6)) > -0.3).astype(float)
    f = f0 * (1 + 0.08 * np.sin(2 * np.pi * 1.3 * t + rng.uniform(0, 6)))
    s = saw(f, t) * 0.5 + noise(len(t)) * 0.15
    return band(s, 200, 1400) * syl * lp_fast(phrase, 6, 1)

# ------------------------------------------------------------------ ambience loops
def amb_crickets(sec=12.0, dens=1.0, buf=None):
    buf = np.zeros(int(sec * SR)) if buf is None else buf
    for c in range(4):
        freq = 4200 + c * 350
        period = rng.uniform(0.7, 1.1)
        k = rng.uniform(0, period)
        while k < sec:
            if rng.random() < dens:
                place(buf, chirp(freq, rng.integers(2, 4)) * rng.uniform(0.15, 0.35), k)
            k += period
    return buf

def amb_wind(sec=12.0, cut=380, gust=0.5):
    n = int((sec + 0.5) * SR)
    w = lp_fast(noise(n), cut, 2)
    t = np.arange(n) / SR
    w *= 0.6 + gust * np.sin(2 * np.pi * t * (2 / sec)) ** 2
    return seamless(norm(w, 0.5))

def amb_fire(sec=8.0):
    n = int((sec + 0.5) * SR)
    base = lp_fast(noise(n), 260, 2)
    buf = norm(base, 0.35)
    k = 0.0
    while k < sec + 0.5:
        place(buf, crackle_pop(), k)
        k += rng.exponential(0.09)
    return seamless(buf)

def amb_chatter(sec=8.0):
    n = int((sec + 0.5) * SR)
    buf = np.zeros(n)
    for f0 in (120, 145, 175, 210, 240):
        buf += voice_babble(sec + 0.5, f0) * rng.uniform(0.6, 1.0)
    return seamless(norm(buf, 0.6))

def with_events(base, snd, every, jitter, gain):
    sec = len(base) / SR
    k = rng.uniform(0, every)
    while k < sec - 1:
        place(base, snd() * gain, k + rng.uniform(-jitter, jitter))
        k += every
    return base

def ambiences():
    out = {}
    out['amb_patio'] = norm(amb_wind(12, 300, 0.3) * 0.35 + amb_crickets(12)[:len(amb_wind(12, 300, 0.3))], 0.6)
    w = amb_wind(12, 420, 0.5)
    out['amb_culdesac'] = norm(w * 0.5 + amb_crickets(12, 0.6)[:len(w)] + with_events(np.zeros(len(w)), (lambda: OV['bark']) if 'bark' in OV else bark, 6.0, 1.0, 0.12), 0.6)
    w = amb_wind(12, 520, 0.8)
    out['amb_pumpkin_patch'] = norm(w * 0.8 + with_events(np.zeros(len(w)), (lambda: OV['caw']) if 'caw' in OV else caw, 3.8, 1.0, 0.22), 0.6)
    w = amb_wind(12, 300, 0.3)
    t = np.arange(len(w)) / SR
    hum = (np.sin(2 * np.pi * 60 * t) + 0.4 * np.sin(2 * np.pi * 120 * t)) * 0.05
    out['amb_old_town'] = norm(w * 0.6 + hum + with_events(np.zeros(len(w)), lambda: footstep(0.8), 0.55, 0.05, 0.05), 0.6)
    w = amb_wind(12, 650, 0.9)
    out['amb_hollow_woods'] = norm(w + with_events(np.zeros(len(w)), (lambda: OV['hoot']) if 'hoot' in OV else hoot, 4.0, 0.8, 0.3) + amb_crickets(12, 0.3)[:len(w)] * 0.6, 0.6)
    out['fire'] = amb_fire(8)
    out['chatter'] = amb_chatter(8)
    return out

def synth_sfx():
    return {'caw': caw(), 'bark': bark(), 'scream': scream(), 'karen': karen(), 'hoot': hoot(),
            'step_0': footstep(1.0), 'step_1': footstep(1.25)}

# ------------------------------------------------------------------ writing
def write_wav(path, x):
    x = np.clip(x, -1, 1)
    with wave.open(str(path), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype('<i2').tobytes())

def to_ogg(src, dst, q=4, extra=()):
    dst.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(src), *extra, '-c:a', 'libvorbis', '-q:a', str(q), str(dst)], check=True)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--kit', help='the sounds/ folder of @fastmotion/sfx (SFX Kit by Wyzowl, CC0); leave out to rebuild only music')
    ap.add_argument('--music', help='folder of the music WAVs, named as in MUSIC below')
    ap.add_argument('--samples', help='folder of recorded samples that replace synthesized sounds by name '
                                      '(bark.wav, caw.wav, scream.wav, karen.wav, hoot.wav, step_0.wav, step_1.wav, '
                                      'or loops such as amb_patio.wav); any format ffmpeg reads')
    a = ap.parse_args()
    manifest = json.loads((OUT / 'manifest.json').read_text()) if (OUT / 'manifest.json').exists() else {'music': [], 'sfx': [], 'loops': []}
    if a.samples:
        _load_overrides(pathlib.Path(a.samples))
    if a.kit:
        _effects(pathlib.Path(a.kit), manifest)
    if a.music:
        _music(pathlib.Path(a.music))
    if a.samples:
        _samples(pathlib.Path(a.samples))
    manifest['music'] = sorted(p.stem for p in (OUT / 'music').glob('*.ogg'))
    (OUT / 'manifest.json').write_text(json.dumps(manifest, indent=1) + '\n')
    print(f"audio: {len(manifest['music'])} music, {len(manifest['sfx'])} sfx, {len(manifest['loops'])} loops")


def _effects(kit, manifest):
    manifest['sfx'], manifest['loops'] = [], []
    with tempfile.TemporaryDirectory() as td:
        td = pathlib.Path(td)
        for name, rel in KIT.items():
            # trim silence at the end, peak-normalise, mono
            to_ogg(kit / f'{rel}.flac', OUT / 'sfx' / f'{name}.ogg', 4,
                   ['-ac', '1', '-af', 'areverse,silenceremove=start_periods=1:start_threshold=-60dB,areverse,alimiter=limit=0.9'])
            manifest['sfx'].append(name)
        for name, x in synth_sfx().items():
            write_wav(td / f'{name}.wav', x)
            to_ogg(td / f'{name}.wav', OUT / 'sfx' / f'{name}.ogg')
            manifest['sfx'].append(name)
        for name, x in ambiences().items():
            write_wav(td / f'{name}.wav', x)
            to_ogg(td / f'{name}.wav', OUT / 'loops' / f'{name}.ogg')
            manifest['loops'].append(name)


SYNTH_SFX = ['caw', 'bark', 'scream', 'karen', 'hoot', 'step_0', 'step_1', 'beagle_bark']
OV = {}   # recorded samples (mono, SR) that also stand in for the synth voices inside the ambience loops

def _load_overrides(folder):
    for f in sorted(folder.iterdir()):
        if f.stem in ('caw', 'bark', 'hoot'):
            raw = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(f), '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'], capture_output=True).stdout
            OV[f.stem] = norm(np.frombuffer(raw, '<i2').astype(float) / 32768)
LOOPS = ['amb_patio', 'amb_culdesac', 'amb_pumpkin_patch', 'amb_old_town', 'amb_hollow_woods', 'fire', 'chatter']

def _samples(folder):
    for f in sorted(folder.iterdir()):
        if f.stem in SYNTH_SFX:
            to_ogg(f, OUT / 'sfx' / f'{f.stem}.ogg', 4,
                   ['-ac', '1', '-af', 'silenceremove=start_periods=1:start_threshold=-50dB,areverse,silenceremove=start_periods=1:start_threshold=-50dB,areverse,alimiter=limit=0.9'])
            print('sample ->', f.stem)
        elif f.stem in LOOPS:
            to_ogg(f, OUT / 'loops' / f'{f.stem}.ogg', 4, ['-ac', '1', '-af', 'loudnorm=I=-22:TP=-3'])
            print('sample loop ->', f.stem)


def _music(folder):
    for wav in sorted(folder.glob('*.wav')):
        name = MUSIC.get(wav.stem, wav.stem if wav.stem in MUSIC.values() else None)
        if not name:
            print('skipping', wav.name, '(not a known track name)')
            continue
        # even out loudness between tracks, short fades so the loop point doesn't click
        dur = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(wav)],
                                   capture_output=True, text=True).stdout)
        to_ogg(wav, OUT / 'music' / f'{name}.ogg', 5,
               ['-af', f'loudnorm=I=-18:TP=-1.5:LRA=11,afade=t=in:d=0.05,afade=t=out:st={dur - 0.3:.2f}:d=0.3'])

# WAV file stem (as Chris uploaded it, id prefix removed) -> game track name
MUSIC = {
    'Patio_of_Dread_-_Day_Outings': 'outing',
    'Patio_of_Dread_-_Movie_Night': 'movie_night',
    'Patio_of_Dread_-_Dusk_Build': 'dusk',
    'Patio_of_Dread_-_Title_Theme': 'title',
    'Patio_of_Dread_-_Boss__Black_Matt': 'boss_black_matt',
    'Patio_of_Dread_-_Boss__Gourd_King': 'boss_gourd_king',
    'Patio_of_Dread_-_Boss__Be_Kind,_Rewind': 'boss_be_kind_rewind',
    'Patio_of_Dread_-_Boss__Groundskeeper': 'boss_groundskeeper',
    'Patio_of_Dread_-_Ending__The_Rising': 'ending_rising',
    'Patio_of_Dread_-_Ending__A_Stirring': 'ending_stirring',
    'Patio_of_Dread_-_Ending__Lights_Out': 'ending_lights_out',
}  # ending_* tracks play once; the rest loop

if __name__ == '__main__':
    main()
