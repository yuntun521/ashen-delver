extends RefCounted
## Data-only item catalog used for run relics and temporary pickups.

static func random_relic() -> Dictionary:
	var items: Array[Dictionary] = [
		{"name": "赤焰徽章", "stat": "attack", "amount": 1, "description": "近战伤害 +1"},
		{"name": "旅者之靴", "stat": "speed", "amount": 12.0, "description": "移动速度 +12"},
		{"name": "幸运骰子", "stat": "crit", "amount": 0.08, "description": "暴击率 +8%"},
		{"name": "月光碎片", "stat": "max_health", "amount": 2, "description": "最大生命 +2"},
		{"name": "灵能石", "stat": "projectile", "amount": 1, "description": "投射物伤害 +1"}
	]
	return items.pick_random().duplicate()

static func random_temporary() -> Dictionary:
	var items: Array[Dictionary] = [
		{"name": "生命药水", "kind": "heal", "amount": 3},
		{"name": "狂战药剂", "kind": "damage", "amount": 2.0}
	]
	return items.pick_random().duplicate()
