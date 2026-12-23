@tool
extends State

@export_enum("Scene", "Sprite") var projectile_type = "Scene":
	set(value):
		projectile_type = value
		notify_property_list_changed()
@export var projectile_scene: PackedScene
@export var projectile_sprite: Sprite2D
@export var proj_offset: Vector2 = Vector2(20, 20)

func _validate_property(property: Dictionary) -> void:
	if property.name == "projectile_scene" and projectile_type == "Sprite":
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name in ["projectile_sprite", ] and projectile_type == "Scene":
		property.usage &= ~PROPERTY_USAGE_EDITOR

func enter(_prev_state: String, _version: int) -> void:
	actor.anim.play("attack 1")
	await actor.anim.animation_finished
	if _version != actor.state_version:
		return
	if projectile_type == "Scene":
		var proj = projectile_scene
		proj = proj.instantiate()
		proj.from = actor
		proj.global_position = Vector2(actor.global_position.x+(actor.direction*proj_offset.x),actor.global_position.y+proj_offset.y)
		Global.get_room().add_child(proj)
	actor.change_state("IdleState")
