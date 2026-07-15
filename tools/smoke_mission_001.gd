extends SceneTree
## Gameplay smoke: load attic, walk player into wonder, require success path.
## Run: godot --headless --path . -s res://tools/smoke_mission_001.gd

const MAIN_PATH := "res://scenes/main.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load(MAIN_PATH)
	if packed == null:
		print("FAIL: load main")
		quit(1)
		return

	var scene_root: Node2D = packed.instantiate()
	get_root().add_child(scene_root)
	await process_frame
	await process_frame

	var player: CharacterBody2D = scene_root.get_node("Player")
	var wonder: Area2D = scene_root.get_node("Wonder")
	var feedback: Label = scene_root.get_node("UI/Feedback")

	var got_found := false
	if not wonder.found.is_connected(func(): pass):
		pass
	wonder.found.connect(func(): got_found = true)

	# Place player on the wonder after signal is wired
	player.global_position = wonder.global_position + Vector2(4, 4)
	for i in range(20):
		await physics_frame
		if got_found:
			break

	var text_ok: bool = "weird" in feedback.text.to_lower() or "found" in feedback.text.to_lower()
	if got_found or text_ok:
		print("PASS: wonder loop completed (signal=%s text_ok=%s)" % [got_found, text_ok])
		print("FEEDBACK: %s" % feedback.text)
		print("RESULT: PASS Mission 001 smoke")
		quit(0)
	else:
		print("FAIL: got_found=%s feedback='%s'" % [got_found, feedback.text])
		print("RESULT: FAIL Mission 001 smoke")
		quit(1)
