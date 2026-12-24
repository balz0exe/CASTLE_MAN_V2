# state.gd
class_name State
extends Node

var actor: Character
var c: Controller
var data: Dictionary = {}

@export_group("AI")
@export_enum("attack", "utility", "none") var type: String = "none"
@export var ai_weight: float = 1.0        # relative chance, 0 = never chosen
@export var ai_min_range: float = 0.0     # only usable at least this far from the target
@export var ai_max_range: float = 1000.0  # ...and no farther than this
@export var ai_cooldown: float = 3     # seconds before this attack can be picked again
@export var sfx: AudioStreamWAV
@export var state_armor: bool = false
var ai_ready_at: int = 0

func enter_super():
	if state_armor:
		actor.state_armor = true
func exit_super():
	actor.state_armor = false

func get_max_range() -> float:
	return ai_max_range
func enter(_prev_state: String, _version: int) -> void: pass
func exit( _version : int) -> void: pass
func update(_delta: float) -> void: pass
func can_enter(_prev_state: String) -> bool: return true
func can_exit(_next_state: String) -> bool: return true
