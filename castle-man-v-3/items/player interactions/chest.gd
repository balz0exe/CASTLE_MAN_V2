extends InteractionObject

var id

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var label: RichTextLabel = $RichTextLabel
@export var contents: Resource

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
		
	

func interaction_behavior():
	sprite.play()
	Global.interacted_objects.append(id)
	if contents is Weapon:
		Global.add_item_to_inv(contents, Global.weapon_inv)
		if Global.player.weapon == null:
			Global.player.equip_weapon(contents)
