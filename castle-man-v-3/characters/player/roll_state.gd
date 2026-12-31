extends State

var timer := 0.0
@export var roll_time := 0.3
var original_move_dir : float

@export var roll_iframes: float = 0.1

func enter(_prev_state: String, v) -> void:
	if not v <= 1:
		Global.play_sfx_pitched(load("uid://idkviefbc8p2"), Global.sfx_volume, actor, 0.8)
	actor.rolls -= 1
	Global.flash_sprite(actor.sprite)
	original_move_dir = c.move_dir
	actor.give_iframes(roll_time, false)
	actor.hurt_box.monitorable = false
	actor.soft_coll.get_child(0).set_deferred("disabled", true)
	actor.anim.play("roll")
	Global.animate_bouncing(actor.sprite)
	actor.velocity.x = actor.roll_strength * 150 * c.move_dir
	actor.velocity.x = clamp(actor.velocity.x, -actor.speed*3, actor.speed*3)
	timer = roll_time

func exit(_v) -> void:
	actor.roll_timer = actor.roll_cooldown
	if actor.has_method("give_iframes"):
		actor.give_iframes(roll_iframes, false)
		if c.move_dir != original_move_dir: actor.velocity.x = 0
	actor.soft_coll.get_child(0).set_deferred("disabled", false)

func can_enter(_prev_state) -> bool:
	if !actor.is_on_floor() or ! actor.rolls > 0:
		return false
	else:
		return true

func update(delta: float) -> void:
	
	timer -= 1 * delta
	if c.jump_pressed:
		actor.change_state("JumpState")
		return
	if timer <= 0:
		if c.move_dir!= 0:
			if c.sprint_held:
				actor.change_state("RunState")
			else:
				actor.change_state("WalkState")
		else:
			actor.change_state("IdleState")
		return
