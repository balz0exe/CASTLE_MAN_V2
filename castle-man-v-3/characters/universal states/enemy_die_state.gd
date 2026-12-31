#enemy_die_state.gd
extends State

var part_fx: ParticleOneshot

func enter(_prev_state: String, _v) -> void:
	actor.hurt_box.monitorable = false
	Global.drop_coins(actor.coins, actor)
	if Global.dead_enemies.has(actor.id):
		push_error("duplicate enemy id: " + actor.id)
	Global.dead_enemies.append(actor.id)
	actor.dead = true
	actor.soft_coll.get_child(0).disabled = true
	while abs(actor.velocity.x) > 10:
		await get_tree().process_frame
	Global.fade_out_sprite(actor.sprite, 0.2)
	if actor.anim.has_animation("die"): actor.anim.play("die")
	part_fx = Global.spawn_particle_oneshot("uid://cy0xoi7weps6r", actor)
	
	await part_fx.done_emitting
	
	actor.queue_free()

func update(_delta: float) -> void:
	actor.hit_box.get_child(0).disabled = true
	actor.weapon_hand.visible = false
	actor.velocity.x = move_toward(actor.velocity.x, 0, 10)
	
	
