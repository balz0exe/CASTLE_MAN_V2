extends Area2D

@onready var player: Character = Global.get_player()

func _ready() -> void:
	connect("body_entered", _on_body_entered)
	connect("area_entered", _on_area_entered)

func _physics_process(_delta: float) -> void:
	var _bodies = get_overlapping_bodies()
	

func _on_body_entered(body):
	
	if body.name.contains("Rope"):
		if !player.is_on_floor() and player.c.up_held:
			player.change_state("ClimbState", {
				"climable": body
			})
	
func _on_area_entered(area):
	
	if area is InteractionObject:
		pass
