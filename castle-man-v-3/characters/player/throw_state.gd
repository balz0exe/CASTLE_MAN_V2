extends State

func can_enter(_prev_state: String) -> bool:
	if actor.ranged_weapon != null:
		return true
	else:
		return false

var windup_done: = false
var weapon: Weapon
var sprite: Sprite2D

var original_speedscale

func enter(_prev_state: String) -> void:
	weapon = actor.ranged_weapon
	sprite = actor.ranged_weapon_sprite
	actor.ranged_weapon_sprite.visible = true
	original_speedscale = actor.anim.speed_scale
	
	windup_done = false
	actor.anim.speed_scale = weapon.windup_speed
	actor.anim.play("throw windup")
	if weapon.animate:
		animate(weapon.anim_speed)
	await actor.anim.animation_finished
	Global.play_sfx_pitched(load("uid://idkviefbc8p2"), Global.sfx_volume, actor, 1.3)
	windup_done = true
	if version != actor.state_version:
		return

func exit() -> void:
	actor.anim.speed_scale = original_speedscale

func update(_delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, actor.acceleration/2)
	if actor.c.jump_pressed:
		actor.velocity.y = -actor.jump_strength * 2
	if actor.c.jump_released:
		actor.velocity.y = 0
	
	if Input.is_action_just_released("throw"):
		if !windup_done:
			actor.change_state("IdleState")
		else:
			fire()

func fire():
	actor.anim.play("throw")
	Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, actor)
	if weapon.animate:
		sprite.frame = 0
	await actor.anim.animation_finished
	actor.change_state("IdleState")

func animate(speed: float):
	for frame in weapon.animation:
		sprite.frame = frame
		await Global.wait_for_seconds(speed)
		if version != actor.state_version:
			break
		
