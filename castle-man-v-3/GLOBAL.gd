extends Node

# =========================================
# CORE GAME VARIABLES
# =========================================
# Global physics constant used by all characters
var GRAVITY: int = 12
# Global color tint used for UI/effects
var COLOR: Color = Color(0.608, 0.0, 0.263, 0.149)

# =========================================
# SFX POOLING SYSTEM
# =========================================
# Maintains a pool of reusable AudioStreamPlayer2D nodes to avoid constant allocation.
# This improves performance for games with lots of sound effects.
var sfx_pool: Array[AudioStreamPlayer2D] = []
var sfx_volume: int = -12  # Default volume in dB

# =========================================
# MUSIC SYSTEM
# =========================================
# Manages crossfading between level music tracks.
var music: bool = true
var room: Node2D
@onready var music_player_a = $MusicPlayer_1
@onready var music_player_b = $MusicPlayer_2
@onready var camera
@onready var fade = $CanvasLayer/FadeScreen
@onready var hue = $CanvasLayer/ColorRect
@onready var world_map = $CanvasLayer/WorldMap
@onready var canvas = $CanvasLayer
var active_player = null  # Current music player
var inactive_player = null  # Queued music player
var current_music_path := ""  # Track path to prevent reloading same music
var fade_time := 1.0  # seconds for music crossfade

# =========================================
# LOW HEALTH AUDIO FILTER
# =========================================
# When player health drops below threshold, apply low-pass filter to music.
var low_health_threshold: int = 30  # Health percent (0-100)
var low_pass_cutoff: float = 1200.0  # Hz for low health filter
var normal_cutoff: float = 22000.0  # Hz for normal filter

var is_ready = false
signal not_ready

var player: Character

func _ready() -> void:
	is_ready = true
	fade_out_sprite(fade)
	hue.color = COLOR
	
	for n in canvas.get_children():
		if n is InvUI:
			inv_pages.append(n)
	inv_pages[0].is_selected_page = true

# =========================================
# INVENTORY SYSTEM
# =========================================

var inv_pages : Array[InvUI]:
	set(value):
		print(value)
		inv_pages = value
var selected_page : = 0

@onready var weapon_inv: InvUI = $CanvasLayer/WeaponInv
@onready var ranged_inv: InvUI = $CanvasLayer/RangedInv

var show_inv: = false
var can_change_inv: = false

func inv_physics_process(_delta: float) -> void:
	
	if Global.get_player().c.inv_pressed:
		if show_inv:
			show_inv = false
			Global.get_player().c.override = false
		else:
			show_inv = true
			Global.get_player().c.override = true
		
	if show_inv:
		world_map.visible = true
		Global.get_player().c.move_dir = 0
		for i in inv_pages:
			i.visible = true
		for i in inv_pages:
			i.update_selection()
	else:
		world_map.visible = false
		for i in inv_pages:
			i.visible = false

	if show_inv:
		if Input.is_action_just_pressed("ui_right"):
			if selected_page != inv_pages.size() - 1 and !inv_pages[selected_page+1].slots == []:
				selected_page += 1
				inv_pages[selected_page].is_selected_page = true
				inv_pages[selected_page-1].is_selected_page = false
		if Input.is_action_just_pressed("ui_left") and !inv_pages[selected_page-1].slots == []:
			if selected_page != 0:
				selected_page -= 1
				inv_pages[selected_page].is_selected_page = true
				inv_pages[selected_page+1].is_selected_page = false
		if Input.is_action_just_pressed("ui_up"):
			if inv_pages[selected_page].name == "RangedInv" and !can_change_inv:
				return
			if inv_pages[selected_page].selected > 0:
				inv_pages[selected_page].selected -= 1
				inv_pages[selected_page].update_selection()
		if Input.is_action_just_pressed("ui_down"):
			if inv_pages[selected_page].name == "RangedInv" and !can_change_inv:
				return
			if inv_pages[selected_page].selected < inv_pages[selected_page].slots.size() - 1:
				inv_pages[selected_page].selected += 1
				inv_pages[selected_page].update_selection()

func add_item_to_inv(item: Resource, inv: InvUI):
	item = item.duplicate()
	inv.inv.items.append(item)
	inv.update()
	print("added: ",item.name," to: ",inv.name)

# =========================================
# ROOM MANAGEMENT
# =========================================

var room_spawn := false

var player_stats: Dictionary[StringName, Variant] = {
	"velocity": null,
	"health": null,
	"weapon": null,
	"direction": null,
	"offset": null,
	"ranged weapon": null,
	"ammo": 0,
	"t area size": null
}

var target_transition_id: String = ""

func get_transition_destination(current_id: String) -> Dictionary:
	for child in find_children("*", "", true, false):
		if not child is TransitionMap:
			continue
		
		var map := child as TransitionMap
		print(" -> ", map.name, " | a_id: '", map.a_id, "' | b_id: '", map.b_id, "' | target: '", current_id, "'")
		
		if map.a_id == current_id:
			return {
				"room": map.room_b.room,
				"id": map.b_id
			}
		elif map.b_id == current_id:
			return {
				"room": map.room_a.room,
				"id": map.a_id
			}
	return {}


# =========================================
# TIMING UTILITIES
# =========================================

# Helper to reload the current level from scratch.
func restart():
	get_tree().reload_current_scene()

# Waits until a condition function returns true.
func wait_until(condition_func: Callable) -> void:
	while not condition_func.call():
		await get_tree().process_frame

# Waits for specified seconds. Returns signal that can be awaited.
# Returns not_ready signal if game isn't ready or seconds == 0.
func wait_for_seconds(seconds: float) -> Signal:
	if is_ready and seconds != 0:
		var timer: Timer = Timer.new()
		timer.wait_time = seconds
		timer.one_shot = true
		call_deferred("add_child", timer)
		timer.autostart = true
		return timer.timeout
	return not_ready

# =========================================
# KEY HANDLER SYSTEM
# =========================================

var dead_enemies: Array[String]
var interacted_objects: Array[String]

# =========================================
# COINS SYSTEM
# =========================================

var coins: int = 0

func drop_coins(coins_: int, from):
	for c in coins_+randi_range(-1, 2):
		var coin = load("uid://ceqv323sh64ra")
		coin = coin.instantiate()
		coin.velocity = Vector2(randf_range(-1, 1), randf_range(-0.3, -0.6))
		coin.global_position = from.global_position
		coin.global_position.y -= 5
		get_room().add_child(coin)

# =========================================
# PAUSE/HIT PAUSE SYSTEM
# =========================================

var pause_timer: float = 0.0
var pause_cooldown: float = 0.3

func _physics_process(delta: float) -> void:
	inv_physics_process(delta)
	
	if pause_timer > 0:
		pause_timer -= 1 * delta

# Briefly pauses the game (time scale) for hit feedback.
# ignore_timer: if true, bypasses cooldown (allows overlapping pauses).
func hit_pause(duration: float = 0.1, pause_scale: float = 0.6, ignore_timer: bool = false) -> void:
	if pause_timer <= 0.0 or ignore_timer:
		await wait_for_seconds(0.01)
		Engine.time_scale = pause_scale
		await get_tree().create_timer(duration, true).timeout
		pause_timer = pause_cooldown
		Engine.time_scale = 1.0

# =========================================
# NODE QUERIES
# =========================================
# Utilities for getting references to important nodes via group queries.

func get_player(_push_error: bool = true) -> Character:
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0]
	if _push_error: push_error("no player found")
	return null

func get_room() -> Room:
	if not is_instance_valid(room):
		room = get_tree().get_first_node_in_group("room")
	return room

# Returns all characters (player + enemies) as CharacterBody2D nodes.
func get_characters() -> Array[Character]:
	var result: Array[Character] = []

	for n in get_tree().get_nodes_in_group("player"):
		if n is Character:
			result.append(n)

	for n in get_tree().get_nodes_in_group("enemies"):
		if n is Character:
			result.append(n)

	return result

# =========================================
# CAMERA EFFECTS
# =========================================

# Shakes camera for specified duration at given intensity for impact feedback.
func camera_shake(duration: float, intensity: float) -> void:
	if not is_instance_valid(camera):
		push_error("camera not found")
		return
	var original_offset: Vector2 = camera.offset
	var elapsed: float = 0.0
	while elapsed < duration:
		var delta = get_process_delta_time()
		camera.offset = original_offset + Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
		elapsed += delta
		await get_tree().process_frame
	camera.offset = original_offset

# =========================================
# MUSIC SYSTEM
# =========================================

# Loads and plays level music if level has get_music_path() method.
# Triggers crossfade if music path changed.
func play_level_music():
	var current_scene = get_tree().current_scene
	if current_scene and current_scene.has_method("get_music_path") and music:
		var path: String = current_scene.get_music_path()
		if not path == current_music_path:
			current_music_path = path
			var stream: AudioStream = load(path)
			if stream:
				_crossfade_to(stream)

# Crossfades to new music track using two players for smooth transition.
# Fade time defined by self.fade_time.
func _crossfade_to(new_stream: AudioStream):
	# Swap active/inactive players
	if active_player == null:
		active_player = music_player_a
		inactive_player = music_player_b
	else:
		var temp = active_player
		active_player = inactive_player
		inactive_player = temp

	# Start the new stream on the new active player
	active_player.stream = new_stream
	active_player.volume_db = -40
	active_player.play()

	# Tween the volumes for smooth crossfade
	var tween := create_tween()
	tween.tween_property(active_player, "volume_db", -12, fade_time)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(inactive_player, "volume_db", -40, fade_time)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await tween.finished
	inactive_player.stop()
	inactive_player.stream = null

# Spawns a particle effect that auto-removes after finishing.
# offset: relative position (auto-flips for enemy direction if available)
# color: optional tint for particles
# behind_parent: determines z_index (-2 for behind, 1 for in front)
func spawn_particle_oneshot(fx: String, from: Node2D, offset := Vector2.ZERO, color: Variant = null, behind_parent := true) -> Node2D:
	var scene := load(fx) as PackedScene
	if scene == null:
		push_error("spawn_particle_oneshot: '%s' is not a PackedScene" % fx)
		return null

	var particles := scene.instantiate() as Node2D
	particles.z_index = 0 if behind_parent else 1

	if color != null and "color" in particles:
		particles.color = color

	var dir = from.get("direction")
	if dir != null:
		particles.position = Vector2(offset.x * dir, offset.y)
	else:
		particles.position = offset

	# Free one-shot particles when they finish
	if particles is GPUParticles2D or particles is CPUParticles2D:
		particles.finished.connect(particles.queue_free)

	from.add_child(particles)
	return particles

# =========================================
# EXPLOSIONS
# =========================================

# Creates and detonates an explosion at specified location.
# impact_only: if true, only affect entities touching it (no radius damage)
# damage_from: if true, damage is always attributed to the explosion (not originating source)
func spawn_explosion(from: Node2D, radius: int = 30, damage: int = 10, knockback: float = 50, damage_from: bool = false, impact_only: bool = false) -> Node2D:
	var explosion = load("")
	explosion = explosion.instantiate()
	explosion.impact_only = impact_only
	explosion.damage_from = damage_from
	call_deferred("explode", from, radius, damage, knockback, explosion)
	if !impact_only: play_sfx(load(""), sfx_volume + 8, from)
	return explosion

# Internal function: adds explosion to level and triggers detonation.
func explode(from, radius, damage, knockback, explosion):
	room.add_child(explosion)
	explosion.from = from
	explosion.global_position = from.global_position
	explosion.explode(radius, damage, knockback)

# =========================================
# CAMERA TWEENING
# =========================================

# Smoothly moves camera to target position over duration.
func tween_camera_position(_camera: Camera2D, position: Vector2, duration: float = 0.5) -> Tween:
	var tween = create_tween()
	tween.tween_property(_camera, "position", position, duration)
	return tween

# =========================================
# SPRITE ANIMATIONS
# =========================================
# Manages tweened animations for sprites (spin, float, bounce, fade)

var active_spins: Array[Node2D] = []

# Spins sprite horizontally, then back to original (flip-flop effect).
# strength: controls speed (higher = faster)
func animate_spining(sprite: Node, strength: float = 20):
	if active_spins.has(sprite):
		return
	var tween = create_tween()
	var original_pos = sprite.scale
	active_spins.append(sprite)

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(sprite, "scale", Vector2(-original_pos.x, original_pos.y), 100/strength)
	tween.tween_property(sprite, "scale", Vector2(original_pos.x, original_pos.y), 100/strength)

	await tween.finished
	
	if is_instance_valid(sprite):
		active_spins.erase(sprite)

var active_floats: Array[Node2D] = []

# Continuously floats sprite up/down (looping bobbing motion).
# amplitude: how far up/down to move (in pixels)
# speed: how fast to bob (cycles per second)
func animate_floating(node: Node, amplitude: float = 5.0, speed: float = 2.0) -> void:
	if active_floats.has(node):
		return
	active_floats.append(node)
	var tween = node.create_tween()  # Tween owned by the node so it dies with it
	var origin_y: float = node.position.y
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_loops()  # Loop indefinitely
	tween.tween_property(node, "position:y", origin_y + amplitude, 1.0 / speed)
	tween.tween_property(node, "position:y", origin_y - amplitude, 1.0 / speed)

# Stops floating animation (removes from tracking list).
func stop_floating(node: Node) -> void:
	active_floats.erase(node)

# Sprite bounces up then back down (quick vertical pulse).
func animate_bouncing(sprite: Node2D, strength: float = 10):
	if active_bounces.has(sprite):
		return
	var tween = create_tween()
	var original_pos = sprite.offset
	active_bounces.append(sprite)

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(sprite, "offset", original_pos + Vector2(0, -strength), 0.1)
	tween.tween_property(sprite, "offset", original_pos, 0.1)

	await tween.finished
	
	if is_instance_valid(sprite):
		active_bounces.erase(sprite)
		
var active_bounces: Array[Node2D] = []

func animate_squish(sprite: Node2D, strength: float = 3):
	var tween = create_tween()
	var original_scale = sprite.scale
	active_bounces.append(sprite)

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(sprite, "scale", original_scale - Vector2(0, strength/10), 0.1)
	tween.tween_property(sprite, "scale", original_scale, 0.1)

	await tween.finished

const FLASH_SHADER_CODE := """
shader_type canvas_item;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0);
void fragment() {
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash);
}
"""

var _flash_shader: Shader

func _get_flash_material(item: CanvasItem) -> ShaderMaterial:
	if _flash_shader == null:
		_flash_shader = Shader.new()
		_flash_shader.code = FLASH_SHADER_CODE
	var mat := item.material as ShaderMaterial
	if mat == null or mat.shader != _flash_shader:
		mat = ShaderMaterial.new()   # one per node, so flashes never leak between instances
		mat.shader = _flash_shader
		item.material = mat
	return mat

func flash_sprite(sprite: CanvasItem, color: Color = Color.WHITE, duration: float = 0.1, include_children: bool = false) -> void:
	if not is_instance_valid(sprite):
		return

	var targets: Array = [sprite]
	if include_children:
		targets.append_array(sprite.find_children("*", "CanvasItem", true, false))

	var ids := {}
	for t in targets:
		var mat := _get_flash_material(t)
		var id: int = int(t.get_meta("flash_id", 0)) + 1
		t.set_meta("flash_id", id)
		ids[t] = id
		mat.set_shader_parameter("flash_color", color)
		mat.set_shader_parameter("flash", 1.0)

	await wait_for_seconds(duration)

	for t in targets:
		# skip freed nodes, and skip any node that was flashed again in the meantime
		if is_instance_valid(t) and t.get_meta("flash_id", 0) == ids[t]:
			var mat := t.material as ShaderMaterial
			if mat:
				mat.set_shader_parameter("flash", 0.0)

func modulate_sprite(sprite: CanvasItem, duration: float = 0.5, color: Color = Color.WHITE):
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", color, duration)
	await tween.finished

# Fades sprite out to transparency.
func fade_out_sprite(sprite: CanvasItem, duration: float = 0.5, to: float = 0):
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", to, duration)
	await tween.finished

# Fades sprite in from transparency.
func fade_in_sprite(sprite: CanvasItem, duration: float = 0.5, to: float = 1.0):
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", to, duration)
	await tween.finished

# =========================================
# SOUND EFFECT SYSTEM (Pooled)
# =========================================
# Maintains a pool of audio players for efficient SFX playback.

# Gets an available SFX player from pool, or creates a new one if all are playing.
func get_available_sfx_player() -> AudioStreamPlayer2D:
	for sfx_player in sfx_pool:
		if is_instance_valid(sfx_player):
			if not sfx_player.playing:
				return sfx_player
	# If all are playing, create a fallback
	var fallback := AudioStreamPlayer2D.new()
	fallback.bus = "SFX"
	fallback.connect("finished", _on_sfx_finished.bind(fallback))
	add_child(fallback)
	sfx_pool.append(fallback)
	return fallback

signal sfx_finished

# Plays a sound effect with random pitch variation (for natural sound repetition).
# origin_node: if provided, plays at that node's position (3D audio positioning)
func play_sfx(stream: AudioStream, db: float, origin_node: Node2D = null, pitch_randomization: bool = true, randomization: Vector2 = Vector2(0.80, 1.20)) -> Signal:
	var sfx_player: AudioStreamPlayer2D = get_available_sfx_player()
	sfx_player.bus = "Sfx"
	sfx_player.stream = stream
	sfx_player.volume_db = db
	sfx_player.pitch_scale = randf_range(randomization.x, randomization.y) if pitch_randomization else 1.0
	sfx_player.global_position = origin_node.global_position if origin_node else Vector2.ZERO
	sfx_player.play()
	await sfx_player.finished
	return sfx_finished

# Plays SFX with fixed or randomized pitch (for controlled pitch modulation).
func play_sfx_pitched(stream: AudioStream, db: float, origin_node: Node2D = null, pitch: float = 1.0, pitch_randomization: bool = true) -> Signal:
	var sfx_player: AudioStreamPlayer2D = get_available_sfx_player()
	sfx_player.bus = "Sfx"
	sfx_player.stream = stream
	sfx_player.volume_db = db
	sfx_player.pitch_scale = pitch if !pitch_randomization else pitch * randf_range(0.80, 1.20)
	sfx_player.global_position = origin_node.global_position if origin_node else Vector2.ZERO
	if is_instance_valid(sfx_player):
		sfx_player.play()
		await sfx_player.finished
	return sfx_finished

# Cleanup callback when SFX finishes playing.
func _on_sfx_finished(sfx_player: AudioStreamPlayer2D) -> void:
	sfx_player.stop()
	sfx_player.stream = null

# =========================================
# AUDIO FILTERS
# =========================================

# Dynamically adjusts music low-pass filter based on player health.
# When health is below threshold, muffles music to create tension feedback.
func update_music_filter(health: int, max_health: int) -> void:
	var music_bus_index: int = AudioServer.get_bus_index("Music")
	var filter: AudioEffectLowPassFilter = AudioServer.get_bus_effect(music_bus_index, 0)
	if not filter:
		return

	var health_percent: float = clamp(health / float(max_health), 0.0, 1.0)
	if health_percent <= low_health_threshold / 100.0:
		filter.cutoff_hz = low_pass_cutoff
	else:
		filter.cutoff_hz = normal_cutoff
