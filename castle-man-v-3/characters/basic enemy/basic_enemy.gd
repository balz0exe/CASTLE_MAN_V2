@tool
extends Enemy
class_name BasicEnemy

@export var attack_range: int = 30

func think(delta):
	
	if cooldown_timer > 0:
		cooldown_timer -= delta

	if player == null:
		if patrol:
			_patrol(delta)
		else:
			c.move_dir = 0
			c.move_dir_y = 0
		return

	dis_to_target_x = abs(player.global_position.x - global_position.x)
	dis_to_target_y = abs(player.global_position.y - global_position.y)

	var outside_detection: bool
	var outside_attack_range: bool

	if flyer:
		outside_detection = dis_to_target_x > detection_range or dis_to_target_y > detection_range
		outside_attack_range = dis_to_target_x > attack_range or dis_to_target_y > attack_range
	else:
		outside_detection = dis_to_target_x > detection_range or dis_to_target_y > 300
		outside_attack_range = dis_to_target_x > attack_range
	
	if detection_cast.is_colliding(): outside_detection = true
	
	if outside_detection:
		if patrol:
			_patrol(delta)
		else:
			c.move_dir = 0
			c.move_dir_y = 0
		return

	if outside_attack_range:
		c.move_towards_x(player.global_position.x)
		if flyer:
			c.move_towards_y(player.global_position.y - attack_range + 10)
		return

	if cooldown_timer > 0:
		return

	chasing = true
	cooldown_timer = attack_cooldown + randf_range(0, 1)

	if states.has("AttackState"):
		c.attack()
	else:
		c.move_towards_x(player.global_position.x)
		if flyer:
			c.move_towards_y(player.global_position.y - attack_range + 10)
		if states.has("JumpState"):
			c.jump()
			velocity.x += 200 * c.move_dir

func _patrol(_delta: float) -> void:
	if chasing:
		# wait until he has landed so the new home isn't a mid-air or knockback position
		if not is_on_floor() and !flyer:
			c.move_dir = 0
			c.move_dir_y = 0
			return
		chasing = false
		patrol_origin = global_position
	if flyer:
		if vertical_patrol:
			c.move_dir = 0
		else:
			c.move_dir_y = 0
	wall_cast.force_raycast_update()
	ledge_cast.force_raycast_update()
	var offset = global_position - patrol_origin
	var past_range
	if vertical_patrol:
		past_range = abs(offset.y) >= patrol_range and sign(offset.y) == patrol_dir
	else:
		past_range = abs(offset.x) >= patrol_range and sign(offset.x) == patrol_dir
	if wall_cast.is_colliding() or (!flyer and !ledge_cast.is_colliding()) or past_range:
		if patrol_dir != direction and !flyer: return
		patrol_dir *= -1
		if !vertical_patrol: c.move_dir = patrol_dir
		else: c.move_dir_y = patrol_dir
	else:
		if !vertical_patrol: c.move_dir = patrol_dir
		else: c.move_dir_y = patrol_dir
