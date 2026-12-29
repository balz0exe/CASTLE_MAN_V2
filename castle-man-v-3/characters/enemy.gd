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
@export var knockback: float = 4
@export var damage: float = 10
@export var coins: int = 3
var cooldown_timer: float = 0.0

@onready var wall_cast: RayCast2D = $Pivot/WallCast
@onready var ledge_cast: RayCast2D = $Pivot/LedgeCast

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
	if Engine.is_editor_hint():
		return
	
	original_wallcast_pos = wall_cast.target_position
	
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
		wall_cast.target_position.x = abs(original_wallcast_pos.x*c.move_dir)
		wall_cast.target_position.y = original_wallcast_pos.x*c.move_dir_y

	super(delta)
	think(delta)
	

func think(_delta):
	pass

func on_take_damage(damage_, knockback_, from):
	Global.flash_sprite(sprite)
	var dir_x = sign(global_position.x - from.global_position.x)
	var kb = Vector2(dir_x * knockback_ * knockback_factor * 10, -knockback_factor* 10 *(knockback_/2))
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
