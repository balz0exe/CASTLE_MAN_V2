extends CharacterBody2D

var lifetime: float = 2.0
var life_timer: float = 0.0
var velocity_goal: Vector2
var amount: int = 100
var procreate_: = true
var health = 1
var damage = 5
var knockback = 2
var dead: bool = false
var from: Node2D

@onready var sprite = $Sprite2D

signal take_damage(damage, knockback, from)

func _ready() -> void:
	
	connect("take_damage", _on_take_damage)
	life_timer = lifetime
	
	if from != null:
		velocity_goal = Vector2(from.direction*randf_range(1, 5), randf_range(-5, 5))
	else:
		velocity_goal = Vector2(randf_range(-5, 5), randf_range(-5, 5))

	velocity = velocity_goal*10
	
	if procreate_: procreate()
	
	Global.fade_out_sprite(sprite, lifetime + 0.5)

func _physics_process(delta: float) -> void:
	velocity = velocity.move_toward(velocity_goal, 1)
	
	if health <= 0:
		call_deferred("queue_free")
		
	if life_timer > 0:
		life_timer -= delta
	if life_timer <= 0:
		health = 0
	
	move_and_slide()

func procreate():
	for s in amount:
		var spore = load("uid://d2ypdg7s1iuwo")
		spore = spore.instantiate()
		spore.procreate_ = false
		spore.global_position = global_position+Vector2(randi_range(-5, 5), randi_range(-5, 5))
		Global.get_room().call_deferred("add_child", spore)

func _on_take_damage(_damage, _knockback, _from):
	health = 0
