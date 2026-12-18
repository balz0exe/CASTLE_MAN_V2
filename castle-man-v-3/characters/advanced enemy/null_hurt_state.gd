extends State

@export var hurt_sfx: String

func enter(_prev_state: String) -> void:
	Global.play_sfx(load(hurt_sfx), 0, actor)
