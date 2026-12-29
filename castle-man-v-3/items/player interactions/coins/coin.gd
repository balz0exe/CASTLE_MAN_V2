extends Area2D

@onready var sprite = $Sprite2D
var velocity: Vector2 = Vector2.ZERO
var sleeping := false
var collectable := false

func _ready() -> void:
	connect("body_entered", _on_body_entered)
	collectable = false
	await Global.wait_for_seconds(0.1)
	collectable = true

func _physics_process(delta: float) -> void:
	animate()
	if !sleeping:
		global_position += 2*velocity
		velocity.y += delta*2
		velocity.x = move_toward(velocity.x, 0, delta*1.5)

func _on_body_entered(body):
	if body.is_in_group("enviroment"):
		if velocity.y > 0.5:
			velocity.y = - velocity.y/1.2
			velocity.y = max(velocity.y, -1)
			Global.play_sfx(load("uid://d1pvvrehfs2wh"), Global.sfx_volume - 24, self)
		else:
			sleeping = true
	
	if body.is_in_group("player") and collectable:
		Global.play_sfx(load("uid://cx6guvnla035p"), Global.sfx_volume - 24, self)
		Global.coins += 1
		queue_free()

var animating := false
func animate():
	if !animating:
		animating = true
		sprite.frame = 0
		for i in range(7):
			await Global.wait_for_seconds(0.2)
			sprite.frame += 1
		animating = false
