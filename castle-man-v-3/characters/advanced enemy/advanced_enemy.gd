#advanced_enemy.gd
@tool
extends Enemy
class_name AdvancedEnemy

@export var prefer_distance: bool = false
@export var do_nothing_weight: float = 1
@export_range(0, 1) var aggressivness: float = 0.5
@export var utility_cooldown: float = 0.3
var utility_cooldown_timer: float = 0.0

@export var return_state: StringName = &"IdleState"

@onready var rev_ledge_cast := $Pivot/ReverseLedgeCast
@onready var rev_wall_cast := $Pivot/ReverseWallCast

var attack_states: Dictionary = {}
var utility_states: Dictionary = {}

func _ready() -> void:
	super()
	for s in states:
		if states[s].type == "attack":
			attack_states[s] = states[s]
	for s in states:
		if states[s].type == "utility":
			utility_states[s] = states[s]
	

@export var wait_time: float = 0.5
var wait_timer: float = 0.0
var was_busy: bool = false
var was_attacking: bool = false

var busy: bool
var attacking: bool

func think(delta: float) -> void:
	if utility_cooldown_timer > 0:
		utility_cooldown_timer -= delta
	if cooldown_timer > 0:
		cooldown_timer -= delta
	dis_to_target_x = abs(player.global_position.x - global_position.x)
	dis_to_target_y = abs(player.global_position.y - global_position.y)
	
	busy = current_state.type == "attack" or current_state.type == "utility"
	attacking = current_state.type == "attack"
	
	if was_attacking and not attacking:
		cooldown_timer = attack_cooldown
	was_attacking = attacking
	if was_busy and not busy:
		wait_timer = wait_time
	was_busy = busy
	if wait_timer > 0:
		wait_timer -= delta
	
	if dis_to_target_x > detection_range or dis_to_target_y > 10 and !busy:
		if patrol: _patrol(delta)
		else: 
			c.move_dir = 0
			if !busy:
				change_state(return_state)
	else:
		var acted := false
		chasing = true
		if not busy:
			# decide whenever ready; each state's own range band filters what qualifies
			if cooldown_timer <= 0 and evaluate_aggressivness():
				var attack := choose_state(attack_states)
				if attack != "":
					var st: State = attack_states[attack]
					st.ai_ready_at = Time.get_ticks_msec() + int(st.ai_cooldown * 1000)
					last_state = attack
					c.move_dir = 0
					face_towards(player)
					change_state(attack)
					utility_cooldown_timer = utility_cooldown
					acted = true
			if not acted and utility_cooldown_timer <= 0:
				var utility := choose_state(utility_states, do_nothing_weight)
				if utility != "":
					var st: State = utility_states[utility]
					st.ai_ready_at = Time.get_ticks_msec() + int(st.ai_cooldown * 1000)
					last_state = utility
					c.move_dir = 0
					change_state(utility)
					acted = true
				utility_cooldown_timer = utility_cooldown
		# movement: only walk while no attack is in reach
		if not busy and not acted:
			if in_reach(attack_states) or wait_timer > 0:
				c.move_dir = 0
			else:
				c.move_towards_x(player.global_position.x)
	
	if player == null and !busy:
		if patrol: _patrol(delta)
		else: c.move_dir = 0

func evaluate_aggressivness() -> bool:
	var e = randf_range(0, 1) < aggressivness
	return e

func in_reach(type: Dictionary) -> bool:
	if !prefer_distance:
		var min_range: float = INF
		var st: State
		for s in type:
			st = type[s]
			if min_range > st.get_max_range() and st.ai_weight > 0.0: min_range = st.get_max_range()
		if dis_to_target_x <= min_range:
			return true
	else:
		var max_range: float = 0
		var st: State
		for s in type:
			st = type[s]
			if max_range < st.get_max_range() and st.ai_weight > 0.0: max_range = st.get_max_range()
		if dis_to_target_x <= max_range:
			return true
	return false

@export var repeat_penalty: float = 0.5   # multiplier on the attack he used last
var last_state: String = ""

func choose_state(type: Dictionary, idle_weight: float = 0.0) -> String:
	var now := Time.get_ticks_msec()
	var options: Array = []
	var total := 0.0
	for s in type:
		var st: State = type[s]
		if st.ai_weight <= 0.0 or now < st.ai_ready_at:
			continue
		if dis_to_target_x < st.ai_min_range or dis_to_target_x > st.get_max_range():
			continue
		if not st.can_enter(current_state_name):
			continue
		var w: float = st.ai_weight
		if s == last_state:
			w *= repeat_penalty
		options.append([s, w])
		total += w
	if options.is_empty():
		return ""
	total += idle_weight
	var roll := randf() * total
	for o in options:
		roll -= o[1]
		if roll <= 0.0:
			return o[0]
	return options[-1][0]

var patrol_walking: bool = false
var patrol_wait: float = 0.0
var patrol_leg: float = 0.0
var patrol_leg_start: float = 0.0

func _patrol(delta: float) -> void:
	if busy:
		return

	if chasing:
		# wait until he has landed so the new home isn't a mid-air or knockback position
		if not is_on_floor():
			c.move_dir = 0
			return
		chasing = false
		patrol_origin.x = global_position.x
	# Waiting between legs
	if not patrol_walking:
		c.move_dir = 0
		patrol_wait -= delta
		if patrol_wait <= 0.0:
			patrol_walking = true
			patrol_leg = randf_range(minf(30.0, patrol_range), patrol_range)
			patrol_leg_start = global_position.x
		return

	# Let the pivot (and the casts under it) catch up before trusting them
	if patrol_dir != direction:
		c.move_dir = patrol_dir
		return

	wall_cast.force_raycast_update()
	ledge_cast.force_raycast_update()

	var offset := global_position.x - patrol_origin.x
	var past_range: bool = abs(offset) >= patrol_range and sign(offset) == patrol_dir
	var leg_done: bool = abs(global_position.x - patrol_leg_start) >= patrol_leg

	if wall_cast.is_colliding() or !ledge_cast.is_colliding() or leg_done or past_range:
		# Turn around, stop, and pause before the next leg
		patrol_dir *= -1
		c.move_dir = 0
		patrol_walking = false
		patrol_wait = randf_range(1.0, 3.0)
	else:
		c.move_dir = patrol_dir
