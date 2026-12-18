extends SceneTree
## Headless verification for MOTE Flight.

func _initialize() -> void:
	var packed: PackedScene = load("res://main.tscn")
	assert(packed != null, "main.tscn loads")
	var inst := packed.instantiate()
	root.add_child(inst)
	await process_frame
	assert(inst.bird != null, "bird built")
	assert(inst.rings.size() == 12, "12 resonance rings created")
	assert(inst.score != null and inst.score.ok, "mote_score.json loaded")
	print("OK: MOTE Flight headless smoke test passed (rings=%d, score_duration=%.1fs)" % [inst.rings.size(), inst.score.duration])
	quit(0)
