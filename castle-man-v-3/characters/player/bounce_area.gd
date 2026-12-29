extends Area2D
class_name BounceArea

@export var bounce_strength: int = 4

func _ready() -> void:
	collision_layer = 32
	collision_mask = 32
	connect("area_entered", _on_area_entered)

func _on_area_entered(area):
	return
	
	if area.owner.is_in_group("player") and area.owner.velocity.y > 100:
		#Global.play_sfx_pitched(load("uid://b212aqoqg8cv0"), 0, area.owner, 0.8)
		if area.owner.c.down_held:
			area.owner.velocity.y = -bounce_strength*150
			area.owner.velocity.x += bounce_strength*(area.owner.velocity.x/2)
		else: area.owner.velocity.y = -bounce_strength*100
		if owner.has_signal("bounced_on"): owner.emit_signal("bounced_on")
