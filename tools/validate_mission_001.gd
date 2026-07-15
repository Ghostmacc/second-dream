extends SceneTree
## Headless validation: load main scene, assert Mission 001 pieces, quit.
## Run: godot --headless --path . -s res://tools/validate_mission_001.gd

const MAIN_PATH := "res://scenes/main.tscn"


func _initialize() -> void:
	var ok := true
	var lines: PackedStringArray = []

	if not ResourceLoader.exists(MAIN_PATH):
		lines.append("FAIL: missing %s" % MAIN_PATH)
		_finish(false, lines)
		return

	var packed: PackedScene = load(MAIN_PATH)
	if packed == null:
		lines.append("FAIL: could not load PackedScene")
		_finish(false, lines)
		return

	var root := packed.instantiate()
	if root == null:
		lines.append("FAIL: instantiate returned null")
		_finish(false, lines)
		return

	root.name = "MainValidate"
	get_root().add_child(root)
	# Let _ready run so groups (player) attach
	await process_frame

	var player_node = root.get_node_or_null("Player")
	var checks := {
		"player": player_node != null,
		"player_is_character": player_node is CharacterBody2D,
		"player_in_group": player_node != null and player_node.is_in_group("player"),
		"wonder": root.get_node_or_null("Wonder") != null,
		"wonder_is_area": root.get_node_or_null("Wonder") is Area2D,
		"boxes": root.get_node_or_null("BoxA") != null and root.get_node_or_null("BoxPocket1") != null,
		"walls": root.get_node_or_null("WallTop") != null and root.get_node_or_null("WallLeft") != null,
		"ui_feedback": root.get_node_or_null("UI/Feedback") != null,
		"ui_hint": root.get_node_or_null("UI/Hint") != null,
		"camera": root.get_node_or_null("Player/Camera2D") != null,
	}

	for key in checks:
		if checks[key]:
			lines.append("PASS: %s" % key)
		else:
			lines.append("FAIL: %s" % key)
			ok = false

	# Controllable + space + action + obstacle + feedback + success path named
	lines.append("CHECKLIST: controllable=Player space=attic main_action=walk obstacle=boxes feedback=UI/Feedback success=Wonder.found")

	_finish(ok, lines)


func _finish(ok: bool, lines: PackedStringArray) -> void:
	for line in lines:
		print(line)
	if ok:
		print("RESULT: PASS Mission 001 structure")
		quit(0)
	else:
		print("RESULT: FAIL Mission 001 structure")
		quit(1)
