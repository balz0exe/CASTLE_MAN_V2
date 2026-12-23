extends Area2D
class_name HurtBox

@export var hurt_sfx: String

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	if owner.is_in_group("enemies"):
		set_collision_layer_value(2, true)
	if owner.is_in_group("player"):
		set_collision_layer_value(3, true)

func take_damage(damage: float, knockback: float, from: Node2D):
	if owner.dead == true and !owner.is_in_group("player"):
		return
	if hurt_sfx != "":
		Global.play_sfx(load(hurt_sfx), Global.sfx_volume, owner)
	owner.emit_signal("take_damage", damage, knockback, from)
	Global.hit_pause(0.05, 0.3)
