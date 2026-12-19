# Hall-oween: Patio of Dread

An offline action-adventure / roguelike / patio-builder for October. David has been chosen by **The Static**, a shadowy Halloween entity, to fill his patio with guests, spooky decor and Halloween movies. Every night's vibes feed The Static. Keep it fed and it appears after the last film.

This build covers **all of October** at 123 North Street: four zones that open week by week, a boss at the end of each week, four Toll Nights, and a five-film Halloween marathon with three possible endings. Design doc: see the project thread.

## Running it

1. Install [Godot 4.4+](https://godotengine.org/download) (built and tested with 4.8 stable, standard build, no C#).
2. Open Godot, choose **Import**, and pick `project.godot` in this folder.
3. Press **F5** (Play).

## The loop

| Phase | What you do |
| --- | --- |
| **Outing** (day) | Pick a zone (new ones open on days 8, 15 and 22), then explore its three screens before sunset (150 s in week one, 15 s less each week). Walk over piles to gather wood, pumpkins, fabric, parts and candy. Fight off pests. Grab the film tape. Press interact next to the guest to invite them. Exit right to go home. Late = 75% of the haul, knocked out = 50%. Every day lays the zone out fresh: the two lead-in screens swap order, piles come scattered, in clumps, along a trail or round the edges, 7 to 10 solid landmarks (parked cars, leaf piles, giant pumpkins, benches, dead trees, an old well) stand in new spots, and the weather changes (fog lets you sneak closer to pests, drizzle slows them, wind blows in extra piles). Hold attack to charge a big swing: it hits everything around David for double damage. David walks at 215 on outings and 235 at night; the Quick Feet (+20%) and Static Sprint (+30%) favors speed him up. |
| **Dusk** (build) | Spend resources on the 8x5 patio grid. Seats, snack tables, cider, decor (Dread), comfort and warmth, power. New pieces unlock each week: Scarecrow and Pumpkin Throne (day 8), Popcorn Cart and Neon Sign (day 15), Coffin Couch and Static Antenna (day 22). Pick tonight's film (two on double features). Click a placed piece to upgrade it: level 2 gives +50% of its stats for one more build cost, level 3 gives +100% for double the cost plus 1 ecto. Seats and power use stay the same, and snack tables hold more snacks. Gold pips show each piece's level. Guests spread across all the snack tables. |
| **Night** (screening) | Pre-show first: guests arrive and mingle, and chatting with them (E) adds a loyalty heart and gets you a gift. Then the film plays on the screen as a short silhouette movie. Keep the fire in its cozy band, restock tables, relight jack-o'-lantern candles, and shoo off Karen and the neighbor dogs. From week 2 crows raid the tables, from week 3 trick-or-treaters want candy at the gate (or they TP the yard), and from week 4 static wisps drift off the screen at your guests. Toll Nights glow red with the Static leaning in, and Halloween lines the fence with jack-o'-lanterns. The on-screen jump scare makes the patio scream. |
| **Tally** | Vibes become Entity Power. Pick one of three Favors from The Static. Days 7, 14, 21 and 28 are Toll Nights: reach the target or the lights go out. Day 31 is the Halloween marathon, and the Static's final verdict: **The Rising**, **A Stirring** or **Lights Out**. |

Night events (Karen, the loose dogs, the TV glitch, crows, trick-or-treaters, static surges) run on timers set in `night_events` in the season file: each has a delay before it can first appear, a rest after it is dealt with, and an expected count per film.

## Story scenes

All dialogue is text only and lives in `data/dialogue.json`. It plays in a pop-up where David and one other character face each other, with the line typed out below them. E, Enter or a click moves on. Esc skips.

- **Opening:** On September 30th the projector clicks on by itself, and the Static introduces itself.
- **Pre-show chats:** Each guest has three conversations, which play in order. The guest's gift comes at the end.
- **After each boss:** A short scene with the beaten boss.
- **Endings:** A last exchange with the Static before the ending card.

## Bosses

Each week's last outing ends at a boss who blocks the way home. Every boss fights on its own ground, the outing's last screen, announced with a title card: Black Matt's Driveway, the Heart of the Maze, the Rewind Video Lot and the Old Cemetery. Specs are in `data/season_october.json` under `bosses`; each fight is a script in `scripts/bosses/` built on `boss.gd`.

| Day | Zone | Boss | How to win |
| --- | --- | --- | --- |
| 6 | Cul-de-sac | **Black Matt** and Calvin | Matt whistles (**!**) and Calvin charges. Press interact to toss candy: Calvin stops to eat and Matt is wide open. Flamingos at half health, tennis balls near the end. Calvin comes home as a patio pet. |
| 13 | Pumpkin Patch | **The Gourd King** | He hides among identical scarecrows that sink and reshuffle. The real one has smoke curling off its straw. Decoys burst into crows. Near the end he lobs flaming pumpkins: step out of the shadow. |
| 20 | Old Town | **Be Kind, Rewind** | Its eyes lock on, then a beam fires along the line. Get caught and you're rewound three seconds and hurt. Firing overheats it, and only then can it be damaged. VHS bats, then a double beam. |
| 27 | Hollow Woods | **The Groundskeeper** | Can't be hurt until you shine the flashlight (interact) on him. Keep your distance from the shovel. Grabbing hands claw out of the graves. |

## Controls

Every key can be rebound in Settings (title screen or pause menu).

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move | WASD / arrows, or click to walk (night) | Left stick / D-pad |
| Attack | Space, J or left click | X / Square |
| Dodge | Shift or K | B / Circle |
| Interact / talk | E or L | A / Cross |
| Confirm | Enter | Start |
| Remove piece (dusk) | Q, Backspace or right click | Y / Triangle |
| Pick a piece (dusk) | Z / X, or click | LB / RB |
| Pick a film (dusk) | F, or click | RT |
| Pause | Esc or P | Back / Select |

## Playing a build

- **Windows:** unzip `PatioOfDread-windows.zip` and double-click `PatioOfDread.exe`. It isn't code-signed, so Windows SmartScreen may ask first ("More info", then "Run anyway").
- **Browser:** the web build needs to be served over http, not opened from disk. Unzip `PatioOfDread-web.zip`, run `python3 -m http.server` in that folder, and open http://localhost:8000. Any static host (itch.io, GitHub Pages, Netlify) works too.
- To rebuild: install the Godot 4.8 export templates, then `godot --headless --export-release "Windows" builds/windows/PatioOfDread.exe` and `godot --headless --export-release "Web" builds/web/index.html`.

## Project layout

```
data/            all tunable content as JSON (films, guests, buildables, favors, season)
scripts/autoload data.gd (loads JSON), game.gd (run state + all rules/math), audio.gd (music, ambience, sound)
scripts/phases/  one script per screen: title, intro, expedition, build, night, tally, ending
scripts/dialogue.gd  the conversation pop-up
scripts/pause_menu.gd, settings_menu.gd  pause and settings (volumes, fullscreen, key rebinding; saved to user://settings.cfg)
scripts/bosses/  boss.gd (shared rules) plus one script per boss
scripts/main.gd  swaps phases; handles --autotest and --shots
scripts/art.gd   sprite and puppet drawing
assets/art/      rendered sprites + manifest (from tools/art/build.py)
assets/audio/    music, ambience loops and sound effects (from tools/audio/build_audio.py)
tools/art/       the art source: Python that draws SVG
tools/audio/     builds the audio: encodes music, picks CC0 effects, synthesizes the rest
tests/           headless rule checks and a script compile check
```

Seasons are data-driven: `data/season_october.json` holds the calendar, tolls, difficulty, timers and events. A winter HALL-iday season is planned as another season file.

## Art

All art is generated from code, in `tools/art/`:

- `style.py` (palette, David, the Static), `guests.py` (the guests, Karen, Black Matt), `echoes.py` (Villain Echoes), `props.py` (pickups, Cul-de-sac pests, dogs, patio pieces, backgrounds) `zones.py` (the other three zones, their pests, boss props, the Groundskeeper) and `arenas.py` (the four boss arenas and the outing landmarks) draw layered SVG.
- `build.py` renders everything to `assets/art/` with headless Chromium and writes `assets/art/manifest.json`: each image's offset from its origin and, for characters, the joint each puppet part turns around.
- `scripts/art.gd` draws sprites and animates the puppets (walk, idle breathing, cheering, sitting) from that manifest.

To regenerate after changing a drawing: `python3 tools/art/build.py` (needs Pillow and Node with Playwright).

Fonts: Chewy by Kimberly Geswein, Apache License 2.0 (`assets/fonts/LICENSE-Chewy.txt`).

## Sound

- Music is Chris's Suno tracks: `outing` on outings, `dusk` while building, `title` on the title screen, `movie_night` on nights and the tally, a track for each boss fight, and a stinger for each ending. `data/audio.json` says which track, level and ambience each phase uses. Changing phase crossfades the music and ambience.
- Each zone has its own ambience loop, and the patio has crickets and wind, a fire whose crackle follows the fuel, and crowd chatter during the pre-show.
- Sound effects come from the CC0 SFX Kit by Wyzowl plus CC0 recordings for the dogs, Calvin, crows, owl, screams, Karen and footsteps. Wind, crickets, fire and chatter are synthesized. See `assets/audio/CREDITS.md`.
- Rebuild with `python3 tools/audio/build_audio.py --kit <sfx kit sounds dir> --music <folder of WAVs> --samples <folder of recordings>` (needs numpy and ffmpeg).

## Tests

```
godot --headless -s tests/run_tests.gd        # 270 rule checks
godot --headless -s tests/load_scripts.gd     # every script compiles
godot --headless --fixed-fps 60 -- --autotest # bot plays all 31 days at 10x speed
```

Screenshots of each phase: `godot --rendering-driver opengl3 -- --autotest --shots=/tmp/shots` (add a run without `--autotest` to capture the title screen; `--day=6 --shot-delay=3.5` captures the boss fight). Run `godot --headless --import` once first on a fresh checkout so the images are imported.
