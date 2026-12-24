extends AnimatedSprite2D

@onready var label := $RichTextLabel

func _process(_delta: float) -> void:
	label.text = str(Global.coins)
