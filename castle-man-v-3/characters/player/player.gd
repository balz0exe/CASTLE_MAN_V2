extends Character

@export var combo_cooldown: float = 0.5
var cooldown_timer: float = 0.0
@export var roll_cooldown: float = 1
var roll_timer: float = 0.0
var rolls: int = 2

var coyote_timer: float = 0.0
@export var coyote_time: float = 0.3

var interaction_overlapping: = false

# Invincibility frames
var invincible: bool = false
var invincible_timer: float = 0.0

@onready var wallgrab_area: Area2D = $Pivot/WallGrabArea
@onready var interaction_bubble: Area2D = $InteractionBubble
@onready var shield_sprite: Sprite2D = $Pivot/ShieldSprite
@onready var chain_sprite: AnimatedSprite2D = $Pivot/ChainSprite
@onready var chain_area: Area2D = $Pivot/ChainArea

func _ready() -> void:
	max_health = health
	shield_sprite.visible = false
	chain_sprite.visible = false
	enter_room()
	super()

func enter_room():
	if Global.room_spawn:
		velocity = Global.player_stats["velocity"]
		Global.room_spawn = false
		
		health = Global.player_stats["health"]
		weapon = Global.player_stats["weapon"]
		pivot.scale.x = Global.player_stats["direction"]
		ranged_weapon = Global.player_stats["ranged weapon"]

func on_take_damage(damage, knockback, from):
	if invincible:
		return
	Global.spawn_particle_oneshot("uid://bynlowytipfhn", self)
	var dir_x = sign(global_position.x - from.global_position.x)
	var kb = Vector2(dir_x * knockback * 10, -10*(knockback/2)) if current_state_name != "DieState" else Vector2(0, -1)
	health -= damage
	if health <= 0:
		die()
	change_state("HurtState", {
		"kb": kb
	})
	invincible = true

func _physics_process(delta: float) -> void:
	$RichTextLabel.text = str(cooldown_timer)
	
	if states["ClimbState"].grab_timer > 0:
		states["ClimbState"].grab_timer -= delta
	
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
	if c.down_held and is_on_floor():
		global_position.y += 10
	if current_state_name == "RollState":
		invincible = true
	super(delta)
	if cooldown_timer > 0:
		cooldown_timer -= delta
	if invincible_timer > 0:
		invincible_timer -= delta
	if roll_timer > 0:
		roll_timer -= delta
		if roll_timer <= 0:
			rolls = 2
	if current_state_name == "ThrowState":
		if weapon_node: weapon_node.visible = false
	else:
		if weapon_node: weapon_node.visible = true
		if ranged_weapon_node: ranged_weapon_node.visible = false

var blinking: bool = false

func give_iframes(time: float) -> void:
	invincible_timer = time
	hurt_box.set_deferred("monitorable", false)
	#soft_coll.get_child(0).set_deferred("disabled", true)
	invincible = true
	while invincible_timer > 0:
		if blinking:
			return
		blinking = true
		await Global.fade_out_sprite(sprite, 0.1, 0.5)
		await Global.fade_in_sprite(sprite, 0.1)
		blinking = false
	hurt_box.set_deferred("monitorable", true)
	#soft_coll.get_child(0).set_deferred("disabled", false)
	invincible = false
