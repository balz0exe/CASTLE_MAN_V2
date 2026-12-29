# controller.gd
class_name Controller
extends Resource

var actor: Character
var move_dir: float = 0.0
var move_dir_y: float = 0.0
var jump_released := false
var sprint_held: bool = false
var up_held: bool = false
var down_held: bool = false
var attack_held: bool = false
var inv_pressed: bool = false
var block_held: bool = false
var override := false

# Internal timers
var _jump_buffer: float = 0.0
var _roll_buffer: float = 0.0
var _attack_buffer: float = 0.0
var _throw_buffer: float = 0.0
var _block_buffer: float = 0.0

# Attack combo
var combo_count: int = 0
var combo_timer: float = 0.0
var combo_window: float = 0.2

@export var buffer_window: float = 0.15

# Auto-consuming getters: reading the variable clears the buffer
var jump_pressed: bool:
	get:
		if _jump_buffer > 0.0:
			_jump_buffer = 0.0
			return true
		return false

var block_pressed: bool:
	get:
		if _block_buffer > 0.0:
			_block_buffer = 0.0
			return true
		return false

var throw_pressed: bool:
	get:
		if _throw_buffer > 0.0:
			_throw_buffer = 0.0
			return true
		return false

var roll_pressed: bool:
	get:
		if _roll_buffer > 0.0:
			_roll_buffer = 0.0
			return true
		return false

var attack_pressed: bool:
	get:
		if _attack_buffer > 0.0:
			_attack_buffer = 0.0
			return true
		return false

func init(actor_ref: Character) -> void:
	actor = actor_ref

func update(delta: float) -> void:
	# Count down any active buffers
	_jump_buffer = maxf(0.0, _jump_buffer - delta)
	_roll_buffer = maxf(0.0, _roll_buffer - delta)
	_attack_buffer = maxf(0.0, _attack_buffer - delta)
