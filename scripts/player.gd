extends CharacterBody2D
## Player movement and combat. All artwork is drawn from small pixel-like shapes.

signal died
signal health_changed

const ProjectileScript = preload("res://scripts/projectile.gd")
var max_health := 8
var health := 8
var move_speed := 92.0
var melee_damage := 2
var projectile_damage := 1
var crit_chance := 0.05
var invulnerability := 0.0
var melee_cooldown := 0.0
var shot_cooldown := 0.0
var facing := Vector2.DOWN
var swing_time := 0.0

func _ready() -> void:
	add_to_group("player")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.5
	shape.shape = circle
	add_child(shape)
	queue_redraw()

func _physics_process(delta: float) -> void:
	var game = get_tree().current_scene
	if game.run_over:
		velocity = Vector2.ZERO
		return
	invulnerability = maxf(0.0, invulnerability - delta)
	melee_cooldown = maxf(0.0, melee_cooldown - delta)
	shot_cooldown = maxf(0.0, shot_cooldown - delta)
	swing_time = maxf(0.0, swing_time - delta)
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input.length_squared() > 0.01:
		facing = input.normalized()
	velocity = input * move_speed
	move_and_slide()
	position.x = clampf(position.x, 12.0, 308.0)
	position.y = clampf(position.y, 12.0, 168.0)
	if Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("attack_mouse"):
		_melee_attack()
	if Input.is_action_just_pressed("shoot") or Input.is_action_just_pressed("shoot_mouse"):
		_shoot()
	if Input.is_action_just_pressed("interact"):
		game.interact_with_room()
	queue_redraw()

func _melee_attack() -> void:
	if melee_cooldown > 0.0:
		return
	melee_cooldown = 0.38
	swing_time = 0.16
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		var enemy_node := enemy as Node2D
		if global_position.distance_to(enemy_node.global_position) <= 23.0:
			var direction := (enemy_node.global_position - global_position).normalized()
			if direction.dot(facing) > -0.25:
				var game = get_tree().current_scene
				var damage := melee_damage + int(game.temporary_bonus)
				if randf() < crit_chance:
					damage *= 2
				enemy.call("take_damage", damage)

func _shoot() -> void:
	if shot_cooldown > 0.0:
		return
	shot_cooldown = 0.62
	var projectile = Area2D.new()
	projectile.set_script(ProjectileScript)
	projectile.position = global_position + facing * 9.0
	projectile.direction = facing
	var game = get_tree().current_scene
	projectile.damage = projectile_damage + int(game.temporary_bonus)
	projectile.from_player = true
	get_tree().current_scene.rooms.add_child(projectile)

func take_damage(amount: int) -> void:
	var game = get_tree().current_scene
	if invulnerability > 0.0 or game.run_over:
		return
	health = maxi(0, health - amount)
	invulnerability = 0.7
	health_changed.emit()
	if health <= 0:
		died.emit()

func heal(amount: int) -> void:
	health = mini(max_health, health + amount)
	health_changed.emit()

func apply_relic(item: Dictionary) -> void:
	match item.stat:
		"attack": melee_damage += item.amount
		"speed": move_speed += item.amount
		"crit": crit_chance += item.amount
		"max_health":
			max_health += item.amount
			health += item.amount
		"projectile": projectile_damage += item.amount
	health_changed.emit()

func reset_stats() -> void:
	max_health = 8
	health = 8
	move_speed = 92.0
	melee_damage = 2
	projectile_damage = 1
	crit_chance = 0.05
	invulnerability = 0.0
	health_changed.emit()

func _draw() -> void:
	if invulnerability > 0.0 and int(Time.get_ticks_msec() / 70) % 2 == 0:
		return
	draw_rect(Rect2(-5, -2, 10, 8), Color("#26364a"))
	draw_rect(Rect2(-4, -7, 8, 7), Color("#edb86a"))
	draw_rect(Rect2(-5, -9, 10, 4), Color("#8f4b52"))
	draw_rect(Rect2(-3, -5, 2, 2), Color("#253342"))
	draw_rect(Rect2(1, -5, 2, 2), Color("#253342"))
	draw_rect(Rect2(-3, 5, 3, 3), Color("#d9c8a4"))
	draw_rect(Rect2(1, 5, 3, 3), Color("#d9c8a4"))
	if swing_time > 0.0:
		draw_line(facing * 6.0, facing * 20.0, Color("#fff1b0"), 3.0)
