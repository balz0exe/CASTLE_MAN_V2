#skeleton.gd
extends Character

@export var patrol_range: int = 300

var player: Character
@export var detection_range: int = 120
@export var attack_range: int = 30
@export var attack_cooldown: float = 1.0
var cooldown_timer: float = 0.0

@onready var wall_cast: RayCast2D = $Pivot/WallCast
@onready var ledge_cast: RayCast2D = $Pivot/LedgeCast

func _ready() -> void:
	super()
	attack_range = attack_range + weapon.reach
	patrol_origin = global_position.x
	player = Global.get_player()

func on_take_damage(damage, knockback, from):
	Global.flash_sprite(sprite)
	var dir_x = sign(global_position.x - from.global_position.x)
	var kb = Vector2(dir_x * knockback * 10, -10)
	health -= damage
	if current_state_name!= "AttackState": velocity=kb

var dis_to_target_x: int
var dis_to_target_y: int

func _physics_process(delta: float) -> void:
	super(delta)
	if player == null:
		patrol(delta)
		return
	if cooldown_timer > 0:
		cooldown_timer -= delta
	dis_to_target_x = abs(player.global_position.x - global_position.x)
	dis_to_target_y = abs(player.global_position.y - global_position.y)
	if dis_to_target_x > detection_range or dis_to_target_y > 10:
		patrol(delta)
	elif dis_to_target_x > attack_range:
		c.move_towards_x(player.global_position.x)
	else:
		c.attack()
	

func die():
	queue_free()

var chasing: bool = false
var patrol_origin: float
var patrol_dir: int = 1
var patrol_walking: bool = false
var patrol_wait: float = 0.0
var patrol_leg: float = 0.0
var patrol_leg_start: float = 0.0

func patrol(delta: float) -> void:
	if chasing:
		# wait until he has landed so the new home isn't a mid-air or knockback position
		if not is_on_floor():
			c.move_dir = 0
			return
		chasing = false
		patrol_origin = global_position.x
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

	var offset := global_position.x - patrol_origin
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
