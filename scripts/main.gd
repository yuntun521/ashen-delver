extends Node2D
## Game coordinator: owns the current run, room transitions, and restart flow.

const PlayerScript = preload("res://scripts/player.gd")
const RoomGeneratorScript = preload("res://scripts/room_generator.gd")
const HUDScript = preload("res://scripts/hud.gd")
const ItemSystem = preload("res://scripts/item_system.gd")

var player
var rooms
var hud: Control
var floor_number := 1
var current_room := Vector2i(1, 3)
var room_map: Dictionary = {}
var visited_rooms: Array[Vector2i] = []
var gold := 0
var relics: Array[Dictionary] = []
var temporary_bonus := 0.0
var run_over := false
var notice := ""
var notice_time := 0.0

func _ready() -> void:
	randomize()
	_setup_input()
	rooms = Node2D.new()
	rooms.set_script(RoomGeneratorScript)
	add_child(rooms)
	player = CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = Vector2(160, 94)
	add_child(player)
	player.died.connect(on_player_died)
	hud = Control.new()
	hud.set_script(HUDScript)
	add_child(hud)
	player.health_changed.connect(hud.queue_redraw)
	_generate_floor()

func _process(delta: float) -> void:
	if notice_time > 0.0:
		notice_time -= delta
		if notice_time <= 0.0:
			notice = ""
			hud.queue_redraw()
	if run_over and Input.is_action_just_pressed("interact"):
		_restart_run()
	if not run_over:
		_check_room_exit()

func _setup_input() -> void:
	_add_key_action("move_up", KEY_W)
	_add_key_action("move_up", KEY_UP)
	_add_key_action("move_down", KEY_S)
	_add_key_action("move_down", KEY_DOWN)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("interact", KEY_E)
	_add_key_action("shoot", KEY_F)
	_add_key_action("attack", KEY_SPACE)
	if not InputMap.has_action("attack_mouse"):
		InputMap.add_action("attack_mouse")
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("attack_mouse", mouse)
	if not InputMap.has_action("shoot_mouse"):
		InputMap.add_action("shoot_mouse")
		var mouse := InputEventMouseButton.new()
		mouse.button_index = MOUSE_BUTTON_RIGHT
		InputMap.action_add_event("shoot_mouse", mouse)

func _add_key_action(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _generate_floor() -> void:
	room_map.clear()
	visited_rooms.clear()
	current_room = Vector2i(1, 3)
	var route: Array[Vector2i] = [current_room]
	var x := current_room.x
	for y in range(3, 0, -1):
		var target_x := randi_range(0, 2)
		while x != target_x:
			x += 1 if target_x > x else -1
			route.append(Vector2i(x, y))
		route.append(Vector2i(x, y - 1))
	while x != 1:
		x += 1 if x < 1 else -1
		route.append(Vector2i(x, 0))
	var branch_candidates: Array[Vector2i] = []
	var directions: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for cell in route:
		for direction in directions:
			var neighbor: Vector2i = cell + direction
			if neighbor.x >= 0 and neighbor.x < 3 and neighbor.y >= 0 and neighbor.y < 4:
				if not route.has(neighbor) and not branch_candidates.has(neighbor):
					branch_candidates.append(neighbor)
	branch_candidates.shuffle()
	for index in range(mini(randi_range(1, 3), branch_candidates.size())):
		route.append(branch_candidates[index])
	for cell in route:
		if cell == Vector2i(1, 3):
			room_map[cell] = "start"
		elif cell == Vector2i(1, 0):
			room_map[cell] = "boss"
		else:
			var roll := randi_range(0, 99)
			room_map[cell] = "shop" if roll < 12 else ("rest" if roll < 25 else ("treasure" if roll < 38 else "combat"))
	visited_rooms.append(current_room)
	_enter_room()

func _enter_room() -> void:
	player.position = Vector2(160, 94)
	rooms.build_room(self, room_map[current_room], current_room)
	hud.queue_redraw()

func _check_room_exit() -> void:
	var target := current_room
	if player.position.x < 18 and room_map.has(current_room + Vector2i(-1, 0)):
		target.x -= 1
	elif player.position.x > 302 and room_map.has(current_room + Vector2i(1, 0)):
		target.x += 1
	elif player.position.y < 17 and room_map.has(current_room + Vector2i(0, -1)):
		target.y -= 1
	elif player.position.y > 163 and room_map.has(current_room + Vector2i(0, 1)):
		target.y += 1
	if target != current_room:
		if not rooms.is_room_cleared():
			player.position = Vector2(160, 94)
			return
		current_room = target
		if not visited_rooms.has(current_room):
			visited_rooms.append(current_room)
		_enter_room()

func on_enemy_died(enemy: Node, at_position: Vector2) -> void:
	if randf() < 0.38:
		rooms.spawn_drop(at_position, "relic")
	elif randf() < 0.5:
		rooms.spawn_drop(at_position, "potion")
	if rooms.is_room_cleared():
		show_notice("房间已清理！出口开启")
	hud.queue_redraw()

func on_player_died() -> void:
	run_over = true
	show_notice("冒险结束 · 按 E 重新开始")
	hud.queue_redraw()

func claim_drop(kind: String, at_position: Vector2) -> void:
	if kind == "relic":
		var item := ItemSystem.random_relic()
		relics.append(item)
		player.apply_relic(item)
		show_notice("获得遗物：" + item.name)
	elif kind == "potion":
		var item := ItemSystem.random_temporary()
		if item.kind == "heal":
			player.heal(item.amount)
		else:
			temporary_bonus += item.amount
		show_notice("获得：" + item.name)
	hud.queue_redraw()

func interact_with_room() -> void:
	var kind: String = room_map[current_room]
	if kind == "treasure":
		gold += randi_range(8, 16)
		room_map[current_room] = "opened"
		rooms.room_kind = "opened"
		rooms.queue_redraw()
		show_notice("宝箱开启！获得金币")
	elif kind == "shop":
		if gold >= 10:
			gold -= 10
			player.heal(2)
			show_notice("花费 10 金币恢复 2 点生命")
		else:
			show_notice("商店：恢复生命需要 10 金币")
	elif kind == "rest":
		player.heal(3)
		room_map[current_room] = "rested"
		rooms.room_kind = "rested"
		rooms.queue_redraw()
		show_notice("休息恢复 3 点生命")
	elif kind == "boss" and rooms.is_room_cleared():
		floor_number += 1
		gold += 15
		temporary_bonus = 0.0
		show_notice("进入第 %d 层" % floor_number)
		_generate_floor()
		return
	else:
		show_notice("没有可交互的东西")
	hud.queue_redraw()

func show_notice(message: String) -> void:
	notice = message
	notice_time = 2.4
	hud.queue_redraw()

func _restart_run() -> void:
	floor_number = 1
	gold = 0
	relics.clear()
	temporary_bonus = 0.0
	run_over = false
	player.reset_stats()
	_generate_floor()
	show_notice("新的冒险开始")

func get_room_label() -> String:
	var kind: String = room_map.get(current_room, "combat")
	match kind:
		"start": return "起始大厅"
		"combat": return "遭遇战"
		"treasure": return "宝箱房"
		"shop": return "商店"
		"rest": return "休息点"
		"boss": return "层级 Boss"
		"opened": return "空宝箱房"
		"rested": return "休息点"
	return kind
