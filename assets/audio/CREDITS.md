# Audio credits

## Music (assets/audio/music)
Made by Chris in Suno for Hall-oween: Patio of Dread.
- `outing.ogg`: "Patio of Dread - Day Outings" (outings and dusk)
- `title.ogg`: "Patio of Dread - Title Theme" (title screen)
- `movie_night.ogg`: "Patio of Dread - Movie Night" (nights, tally)
- `dusk.ogg`: "Patio of Dread - Dusk Build" (dusk)
- `boss_black_matt.ogg`, `boss_gourd_king.ogg`, `boss_be_kind_rewind.ogg`, `boss_groundskeeper.ogg`: the four boss fights
- `ending_rising.ogg`, `ending_stirring.ogg`, `ending_lights_out.ogg`: the ending stingers (play once)

## Sound effects from a library (assets/audio/sfx)
These come from **SFX Kit by Wyzowl** (https://github.com/wyzowl/sfx-kit), taken from its npm
packaging `@fastmotion/sfx` 0.7.0. License: **CC0 1.0** (public domain), so no credit is required.
We credit it anyway. The game name for each sound and its source file are listed in `KIT` in
`tools/audio/build_audio.py`. They were trimmed, made mono, limited and encoded to Ogg.

swing, swing_big, hit, hurt, pest_pop, pickup, pickup_big, favor, chat, gift, restock, log, candle,
yum, click, build, unbuild, glitch, tv_fixed, static_surge, wisp_catch, doorbell, tp, scare_hit,
boss_appear, boss_phase, boss_down, toll_pass, toll_fail, power_rise, dodge (sting_* are spares)

## Recorded samples (assets/audio/sfx)
CC0 recordings that Chris picked and uploaded: bark (the neighbor dogs), beagle_bark (Calvin), caw (crows),
scream (the jump scare), karen, step_0 and step_1 (footsteps), and hoot (the owl in the Hollow Woods).
They were trimmed to one call each and level-matched. The bark, caw and hoot recordings are also mixed
into the Cul-de-sac, Pumpkin Patch and Hollow Woods ambience loops. Rebuild with
`--samples <folder>`, naming each file as above.

## Made for this game (synthesized in tools/audio/build_audio.py)
Original sounds generated from code for this project, with no outside samples:
- loops (wind, crickets, fire, chatter and the town hum): amb_patio, amb_culdesac, amb_pumpkin_patch, amb_old_town, amb_hollow_woods, fire, chatter

To rebuild everything, see the header of `tools/audio/build_audio.py`.
