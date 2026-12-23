@tool
extends BasicEnemy

signal bounced_on

func _ready() -> void:
	super()
	connect("bounced_on", _on_bounced_on)

var squished: bool = false

func _on_bounced_on():
	if ! squished:
		squished = true
		await Global.animate_squish(sprite, 1.5)
		squished = false
