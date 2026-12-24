extends HitBox

@onready var sprite := $AnimatedSprite2D2

func _ready() -> void:
	super()
	sprite.visible = false

func activate():
	super()
	sprite.visible = true
	if owner.anim.assigned_animation == "attack up":
		sprite.position.x = 0
		sprite.position.y = -9
	else:
		sprite.position.x = 9
		sprite.position.y = 0
	sprite.play(owner.anim.assigned_animation)
	await sprite.animation_finished
	sprite.visible = false
