extends Area2D
class_name HitBox

@onready var coll = $CollisionShape2D

var damage: float = 10
var knockback: float = 2
var from: Node2D
@export var start_active: bool = false

var hits: Array[Node2D]

func _ready() -> void:
	connect("area_entered", _on_area_entered)
	coll.disabled = not start_active
	monitorable = false
	collision_layer = 0
	collision_mask = 0
	var source: Node2D = from if from else owner
	if source and source.is_in_group("enemies"):
		set_collision_mask_value(3, true)
	else:
		set_collision_mask_value(2, true)
	
func _on_area_entered(area):
	var source: Node2D = from if from else owner
	if from == null: from = owner

	if ! area is HurtBox:
		return
	if hits.has(area.owner):
		return
	hits.append(area.owner)
	area.take_damage(damage, knockback, from)
	if source and source.has_signal("hit"):
		source.emit_signal("hit", area.owner)

func activate():
	print_stack()
	print(get_path(), " activate() called")
	hits.clear()
	coll.set_deferred("disabled", false)

func deactivate():
	hits.clear()
	coll.set_deferred("disabled", true)
