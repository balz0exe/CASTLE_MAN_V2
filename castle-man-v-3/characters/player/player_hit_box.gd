extends HitBox

@onready var sprite := $AnimatedSprite2D2
var original_pos

func _ready() -> void:
	super()
	sprite.visible = false
	original_pos = sprite.position

func activate():
	super()
	Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, owner)
	sprite.visible = true
	if owner.anim.assigned_animation == "attack up":
		sprite.position.x = original_pos.x
		sprite.position.y = original_pos.y-9
	else:
		sprite.position.x = original_pos.x
		sprite.position.y = original_pos.y
	if owner.current_state_name == "ShieldDash":
		sprite.play("attack 2")
	else:
		sprite.play(owner.anim.assigned_animation)
	await sprite.animation_finished
	sprite.visible = false
