extends RefCounted
## What the Giant can pick up. Pure functions plus the scent trail.

const BODY_POINTS: Array[Vector3] = [
	Vector3(0, 1.7, 0), Vector3(0, 1.1, 0), Vector3(0, 0.2, 0),
	Vector3(0.3, 1.3, 0), Vector3(-0.3, 1.3, 0), Vector3(0, 1.3, 0.3), Vector3(0, 1.3, -0.3),
]


static func can_see(maze, eye: Vector3, player_pos: Vector3) -> bool:
	for offset in BODY_POINTS:
		if maze.raycast(eye, player_pos + offset).is_empty():
			return true
	return false


## Sound carries over walls, so distance is a straight line on the ground.
static func can_hear(listener: Vector3, source: Vector3, moving: bool, running: bool, config) -> bool:
	if not moving:
		return false
	var reach: float = config.run_noise_range if running else config.walk_noise_range
	return Vector2(listener.x - source.x, listener.z - source.z).length() <= reach


class Scent:
	const INTERVAL := 0.5
	var lifetime: float
	var points: Array[Dictionary] = []  # {pos, time}, oldest first

	func _init(p_lifetime: float) -> void:
		lifetime = p_lifetime

	func update(pos: Vector3, now: float) -> void:
		while not points.is_empty() and now - points[0].time > lifetime:
			points.pop_front()
		if points.is_empty() or now - points.back().time >= INTERVAL:
			points.append({"pos": pos, "time": now})

	## Freshest point in range that is newer than `after`, or {}.
	func pick(nose: Vector3, reach: float, after: float, now: float) -> Dictionary:
		for i in range(points.size() - 1, -1, -1):
			var p := points[i]
			if p.time <= after or now - p.time > lifetime:
				break
			if Vector2(nose.x - p.pos.x, nose.z - p.pos.z).length() <= reach:
				return p
		return {}
