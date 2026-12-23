extends HBoxContainer

var health
var orb_count

var regions : Dictionary[int, Rect2] = {
	1: Rect2(Vector2.ZERO, Vector2(16, 16)),
	2: Rect2(Vector2(16, 0), Vector2(16, 16)),
	3: Rect2(Vector2(0, 16), Vector2(16, 16))
}

var orbs :Dictionary[int, TextureRect]

func _process(_delta: float) -> void:
	if Global.get_player() == null:
		return
	if Global.get_player().max_health == INF:
		return
	
	health = Global.get_player().max_health
	orb_count = int(health/10)
	if get_child_count() < orb_count:
		for n in orb_count - get_child_count():
			add_child(_orb(n))
	
	for o in orbs:
		if ((orbs[o].get_index()+1)*10) > Global.get_player().health:
			if ((orbs[o].get_index()+1)*10-5) > Global.get_player().health:
				orbs[o].texture.region = regions[3]
			else:
				orbs[o].texture.region = regions[2]
		else:
			orbs[o].texture.region = regions[1]

func _orb(n) -> TextureRect:
	var orb = TextureRect.new()
	var texture = AtlasTexture.new()
	orb.expand_mode = TextureRect.EXPAND_FIT_WIDTH
	texture.atlas = load("uid://dw0lgflioi3ue")
	texture.region = Rect2(Vector2.ZERO, Vector2(16, 16))
	orb.texture = texture
	orbs[n] = orb
	return orb
