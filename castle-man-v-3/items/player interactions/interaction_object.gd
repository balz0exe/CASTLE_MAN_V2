extends Area2D
class_name InteractionObject

@export var press_to_activate: bool = true
@export var held_interaction: bool = false

func _ready() -> void:
	collision_mask = 32
	collision_layer = 32
	z_as_relative = false
	z_index =-1
	
	connect("area_entered", _on_area_entered)
	connect("area_exited", _on_area_exited)

var can_interact: bool = true

func _on_area_entered(area):
	if !can_interact:
		return
	
	if area.owner.is_in_group("player"):
		if press_to_activate:
			while get_overlapping_areas() != []:
				area.owner.interaction_overlapping = true
				if area.owner.c.attack_held:
					interaction_behavior()
					if !held_interaction:
						area.owner.interaction_overlapping = false
						can_interact = false
						break
				await get_tree().process_frame
		else:
			interaction_behavior()

func _on_area_exited(area):
	area.owner.interaction_overlapping = false

func interaction_behavior():
	print("INTERACTED WITH ", str(name))
