"""Bring Chris's illustrated art into tools/art/painted/, ready for build.py.

    python3 tools/art/import_painted.py <folder of source images>

Each entry of ART maps a source file name to a game image name and its size
in the game: backgrounds are fitted to 1280x720, sprites are cut out (white
backgrounds removed if they have no transparency), trimmed and scaled so
their longest side matches the size given. build.py then swaps them in for
the code-drawn images of the same name."""
import pathlib, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / 'painted'

BG = 'bg'
HI_PREFIX = 'characters/'   # characters and the bosses who talk get sharp _hi copies too
HI_NAMES = {'bosses/gourd_king', 'bosses/rewinder', 'pests/beagle_0'}
HI_SCALE = 3
SCREEN = 'screen'   # the wide movie screen: widened to fit the night's picture (wide_screen)
ART = {
    # ---- outing screens: _a/_b are the two lead-in screens, the bare name is the home screen
    'input_file_0.png': ('bg/culdesac_a', BG), 'input_file_24.png': ('bg/culdesac_b', BG), 'input_file_12.png': ('bg/culdesac', BG),
    'input_file_1.png': ('bg/pumpkin_patch_a', BG), 'input_file_25.png': ('bg/pumpkin_patch_b', BG), 'input_file_13.png': ('bg/pumpkin_patch', BG),
    'input_file_2.png': ('bg/old_town_a', BG), 'input_file_26.png': ('bg/old_town_b', BG), 'input_file_14.png': ('bg/old_town', BG),
    'input_file_3.png': ('bg/hollow_woods_a', BG), 'input_file_27.png': ('bg/hollow_woods_b', BG), 'input_file_15.png': ('bg/hollow_woods', BG),
    'input_file_16.png': ('bg/arena_black_matt', BG), 'input_file_4.png': ('bg/arena_gourd_king', BG), 'input_file_17.png': ('bg/arena_be_kind_rewind', BG),
    'input_file_5.png': ('bg/backyard_dusk', BG),
    'input_file_28.png': ('overlay/cul_de_sac', BG), 'input_file_29.png': ('overlay/pumpkin_patch', BG), 'input_file_30.png': ('overlay/old_town', BG),
    # ---- landmarks (longest side in game pixels)
    'input_file_34.png': ('landmarks/mailbox', 84), 'input_file_35.png': ('landmarks/trash_cans', 110), 'input_file_36.png': ('landmarks/parked_car', 210),
    'input_file_37.png': ('landmarks/leaf_pile', 150), 'input_file_38.png': ('landmarks/giant_pumpkin', 160), 'input_file_39.png': ('landmarks/wheelbarrow', 140),
    'input_file_40.png': ('landmarks/bench', 130), 'input_file_41.png': ('landmarks/lamp_post', 160), 'input_file_42.png': ('landmarks/news_box', 80),
    'input_file_43.png': ('landmarks/stump', 100), 'input_file_19.png': ('landmarks/boulder', 115), 'input_file_44.png': ('landmarks/dead_tree', 200),
    'input_file_45.png': ('landmarks/old_well', 130),
    # extra landmarks from this batch
    'input_file_53.png': ('landmarks/apple_crate', 100), 'input_file_54.png': ('landmarks/apple_tub', 120), 'input_file_55.png': ('landmarks/mum_barrel', 85),
    'input_file_60.png': ('landmarks/barrel', 80), 'input_file_61.png': ('landmarks/crates', 115), 'input_file_63.png': ('landmarks/corn_shock', 130),
    'input_file_66.png': ('landmarks/signpost', 130), 'input_file_69.png': ('landmarks/birdhouse', 125), 'input_file_67.png': ('landmarks/plant_stand', 95),
    'input_file_68.png': ('landmarks/watering_can', 70), 'input_file_64.png': ('landmarks/bistro_set', 125),
    # ---- patio pieces and the patio set
    'input_file_46.png': ('patio/lawn_chair', 78), 'input_file_47.png': ('patio/old_couch', 100), 'input_file_48.png': ('patio/hay_bale', 88),
    'input_file_49.png': ('patio/snack_table', 90), 'input_file_50.png': ('patio/cider_cauldron', 92), 'input_file_51.png': ('patio/jack_o_lantern', 62),
    'input_file_56.png': ('patio/string_lights', 92), 'input_file_57.png': ('patio/scarecrow', 125), 'input_file_52.png': ('patio/fire_pit', 105),
    'input_file_59.png': ('patio/woodpile', 92),
    'Gemini_Generated_Image_8fe619b70e23c9b7.jpeg': ('patio/tombstone', 84), 'Gemini_Generated_Image_b65478d4010f6111.jpeg': ('patio/fog_machine', 92),
    'Gemini_Generated_Image_2668a2c11bbe3192.jpeg': ('patio/pumpkin_throne', 118), 'Gemini_Generated_Image_63000d157046da99.jpeg': ('patio/static_shrine', 96),
    'Gemini_Generated_Image_7658945f1e9eb321.jpeg': ('patio/generator', 92), 'Gemini_Generated_Image_9bc59c30e59eedaa.jpeg': ('patio/heat_lamp', 115),
    'Gemini_Generated_Image_558a06ddae8ce7ea.jpeg': ('patio/neon_sign', 100), 'Gemini_Generated_Image_3b46028448a4618a.jpeg': ('patio/popcorn_machine', 112),
    'Gemini_Generated_Image_c0e04dffc58b42ca.jpeg': ('patio/static_antenna', 130), 'Gemini_Generated_Image_fdfe5f51c120ceb6.jpeg': ('patio/coffin_couch', 110),
    # ---- pickups
    'Gemini_Generated_Image_95f558d19c63cd17.jpeg': ('pickups/pumpkins', 54), 'Gemini_Generated_Image_5db44ac5f3d45fe4.jpeg': ('pickups/wood', 62),
    'Gemini_Generated_Image_37811b825c95147b.jpeg': ('pickups/fabric', 54), 'Gemini_Generated_Image_e0e9d47500f99e33.jpeg': ('pickups/parts', 56),
    'Gemini_Generated_Image_e7308e9ab3d4e9d5.jpeg': ('pickups/tape', 56),
    'Gemini_Generated_Image_c74e1b274daab821.jpeg': ('patio/projector', 70), 'Gemini_Generated_Image_473e9865513ff0dc.jpeg': ('bosses/grave_mound', 72),
    'Gemini_Generated_Image_8f634bc7ae7b36f0.jpeg': ('patio/screen', SCREEN),
    # (input_file_7.png, the old pumpkin pile, gave way to the burlap sack)
    'input_file_70.png': ('pickups/candy', 54), 'Gemini_Generated_Image_5f153d78bd46b554.jpeg': ('pickups/ecto', 50),
    # ---- pests and boss props
    'input_file_8.png': ('pests/feral_inflatable_0', 90), 'input_file_9.png': ('bosses/gourd_king', 125), 'input_file_21.png': ('bosses/rewinder', 110),
    'Gemini_Generated_Image_0afd063e0710660c.jpeg': ('bosses/flaming_pumpkin', 48),
    # ---- characters, whole body (drawn whole instead of as puppet parts)
    'input_file_10.png': ('characters/david_full', 160), 'input_file_11.png': ('characters/matt_old', 168),
    'Gemini_Generated_Image_04b6d1a5be325db4.jpeg': ('characters/groundskeeper_full', 152),
    # ---- round 2 characters (adult and teen proportions)
    'Gemini_Generated_Image_6fe861a2f3f3c011.jpeg': ('characters/matt_first', 168),
    'Gemini_Generated_Image_14896fbbee1b4eee.jpeg': ('characters/matt_full', 168),
    'Gemini_Generated_Image_a6a47fb55a923f91.jpeg': ('characters/david_full', 165),
    'Gemini_Generated_Image_069ed58435505ceb.jpeg': ('characters/asa_full', 168),
    'Gemini_Generated_Image_09e835cec6a660c1.jpeg': ('characters/jill_full', 160),
    'Gemini_Generated_Image_1b8fc9b8aadc4eb6.jpeg': ('characters/terry_full', 150),
    'Gemini_Generated_Image_327090f64927df09_1.jpeg': ('characters/karen_full', 156),
    'Gemini_Generated_Image_35ad073ca7f3536d.jpeg': ('characters/gary_full', 174),
    'Gemini_Generated_Image_74ea3d7e5d00e449.jpeg': ('characters/james_full', 156),
    'Gemini_Generated_Image_78ead80abc3eca1f.jpeg': ('characters/peter_full', 162),
    'Gemini_Generated_Image_8759d2ddc60d70bb.jpeg': ('characters/katie_full', 168),
    'Gemini_Generated_Image_94e175b623698093.jpeg': ('characters/jackson_full', 166),
    'Gemini_Generated_Image_9c1cc21e2ad35942.jpeg': ('characters/phillip_full', 160),
    'Gemini_Generated_Image_e9bf93bca36fc619.jpeg': ('characters/ellen_full', 160),
    # ---- the Static, growing through October (stage 1 is day 1, stage 5 is Halloween)
    'Gemini_Generated_Image_9a9689007031e1ba.jpeg': ('static/static_day1', 225),
    'Gemini_Generated_Image_7f8fd6940544599d.jpeg': ('static/static_stage2', 240),   # redo with arms and legs
    'Gemini_Generated_Image_fb7e8359022463a4.jpeg': ('static/static_stage3', 258),
    'Gemini_Generated_Image_24891a753d8b3aea.jpeg': ('static/static_stage4', 274),
    'Gemini_Generated_Image_45428489cb006ba7.jpeg': ('static/static_day31', 290),
    'Gemini_Generated_Image_948ced91d0c63057.jpeg': ('characters/chris_full', 160),
    'Gemini_Generated_Image_fe8e60daab672b9f.jpeg': ('characters/jesse_full', 162),
    # ---- pests (two poses each; same size so the body stays the same scale)
    'Gemini_Generated_Image_4922fa06ab28e55c.jpeg': ('pests/lawn_flamingo_0', 124),
    'Gemini_Generated_Image_ab010a68cbaab95f.jpeg': ('pests/lawn_flamingo_1', 124),
    'Gemini_Generated_Image_1f18e75803980a98.jpeg': ('pests/crow_0', 120),       # wings half up
    'Gemini_Generated_Image_52632b4d22857ba5.jpeg': ('pests/crow_1', 112),        # wings up, swooping
    'Gemini_Generated_Image_6fec5fea0a6f28b8.jpeg': ('pests/crow_perch', 101),    # perched on the patio at night
    'Gemini_Generated_Image_1c5e8845e09b5ed2.jpeg': ('pests/gourdling_0', 110),   # walking
    'Gemini_Generated_Image_9472323c1f6c04d4.jpeg': ('pests/gourdling_1', 123),   # arms out
    'Gemini_Generated_Image_104ea24586fa2549.jpeg': ('pests/gourdling_2', 126),   # lashing vines
    'Gemini_Generated_Image_279cb4efa8f1ebde.jpeg': ('pests/vhs_bat_0', 110),     # wings out
    'Gemini_Generated_Image_185707080ea5a827.jpeg': ('pests/vhs_bat_1', 104),     # wings down, tape streaming
    'Gemini_Generated_Image_e1f07ca140d36739.jpeg': ('pests/mannequin_0', 140),   # reaching
    'Gemini_Generated_Image_07ea0c6627fe516b.jpeg': ('pests/mannequin_1', 138),   # lurching step
    'Gemini_Generated_Image_78bc0d1b65760d7f.jpeg': ('pests/wisp_0', 90),         # upright flame
    'Gemini_Generated_Image_c6066bb3566f6b62.jpeg': ('pests/wisp_1', 79),         # swishing tail
    'Gemini_Generated_Image_cda4d91b5688105a.jpeg': ('pests/dog_0', 110),         # leaping
    'Gemini_Generated_Image_1e76b76526a77b81.jpeg': ('pests/dog_1', 105),         # trotting
    'Gemini_Generated_Image_9003dd54ec6dbcce.jpeg': ('pests/grabbing_hand_0', 100),  # open claw
    'Gemini_Generated_Image_5ccd1a824458dbd3.jpeg': ('pests/grabbing_hand_1', 89),   # fist
    # ---- the Be Kind Rewind video lot arena (gates shut, then the right gate open after the win)
    'Gemini_Generated_Image_bb2c9d7e93398219.jpeg': ('bg/arena_be_kind_rewind', BG),
    'Gemini_Generated_Image_7068c5bb1ed21c7a.jpeg': ('bg/arena_be_kind_rewind_open', BG),
}
# pieces cut from a sheet: (source, box in source pixels, name, size)
CROPS = [
    ('input_file_22.png', (60, 950, 420, 1210), 'pests/beagle_0', 92),     # Calvin running
    ('input_file_22.png', (460, 950, 780, 1210), 'pests/beagle_sit', 80),  # Calvin sitting
    ('input_file_33.png', (0, 0, 704, 704), 'patio/deck_0', None),
    ('input_file_33.png', (704, 0, 1408, 704), 'patio/deck_1', None),
]


# animation frames that only have one painted pose yet: the same image stands in for both
COPIES = [('pests/beagle_0', 'pests/beagle_1'), ('pests/feral_inflatable_0', 'pests/feral_inflatable_1'),
          ('pickups/wood', 'patio/log')]   # David carries the same bundle of logs to the fire


def night(im):
    """The backyard at night: the dusk painting, darkened and pushed toward moonlit violet."""
    from PIL import ImageEnhance
    im = ImageEnhance.Brightness(im.convert('RGB')).enhance(0.42)
    return Image.blend(im, Image.new('RGB', im.size, (40, 30, 70)), 0.28)


def cut_white(im, tol=232, holes_out=True):
    """Make the white background transparent: only near-white pixels connected to the border go."""
    im = im.convert('RGBA')
    px = im.convert('RGB')
    w, h = im.size
    mask = Image.eval(px.convert('L'), lambda v: 255 if v >= tol else 0)
    # near-white must also be unsaturated
    r, g, b = px.split()
    spread = Image.eval(Image.merge('RGB', (r, g, b)).convert('HSV').split()[1], lambda s: 255 if s < 28 else 0)
    mask = Image.composite(mask, Image.new('L', im.size, 0), spread)
    seeds = [(x, 0) for x in range(0, w, 12)] + [(x, h - 1) for x in range(0, w, 12)] + [(0, y) for y in range(0, h, 12)] + [(w - 1, y) for y in range(0, h, 12)]
    for s in seeds:
        if mask.getpixel(s) == 255:
            ImageDraw.floodfill(mask, s, 128)
    # big pure-white pockets closed in by the outline (inside a leash loop, between an arm and the body)
    # are background too; small ones (eye whites, highlights) stay
    import numpy as np
    holes = Image.eval(Image.eval(px.convert('L'), lambda v: 255 if v >= 246 else 0), lambda v: v)
    holes = ImageChops.multiply(holes, Image.eval(mask, lambda v: 255 if v == 255 else 0))
    min_area = int(w * h * 0.0008)
    arr = np.asarray(holes)
    tries = 0
    while holes_out and tries < 400:
        ys, xs = np.nonzero(arr == 255)
        if len(xs) == 0:
            break
        tries += 1
        ImageDraw.floodfill(holes, (int(xs[0]), int(ys[0])), 64)
        arr = np.asarray(holes)
        area = int((arr == 64).sum())
        if area >= min_area:
            mask.paste(128, mask=Image.eval(holes, lambda v: 255 if v == 64 else 0))
        holes = Image.eval(holes, lambda v: 32 if v == 64 else v)
        arr = np.asarray(holes)
    bgm = Image.eval(mask, lambda v: 255 if v == 128 else 0).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    alpha = Image.eval(bgm, lambda v: 255 - v)
    im.putalpha(ImageChops.multiply(alpha, im.getchannel('A')))
    return im


# pale creatures whose bright insides would be mistaken for enclosed background
KEEP_HOLES = {'pests/wisp_0', 'pests/wisp_1'}


def sprite(im, size, name=''):
    if im.mode != 'RGBA' or im.getchannel('A').getextrema()[0] == 255:
        im = cut_white(im, holes_out=name not in KEEP_HOLES)
    a = im.getchannel('A').point(lambda v: 255 if v > 24 else 0)
    im = im.crop(a.getbbox())
    if size:
        k = size / max(im.size)
        im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
    return im


def pumpkin_display():
    """Until Chris paints one: a harvest display built from painted pieces (corn
    stalks, a big hay bale, jack-o'-lanterns on top), so decor pumpkins never look
    like the single pumpkin pickup."""
    def load(n, w):
        im = Image.open(OUT / f'{n}.png').convert('RGBA')
        return im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    corn, bale, jack = load('landmarks/corn_shock', 70), load('patio/hay_bale', 140), load('patio/jack_o_lantern', 46)
    W, H = 170, 160
    c = Image.new('RGBA', (W, H))
    c.alpha_composite(corn, (8, H - bale.height - corn.height + 40))
    c.alpha_composite(corn.transpose(Image.FLIP_LEFT_RIGHT), (W - corn.width - 8, H - bale.height - corn.height + 40))
    c.alpha_composite(bale, ((W - bale.width) // 2, H - bale.height))
    top = H - bale.height - jack.height + 22
    for x in (32, 92):
        c.alpha_composite(jack, (x, top))
    c.alpha_composite(load('patio/jack_o_lantern', 54), ((W - 54) // 2, top - 26))
    c.crop(c.getbbox()).save(OUT / 'landmarks/pumpkin_display.png')


def wide_screen(im, sheet=(572, 108), sheet_top=138):
    """The painted movie screen, made as wide as the night's picture (564x100 above the
    deck): the posts stay as painted and a slice of the middle repeats until the sheet is
    wide enough. Rows of padding put the sheet's top sheet_top px above the sprite's foot
    (painted sprites stand at 92% of their height)."""
    import numpy as np
    im = cut_white(im, holes_out=False)        # the sheet stays: a white border round the picture
    im = im.crop(im.getchannel('A').point(lambda v: 255 if v > 24 else 0).getbbox())
    # the sheet: the longest run of bright cloth down the middle column and across the middle row
    lum = np.asarray(im.convert('L'))
    h, w = lum.shape

    def run(line):
        best, start, cur = (0, 0), None, 0
        for i, v in enumerate(list(line) + [0]):
            if v > 205:
                start = i if start is None else start
            elif start is not None:
                if i - start > best[1] - best[0]:
                    best = (start, i)
                start = None
        return best
    y0, y1 = run(lum[:, w // 2])
    x0, x1 = run(lum[(y0 + y1) // 2])
    k = sheet[1] / (y1 - y0)
    im = im.resize((round(w * k), round(h * k)), Image.LANCZOS)
    x0, x1, y0 = round(x0 * k), round(x1 * k), round(y0 * k)
    w, h = im.size
    need = sheet[0] - (x1 - x0)
    if need > 0:
        left, right = im.crop((0, 0, w // 2, h)), im.crop((w // 2, 0, w, h))
        strip = im.crop((w // 2 - 60, 0, w // 2 + 60, h))
        out = Image.new('RGBA', (w + need, h))
        out.alpha_composite(left, (0, 0))
        x = w // 2
        while x < w // 2 + need:
            out.alpha_composite(strip, (x, 0))
            x += strip.width
        out.alpha_composite(right, (w // 2 + need, 0))
        im = out
    # foot at 92% of the height: pad so the sheet's top lands sheet_top above it
    H = round((y0 + sheet_top) / 0.92)
    pad = Image.new('RGBA', (im.width, max(H, im.height)))
    pad.alpha_composite(im, (0, 0))
    return pad


def main(src):
    src = pathlib.Path(src)
    n = 0
    for f, (name, size) in ART.items():
        p = src / f
        if not p.exists():
            print('missing', f)
            continue
        im = Image.open(p)
        if size == BG:
            im = im.convert('RGB').resize((1280, 720), Image.LANCZOS)
        elif size == SCREEN:
            im = wide_screen(im)
        else:
            if name.startswith(HI_PREFIX) or name in HI_NAMES:
                # a sharp copy at three times the size for the dialogue close-ups (Art.sharp)
                hi = sprite(Image.open(p), size * HI_SCALE, name)
                (OUT / f'{name}_hi.png').parent.mkdir(parents=True, exist_ok=True)
                hi.save(OUT / f'{name}_hi.png')
            im = sprite(im, size, name)
        out = OUT / f'{name}.png'
        out.parent.mkdir(parents=True, exist_ok=True)
        im.save(out)
        n += 1
    for f, box, name, size in CROPS:
        if not (src / f).exists():
            continue
        im = Image.open(src / f).crop(box)
        im = sprite(im, size) if size else im.convert('RGB').resize((84, 84), Image.LANCZOS)
        out = OUT / f'{name}.png'
        out.parent.mkdir(parents=True, exist_ok=True)
        im.save(out)
        n += 1
    for a, b in COPIES:
        if (OUT / f'{a}.png').exists():
            Image.open(OUT / f'{a}.png').save(OUT / f'{b}.png')
            n += 1
    if (OUT / 'bg/backyard_dusk.png').exists():
        night(Image.open(OUT / 'bg/backyard_dusk.png')).save(OUT / 'bg/backyard_night.png')
        n += 1
    if not (src / 'pumpkin_display.png').exists():
        pumpkin_display()
    print(f'imported {n} images into {OUT}')


if __name__ == '__main__':
    if sys.argv[1:] == ['--derived']:
        pumpkin_display()
    else:
        main(sys.argv[1])
