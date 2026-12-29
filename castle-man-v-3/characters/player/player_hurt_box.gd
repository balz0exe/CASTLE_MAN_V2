extends HurtBox

var hit_by: Array[Node2D]

func _ready() -> void:
	super()
	set_collision_mask_value(4, true)
	connect("body_entered", _on_body_entered)
	connect("body_exited", _on_body_exited)

func _on_body_entered(from: Node2D) -> void:
	var dir_x = sign(from.global_position.x - owner.global_position.x)
	
	if (owner.current_state_name == "BlockState" and owner.states["BlockState"].block) and dir_x == owner.direction:
		if from is Character:
			
			owner.states["BlockState"].blocks += 1
			
			var kb = Vector2(dir_x * 30, -10)
			
			from.change_state("IdleState")
			
			if owner.states["BlockState"].parry and 1==0:
				from.stun(owner)
				owner.anim.play("parry")
				from.emit_signal("take_damage", 5, abs(kb.x/10), owner)
				Global.flash_sprite(from.sprite)
				Global.hit_pause(0.1, 0.3)
				Global.play_sfx_pitched(load("uid://dlsi80nwvimro"), Global.sfx_volume, owner, 1.4)
			else:
				if from.states.has("HurtState"):
					from.change_state("HurtState", {
						"kb": kb
					})
				else:
					from.velocity = kb
				Global.animate_bouncing(owner.sprite)
		
		Global.play_sfx(load("uid://dxodflxngvnrs"), Global.sfx_volume, owner)
		owner.velocity.x = -dir_x*50
		return

	if from.is_in_group("enemies"):
		if from.health <= 0 or hit_by.has(from) or owner.invincible or owner.current_state_name == "RollState":
			return
		hit_by.append(from)
		owner.emit_signal("take_damage", from.damage, from.knockback, from)
		if hurt_sfx != "":
			Global.play_sfx(load(hurt_sfx), Global.sfx_volume, owner)
		Global.hit_pause(0.05, 0.3)

func _on_body_exited(body: Node2D) -> void:
	if hit_by.has(body):
		hit_by.erase(body)
