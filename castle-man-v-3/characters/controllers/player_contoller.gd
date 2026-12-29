# player_controller.gd
class_name PlayerController
extends Controller

var attack_hold_timer := 0.0
var attack_hold_time := 0.3

func init(actor_ref: Character) -> void:
	super(actor_ref)

var interaction_held: = false

func update(delta: float) -> void:
	if actor.current_state_name == "DieState":
		move_dir = 0
		up_held = false
		down_held = false
		attack_held = false
		sprint_held = false
		return

	if Input.is_action_just_pressed("inv"):
		inv_pressed = true
	else:
		inv_pressed = false

	if override:
		return

	super.update(delta) # Counts down the timers in Controller
	
	move_dir = Input.get_axis("ui_left", "ui_right")
	jump_released = Input.is_action_just_released("jump")
	
	if Input.is_action_just_pressed("jump"):
		_jump_buffer = buffer_window
		
	if Input.is_action_just_pressed("roll"):
		_roll_buffer = buffer_window

	if Input.is_action_just_pressed("throw"):
		_throw_buffer = buffer_window

	if Input.is_action_just_pressed("block"):
		_block_buffer = buffer_window
		
	if Input.is_action_pressed("sprint"):
		sprint_held = true
	else:
		sprint_held = false
		
	if Input.is_action_pressed("ui_down"):
		down_held = true
	else:
		down_held = false
	
	if Input.is_action_pressed("ui_up"):
		up_held = true
	else:
		up_held = false

	if Input.is_action_pressed("attack"):
		interaction_held = true
	else:
		interaction_held = false

	if Input.is_action_pressed("block"):
		block_held = true
	else:
		block_held = false

	if Input.is_action_just_pressed("attack"):
		_attack_buffer = buffer_window
		

	if combo_timer > 0 and !actor.current_state.type == "attack":
		combo_timer -= delta
		if combo_timer <= 0: combo_count = 0
		
