extends CharacterBody2D
## Lightweight enemy archetypes with chase, contact, and ranged attack behavior.

var enemy_type := "grunt"
var max_health := 3
var health := 3
var move_speed := 35.0
var attack_range := 11.0
var attack_cooldown := 0.0
var flash_time := 0.0
var wander_offset := Vector2.ZERO

func setup(kind: String) -> void:
	enemy_type = kind
	match enemy_type:
		"swift":
			max_health = 2
			move_speed = 61.0
		"ranged":
			max_health = 3
			move_speed = 27.0
			attack_range = 92.0
		"boss":
			max_health = 18
			move_speed = 25.0
			attack_range = 16.0
		_:
			max_health = 4
			move_speed = 35.0
	health = max_health
	queue_redraw()

func _ready() -> void:
	add_to_group("enemies")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 6.0 if enemy_type != "boss" else 10.0
	shape.shape = circle
	add_child(shape)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	flash_time = maxf(0.0, flash_time - delta)
	var game = get_tree().current_scene
	var player = game.player
	var offset: Vector2 = player.global_position - global_position
	var distance := offset.length()
	if distance < 132.0 and distance > attack_range * 0.72:
		velocity = offset.normalized() * move_speed
	elif enemy_type == "ranged" and distance < attack_range and distance > 28.0:
		velocity = -offset.normalized() * move_speed * 0.35
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	position.x = clampf(position.x, 25.0, 295.0)
	position.y = clampf(position.y, 26.0, 153.0)
	if distance <= attack_range and attack_cooldown <= 0.0:
		attack_cooldown = 1.15 if enemy_type == "boss" else 1.0
		if enemy_type == "ranged":
			_fire_at_player(player)
		else:
			player.take_damage(2 if enemy_type == "boss" else 1)
	queue_redraw()

func _fire_at_player(player: Node2D) -> void:
	var projectile_script = preload("res://scripts/projectile.gd")
	var projectile = Area2D.new()
	projectile.set_script(projectile_script)
	projectile.position = global_position
	projectile.direction = (player.global_position - global_position).normalized()
	projectile.from_player = false
	projectile.speed = 90.0
	get_tree().current_scene.rooms.add_child(projectile)

func take_damage(amount: int) -> void:
	if health <= 0 or is_queued_for_deletion():
		return
	health -= amount
	flash_time = 0.12
	if health <= 0:
		var game = get_tree().current_scene
		var death_position := global_position
		queue_free()
		game.on_enemy_died(self, death_position)

func _draw() -> void:
	var core := Color("#af5666")
	match enemy_type:
		"swift": core = Color("#d69a58")
		"ranged": core = Color("#8e83bd")
		"boss": core = Color("#773e64")
	if flash_time > 0.0:
		core = Color.WHITE
	var size := 16.0 if enemy_type == "boss" else 10.0
	draw_rect(Rect2(-size / 2.0, -size / 2.0, size, size), core)
	draw_rect(Rect2(-size / 2.0, -size / 2.0 - 3.0, size, 2.0), Color("#372c3a"))
	draw_rect(Rect2(-size / 2.0, -size / 2.0 - 3.0, size * float(health) / float(max_health), 2.0), Color("#ed756c"))
	draw_rect(Rect2(-3, -2, 2, 2), Color("#ffe39b"))
	draw_rect(Rect2(1, -2, 2, 2), Color("#ffe39b"))
	if enemy_type == "boss":
		draw_rect(Rect2(-4, -size / 2.0 - 2.0, 3, 5), Color("#e1bb72"))
		draw_rect(Rect2(1, -size / 2.0 - 2.0, 3, 5), Color("#e1bb72"))
