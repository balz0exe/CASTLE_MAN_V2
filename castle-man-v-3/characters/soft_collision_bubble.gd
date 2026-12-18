extends Area2D
class_name SoftCollision

@export var rope_push_scale := 0.5   # impulse per pixel/sec of character speed
@export var rope_max_speed := 60      # cap on a single kick

var character: Character
var rope_body: RigidBody2D

func _ready() -> void:
	var parent := get_parent()
	character = parent as Character
	rope_body = parent as RigidBody2D

	if rope_body:
		# Rope segment: own layer, only watches characters, never other segments
		collision_layer = 32
		collision_mask = 16
		area_entered.connect(_on_area_entered)
		set_physics_process(false)
	else:
		# Character: visible to rope segments, watches other characters
		collision_layer = 16
		collision_mask = 16

func _physics_process(_delta: float) -> void:
	if character == null or character.current_state_name == "HurtState":
		return

	for area in get_overlapping_areas():
		var other = area.get_parent()
		if not (other is Character):
			continue

		# Horizontal push only; tiebreak so two characters at the same x separate
		var dir := signf(character.global_position.x - other.global_position.x)
		if dir == 0.0:
			dir = 1.0 if character.get_instance_id() > other.get_instance_id() else -1.0

		var strength := 8.0
		match character.current_state_name:
			"AttackState": strength = 4
			"WalkState": strength = 2
		character.velocity.x += dir * strength

func _on_area_entered(area: Area2D) -> void:
	var other = area.get_parent()
	if not (other is Character):
		return

	# A character overlaps several segments at once, so only kick the rope once per pass
	var rope := rope_body.get_parent()
	var now := Time.get_ticks_msec()
	if now - int(rope.get_meta("last_kick", 0)) < 150:
		return
	rope.set_meta("last_kick", now)

	var tip_speed := clampf(other.velocity.x * rope_push_scale, -rope_max_speed, rope_max_speed)
	var segments := rope.get_children().filter(func(n): return n is RigidBody2D)
	var count := segments.size()
	for i in count:
		var seg: RigidBody2D = segments[i]
		var weight := float(i + 1) / count   # near 0 at the anchor, 1 at the tip
		seg.apply_central_impulse(Vector2(tip_speed * weight * seg.mass, 0))
