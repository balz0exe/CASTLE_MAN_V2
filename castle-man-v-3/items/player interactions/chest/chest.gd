#chest.gd
extends InteractionObject

var id

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var label: RichTextLabel = $RichTextLabel
@export var contents: Resource
@export var coin_chest: bool = false
@export var coins: int

func _ready() -> void:
	super()
	label.visible = false
	sprite.animation = "open"
	sprite.frame = 0
	
	await get_tree().process_frame
	
	id = str(str(ResourceLoader.get_resource_uid(Global.get_room().scene_file_path)) + name)
	if Global.interacted_objects.has(id):
		can_interact = false
		sprite.frame = 4
		

var show_label: bool = false

func _process(_delta: float) -> void:
	if can_interact:
		for a in get_overlapping_areas():
			if a.owner.is_in_group("player"):
				show_label = true
				break
		if get_overlapping_areas() == []:
			show_label = false
			
		label.visible = show_label
	else:
		label.visible = false
		
	

var display: Sprite2D

func interaction_behavior():
	sprite.play()
	Global.play_sfx(load("uid://bxeb1ontpwboj"), Global.sfx_volume)
	Global.interacted_objects.append(id)
		
	if coin_chest:
		Global.drop_coins(coins, self)
	else:
		if contents is Weapon:
			display = Sprite2D.new()
			display.texture = contents.sprite
			display.scale = Vector2.ZERO
			display.hframes = contents.h_frames
			display.vframes = contents.v_frames
			display.modulate = contents.modulate
			display.position.y -= 20
			display.position.x -= contents.offset.x
			animate_display()
			
			var inv
			if contents.ranged == true:
				inv = Global.ranged_inv
			else:
				inv = Global.weapon_inv
			
			Global.add_item_to_inv(contents, inv)

			if (Global.player.weapon == null and !contents.ranged):
				await Global.wait_for_seconds(0.1)
				Global.player.equip_weapon(contents)

			if (Global.player.ranged_weapon == null and contents.ranged):
				await Global.wait_for_seconds(0.1)
				Global.player.equip_weapon(contents)

func animate_display():
	add_child(display)
	var tween = create_tween()
	tween.tween_property(display, "scale", contents.scale, 0.3)
	Global.animate_floating(display)
	await Global.wait_for_seconds(0.5)
	Global.fade_out_sprite(display, 0.5)
	await Global.wait_for_seconds(0.5)
	display.queue_free()
	
