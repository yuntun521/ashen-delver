extends Area2D
## Tiny reusable projectile for both player magic and enemy ranged attacks.

var direction := Vector2.RIGHT
var damage := 1
var from_player := true
var speed := 150.0
var lifetime := 1.6

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 2.5
	shape.shape = circle
	add_child(shape)
	collision_layer = 0
	collision_mask = 0

func _physics_process(delta: float) -> void:
	position += direction.normalized() * speed * delta
	lifetime -= delta
	if lifetime <= 0.0 or position.x < 0 or position.x > 320 or position.y < 0 or position.y > 180:
		queue_free()
		return
	if from_player:
		for enemy in get_tree().get_nodes_in_group("enemies"):
			var enemy_node := enemy as Node2D
			if global_position.distance_to(enemy_node.global_position) < 9.0:
				enemy.call("take_damage", damage)
				queue_free()
				return
	else:
		var game = get_tree().current_scene
		var player = game.player
		if global_position.distance_to(player.global_position) < 9.0:
			player.take_damage(damage)
			queue_free()

func _draw() -> void:
	draw_rect(Rect2(-3, -3, 6, 6), Color("#ffe28a") if from_player else Color("#dc6d73"))
	draw_rect(Rect2(-1, -1, 2, 2), Color.WHITE)
