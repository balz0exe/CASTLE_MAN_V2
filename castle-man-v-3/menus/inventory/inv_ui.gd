@tool
extends Control
class_name InvUI

@export var inv: Inv

@export var rect_size: Vector2 = Vector2(500, 500):
	set(value):
		rect_size = value
		_apply_size()

@onready var grid := $CenterContainer/GridContainer
@onready var rect := $CenterContainer/ColorRect

func _ready() -> void:
	_apply_size()
	if not Engine.is_editor_hint():
		visible = false

func _apply_size() -> void:
	if not is_node_ready():
		return
	grid.custom_minimum_size = rect_size * 0.80
	rect.custom_minimum_size = rect_size


var slots: Array[Panel]
var item_ids: Array[int]

var selected : int = 0

var is_selected_page: bool = false

func _process(_delta: float) -> void:
	if is_selected_page:
		rect.color = Color(0.5, 0.5, 0.5, 0.9)
	else:
		rect.color = Color(0, 0, 0, 0.8)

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
			slot.update(inv.slot_size)

func update_selection():
	for s in slots:
		if s.get_index() == selected:
			s.color_rect.visible = true
			if s.item is Weapon and Global.player:
					if !s.item.ranged: Global.player.unequip_weapon()
					else: Global.player.unequip_ranged()
					Global.player.equip_weapon(s.item)
		else:
			s.color_rect.visible = false
