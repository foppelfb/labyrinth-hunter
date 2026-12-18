# Giant model

Put the model here as `giant.glb`. The game uses it on the next start; without it, the box placeholder is shown.

- **Pose and size:** rig in an A-pose, arms close to the body. Corridors are 3.7 m wide, so at 13.9 m tall keep it under about 3.5 m wide.
- **Animations:** walk, idle and attack, named in `config/game.tres` (`giant_anim_*`). Walk in place (no root motion); `giant_anim_walk_speed` matches the feet to the ground.
- **Weight:** aim for 20-40k triangles and 2K textures, for the web build.

The model is scaled to `giant_model_height` with its lowest point on the floor. If the size comes out wrong (common with rigged models), set `giant_model_scale`. If it walks backwards, change `giant_model_yaw`. These are in `config/game.tres`. Sight is measured from `giant_eye_height`, whatever the model looks like.

## Other models

- `pillar_of_light.glb` is the beacon at the exit. `models/originals/` holds the doorway and the large full-detail models (Godot ignores that folder); `tools/make_icons.gd` renders the HUD pictures from the doorway and the pillar into `textures/icon_*.png`. Re-run it after changing a model.
