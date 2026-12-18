extends Node2D
class_name Room

@onready var map = $Map
@onready var camera_bounds: Rect2 = map.get_used_rect()

func _init() -> void:
	pass

func _ready() -> void:
	add_to_group("room")
	print("changed to room: ", str(name), " camera bounds: ", str(camera_bounds))
	
	Global.player = Global.get_player()
	
	await get_tree().process_frame
	
	
	#get enemies
	var enemies: Array[Enemy]
	for e in Global.get_characters():
		if e.is_in_group("enemies"):
			enemies.append(e)
	
	#assign ids
	var x: int = 0
	for e in enemies:
		e.id = (str(ResourceLoader.get_resource_uid(scene_file_path)) + str(x))
		x += 1
		if Global.dead_enemies.has(e.id):
			e.queue_free()
	
	await Global.wait_for_seconds(0.1)
	Global.fade_out_sprite(Global.fade, 0.05)
