# YOU AR AN IDOIT — Godot 4

This project now uses Godot-native level editing. There is no in-game level editor and no JSON level format. Every playable level is an editable `.tscn` scene.

## Run

1. Install Godot 4.x.
2. Open `project.godot` in Godot Project Manager.
3. Click Import, then Edit.
4. Press F6 to play the currently open level, or F5 to run the game through `scenes/main.tscn`.

The supplied music is `You_Are_An_Idiot.mp3` at the project root. The game currently plays `You_Are_An_Idiot_Loop.mp3`, an 8.2-second trimmed loop from the opening “YOU ARE AN IDIOT / AHAHA…” section. The original full-length file remains untouched. Loop playback is handled by `scripts/music_player.gd`.

World 1 now contains ten authored native scenes, `level_01.tscn` through `level_10.tscn`. The later levels use the complete 1100×650 viewport with tight platform spacing, permanent spikes, toggle spikes, and reusable ceiling head-bops. `scenes/objects/head_bop.tscn` is the reusable head-smash hazard.

Death handling now uses one shared path for spikes, void exits, and timeout: the player is hidden, a small monochrome burst expands at the death position, gameplay is frozen, and the level respawns after `death_respawn_delay` seconds in `scripts/game.gd` (default `0.85`). Spike detection uses both the normal `Area2D.body_entered` signal and a direct overlap fallback.

Respawns synchronously free the previous player and level roots before instantiating replacements. This prevents queued-old scenes, duplicate players, stale physics bodies, and duplicate finish/spike signals from surviving repeated deaths. Platform instances now have an explicit `platform_type`: permanent blocks are never registered in the toggle group, while Group A/B blocks update collision immediately.

Finish transitions are also one-shot now. The finish Area2D disables monitoring after its first valid player entry, the game ignores duplicate transition requests, and the last registered level stops at a completion message instead of falling back to level 1 and repeatedly incrementing progress.

The Godot crash was traced to the old synchronous finish transition: `body_entered` was still flushing physics queries while `load_level()` freed/recreated collision bodies. Level loads are now queued with `call_deferred()` and executed once the query flush completes. A headless Godot 4.7.2 editor parse and three-second game startup check completed without errors.

The lifecycle regression test is `tests/death_lifecycle_test.gd`. It completed 50 consecutive deaths with exactly one player, stable gameplay-object counts, and zero lingering death effects.

The background is an infinite screen-space notebook stripe field in `scenes/background.tscn`. Its Inspector controls are exposed by `scripts/notebook_background.gd`: spacing, line thickness, rotation speed, movement speed, randomness, curvature, transition smoothness, and secondary gray-line amount. The shader keeps each configuration as one coherent parallel group and smoothly transitions the group as a whole.

The visual overhaul adds reusable, collision-free decoration scenes: `scenes/objects/block_decoration.tscn` is attached to every block with four intentional industrial styles, `scripts/spike_decoration.gd` gives spikes layered geometric details, and `scripts/visual_effects.gd` provides controlled scanlines, fragments, and glitch pulses above gameplay but below the HUD. The notebook background shader and scene were not modified.

The animation layer adds `scenes/objects/fake_block.tscn` and `scenes/objects/glitch_layout.tscn`. Fake blocks are pure `Node2D` visuals with Inspector-selectable Flickering, Displaced, Fragmented, Duplicate, Unstable, and Corrupted behaviors. Glitch layouts animate only their own drawing layer. Both can be dragged into a level scene and configured without changing gameplay geometry. Level 1 and Level 2 include small example compositions under `VisualDecor`; the original collision layout remains separate.

Visual Effects V2 adds actual geometry corruption rather than background-line distortion: horizontal tear bands move in opposite directions, decorative sections fragment and reconstruct, ghost outlines duplicate and fade, and layout structures produce short glitch bursts. Additional reusable visual-only scenes are available at `scenes/objects/decorative_frame.tscn`, `industrial_panel.tscn`, `decorative_beam.tscn`, and `fragment_effect.tscn`. The audio asset is unchanged in this pass so it can be replaced by the creator's own clip.

Gameplay blocks now use `shaders/block_pattern.gdshader` on their existing Fill polygons. Group A defaults to animated diagonal stripes and Group B to drifting dots; the Inspector also exposes horizontal, vertical, crosshatch, checkerboard, dashed, small-square, broken-diagonal, and pixel patterns. The original `BlockDecoration` is hidden during normal play and briefly restored during each block's independent glitch event. Pattern animation is shader-UV based and does not move the block or collision shape.

Whole-screen glitching has been removed. Glitching remains limited to block surfaces and decorative visual objects; the notebook background is untouched.

Visual Effects V3 adds `scripts/visual_effect_profile.gd` and `scenes/effects/presets/`. Profiles expose organized General, Tearing, Fragmentation, Ghosting, Shivering, Flickering, Animation, Randomization, and Advanced settings. The reusable fake block accepts a profile, deterministic seed, Inspector preview toggles, and independent effect controls. `EffectsManager` in `scenes/main.tscn` provides global enable, intensity, frequency, animation speed, presets, pause, and reset controls without changing object configurations.

## Native level workflow

Open a level such as `scenes/levels/level_01.tscn`. Build it directly in Godot's 2D viewport. Use the FileSystem panel to drag in:

- `scenes/objects/block.tscn` — reusable StaticBody2D block. Set `toggle_group` to A or B in the Inspector.
- `scenes/objects/spike.tscn` — reusable Area2D spike. Set `spike_type` to Permanent or Toggle and choose its toggle group.
- `scenes/player/player_spawn.tscn` — reusable player spawn Marker2D.
- `scenes/objects/finish.tscn` — reusable Area2D level finish.

Use Godot's Grid Snap toolbar for precise placement. Duplicate nodes with Ctrl+D, resize by changing the instance scale, and keep objects organized under named level nodes. Save the level scene, then press F6 to play it.

The shared loader in `scripts/game.gd` loads level scenes from the `LEVELS` map. Add a new `.tscn` to that map when a level is ready. Do not construct level geometry in GDScript.

## Controls

W/S are reserved; A/D move, Space jumps and swaps groups, R restarts, and Esc pauses. The game remains keyboard-only during play. The project targets Windows and should also run under Wine with Godot's Compatibility renderer.
