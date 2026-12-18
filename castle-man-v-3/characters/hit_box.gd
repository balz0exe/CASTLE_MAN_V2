extends Area2D
class_name HitBox

@onready var coll = $CollisionShape2D

var damage: float = 10
var knockback: float = 2
var from: Node2D

var hits: Array[Node2D]

func _ready() -> void:
	connect("area_entered", _on_area_entered)
	coll.disabled = true
	monitorable = false
	collision_layer = 0
	collision_mask = 0
	if owner.is_in_group("enemies"):
		set_collision_mask_value(3, true)
	if owner.is_in_group("player"):
		set_collision_mask_value(2, true)
	
func _on_area_entered(area):
	if ! area is HurtBox:
		return
	if hits.has(area.owner):
		return
	hits.append(area.owner)
	area.take_damage(damage, knockback, from)
	owner.emit_signal("hit", area.owner)

func activate():
	hits.clear()
	coll.set_deferred("disabled", false)
	
func deactivate():
	hits.clear()
	coll.set_deferred("disabled", true)
