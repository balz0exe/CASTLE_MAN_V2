extends HurtBox

var hit_by: Array[Character]

func _ready() -> void:
	super()
	set_collision_mask_value(4, true)
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		if body.health <= 0 or hit_by.has(body) or owner.invincible:
			return
		hit_by.append(body)
		owner.emit_signal("take_damage", 10*body.damage_mod, 4, body)
		if hurt_sfx != "":
			Global.play_sfx(load(hurt_sfx), Global.sfx_volume, owner)
			print("played hurt")
		Global.hit_pause(0.05, 0.3)

func _on_body_exited(body: Node2D) -> void:
	if hit_by.has(body):
		hit_by.erase(body)
