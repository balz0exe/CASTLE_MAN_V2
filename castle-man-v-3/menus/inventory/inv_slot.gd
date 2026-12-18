extends Panel

var item: Resource
@onready var display := $CenterContainer/Panel/item_display
@onready var color_rect := $CenterContainer/Panel/ColorRect

func update():
	if item is Weapon:
		display.texture = item.sprite
		display.scale = Vector2.ONE * 5
		display.position.x = -25
