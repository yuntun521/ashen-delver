extends Node2D
## Proximity pickup; resolves its effect through the run coordinator.

var kind := "relic"
var age := 0.0

func _process(delta: float) -> void:
	age += delta
	var game = get_tree().current_scene
	var player = game.player
	if global_position.distance_to(player.global_position) < 11.0:
		game.claim_drop(kind, global_position)
		queue_free()
	queue_redraw()

func _draw() -> void:
	var bob := sin(age * 5.0) * 1.5
	if kind == "relic":
		draw_rect(Rect2(-4, -4 + bob, 8, 8), Color("#75d4bc"))
		draw_rect(Rect2(-2, -2 + bob, 4, 4), Color("#d4fff0"))
	else:
		draw_rect(Rect2(-3, -4 + bob, 6, 8), Color("#d66d72"))
		draw_rect(Rect2(-2, -6 + bob, 4, 2), Color("#f0cf87"))
