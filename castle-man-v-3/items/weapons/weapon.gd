@tool
extends Resource

class_name Weapon

var id: int

@export var name: String
@export_enum("Scene","Sprite") var type = "Sprite":
	set(value):
		type = value
		notify_property_list_changed()
@export var sprite: Texture2D
@export var scene: PackedScene
@export var offset: Vector2
@export var reach: int
@export var combo: Array[int]
@export var damage: float = 10
@export var knockback: float = 30
@export var speed: float = 1.0

@export_category("ranged")
@export var ranged : bool = false
@export_enum("Scene","Sprite") var projectile_type = "Scene":
	set(value):
		projectile_type = value
		notify_property_list_changed()
@export var projectile : PackedScene
@export var projectile_sprite : Texture2D
@export var projectile_hframes : int = 1
@export var projectile_vframes : int = 1
@export var projectile_frame : = 0
@export var gravity_scale := 0.4
@export var ammo_count := 3
@export var windup_speed : float = 1.0
@export var windup_anim: String = "throw windup"
@export var impulse: Vector2 = Vector2(100, -10)

@export_category("texture porperties")
@export var modulate: Color = Color.WHITE
@export var scale: Vector2 = Vector2(1,1)

@export_category("Special Attack States")
@export var running_attack: Script
@export var jumping_attack: Script

@export_category("animation")
@export var animate: bool = false
@export var h_frames: int = 1
@export var v_frames: int = 1
@export var animation: Array[int]
@export var anim_speed: float = 0.5

func _validate_property(property: Dictionary) -> void:
	if property.name == "projectile" and projectile_type == "Sprite":
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name in ["projectile_sprite", "gravity_scale", "impulse", "projectile_hframes", "projectile_vframes", "projectile_frame"] and projectile_type == "Scene":
		property.usage &= ~PROPERTY_USAGE_EDITOR
	if property.name == "scene" and type == "Sprite":
		property.usage &= ~PROPERTY_USAGE_EDITOR
