extends HurtBox

var body_hit_cooldowns: Dictionary = {}
@export var body_hit_cooldown: float = 0.5

func _ready() -> void:
	super()
	set_collision_mask_value(4, true)
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)

func _process(delta: float) -> void:
	for body in body_hit_cooldowns.keys():
		body_hit_cooldowns[body] -= delta
		if body_hit_cooldowns[body] <= 0:
			body_hit_cooldowns.erase(body)

	for body in get_overlapping_bodies():
		if body is Node2D:
			_handle_body_contact(body)

func _on_body_entered(from: Node2D) -> void:
	_handle_body_contact(from)

func _handle_body_contact(from: Node2D) -> void:
	if not from.is_in_group("enemies") or owner.dead:
		return

	var dir_x = sign(from.global_position.x - owner.global_position.x)
	
	if (owner.current_state_name == "BlockState" and owner.states["BlockState"].block) and dir_x == owner.direction:
		if from is Character:
			owner.states["BlockState"].blocks += 1
			var kb = Vector2(dir_x * 300, -100)
			from.change_state("IdleState")
			
			if owner.states["BlockState"].parry and 1 == 0:
				owner.anim.play("parry")
				from.emit_signal("take_damage", 5, abs(kb.x / 10), owner)
				Global.flash_sprite(from.sprite)
				Global.hit_pause(0.1, 0.3)
				Global.play_sfx_pitched(load("uid://dlsi80nwvimro"), Global.sfx_volume, owner, 1.4)
			else:
				if from.states.has("HurtState"):
					from.change_state("HurtState", {"kb": kb})
				else:
					from.velocity = kb
				Global.animate_bouncing(owner.sprite)
		
		Global.play_sfx(load("uid://dxodflxngvnrs"), Global.sfx_volume, owner)
		owner.velocity.x = -dir_x * 50
		body_hit_cooldowns[from] = body_hit_cooldown
		return

	if from.health <= 0 or body_hit_cooldowns.has(from) or owner.invincible or owner.current_state_name == "RollState":
		return
	body_hit_cooldowns[from] = body_hit_cooldown
	var body_knockback: float = from.knockback
	if from is Character:
		if from.weapon != null:
			body_knockback = from.weapon.knockback
	owner.emit_signal("take_damage", from.damage, body_knockback, from)
	if hurt_sfx != "":
		Global.play_sfx(load(hurt_sfx), Global.sfx_volume, owner)
	Global.hit_pause(0.05, 0.3)
	Global.camera_shake(0.05, 2)

func _on_body_exited(body: Node2D) -> void:
	body_hit_cooldowns.erase(body)
