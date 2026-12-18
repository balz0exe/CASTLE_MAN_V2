extends Resource

class_name Weapon

var id: int

@export var name: String
@export var sprite: Texture2D
@export var sprite_offset: Vector2
@export var reach: int
@export var combo: Array[int]
@export var damage: float = 10
@export var knockback: float = 5
@export var speed: float = 1.0

@export_category("texture porperties")
@export var modulate: Color = Color.WHITE
@export var scale: Vector2 = Vector2(1,1)

@export_category("Special Attack States")
@export var running_attack: Script
@export var jumping_attack: Script
