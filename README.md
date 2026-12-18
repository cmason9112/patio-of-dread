# Hall-oween: Patio of Dread

An offline action-adventure / roguelike / patio-builder for October. David has been chosen by **The Static**, a shadowy Halloween entity, to fill his patio with guests, spooky decor and Halloween movies. Every night's vibes feed The Static. Keep it fed and it appears after the last film.

This branch is the **gray-box prototype**: the first week of October with placeholder shapes, so the loop and the numbers can be tested before art goes in. Design doc: see the project thread.

## Running it

1. Install [Godot 4.4+](https://godotengine.org/download) (built and tested with 4.8 stable, standard build, no C#).
2. Open Godot, choose **Import**, and pick `project.godot` in this folder.
3. Press **F5** (Play).

## The loop

| Phase | What you do |
| --- | --- |
| **Outing** (day) | Explore one room before sunset. Walk over piles to gather wood, pumpkins, fabric, parts and candy. Fight off pests. Grab the film tape. Press interact next to the guest to invite them. Exit right to go home. Late = 75% of the haul, knocked out = 50%. |
| **Dusk** (build) | Spend resources on the 8x5 patio grid. Seats, snack tables, cider, decor (Dread), comfort and warmth, power. Pick tonight's film (two on double features). |
| **Night** (screening) | Keep the fire fed from the woodpile, restock tables, answer guest wants, and shoo off Karen and the neighbor dogs. Matching films to guests' favorite genres builds vibes. |
| **Tally** | Vibes become Entity Power. Pick one of three Favors from The Static. Day 7 is a Toll Night: reach the target or the lights go out. |

## Controls

| Action | Keyboard / mouse | Controller |
| --- | --- | --- |
| Move | WASD / arrows, or click to walk (night) | Left stick / D-pad |
| Attack | Space, J or left click | X / Square |
| Dodge | Shift or K | B / Circle |
| Interact | E or L | A / Cross |
| Confirm | Enter | Start |
| Cancel / remove piece | Esc, Q or right click | Y / Triangle |

## Project layout

```
data/            all tunable content as JSON (films, guests, buildables, favors, season)
scripts/autoload data.gd (loads JSON) and game.gd (run state + all rules/math)
scripts/phases/  one script per screen: title, expedition, build, night, tally, ending
scripts/main.gd  swaps phases; handles --autotest and --shots
tests/           headless rule checks and a script compile check
```

Seasons are data-driven: `data/season_october.json` holds the calendar, tolls, difficulty, timers and events. A winter HALL-iday season is planned as another season file.

## Tests

```
godot --headless -s tests/run_tests.gd        # 95 rule checks
godot --headless -s tests/load_scripts.gd     # every script compiles
godot --headless --fixed-fps 60 -- --autotest # bot plays all 7 days at 10x speed
```

Screenshots of each phase: `godot --rendering-driver opengl3 -- --autotest --shots=/tmp/shots`.
