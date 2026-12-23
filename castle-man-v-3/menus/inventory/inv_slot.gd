#inv_slot.gd
extends Panel

var item: Resource
@onready var display := $CenterContainer/Panel/item_display
@onready var color_rect := $CenterContainer/Panel/ColorRect
@onready var center := $CenterContainer
@onready var panel := $CenterContainer/Panel

func update(slot_size: Vector2):
	
	custom_minimum_size = slot_size
	center.custom_minimum_size = slot_size
	color_rect.custom_minimum_size = slot_size
	
	
	if item is Weapon:
		display.texture = item.sprite
		display.modulate = item.modulate
		display.scale = item.scale
		display.hframes = item.h_frames
		display.vframes = item.v_frames
		display.scale = Vector2.ONE * 5
		
		if item.animate:
			var frame_w: int = display.texture.get_image().get_width() / item.h_frames
			var frame_h: int = display.texture.get_image().get_height() / item.v_frames
			var col: int = 1 % item.h_frames
			var row: int = 1 / item.h_frames
			var frame_rect := Rect2i(col * frame_w, row * frame_h, frame_w, frame_h)
			display.position.x = -display.texture.get_image().get_region(frame_rect).get_used_rect().size.x/item.h_frames
		else:
			display.position.x = -display.texture.get_image().get_used_rect().size.x
