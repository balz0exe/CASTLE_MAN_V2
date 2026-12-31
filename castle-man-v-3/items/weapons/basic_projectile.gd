extends RigidBody2D
class_name BasicProjectile

var from_weapon: Weapon
var from: Node2D
var coll
var hitbox
var sprite
var hitbox_coll
var direction

signal hit(target)

func _ready() -> void:
	if from.is_in_group("enemies"):
		add_to_group("enemies")
	
	connect("hit", _on_hit)
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_touched)
	
	set_collision_layer_value(1, false)
	
	coll = CollisionShape2D.new()
	coll.shape = RectangleShape2D.new()
	sprite = Sprite2D.new()
	hitbox = HitBox.new()
	hitbox_coll = CollisionShape2D.new()
	hitbox_coll.shape = CircleShape2D.new()
	
	hitbox.set_collision_mask_value(1, true)
	
	coll.shape.size = Vector2.ONE*3
	hitbox.start_active = true
	hitbox.from = self
	hitbox_coll.name = "CollisionShape2D"
	hitbox_coll.shape.radius = 8
	hitbox.damage = from_weapon.damage
	hitbox.knockback = from_weapon.knockback
	sprite.texture = from_weapon.projectile_sprite
	sprite.hframes = from_weapon.projectile_hframes
	sprite.vframes = from_weapon.projectile_vframes
	sprite.frame = from_weapon.projectile_frame
	sprite.scale.x = from.direction
	global_position = from.weapon_hand.global_position
	gravity_scale = from_weapon.gravity_scale
	
	
	hitbox.add_child(hitbox_coll)
	add_child(coll)
	add_child(sprite)
	add_child(hitbox)
	
	apply_impulse(Vector2(from_weapon.impulse.x*from.direction, from_weapon.impulse.y)*10)
	
	await Global.wait_for_seconds(0.1)
	
	fired = true

var fired := false

func _on_body_touched(body: Node) -> void:
	if body == from or body.owner == from:
		return
	hit.emit(body)

func _on_hit(_target):
	queue_free()
	
