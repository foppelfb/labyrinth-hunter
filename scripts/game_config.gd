extends Resource
## All tunable values. Edit config/game.tres; no code changes needed.

@export_group("Maze")
@export var maze_width := 15
@export var maze_height := 15
@export var cell_size := 4.0
@export var wall_height := 3.5
@export var wall_thickness := 0.3
## Up to this share of dead ends get a second way out, making circular routes. 0 for none.
@export_range(0.0, 1.0) var loop_share := 0.5
## Each maze gets between 0 and this many open rooms.
@export var max_rooms := 4

@export_group("Levels")
## Each level's maze has this many times the floor area of the one before. maze_width
## and maze_height above are the size of level 1.
@export var level_growth := 1.15
@export var max_maze_side := 41
## One more Giant joins at every level that is a multiple of this.
@export var levels_per_giant := 5

@export_group("Score")
@export var points_per_level := 1000
@export var time_penalty := 25
@export var time_penalty_seconds := 10.0
@export var door_cost := 100
@export var beacon_cost := 100

@export_group("Online")
## The leaderboard service (server/scoreboard). Keep the trailing slash; empty turns it off.
@export var online_url := "https://foppel.de/maze/scoreboard/"

@export_group("Speeds")
@export var walk_speed := 3.0
@export var giant_speed := 4.5
@export var run_speed := 6.0

@export_group("Giant")
@export var giant_eye_height := 6.3
@export_file("*.glb") var giant_model_path := "res://models/giant.glb"
@export var giant_model_height := 8.0
## 0 fits the model to giant_model_height; set a value if that comes out wrong.
@export var giant_model_scale := 0.0
## glTF models face +Z and the game's forward is -Z, hence 180.
@export var giant_model_yaw := 180.0
## Animation names in the model. A missing one falls back to any name containing walk, idle or attack.
@export var giant_anim_walk := "Casual_Walk"
@export var giant_anim_idle := "Alert"
@export var giant_anim_attack := "Angry_Ground_Stomp_2"
## Metres per second the walk covers at normal playback, so the feet do not slide.
@export var giant_anim_walk_speed := 4.1
@export var catch_radius := 2.2
## When a trail goes cold the Giant stops to look and listen this long. 0 turns it off.
@export var giant_listen_time := 4.0
@export var walk_noise_range := 15.0
@export var run_noise_range := 40.0
@export var smell_range := 9.0
@export var scent_lifetime := 30.0

@export_group("Tools")
@export var door_count := 3
@export var door_reach := 2.5
@export var paint_reach := 4.0
@export var beacon_count := 3
@export var beacon_duration := 8.0
## The pillar model is scaled up by this much; about the width of a corridor.
@export var beacon_model_scale := 4.0

@export_group("Bird's-eye view")
@export var intro_hold := 2.0
@export var flight_time := 3.0
@export_range(30.0, 90.0) var overhead_tilt := 55.0
