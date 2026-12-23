# Arena Survivor

A small 3D arena survivor made in Godot 4. Survive wave after wave of enemies, pick 1 of 3 upgrades between waves, and chase a high score.

Solo project, built as a learning and portfolio piece.

## Gameplay
- Survive escalating waves in a sunken arena. Every 5th wave has a boss.
- After each wave, choose 1 of 3 random upgrades from a pool of 17 (extra bullets, piercing, crits, lifesteal, regeneration, dash upgrades and more).
- Enemies get tougher and faster each wave, and some spawn as gold elites.
- Score for kills and wave clears, with your best score saved between runs.

## Controls
| Input | Action |
| --- | --- |
| WASD | Move |
| Mouse | Aim |
| Left click (hold) | Shoot |
| Shift | Dash |
| Esc | Pause |

## Enemies
| Enemy | Appears | Behaviour |
| --- | --- | --- |
| Grunt (red) | Wave 1 | Chases and hits you |
| Speeder | Wave 2 | Fast, low health |
| Tank | Wave 3 | Slow, lots of health |
| Shooter (blue) | Wave 4 | Keeps its distance and fires shots |
| Boss | Every 5th wave | Chases and fires a fan of shots, enraged below half health |
| Charger (orange) | Wave 6 | Winds up, then rushes in a straight line |
| Swarm (pink) | Wave 7 | Groups of small, fast enemies |
| Splitter (green) | Wave 8 | Splits into two swarm enemies when killed |
| Elite (gold) | Wave 5+ | Any enemy with extra health, speed and points |

## Run from source
1. Install [Godot](https://godotengine.org/) 4.4 or newer (developed on 4.8).
2. Open this folder as a project.
3. Press F5 to run, or open `scenes/title.tscn` and press F6 to start from the title screen.

## Project layout
- `scenes/` scenes (`.tscn`)
- `scripts/` GDScript files
- `assets/` models, audio, fonts and the UI theme

## Credits
Made by Tin.

### Art, sound and fonts
Models, sound effects and fonts are by **[Kenney](https://kenney.nl)** and released under [CC0](https://creativecommons.org/publicdomain/zero/1.0/):
- [Space Kit](https://kenney.nl/assets/space-kit): spacecraft, terrain, rocks, hangars and the alien
- [Blaster Kit](https://kenney.nl/assets/blaster-kit): the player's blaster
- [Sci-fi Sounds](https://kenney.nl/assets/sci-fi-sounds): shooting, hit and explosion sounds
- [Kenney Fonts](https://kenney.nl/assets/kenney-fonts): Kenney Rocket, Kenney Future and Kenney Future Narrow

### Music
"UFO" by Akibakid, via Epidemic Sound.

### Engine
Built with [Godot Engine](https://godotengine.org/) (MIT license).
