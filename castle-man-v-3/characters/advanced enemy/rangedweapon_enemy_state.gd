extends State

@export var windup_anim := "ranged windup"
@export var fire_anim := "throw"
@export var delay : float = 0.3

func can_enter(_prev_state: String) -> bool:
	if actor.ranged_weapon == null:
		return false
	else:
		return true

var weapon: Weapon
var node: Node2D

func enter(_prev_state: String, _version: int) -> void:
	if actor.weapon_node: actor.weapon_node.visible = false
	actor.ranged_weapon_node.visible = true
	
	
	weapon = actor.ranged_weapon
	node = actor.ranged_weapon_node
	
	actor.anim.play(windup_anim)
	if weapon.animate:
		animate(weapon.anim_speed, _version)
	await actor.anim.animation_finished
	if _version != actor.state_version:
		return
	
	await Global.wait_for_seconds(delay)
	if _version != actor.state_version:
		return
	fire(_version)

func update(_delta: float) -> void:
	actor.velocity.x = move_toward(actor.velocity.x, 0, 5)

func fire(v):
	actor.anim.play(fire_anim)
	Global.play_sfx(load("uid://dlsi80nwvimro"), Global.sfx_volume, actor)
	if weapon.animate:
		node.frame = 0
	
	await actor.anim.animation_finished
	if v != actor.state_version:
		return
	
	var p: Variant
	
	if weapon.projectile != null:
		p = load(weapon.projectile.resource_path)
		p = p.instantiate()
		p.global_position = actor.weapon_hand.global_position
		p.from = actor
	else:
		p = BasicProjectile.new()
		p.from = actor
		p.from_weapon = weapon
		
	
	Global.get_room().add_child(p)
	actor.change_state("IdleState")

func exit( _version : int) -> void:
	if actor.weapon_node:
		actor.weapon_node.visible = true
		actor.ranged_weapon_node.visible = false

func animate(speed: float, v):
	for frame in weapon.animation:
		node.frame = frame
		await Global.wait_for_seconds(speed)
		if v != actor.state_version:
			break
