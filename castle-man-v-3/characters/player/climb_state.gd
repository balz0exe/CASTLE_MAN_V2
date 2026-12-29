#clim_state.gd
extends State

var climable: Node2D
var grab_timer: = 0.0

func can_enter(_prev_state: String) -> bool:
	if grab_timer > 0:
		return false
	else:
		return true

func enter(_prev_state: String, _v) -> void:
	actor.velocity.x = 0
	segments.clear()
	actor.soft_coll.get_child(0).disabled = true
	actor.anim.play("climb")
	actor.anim.stop()
	actor.sprite.frame = 0
	climable = data["climable"]
	rope_velocity = Vector2.ZERO
	segments.clear()
	if climable.name.contains("Rope"):
		for n in climable.get_parent().get_children():
			if n is RigidBody2D:
				segments.append(n)
		spacing = maxf(segments[0].global_position.distance_to(segments[1].global_position), 1.0)
		var best := INF
		for i in segments.size():
			var d := segments[i].global_position.distance_squared_to(actor.global_position)
			if d < best:
				best = d
				climb_pos = float(i)
	
		if segments.size() > 0:
			base_linear_damp = segments[0].linear_damp
			base_angular_damp = segments[0].angular_damp
			damp_blend = 0.0

var climb_speed := 40.0   # px/s along the rope
var segments: Array[RigidBody2D] = []
var climb_pos := 0.0              # float index into rope_segments, 0 = top
var spacing := 1.0
var rope_velocity := Vector2.ZERO
var hold_linear_damp := 2.0
var hold_angular_damp := 6.0
var base_linear_damp := 0.0
var base_angular_damp := 0.0
var damp_blend := 0.0

func update(delta: float) -> void:
	actor.velocity = Vector2.ZERO

	# climb along the rope
	var dir_y : int
	
	if c.up_held:
		dir_y = -1
	elif c.down_held:
		dir_y = 1
	else:
		dir_y = 0
	
	climb_pos = clampf(climb_pos + dir_y * climb_speed * delta / spacing, 0.0, segments.size() - 1)

	if dir_y > 0 and climb_pos >= segments.size() - 1:
		actor.change_state("IdleState")
		return

	damp_blend = move_toward(damp_blend, 0.0 if c.move_dir != 0 else 1.0, delta * 3.0)
	for seg in segments:
		seg.linear_damp = lerpf(base_linear_damp, hold_linear_damp, damp_blend)
		seg.angular_damp = lerpf(base_angular_damp, hold_angular_damp, damp_blend)

	# ride the arc between two neighbouring segments
	var i := int(climb_pos)
	var j := mini(i + 1, segments.size() - 1)
	var t := climb_pos - i
	var grab_offset := Vector2(-2, 0)   # where the actor origin sits relative to the rope point (tune this)

	# in update(), replacing the position and rotation lines:
	var rope_point := segments[i].global_position.lerp(segments[j].global_position, t)
	var rope_angle := lerp_angle(segments[i].rotation, segments[j].rotation, t)

	# Character flips the pivot after update(), so predict that facing now
	var facing: float = actor.direction
	if c.move_dir != 0:
		facing = signf(c.move_dir)

	var off := Vector2(grab_offset.x * facing, grab_offset.y)  # mirror x when facing left
	actor.global_position = rope_point + off.rotated(rope_angle)

	var s := segments[roundi(climb_pos)]
	actor.sprite.rotation = s.rotation * facing

	# pump: whole rope, weighted toward the tip, stronger when pushing with the swing
	if c.move_dir != 0:
		rope_velocity = segments[climb_pos].linear_velocity
		var in_phase := absf(rope_velocity.x) < 5.0 or signf(rope_velocity.x) == signf(c.move_dir)
		var accel := 120.0 if in_phase else 36.0
		accel *= lerpf(0.2, 1.0, climb_pos / (segments.size() - 1))
		segments[climb_pos].apply_central_impulse(Vector2(signf(c.move_dir) * accel * segments[climb_pos].mass * delta * 10, 0))

	if dir_y != 0:
		actor.anim.play("climb")
	else:
		actor.anim.stop()
		actor.sprite.pause()
		actor.sprite.frame = 0
	
	if Input.is_action_just_pressed("sprint"):
		actor.change_state("IdleState")
	if c.jump_pressed:
		grab_timer = 0.1
		actor.change_state("JumpState")
		print("rope velocity: ",str(rope_velocity))
		actor.velocity.x += rope_velocity.x *1.5
	
	
func exit(_v) -> void:
	actor.fall_factor = 0.0
	actor.sprite.rotation = 0
	actor.soft_coll.get_child(0).disabled = false
	
	for seg in segments:
		if is_instance_valid(seg):
			seg.linear_damp = base_linear_damp
			seg.angular_damp = base_angular_damp
