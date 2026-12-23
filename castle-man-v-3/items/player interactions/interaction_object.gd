extends Area2D
class_name InteractionObject

@export var press_to_activate: bool = true
@export var held_interaction: bool = false
@export var one_time_use: bool = false

func _ready() -> void:
	
	collision_mask = 32
	collision_layer = 32
	z_as_relative = false
	z_index =-1
	
	connect("area_entered", _on_area_entered)
	connect("area_exited", _on_area_exited)

var can_interact: bool = true

var player: Character = null

func _on_area_entered(area):
	print(name, " area_entered by ", area.name, " owner=", area.owner)
	if area.owner.is_in_group("player") and can_interact:
		player = area.owner
		
		if !press_to_activate:
			interaction_behavior()
			return
		
		player.interaction_overlapping = true

func _on_area_exited(area):
	if area.owner == player:
		player.interaction_overlapping = false
		player = null

func _physics_process(_delta):
	if player == null or not can_interact:
		return
	if held_interaction:
		if player.c.interaction_held:
			interaction_behavior()
	elif player.c.interaction_held:
		interaction_behavior()
		if one_time_use:
			can_interact = false
		interaction_off()

func interaction_off():
	await get_tree().process_frame
	player.interaction_overlapping = false

func interaction_behavior():
	print("INTERACTED WITH ", str(name))
