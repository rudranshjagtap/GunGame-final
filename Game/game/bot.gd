# Bot: the AI that plays a Player in the training arena.
# Only exists offline (Game.is_training), where this PC is the host and runs
# everything, so a bot just drives its Player node directly: it moves it,
# aims it and pulls the trigger through the same code a person's player uses.
# The difficulty (EASY / MEDIUM / HARD) only changes how well it plays (see
# LEVELS); HP, damage, speed caps and the gun are the same for everyone.
class_name Bot
extends RefCounted

const CELL := 32.0          # path-finding grid size in px

# Per difficulty:
#  react     s before it starts shooting at someone it just spotted
#  err       degrees its aim wobbles around the target
#  turn      how fast it can swing its aim (rad/s)
#  burst_on / burst_off   s of holding fire / s of pausing between bursts
#  sight     px it notices enemies from (needs a clear line too)
#  speed     x normal walk speed
#  strafe    0..1 how much it side-steps while fighting
#  lead      aims where a moving target is going
#  heal_at   goes for heal packs below this share of max HP (0 = never)
#  pickups   goes for ability pickups
#  dodge     chance to dash sideways when it gets hit
#  keep      distance in px it likes to fight from
const LEVELS := [
	{"react": 0.75, "err": 14.0, "turn": 4.0, "burst_on": 0.45, "burst_off": 0.9, "sight": 650.0,
		"speed": 0.8, "strafe": 0.0, "lead": false, "heal_at": 0.0, "pickups": false, "dodge": 0.0, "keep": 260.0},
	{"react": 0.45, "err": 9.0, "turn": 7.0, "burst_on": 0.7, "burst_off": 0.5, "sight": 800.0,
		"speed": 0.95, "strafe": 0.6, "lead": false, "heal_at": 0.4, "pickups": true, "dodge": 0.15, "keep": 320.0},
	{"react": 0.18, "err": 2.5, "turn": 16.0, "burst_on": 99.0, "burst_off": 0.0, "sight": 950.0,
		"speed": 1.0, "strafe": 1.0, "lead": true, "heal_at": 0.5, "pickups": true, "dodge": 0.4, "keep": 360.0},
]

var p: Player
var m: Node                 # the Match scene
var cfg: Dictionary
var nav: AStarGrid2D

var target: Player          # who we're after
var target_seen := false    # in sight right now
var _react := 0.0
var _think := 0.0
var _goal = null            # Vector2 we walk to, or null
var _path: Array[Vector2] = []
var _path_for := Vector2.INF
var _repath := 0.0
var _err := 0.0
var _err_to := 0.0
var _err_t := 0.0
var _side := 1.0
var _side_t := 0.0
var _burst := 0.0
var _firing := true
var _last_hp := Tuning.MAX_HP
var _stuck_at := Vector2.ZERO
var _stuck_t := 0.0
var _unstick := Vector2.ZERO
var _unstick_t := 0.0
var _wander_t := 0.0
var _wander_to := Vector2.ZERO


func _init(player: Player, match_node: Node, difficulty: int) -> void:
	p = player
	m = match_node
	cfg = LEVELS[clampi(difficulty, 0, LEVELS.size() - 1)]


func on_respawn() -> void:
	target = null
	target_seen = false
	_goal = null
	_path.clear()
	_last_hp = Tuning.MAX_HP


## Called from Player._physics_process instead of reading the keyboard.
func tick(delta: float) -> void:
	if not p.alive or not p.can_act or Game.phase != "match" or m.ended:
		p.velocity = Vector2.ZERO
		return
	if nav == null:
		nav = _nav_for(m, p)
	p.tick_timers(delta)

	_think -= delta
	if _think <= 0.0:
		_think = randf_range(0.12, 0.22)
		_pick_target()
		_pick_goal()

	var dir := _move_dir(delta)
	_aim(delta, dir)

	if p.dash_left > 0.0:
		p.dash_left -= delta
		p.velocity = p.dash_vel
	else:
		p.velocity = p.well_drag(dir * p.move_speed() * cfg.speed)
	p.move_and_slide()
	# Bots don't use the portal edges.
	var r := Tuning.RADIUS
	p.position = p.position.clamp(Vector2(r, r), Vector2(Tuning.ARENA - r, Tuning.ARENA - r))
	p.move_blend = move_toward(p.move_blend, 1.0 if p.velocity.length() > 5.0 else 0.0, delta / Tuning.SPREAD_BLEND)

	_shoot(delta)
	_dodge()


# ------------------------------------------------------------------ seeing

func _pick_target() -> void:
	var best: Player = null
	var best_score := INF
	var best_seen := false
	for o: Player in m.players.values():
		if o == p or not o.alive:
			continue
		var d := p.position.distance_to(o.position)
		var seen: bool = d <= cfg.sight and _clear(p.position, o.position)
		# Prefer someone in sight, then whoever is closest. The person
		# training counts as a bit closer, so the bots don't just fight each other.
		var score := d * (0.75 if o.is_local else 1.0)
		if o == target:
			score *= 0.7   # don't flip between two targets every moment
		if not seen:
			score += 5000.0
		if score < best_score:
			best_score = score
			best = o
			best_seen = seen
	if best_seen and (best != target or not target_seen):
		_react = cfg.react   # just spotted them: a moment before we shoot
	target = best
	target_seen = best_seen


func _clear(a: Vector2, b: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(a, b, 1)
	return p.get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## A path for a whole body, not just a thin ray: three parallel rays.
func _clear_wide(a: Vector2, b: Vector2) -> bool:
	var side := (b - a).normalized().orthogonal() * (Tuning.RADIUS - 2.0)
	return _clear(a, b) and _clear(a + side, b + side) and _clear(a - side, b - side)


# ------------------------------------------------------------------ moving

func _pick_goal() -> void:
	_goal = null
	var hp_share := float(p.hp) / Tuning.MAX_HP
	if cfg.heal_at > 0.0 and hp_share < cfg.heal_at:
		var pack = _nearest(m.heal_packs.values(), 900.0)
		if pack:
			_goal = pack.position
			return
	if target and target_seen:
		return   # fighting: _move_dir steers around them
	if cfg.pickups and m.held.get(p.peer_id, []).size() < Abilities.MAX_HELD:
		var pk = _nearest(m.pickups.values(), 750.0)
		if pk:
			_goal = pk.position
			return
	if target == null:
		return
	# Easy bots stroll around half the time instead of always hunting you down.
	if cfg.strafe == 0.0:
		_wander_t -= 0.2
		if _wander_t <= -4.0:
			_wander_t = 4.0 if randf() < 0.5 else 0.0
			_wander_to = Vector2(randf_range(150, Tuning.ARENA - 150), randf_range(150, Tuning.ARENA - 150))
		if _wander_t > 0.0:
			_goal = _wander_to
			return
	_goal = target.position


func _nearest(nodes: Array, max_d: float):
	var best = null
	var best_d := max_d
	for n in nodes:
		var d: float = p.position.distance_to(n.position)
		if d < best_d:
			best_d = d
			best = n
	return best


func _move_dir(delta: float) -> Vector2:
	# stuck on a corner: walk a random way for a moment
	_stuck_t -= delta
	if _stuck_t <= 0.0:
		_stuck_t = 0.8
		var wants_move: bool = _goal != null or (target and target_seen)
		if wants_move and p.position.distance_to(_stuck_at) < 12.0:
			_unstick = Vector2.RIGHT.rotated(randf() * TAU)
			_unstick_t = 0.45
			_path_for = Vector2.INF
		_stuck_at = p.position
	if _unstick_t > 0.0:
		_unstick_t -= delta
		return _unstick

	_side_t -= delta
	if _side_t <= 0.0:
		_side_t = randf_range(0.6, 1.4)
		_side = -_side if randf() < 0.7 else _side

	if target and target_seen and _goal == null:
		var to := target.position - p.position
		var d := to.length()
		var fwd := to / maxf(d, 1.0)
		var dir := Vector2.ZERO
		if d > cfg.keep + 120.0:
			dir += fwd
		elif d < cfg.keep - 100.0:
			dir -= fwd
		dir += fwd.orthogonal() * _side * cfg.strafe
		if cfg.strafe == 0.0 and d <= cfg.keep + 120.0:
			dir = Vector2.ZERO   # easy bots stand and shoot
		return dir.limit_length(1.0)

	if _goal == null:
		return Vector2.ZERO
	var goal: Vector2 = _goal
	if _clear_wide(p.position, goal):
		_path.clear()
		return (goal - p.position).normalized() if p.position.distance_to(goal) > 8.0 else Vector2.ZERO
	_repath -= delta
	if _repath <= 0.0 or _path.is_empty() or goal.distance_to(_path_for) > CELL * 2.0:
		_repath = 0.6
		_find_path(goal)
	while _path.size() > 1 and (p.position.distance_to(_path[0]) < 18.0 or _clear_wide(p.position, _path[1])):
		_path.pop_front()
	if _path.is_empty():
		return (goal - p.position).normalized()
	if p.position.distance_to(_path[0]) < 8.0:
		_path.pop_front()
		return Vector2.ZERO
	return (_path[0] - p.position).normalized()


func _find_path(goal: Vector2) -> void:
	_path_for = goal
	_path.clear()
	var a := _free_cell(_cell(p.position))
	var b := _free_cell(_cell(goal))
	if a.x < 0 or b.x < 0:
		return
	for c in nav.get_id_path(a, b, true):
		_path.append((Vector2(c) + Vector2(0.5, 0.5)) * CELL)


func _cell(v: Vector2) -> Vector2i:
	var n := nav.region.size.x
	return Vector2i(clampi(int(v.x / CELL), 0, n - 1), clampi(int(v.y / CELL), 0, n - 1))


## The closest walkable cell to c (c itself if it's free).
func _free_cell(c: Vector2i) -> Vector2i:
	if not nav.is_point_solid(c):
		return c
	for r in range(1, 5):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				var t := c + Vector2i(dx, dy)
				if nav.is_in_boundsv(t) and not nav.is_point_solid(t):
					return t
	return Vector2i(-1, -1)


## One walk grid per match, shared by every bot. Built from the real wall
## bodies, so it follows any change to the map.
static func _nav_for(match_node: Node, player: Player) -> AStarGrid2D:
	if match_node.has_meta("bot_nav"):
		return match_node.get_meta("bot_nav")
	var g := AStarGrid2D.new()
	var n := int(ceil(Tuning.ARENA / CELL))
	g.region = Rect2i(0, 0, n, n)
	g.cell_size = Vector2(CELL, CELL)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	var space := player.get_world_2d().direct_space_state
	var q := PhysicsShapeQueryParameters2D.new()
	var c := CircleShape2D.new()
	c.radius = Tuning.RADIUS + 2.0
	q.shape = c
	q.collision_mask = 1
	for x in n:
		for y in n:
			q.transform = Transform2D(0.0, (Vector2(x, y) + Vector2(0.5, 0.5)) * CELL)
			if not space.intersect_shape(q, 1).is_empty():
				g.set_point_solid(Vector2i(x, y))
	match_node.set_meta("bot_nav", g)
	return g


# ------------------------------------------------------------------ aiming and shooting

func _aim(delta: float, dir: Vector2) -> void:
	_err_t -= delta
	if _err_t <= 0.0:
		_err_t = randf_range(0.25, 0.5)
		_err_to = deg_to_rad(randf_range(-cfg.err, cfg.err))
	_err = lerpf(_err, _err_to, clampf(delta * 6.0, 0.0, 1.0))
	var want := p.aim
	if target and target_seen:
		var tp := target.position
		if cfg.lead:
			tp += target.vel * (p.position.distance_to(tp) / Tuning.BULLET_SPEED)
		want = (tp - p.position).angle() + _err
	elif dir.length() > 0.1:
		want = dir.angle()
	p.aim = rotate_toward(p.aim, want, cfg.turn * delta)


func _shoot(delta: float) -> void:
	_react = maxf(0.0, _react - delta)
	if not (target and target_seen):
		if p.ammo < Tuning.MAG / 2:
			p.start_reload()   # nobody around: top up
		return
	_burst -= delta
	if _burst <= 0.0:
		_firing = not _firing if cfg.burst_off > 0.0 else true
		_burst = (cfg.burst_on if _firing else cfg.burst_off) * randf_range(0.7, 1.3)
	var to := target.position - p.position
	if not _firing or _react > 0.0 or to.length() > Tuning.RANGE:
		return
	if absf(angle_difference(p.aim, to.angle())) > deg_to_rad(cfg.err + 10.0):
		return   # still swinging round
	if p.fire_cooldown > 0.0 or p.reload_left > 0.0:
		return
	if p.ammo > 0:
		p.fire_once()
	else:
		p.start_reload()


## Got hit: sometimes dash sideways out of the line of fire.
func _dodge() -> void:
	var hurt := p.hp < _last_hp
	_last_hp = p.hp
	if not hurt or cfg.dodge <= 0.0 or randf() > cfg.dodge:
		return
	var away := Vector2.RIGHT.rotated(p.aim).orthogonal() * _side
	p.start_dash(away)
