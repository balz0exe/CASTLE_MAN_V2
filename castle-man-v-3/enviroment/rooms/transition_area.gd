@tool
extends Area2D
class_name TransitionArea

@export var spawn_dir: Vector2
@export var jump_on_enter: bool = false
var player_stats: Dictionary[StringName, Variant] = {
	"velocity": null,
	"health": null,
	"weapon": null,
	"state": null,
	"direction": null,
	"offset": null,
	"ranged weapon": null,
	"ammo": null,
	"t area size": null
}

@export var transition_name: String = ""
@export_storage var id: String = ""

@export_tool_button("Regenerate ID") var regen_id_btn := _force_new_id

func _force_new_id() -> void:
	id = str(ResourceUID.create_id())
	_used_ids[id] = get_instance_id()
	notify_property_list_changed()

static var _used_ids: Dictionary[String, int] = {}

func _enter_tree() -> void:
	if Engine.is_editor_hint():
		_ensure_unique_id()

func _exit_tree() -> void:
	if Engine.is_editor_hint() and _used_ids.get(id) == get_instance_id():
		_used_ids.erase(id)

func _ensure_unique_id() -> void:
	if id.is_empty() or (_used_ids.has(id) and _used_ids[id] != get_instance_id()):
		id = str(ResourceUID.create_id())
		notify_property_list_changed()
	_used_ids[id] = get_instance_id()

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	print("Runtime TransitionArea: ", transition_name, " -> ID: ", id)
	
	body_entered.connect(_on_body_entered)
	collision_mask = 32
	
	# Spawn the player here if they just traveled to this exact transition ID
	if Global.target_transition_id == id and not id.is_empty():
		Global.target_transition_id = ""
		var player: Character = get_tree().get_first_node_in_group("player")
		if player:
			player.global_position = get_child(0).global_position + Vector2(spawn_dir.x*64, spawn_dir.y*32) - Global.player_stats["offset"]
			print(str(player.global_position))
			if jump_on_enter: player.velocity.y -= player.jump_strength

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	
	var target: Dictionary = Global.get_transition_destination(id)
	if target.is_empty():
		push_warning("No TransitionMap found for ID: " + id)
		return
	 
	var target_scene : Node = target["room"].instantiate()
	var target_t_area: TransitionArea
	
	for n in target_scene.get_children():
		if n is TransitionArea:
			if n.id == target["id"]:
				target_t_area = n
	
	player_stats["offset"] = (target_t_area.get_child(0).shape.size/get_child(0).shape.size)*(get_child(0).global_position - Global.get_player().global_position)
	player_stats["velocity"] = Global.get_player().velocity
	player_stats["health"] = Global.get_player().health
	player_stats["state"] = Global.get_player().current_state_name
	player_stats["weapon"] = Global.get_player().weapon
	player_stats["direction"] = Global.get_player().pivot.scale.x
	player_stats["ranged weapon"] = Global.get_player().ranged_weapon
	player_stats["ammo"] = Global.get_player().ranged_weapon_ammo
	
	Global.fade_in_sprite(Global.fade, 0.2)
	
	await Global.wait_for_seconds(0.2)
	
	Global.room_spawn = true
	Global.player_stats = player_stats
	Global.target_transition_id = target["id"]
	get_tree().call_deferred("change_scene_to_packed", target["room"])
