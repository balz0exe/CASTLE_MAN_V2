extends Control
class_name InvUI

@export var inv: Inv
var slots: Array[Panel]
var item_ids: Array[int]

@onready var grid := $GridContainer

var selected : int = 0

func _ready() -> void:
	visible = false

func update():
	for s in inv.items:
		if !item_ids.has(s.id):
			var slot = load("uid://jxujlppyj8ri")
			slot = slot.instantiate()
			grid.add_child(slot)
			slots.append(slot)
			s.id = ResourceUID.create_id()
			item_ids.append(s.id)
			slot.item = s
			slot.update()

func update_selection():
	for s in slots:
		if s.get_index() == selected:
			s.color_rect.visible = true
			if s.item is Weapon and Global.player:
				Global.player.unequip_weapon()
				print("trying to equip: ",str(s.item.name)," with ",str(s.item.get_property_list()))
				Global.player.equip_weapon(s.item)
		else:
			s.color_rect.visible = false
