extends HitBox

@onready var sprite := $AnimatedSprite2D2
@onready var coll_2 := $CollisionShape2D2
var original_pos

func _ready() -> void:
	super()
	coll_2.disabled = true
	sprite.visible = false
	original_pos = sprite.position

func activate():
	hits.clear()
	Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, owner)
	sprite.visible = true
	if owner.anim.assigned_animation == "attack up":
		coll.set_deferred("disabled", false)
		sprite.position.x = original_pos.x
		sprite.position.y = original_pos.y-9
	elif owner.anim.assigned_animation == "attack 6":
		coll_2.set_deferred("disabled", false)
		coll_2.disabled = false
		coll.disabled = true
	else:
		coll.set_deferred("disabled", false)
		sprite.position.x = original_pos.x
		sprite.position.y = original_pos.y
	if owner.current_state_name == "ShieldDash":
		sprite.play("attack 2")
	else:
		sprite.play(owner.anim.assigned_animation)
	await sprite.animation_finished
	sprite.visible = false

func deactivate():
	hits.clear()
	coll.set_deferred("disabled", true)
	coll_2.set_deferred("disabled", true)
