extends StaticBody2D

@onready var line := $Line2D
@onready var segments: Array[RigidBody2D]

var linear_damp: float = 0.5
var angular_damp: float = 0

func _ready() -> void:
	line.default_color = Color.SADDLE_BROWN
	
	var x: float = 0
	for n in get_children():
		if n is RigidBody2D:
			n.set_collision_mask_value(1, true)
			x += 0.5
			segments.append(n)
			n.mass = 5000
			n.linear_damp = linear_damp
			n.angular_damp = angular_damp
			n.mass = 1/x

func _process(_delta: float) -> void:
	line.clear_points()
	line.add_point(Vector2.ZERO)
	for n in segments:
		#print("segment " +str(n)+" has linear velocity "+str(n.linear_velocity)+" and angular velocity "+str(n.angular_velocity))
		line.add_point(n.position)
