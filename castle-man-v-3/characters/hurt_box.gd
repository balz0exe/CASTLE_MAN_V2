extends Area2D
class_name HurtBox

@export var hurt_sfx: String

func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	if owner.is_in_group("enemies"):
		set_collision_layer_value(2, true)
	if owner.is_in_group("player"):
		set_collision_layer_value(3, true)

func take_damage(damage: float, knockback: float, from: Node2D):
	if owner.dead == true and !owner.is_in_group("player"):
		return
	
	var dir_x = sign(owner.global_position.x - from.global_position.x) if not from is BasicProjectile else sign(from.direction)
	
	if owner is Character and (owner.current_state_name == "BlockState" and owner.states["BlockState"].block) and dir_x == owner.direction:
		if from is Character:
			
			owner.states["BlockState"].blocks += 1
			
			var kb = Vector2(dir_x * 300, -100)
			
			from.change_state("IdleState")
			
			if owner.states["BlockState"].parry:
				owner.anim.play("parry")
				from.health -= 5
				kb *= 1.5
				Global.flash_sprite(from.sprite)
				Global.hit_pause(0.1, 0.3)
				Global.play_sfx_pitched(load("uid://dlsi80nwvimro"), Global.sfx_volume, owner, 1.4)
				if from.states.has("HurtState"):
					from.change_state("HurtState", {
						"kb": kb
					})
				else:
					from.velocity = kb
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
	
	if hurt_sfx != "":
		Global.play_sfx(load(hurt_sfx), Global.sfx_volume, owner)
	owner.emit_signal("take_damage", damage, knockback, from)
	Global.hit_pause(0.05, 0.3)
	if owner.is_in_group("player"): Global.camera_shake(0.05, 2)
