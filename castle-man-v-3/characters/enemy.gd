@tool
extends Character
class_name Enemy

var id: String

@export var flyer: bool = false:
	set(value):
		flyer = value
		notify_property_list_changed()

@export var knockback_factor: float = 1.0
@export var patrol_range: float = 100
@export var patrol: bool = true
@export var vertical_patrol: bool = false
@export var detection_range: int = 120
@export var attack_cooldown: float = 1
@export var knockback: float = 50
@export var damage: float = 10
@export var coins: int = 3
var cooldown_timer: float = 0.0

@onready var wall_cast: RayCast2D = $Pivot/WallCast
@onready var ledge_cast: RayCast2D = $Pivot/LedgeCast
@onready var detection_cast: RayCast2D = RayCast2D.new()

var player: Character

var dis_to_target_x: int
var dis_to_target_y: int

var chasing: bool = false
var patrol_origin: Vector2
var patrol_dir: int = 1

func _validate_property(property: Dictionary) -> void:
	if property.name == "vertical_patrol":
		if !flyer:
			property.usage &= ~PROPERTY_USAGE_EDITOR

func _ready() -> void:
	add_child(detection_cast)
	
	if Engine.is_editor_hint():
		return
	
	original_wallcast_pos = wall_cast.target_position
	wall_cast.collision_mask = 1
	ledge_cast.collision_mask = 1
	
	if !flyer: set_collision_mask_value(8, true)
	
	super()
	hit_box.damage = damage
	hit_box.knockback = knockback
	patrol_origin = global_position
	player = Global.get_player()
	if flyer: has_gravity = false

var original_wallcast_pos

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

	if flyer:
		if vertical_patrol:
			wall_cast.target_position = Vector2(0, abs(original_wallcast_pos.x) * c.move_dir_y)

	detection_cast.target_position = detection_cast.to_local(Vector2(player.global_position.x, player.global_position.y -10))
	
	super(delta)
	think(delta)
	

func think(_delta):
	pass

func on_take_damage(damage_, knockback_, from):
	Global.flash_sprite(sprite)
	var dir_x = sign(owner.global_position.x - from.global_position.x) if not from is BasicProjectile else sign(from.direction)
	var kb = Vector2(
		dir_x * knockback_ * knockback_factor * 10,
		0.0 if flyer else -knockback_ * knockback_factor * 5
	)
	health -= damage_
	if health <= 0:
		die()
	if !current_state.state_armor:
		change_state("HurtState", {
			"kb": kb
		})
	else:
		velocity = kb
	

func die():
	super()
