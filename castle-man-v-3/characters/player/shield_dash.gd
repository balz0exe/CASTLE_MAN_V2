extends State

var launched : bool = false
var original_speed: float
var original_damage
var original_kb

var v_

func enter(_prev_state: String, v: int) -> void:
	v_ = v
	c.override = true
	
	original_damage = actor.hit_box.damage
	original_kb = actor.hit_box.knockback
	
	actor.hit_box.damage = 5
	actor.hit_box.knockback = 2
	
	actor.hit_box.activate()
	launched = false
	rebounding = false
	original_speed = actor.anim.speed_scale
	actor.chain_sprite.visible = true
	actor.anim.play("chain throw")
	Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, actor)
	Global.flash_sprite(actor.sprite)
	await actor.anim.animation_finished
	launched = true
	if v != actor.state_version or rebounding:
		return
	actor.anim.speed_scale = 1.2
	actor.anim.play_backwards("chain throw")
	await actor.anim.animation_finished
	if v != actor.state_version:
		return
	finish()

func finish() -> void:
	if actor.wallgrab_area.has_overlapping_bodies():
		actor.change_state("WallgrabState")
	if actor.current_state_name == "ShieldDash":
		actor.change_state("IdleState")

var rebounding: bool = false

func update(_delta: float) -> void:
	actor.invincible = true
	if launched:
		var dir = sign(actor.chain_area.global_position.x - actor.global_position.x)
		actor.velocity.x = dir*1500
	if actor.chain_area.has_overlapping_bodies() and !rebounding:
		Global.play_sfx_pitched(load("uid://dxodflxngvnrs"), Global.sfx_volume, actor.chain_area, 2)
		
		rebounding = true
		launched = true
		actor.anim.stop()
		
		actor.chain_sprite.visible = false
		await Global.wait_for_seconds(0.1)
		if v_ != actor.state_version:
			return
		
		finish()
	
	if actor.weapon_hand: actor.weapon_hand.visible = false
	actor.velocity.y = 0
	actor.velocity.x = move_toward(actor.velocity.x, 0, 5)
	

func exit( _version : int) -> void:
	c.override = false
	actor.hit_box.damage = original_damage
	actor.hit_box.knockback = original_kb
	actor.invincible = false
	actor.invincible_timer = 0
	actor.give_iframes(0.1, false)
	actor.hurt_box.set_deferred("monitorable", true)
	actor.hit_box.deactivate()
	actor.anim.speed_scale = original_speed
	actor.chain_sprite.visible = false
	if actor.weapon_hand: actor.weapon_hand.visible = true
