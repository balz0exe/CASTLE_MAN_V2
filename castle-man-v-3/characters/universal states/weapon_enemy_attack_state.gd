#AttackState.gd
extends State

func can_enter(_prev_state) -> bool:
	if actor.cooldown_timer > 0: return false
	if actor.weapon == null: return false
	else: return true

func get_max_range() -> float:
	var reach := 0.0
	if actor and actor.weapon:
		reach = actor.weapon.reach
	return ai_max_range + reach

func enter(_prev_state: String, v) -> void:
	actor.face_towards(Global.get_player())
	re_enter(v)
	
func re_enter(v):
	actor.velocity.x = move_toward(actor.velocity.x, 0, 50)
	actor.anim.speed_scale = actor.weapon.speed/2
	
	if c.combo_count < actor.weapon.combo.size(): c.combo_count += 1
	else:
		c.combo_count = 1
	c.combo_timer = c.combo_window
	
	var attack: String
	match actor.weapon.combo.get(c.combo_count-1):
		1: attack = "1"
		2: attack = "2"
		3: attack = "3"
	
	actor.anim.play("attack " + attack)
	await actor.anim.animation_finished
	if v != actor.state_version:
		return
	if c.combo_count < actor.weapon.combo.size():
		re_enter(v)
		return
	if c.move_dir == 0:
		actor.change_state("IdleState")
	else:
		actor.change_state("WalkState")

func exit(_v) -> void:
	actor.hit_box.get_child(0).disabled = true
	actor.anim.speed_scale = 0.5
