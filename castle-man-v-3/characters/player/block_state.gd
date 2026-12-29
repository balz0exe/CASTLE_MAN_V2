extends State

var blocks: int = 0
var release_timer: float = 0.0
var parry_window: float = 0.0
var parry: bool = false
var block: bool = false

func can_enter(_prev_state: String) -> bool:
	if actor.is_on_floor():
		return true
	else:
		return false

func enter(_prev_state: String, version: int) -> void:
	actor.anim.play("block")
	parry = false
	block = false
	blocks = 0
	release_timer = 0.2
	parry_window = 0.2
	await Global.wait_for_seconds(0.1)
	if version != actor.state_version:
		return
	parry = true
	block = true
	
func exit( _version : int) -> void:
	actor.shield_sprite.visible = false

func update(delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, 5)
	
	if parry:
		parry_window -= delta
		if parry_window <= 0:
			parry = false
	
	if blocks > 0:
		release_timer -= delta
	
	if !actor.c.block_held or release_timer <= 0:
		actor.change_state("IdleState")
