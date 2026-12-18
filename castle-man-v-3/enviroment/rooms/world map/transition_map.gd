@tool
extends Node2D
class_name TransitionMap

var a_options: PackedStringArray = []
var b_options: PackedStringArray = []

var _a_lookup: Dictionary[String, String] = {}
var _b_lookup: Dictionary[String, String] = {}

var line: Line2D

var a_transition: String = "":
	set(value):
		a_transition = value
		a_id = _a_lookup.get(a_transition, "")
		if is_inside_tree():
			redraw_line()

var b_transition: String = "":
	set(value):
		b_transition = value
		b_id = _b_lookup.get(b_transition, "")
		if is_inside_tree():
			redraw_line()

@export_storage var a_id: String = ""
@export_storage var b_id: String = ""

@export var room_a: RoomMap:
	set(value):
		if room_a and room_a.moved.is_connected(redraw_line):
			room_a.moved.disconnect(redraw_line)
		room_a = value
		if room_a and not room_a.moved.is_connected(redraw_line):
			room_a.moved.connect(redraw_line)
		_refresh_room_a()
		notify_property_list_changed()
		if is_inside_tree():
			redraw_line()

@export var room_b: RoomMap:
	set(value):
		if room_b and room_b.moved.is_connected(redraw_line):
			room_b.moved.disconnect(redraw_line)
		room_b = value
		if room_b and not room_b.moved.is_connected(redraw_line):
			room_b.moved.connect(redraw_line)
		_refresh_room_b()
		notify_property_list_changed()
		if is_inside_tree():
			redraw_line()


func _ready() -> void:
	if room_a and not room_a.moved.is_connected(redraw_line):
		room_a.moved.connect(redraw_line)
	if room_b and not room_b.moved.is_connected(redraw_line):
		room_b.moved.connect(redraw_line)

	_refresh_room_a()
	_refresh_room_b()
	redraw_line()

	#if not Engine.is_editor_hint():
		#visible = false

	print(name, " | A: ", a_transition, " (", a_id, ") <-> B: ", b_transition, " (", b_id, ")")


func redraw_line() -> void:
	if line:
		line.queue_free()
		line = null

	if not (room_a and room_b):
		return
	if not (room_a.transitions.has(a_transition) and room_b.transitions.has(b_transition)):
		return

	line = Line2D.new()
	line.width = 4.0
	line.default_color = Color.RED
	line.add_point(to_local(room_a.get_door_global_pos(a_transition)))
	line.add_point(to_local(room_b.get_door_global_pos(b_transition)))
	add_child(line)


func _refresh_room_a() -> void:
	a_options.clear()
	_a_lookup.clear()

	if room_a and room_a.room:
		_a_lookup = _get_room_transitions(room_a.room)
		a_options = PackedStringArray(_a_lookup.keys())

		if a_options.size() > 0:
			if not a_transition in a_options:
				a_transition = a_options[0]
			a_id = _a_lookup.get(a_transition, "")
	else:
		a_transition = ""
		a_id = ""


func _refresh_room_b() -> void:
	b_options.clear()
	_b_lookup.clear()

	if room_b and room_b.room:
		_b_lookup = _get_room_transitions(room_b.room)
		b_options = PackedStringArray(_b_lookup.keys())

		if b_options.size() > 0:
			if not b_transition in b_options:
				b_transition = b_options[0]
			b_id = _b_lookup.get(b_transition, "")
	else:
		b_transition = ""
		b_id = ""


func _get_property_list() -> Array[Dictionary]:
	var props: Array[Dictionary] = []

	if a_options.size() > 0:
		props.append({
			"name": "a_transition",
			"type": TYPE_STRING,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": ",".join(a_options)
		})

	if b_options.size() > 0:
		props.append({
			"name": "b_transition",
			"type": TYPE_STRING,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": ",".join(b_options)
		})

	return props


func _get_room_transitions(room: PackedScene) -> Dictionary[String, String]:
	var transitions_dictionary: Dictionary[String, String] = {}
	var state: SceneState = room.get_state()

	for i in range(state.get_node_count()):
		var class_label: String = ""

		for p in range(state.get_node_property_count(i)):
			if state.get_node_property_name(i, p) == &"script":
				var script: Script = state.get_node_property_value(i, p)
				if script:
					class_label = script.get_global_name()
				break

		if class_label == "TransitionArea":
			var id = null
			var label = null

			# 1. Check properties overridden on this node inside the room scene
			for p in range(state.get_node_property_count(i)):
				var prop_name := state.get_node_property_name(i, p)
				if prop_name == &"transition_name":
					label = state.get_node_property_value(i, p)
				elif prop_name == &"id":
					id = state.get_node_property_value(i, p)

			# 2. If `id` wasn't overridden in the room scene, check the instanced TransitionArea scene itself
			if id == null:
				var inst_scene: PackedScene = state.get_node_instance(i)
				if inst_scene:
					var inst_state: SceneState = inst_scene.get_state()
					for p in range(inst_state.get_node_property_count(0)):
						if inst_state.get_node_property_name(0, p) == &"id":
							id = inst_state.get_node_property_value(0, p)
							break

			if label != null:
				transitions_dictionary[str(label)] = str(id) if id != null else ""
			else:
				push_error("transition dictionary failed")

	return transitions_dictionary
