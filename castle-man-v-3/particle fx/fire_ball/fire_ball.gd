extends CPUParticles2D

func _process(_delta: float) -> void:
	if visible:
		emitting = true
	else:
		restart()
		emitting = false
