extends Character
class_name Enemy

var id: String

@export var flyer: bool = false
@export var knockback_factor: int = 50
@export var patrol_range: float = 100
@export var patrol: bool = true
@export var detection_range: int = 120
@export var attack_cooldown: float = 1
var cooldown_timer: float = 0.0

@onready var wall_cast: RayCast2D = $Pivot/WallCast
@onready var ledge_cast: RayCast2D = $Pivot/LedgeCast

var player: Character

var dis_to_target_x: int
var dis_to_target_y: int

var chasing: bool = false
var patrol_origin: Vector2
var patrol_dir: int = 1

func _ready() -> void:
	super()
	patrol_origin.x = global_position.x
	player = Global.get_player()
	if flyer: has_gravity = false

func _physics_process(delta: float) -> void:
	super(delta)
	think(delta)

func think(_delta):
	pass

func on_take_damage(damage, knockback, from):
	Global.flash_sprite(sprite)
	var dir_x = sign(global_position.x - from.global_position.x)
	var kb = Vector2(dir_x * knockback * knockback_factor, -knockback_factor*(knockback/2))
	health -= damage
	if health <= 0:
		die()
	if states.has("HurtState"):
		change_state("HurtState", {
			"kb": kb
		})
	else:
		velocity = kb
	

func die():
	super()
