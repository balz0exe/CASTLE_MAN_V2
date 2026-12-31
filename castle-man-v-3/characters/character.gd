# character.gd
class_name Character
extends CharacterBody2D

signal state_changed

@export var monitor: bool = false

@export var health: float = 100
var max_health: float
@export var speed: float = 100
@export var acceleration: float = 10
@export var jump_strength: float = 100
@export var roll_strength: float = 50
@export var weapon: Weapon
@export var ranged_weapon: Weapon
var ranged_weapon_ammo: float = 0

@export var c: Controller
@export var initial_state: StringName = &"IdleState"

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var sprite: AnimatedSprite2D = $Pivot/AnimatedSprite2D
@onready var pivot: Node2D = $Pivot
@onready var weapon_hand: Node2D = $Pivot/WeaponHand
@onready var hit_box: HitBox = $Pivot/HitBox
@onready var hurt_box: HurtBox = $HurtBox
@onready var soft_coll: SoftCollision = $SoftCollision

var states: Dictionary = {}
var current_state: State
var current_state_name: String
var state_version := 0
var state_armor: bool = false

signal hit(from)
signal take_damage(damage, knockback, from)

func _ready() -> void:
	
	weapon_hand.get_child(0).visible = false
	if is_in_group("player"):
		original_hitbox_2 = hit_box.coll_2.shape.height
	
	# Resources set in the editor are shared between instances of a scene,
	# and controllers hold per-actor data (cooldowns, targets), so copy it.
	if c:
		c = c.duplicate()
	else:
		c = ActorController.new()
	c.init(self)

	# Every State child becomes part of this character's state machine
	for child in get_children():
		if child is State:
			child.actor = self
			child.c = c
			states[child.name] = child

	if not states.has(initial_state):
		initial_state = "IdleState"

	current_state = states[initial_state]
	current_state.enter("null", state_version)
	current_state_name = current_state.name
	
	if weapon != null:
		equip_weapon(weapon)
	if ranged_weapon != null:
		equip_weapon(ranged_weapon)
	
	hit_box.from = self
	
	connect("take_damage", on_take_damage)
	connect("hit", on_hit)
	
	print(name, " initial_state=", initial_state, " current=", current_state_name)

var direction: int = 0
var dead: bool = false
var has_gravity: bool = true
var fall_factor: float = 0.0

func _physics_process(delta: float) -> void:
	
	if not anim.current_animation.contains("attack") and not current_state_name == "ShieldDash":
		hit_box.deactivate()
	
	if !is_on_floor() and has_gravity and current_state_name != "WallgrabState":                # gravity
		velocity.y += Global.GRAVITY + fall_factor
		fall_factor += 1
	elif !has_gravity:
		Global.animate_floating(sprite)
	if has_gravity and is_on_floor():
		fall_factor = 0.0
		
	c.update(delta)          # decide first...
	current_state.update(delta)  # ...then act
	
	move_and_slide()
	
	if current_state_name != "WallgrabState":
		if c.move_dir > 0:           # face the right direction
			pivot.scale.x = 1
		elif c.move_dir < 0:
			pivot.scale.x = -1
	direction = int(pivot.scale.x)

func _process(_delta: float) -> void:
	pass

func change_state(new_state_name: Variant, data: Dictionary = {}) -> void:
	call_deferred("_change_state", new_state_name, state_version, data)

func _change_state(new_state_name: Variant, version: int, data: Dictionary = {}) -> void:
	if states.keys().has("DieState"):
		if current_state == states["DieState"]:
			print(str(name)," cannot change state from DieState")
			return
	
	if new_state_name is String or new_state_name is StringName:
		if new_state_name != "HurtState" and new_state_name != "DieState" and state_version != version:
			return
	else:
		if state_version != version:
			return
	
	var new_state
	if new_state_name is String or new_state_name is StringName:
		new_state = states.get(new_state_name)
	if new_state_name is Script:
		new_state = Node.new()
		new_state.set_script(new_state_name)
		new_state.actor = self
	if new_state == null or new_state == current_state:
		if new_state == null:
			push_error("Change state failed @ ",name)
		return
	
	var _new_state_name
	if new_state.name != "":
		_new_state_name = new_state.name
	else:
		_new_state_name = "UniqueState"
		new_state.name = _new_state_name
	
	new_state.data = data              # set before can_enter so it can inspect it
	if not new_state.can_enter(current_state_name) or not current_state.can_exit(_new_state_name):
		new_state.data = {}
		if new_state_name is Script: new_state.queue_free()
		return

	var prev_state := current_state_name
	
	current_state.exit(state_version)
	current_state.exit_super()
	
	if current_state_name == "UniqueState":
		current_state.queue_free()
	
	current_state = new_state
	current_state_name = _new_state_name
	state_version += 1
	current_state.enter(prev_state, state_version)
	current_state.enter_super()
	state_changed.emit()
	if monitor: print(name+" changed state to "+ _new_state_name, " version: ", state_version)

@onready var original_hitbox_pos : Vector2 = hit_box.coll.position
@onready var original_hitbox_2 : float

var ranged_weapon_node : Variant
var weapon_node : Variant

func equip_weapon(_weapon: Weapon):
	
	var new_weapon = _weapon
	
	var w
	
	if new_weapon.type == "Sprite": w = Sprite2D.new()
	elif new_weapon.type == "Scene":
		w = new_weapon.scene.instantiate()
	
	if new_weapon.ranged:
		
		weapon_hand.add_child(w)
		ranged_weapon = new_weapon
		
		ranged_weapon_node = w
		if is_in_group("player"):
			print("global ammo: ",str(Global.player_stats["ammo"]))
			if Global.player_stats["ammo"] != 0:
				ranged_weapon_ammo = Global.player_stats["ammo"]
			else:
				ranged_weapon_ammo = ranged_weapon.ammo_count
			print("ammo: ",str(ranged_weapon_ammo))
		
	else:
		if is_in_group("player"):
			hit_box.damage = new_weapon.damage
			hit_box.knockback = new_weapon.knockback
		
		hit_box.coll.position.x = original_hitbox_pos.x + new_weapon.reach
		if is_in_group("player"): hit_box.coll_2.shape.height = original_hitbox_2 + new_weapon.reach
		weapon_hand.add_child(w)
		weapon = new_weapon
		
		weapon_node = w
	
	if new_weapon.type == "Sprite":
		w.texture = new_weapon.sprite
		w.hframes = new_weapon.h_frames
		w.vframes = new_weapon.v_frames
	w.position = new_weapon.offset
	w.scale = new_weapon.scale
	w.modulate = new_weapon.modulate

	if weapon != null and ranged_weapon != null:
		if ranged_weapon_node: ranged_weapon_node.visible = false
	
func unequip_weapon():
	weapon = null
	if weapon_node != null:
		weapon_node.queue_free()

func unequip_ranged():
	ranged_weapon = null
	if ranged_weapon_node != null:
		ranged_weapon_node.queue_free()

	
func on_hit(from):
	var dir_x = sign(global_position.x - from.global_position.x)
	var recoil: float
	if is_in_group("player") and is_on_floor() and anim.current_animation != "attack up":
		recoil = dir_x * 200
	else:
		recoil = dir_x * 10
	velocity.x = recoil
	while current_state_name == "UniqueState" or current_state_name.contains("Attack"):
		velocity.x = move_toward(velocity.x, 0, get_physics_process_delta_time()*200)
		await get_tree().process_frame
	
func die():
	if !dead:
		if states.has("DieState"):
			change_state("DieState")
		else:
			queue_free()
	
func flip():
	pivot.scale.x *= -1
	
func on_take_damage(damage, knockback, from):
	print(from.name+" hit "+name+" for "+str(damage)+" damage with "+str(knockback)+" knockback!")

func face_towards(target: Node2D) -> void:
	if target.global_position.x > global_position.x:
		pivot.scale.x = 1
	elif target.global_position.x < global_position.x:
		pivot.scale.x = -1

	direction = int(pivot.scale.x)
