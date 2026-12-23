@tool
extends AdvancedEnemy

@onready var shape_1 := $CollisionShape2D
@onready var shape_2 := $CollisionShape2D2
@onready var bounce_area := $Pivot/BounceArea

signal bounced_on
signal toggle_shape

func _ready() -> void:
	super()
	connect("bounced_on", _on_bounced_on)
	connect("toggle_shape", _on_toggle_shape)

var squished: bool = false

func _on_bounced_on():
	if ! squished:
		squished = true
		await Global.animate_squish(sprite, 1.5)
		squished = false

func _on_toggle_shape():
	if shape_1.disabled:
		bounce_area.position = Vector2(0, -1)
		shape_1.disabled = false
		shape_2.disabled = true
	if shape_2.disabled:
		bounce_area.position = Vector2(0, 10)
		shape_2.disabled = false
		shape_1.disabled = true
