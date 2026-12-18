@tool
extends Node2D
class_name RoomMap

signal moved

@export var room: PackedScene:
	set(value):
		room = value
		if is_inside_tree():
			_update_polygon()
			moved.emit()

var _shape: Polygon2D
var transitions: Dictionary[String, Vector2] = {}


func _ready() -> void:
	set_notify_transform(true)
	_update_polygon()
	#if not Engine.is_editor_hint():
		#visible = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		moved.emit()


func get_door_global_pos(transition_name: String) -> Vector2:
	return global_position + transitions.get(transition_name, Vector2.ZERO)


func _update_polygon() -> void:
	if _shape:
		_shape.queue_free()
		_shape = null

	transitions.clear()

	if not room:
		push_warning("RoomMap: 'room' is null.")
		return

	var temp_room := room.instantiate()
	var rect := Rect2i()
	var found_map := false

	# 1. Check for TileMapLayer nodes
	for layer in temp_room.find_children("*", "TileMapLayer", true, false):
		var layer_rect: Rect2i = (layer as TileMapLayer).get_used_rect()
		if layer_rect.has_area():
			rect = layer_rect if not found_map else rect.merge(layer_rect)
			found_map = true

	var top_left := Vector2(rect.position) * 8.0 if found_map else Vector2.ZERO
	var half_size := Vector2(rect.size) * 4.0 if found_map else Vector2.ZERO

	# 2. Find TransitionAreas and store offsets relative to the centered polygon
	for child in temp_room.find_children("*", "", true, false):
		if child is TransitionArea:
			var door_local: Vector2 = (child.position + child.get_child(0).position)/4
			transitions[child.transition_name] = (door_local - top_left) - half_size

	if found_map:
		_shape = Polygon2D.new()
		_shape.color = Color(0.2, 0.7, 1.0, 0.35)
		_shape.polygon = PackedVector2Array([
			-half_size,
			Vector2(half_size.x, -half_size.y),
			half_size,
			Vector2(-half_size.x, half_size.y)
		])
		add_child(_shape)
	else:
		push_warning("RoomMap: No non-empty TileMapLayer found in " + room.resource_path)

	temp_room.free()
