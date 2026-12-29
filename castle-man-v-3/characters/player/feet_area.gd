extends Area2D

func _ready() -> void:
	connect("area_entered", _on_area_entered)
	
func _on_area_entered(area):
	if area is BounceArea:
		return
		Global.play_sfx_pitched(load("uid://b212aqoqg8cv0"), Global.sfx_volume, owner, 0.6)
