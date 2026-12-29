extends InteractionObject

@onready var label = $RichTextLabel

func interaction_behavior():
	Global.show_inv = true
	Global.get_player().c.override = true
	Global.dead_enemies.clear()
	Global.get_player().health = Global.get_player().max_health
	if Global.get_player().ranged_weapon: Global.get_player().ranged_weapon_ammo = Global.get_player().ranged_weapon.ammo_count

var show_label := false

func _process(_delta: float) -> void:
		for a in get_overlapping_areas():
			if a.owner.is_in_group("player"):
				show_label = true
				if Global.show_inv:
					Global.can_change_inv = true
				else:
					Global.can_change_inv = false
		
		if get_overlapping_areas() == []:
			show_label = false
			
		if show_label:
			label.visible = show_label
		else:
			label.visible = false
