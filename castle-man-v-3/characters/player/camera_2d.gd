extends Camera2D

@onready var player: Character = get_parent()
var room: Room

func _ready() -> void:
	await get_tree().process_frame
	room = get_tree().get_first_node_in_group("room")
	if room == null:
		return
	var b: Rect2 = room.camera_bounds
	limit_left = int(b.position.x * 32.0)
	limit_right = int((b.position.x + b.size.x) * 32.0)
	limit_top = int(b.position.y * 32.0)
	limit_bottom = int((b.position.y + b.size.y) * 32.0)
	print("limits | top ", str(limit_top), " | bottom ", str(limit_bottom), " | left ", str(limit_left), " | right ", str(limit_right))

func _physics_process(delta: float) -> void:
		global_position = global_position.lerp(Vector2((player.global_position.x + (player.direction * 200)), player.global_position.y), delta/2)
