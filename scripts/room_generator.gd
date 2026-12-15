extends Node2D
## Creates the room floor, props, exits, enemies, and drops procedurally.

const EnemyScript = preload("res://scripts/enemy.gd")
const PickupScript = preload("res://scripts/pickup.gd")
var game
var room_kind := "combat"
var room_coordinate := Vector2i.ZERO

func build_room(owner_game: Node, kind: String, coordinate: Vector2i) -> void:
	game = owner_game
	room_kind = kind
	room_coordinate = coordinate
	for child in get_children():
		child.free()
	if room_kind == "combat":
		var count := randi_range(2, 4)
		for i in range(count):
			_spawn_enemy(_random_enemy_kind(), _random_position())
	elif room_kind == "boss":
		_spawn_enemy("boss", Vector2(220, 91))
		for i in range(2):
			_spawn_enemy("swift", _random_position())
	queue_redraw()

func _random_enemy_kind() -> String:
	var roll := randi_range(0, 99)
	return "swift" if roll < 30 else ("ranged" if roll < 56 else "grunt")

func _random_position() -> Vector2:
	return Vector2(randf_range(70, 260), randf_range(52, 138))

func _spawn_enemy(kind: String, at_position: Vector2) -> void:
	var enemy = CharacterBody2D.new()
	enemy.set_script(EnemyScript)
	enemy.position = at_position
	enemy.setup(kind)
	add_child(enemy)

func spawn_drop(at_position: Vector2, kind: String) -> void:
	var pickup = Node2D.new()
	pickup.set_script(PickupScript)
	pickup.kind = kind
	pickup.position = at_position
	add_child(pickup)

func is_room_cleared() -> bool:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.is_queued_for_deletion():
			return false
	return true

func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 180), Color("#111c26"))
	draw_rect(Rect2(12, 12, 296, 156), Color("#283844"))
	draw_rect(Rect2(18, 18, 284, 144), Color("#334650"))
	for x in range(20, 302, 16):
		draw_line(Vector2(x, 20), Vector2(x, 160), Color("#3d5158", 0.35), 1.0)
	for y in range(20, 162, 16):
		draw_line(Vector2(20, y), Vector2(300, y), Color("#3d5158", 0.35), 1.0)
	for i in range(11):
		var x := 26 + i * 25
		draw_rect(Rect2(x, 23 + (i % 3) * 39, 2, 2), Color("#61716c", 0.7))
	draw_rect(Rect2(12, 12, 296, 6), Color("#8b795f"))
	draw_rect(Rect2(12, 162, 296, 6), Color("#8b795f"))
	draw_rect(Rect2(12, 12, 6, 156), Color("#8b795f"))
	draw_rect(Rect2(302, 12, 6, 156), Color("#8b795f"))
	if room_kind in ["treasure"]:
		draw_rect(Rect2(147, 84, 26, 19), Color("#705036"))
		draw_rect(Rect2(148, 80, 24, 10), Color("#c18b4e"))
		draw_rect(Rect2(157, 85, 5, 6), Color("#f0d17c"))
	elif room_kind == "shop":
		draw_rect(Rect2(140, 80, 40, 24), Color("#493c4e"))
		draw_rect(Rect2(144, 84, 32, 16), Color("#b58e66"))
	elif room_kind == "rest":
		draw_rect(Rect2(147, 80, 26, 21), Color("#526b60"))
		draw_rect(Rect2(153, 85, 14, 11), Color("#a5c19a"))
	elif room_kind == "boss":
		draw_rect(Rect2(146, 77, 28, 28), Color("#503047"))
		draw_rect(Rect2(152, 83, 16, 16), Color("#874d69"))
	if is_room_cleared():
		if game.room_map.has(room_coordinate + Vector2i(1, 0)):
			draw_rect(Rect2(299, 82, 9, 20), Color("#d1bd7b"))
		if game.room_map.has(room_coordinate + Vector2i(-1, 0)):
			draw_rect(Rect2(12, 82, 8, 20), Color("#d1bd7b"))
		if game.room_map.has(room_coordinate + Vector2i(0, -1)):
			draw_rect(Rect2(150, 12, 20, 8), Color("#d1bd7b"))
		if game.room_map.has(room_coordinate + Vector2i(0, 1)):
			draw_rect(Rect2(150, 160, 20, 8), Color("#d1bd7b"))
