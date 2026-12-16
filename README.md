# mario-godot

A one-level Mario game implemented with Godot 4.7. For learning and research purposes only.

## Demo

<video src="docs/demo.mp4" controls width="800"></video>

[Download the demo video](docs/demo.mp4)

## Running

Open the folder in Godot 4.7 and run the project, or from the project root:

```bash
godot --path .
```

Controls:

| Key | Action |
| --- | --- |
| Arrow left / right | Move |
| Arrow down | Crouch (big/fire Mario only) |
| Arrow up | Menu cursor |
| `A` | Jump / menu confirm |
| `S` | Run / fire ball / menu confirm |
| `Enter` | Menu confirm |

## Features

- Complete game flow: title menu, load / time out / game over screens, level, flag pole and
  castle ending, lives and the half-level restart point.
- Mario's full state machine: walk, run, variable-height jump, crouch, transformations,
  star invincibility, hurt invincibility and fire balls.
- Goombas, Koopas and sliding shells, bricks, coin boxes, coins, mushrooms, fire flowers,
  stars, 1-up mushrooms, floating scores and checkpoint-triggered enemy spawns.
- Bitmap-font HUD, 400-second countdown, music state machine and sound effects.

## How it works

- `project.godot`: 800x600 viewport, 60 physics ticks/s, nearest texture filter, autoloads
  `GameInfo`, `Gfx`, `SoundManager`, main scene `res://scenes/main.tscn`. The input map is
  registered in `scripts/core/game_info.gd`.
- `scripts/core/gfx.gd`: `Gfx.frame(sheet, x, y, w, h, color_key)` crops a region from a
  sprite sheet, turns the color key into alpha and caches it as an `ImageTexture`.
  `Sprite2D.centered = false` and `scale` enlarge frames with `int(w * mult)` and top-left
  rects (`2.5` for sprites, `2.69` for tiles, `2.9` for HUD text, `2.679` for the background).
  Color keys: black for `mario_bros`, `tile_set`, `item_objects`, `smb_enemies_sheet`;
  `(92,148,252)` for `text_images`; `(255,0,220)` for `title_screen`.
- `scripts/core/constants.gd`: constants and state names. `scripts/core/game_flow.gd`,
  `scripts/ui/menu.gd` and `scripts/ui/load_screen.gd` form the state machine;
  `scripts/core/sound_manager.gd` handles music transitions.
- `scripts/level/level_data.gd`: hardcoded level geometry (ground, pipes, steps, bricks,
  coin boxes, enemy spawn groups, checkpoints, flag pole). The level is a single scaled
  background image plus invisible collision rectangles, without a tile map.
- `scripts/level/level1.gd`: update, collision, scoring and end-game logic. Physics is
  deliberately **not** Godot's `CharacterBody2D`: it runs at a fixed 60 Hz with px/frame
  values, axis-separated `Rect2` overlaps and manual snapping, plus the `+1 px` ground
  probe. `scripts/level/physics.gd` supplies `snapi()` (round-half-away-from-zero) and
  half-open `Rect` overlap.
- `scripts/entities/`: one script per entity type (`mario`, `enemy`, `brick`, `coin_box`,
  `coin`, `powerup`, `score`, `flagpole`, `entity` base). `scripts/ui/overhead_info.gd`
  builds the HUD from the `text_images.png` bitmap font.
- `Camera2D` implements one-way scrolling: trigger at the left third, half speed in the
  left half of the screen, clamped to x=8287 (level width 9087).

## Project layout

```
assets/      graphics, music and sound
scenes/      main scene
scripts/
  core/      constants, state flow, sprite cropping, audio
  level/     level geometry, physics helpers, main level logic
  entities/  Mario, enemies, blocks, items, scores
  ui/        menu, transition screens, HUD
```

## Headless checks

```bash
godot --headless --path . --editor --quit
godot --headless --path . --quit-after 300 -- --start-level --dump-stats
```

Optional user args (after `--`): `--start-level`, `--state "<name>"`, `--start-x N`,
`--auto-play`, `--auto-jump`, `--trace`, `--dump-stats`, `--screenshot`.
Audio is disabled in headless mode because there is no audio device.

## Disclaimer

For learning and research purposes only; not for commercial use.
