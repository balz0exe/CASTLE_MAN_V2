extends Node2D

@onready var hitbox: HitBox = $HitBox
@onready var ball: CPUParticles2D = $ball2
var from: Variant
var direction: int = 0
var dead: bool = false

func _ready() -> void:
	direction = from.direction
	hitbox.damage = 20
	hitbox.knockback = 8
	hitbox.body_entered.connect(_on_body_entered)
	hitbox.set_collision_mask_value(4, true)
	hitbox.set_collision_mask_value(1, true)

var last_seen := []

func _process(_delta):
	var now = hitbox.get_overlapping_bodies()
	if now != last_seen:
		last_seen = now
		print("overlapping: ", now)

func _physics_process(delta: float) -> void:
	if !dead:
		global_position.x += delta*direction*100

func _on_body_entered(body):
	print("!!!")
	if body != from or body.is_in_group("enviroment"):
		await get_tree().process_frame
		dead = true
		ball.lifetime = 1
		ball.speed_scale = 2
		ball.amount = 20
		ball.restart()
		Global.fade_out_sprite(ball, 1)
		await Global.wait_for_seconds(1)
		queue_free()
	
