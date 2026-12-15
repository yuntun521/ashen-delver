extends Control
## Pixel-style HUD with run stats, relics, room map, and contextual messages.

var game
var font: Font

func _ready() -> void:
	game = get_tree().current_scene
	font = ThemeDB.fallback_font
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	if game == null:
		return
	var player = game.player
	draw_rect(Rect2(4, 4, 110, 23), Color("#17232c", 0.92))
	draw_rect(Rect2(7, 7, 58, 6), Color("#452d35"))
	var health_width := 56.0 * float(player.health) / float(player.max_health)
	if health_width > 0:
		draw_rect(Rect2(8, 8, health_width, 4), Color("#e36f70"))
	_draw_text("HP %d/%d" % [player.health, player.max_health], Vector2(69, 13), Color("#f2dfc0"), 8)
	_draw_text("层 %d  ·  %s" % [game.floor_number, game.get_room_label()], Vector2(8, 23), Color("#c9d4c3"), 8)
	_draw_text("金币 %d" % game.gold, Vector2(8, 37), Color("#f0d17c"), 8)
	_draw_text("遗物", Vector2(8, 52), Color("#8fe0c6"), 8)
	var display_count := mini(game.relics.size(), 4)
	for index in range(display_count):
		var item: Dictionary = game.relics[index]
		_draw_text("◆ " + item.name, Vector2(8, 63 + index * 10), Color("#d7eadf"), 7)
	if game.relics.size() > display_count:
		_draw_text("+%d" % (game.relics.size() - display_count), Vector2(8, 63 + display_count * 10), Color("#d7eadf"), 7)
	_draw_map()
	if game.notice != "":
		var width := minf(270.0, float(game.notice.length() * 8 + 16))
		draw_rect(Rect2((320 - width) / 2.0, 146, width, 18), Color("#17232c", 0.94))
		_draw_text(game.notice, Vector2((320 - width) / 2.0 + 5, 159), Color("#fff0cb"), 8)
	_draw_text("WASD/方向移动  Space/左键挥砍  F/右键投射  E互动", Vector2(53, 175), Color("#aab7ad"), 6)
	if game.run_over:
		draw_rect(Rect2(0, 0, 320, 180), Color("#0d1318", 0.84))
		_draw_text("冒险结束", Vector2(126, 79), Color("#f2c084"), 14)
		_draw_text("按 E 重新开始", Vector2(121, 97), Color("#eff0d0"), 9)

func _draw_map() -> void:
	draw_rect(Rect2(265, 5, 50, 55), Color("#17232c", 0.92))
	for y in range(4):
		for x in range(3):
			var cell := Vector2i(x, y)
			var color := Color("#52616a")
			if game.room_map.has(cell):
				var kind: String = game.room_map[cell]
				match kind:
					"start": color = Color("#94c3a1")
					"shop": color = Color("#e2bd73")
					"rest": color = Color("#76c3b0")
					"treasure": color = Color("#e8a65f")
					"boss": color = Color("#d46f78")
					_: color = Color("#8791a0")
				if game.visited_rooms.has(cell):
					color = color.lightened(0.15)
				if cell == game.current_room:
					color = Color("#fff0a5")
				draw_rect(Rect2(271 + x * 12, 10 + y * 11, 7, 7), color)

func _draw_text(text: String, at: Vector2, color: Color, size: int) -> void:
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
