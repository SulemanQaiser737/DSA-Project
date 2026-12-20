# Run and Gun Prototype

A lightweight Godot 4 side-scrolling shooter prototype. The player uses sprite-sheet animations in `Sprites/`; the rest of the art is drawn from simple shapes in GDScript.

The current build includes a tilemap route with raised platforms and jump gaps, parallax scenery, patrolling soldiers, chargers, aiming turrets, player health and lives, hit invincibility, and checkpoints. Falling into a gap costs a life and respawns at the latest checkpoint. Pick up machine guns, shotguns, and flamethrowers for limited ammo; when a weapon runs out, the pistol returns. Grenades damage enemies and crates in a blast radius. Crates drop a random item. The player can ride a tank, rescue POWs for rewards, and use a knife against nearby enemies. The level ends with a three-phase boss; score and high score appear on the result screen, and the high score is saved locally.

Milestone 6 adds pooled bullets and visual effects, generated placeholder sound effects and looping music, explosion camera shake, muzzle flashes, hit sparks, and explosion particles. The main menu and pause menu both open the settings panel for master volume and fullscreen. Volume and fullscreen choices are saved locally.

## Player animations

The player uses the named clips from `scenes/player.tscn` and fills in missing clips from the labeled sheets in `Sprites/`. The state mapping is **idle** for standing, **run** for ordinary movement, **move** while aiming or airborne, **crouch** while crouched, **shoot** while firing, **grenade** while throwing, **slash** for the knife, **hurt** after damage, and **dead** after losing health. The sprite flips to face left or right with the player.

## Run

Open this folder in Godot 4.x and press **F5** to open the main menu, then choose **Start Game**. To run the game in its own window in Godot 4.8, choose the **Disabled** game embedding mode in the Game workspace toolbar, or set **Editor Settings → Run → Window Placement → Game Embed Mode** to **Disabled**. The playable level scene is `scenes/main.tscn`.

## Controls

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move | A / D or ← / → | Left stick or D-pad |
| Jump | Space | A / Cross |
| Aim up | W or ↑ | D-pad up |
| Crouch / aim down | S or ↓ | D-pad down |
| Shoot | J or Ctrl | RB or right trigger |
| Grenade | G | LB |
| Interact / enter / exit | E | Y / Triangle |
| Knife | F | B / Circle |
| Tank cannon | K | X / Square |
| Pause / resume | Esc | Start |

Jump height depends on how long jump is held. The camera follows as the player moves right and does not scroll back when the player turns around. Soldiers and turrets shoot back, while chargers rush toward you. Shoot wooden crates to break them open; the HUD shows current weapon ammo, grenades, score, health, lives, and checkpoint. Press E near the tank to board or leave; while driving, J fires the machine gun and K fires the cannon. Press E beside a POW to rescue them. Press F near an enemy to stab it.

Choose **Settings** from the main menu or pause menu to adjust master volume or toggle fullscreen. The placeholder sounds are generated in `scripts/audio_manager.gd`, so they can be replaced later with imported audio streams.

## Project layout

- `scenes/` contains the level, player, enemy, projectile, boss, crate, and pickup scenes.
- `scripts/` contains movement, combat, enemy behavior, level generation, pooling, audio, and placeholder drawing code.
- `ui/` contains the main menu, pause menu, settings, and game-over / level-complete screens.
- `assets/` and `audio/` are ready for swappable art and sound assets.
