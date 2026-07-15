extends SceneTree
## One-shot: builds Mission 001 main scene, saves it, quits.
## Run: godot --headless --path . -s res://tools/bootstrap_mission_001.gd

const MAIN_PATH := "res://scenes/main.tscn"
const PLAYER_SCRIPT := "res://scripts/player.gd"
const WONDER_SCRIPT := "res://scripts/wonder.gd"
const MAIN_SCRIPT := "res://scripts/main.gd"
const BOX_SCRIPT := "res://scripts/box_obstacle.gd"


func _initialize() -> void:
	var err := _build_and_save()
	if err != OK:
		push_error("bootstrap failed: %s" % error_string(err))
		quit(1)
	else:
		print("BOOTSTRAP_OK: wrote %s" % MAIN_PATH)
		quit(0)


func _build_and_save() -> Error:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes"))

	var root := Node2D.new()
	root.name = "Main"
	root.set_script(load(MAIN_SCRIPT))

	# Floor — warm attic wood tone
	var floor := ColorRect.new()
	floor.name = "Floor"
	floor.color = Color(0.62, 0.5, 0.38, 1.0)
	floor.position = Vector2(80, 40)
	floor.size = Vector2(800, 460)
	floor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(floor)
	floor.owner = root

	# Soft floor grain stripes (decoration only)
	for i in range(6):
		var stripe := ColorRect.new()
		stripe.name = "Grain_%d" % i
		stripe.color = Color(0.55, 0.44, 0.33, 0.35)
		stripe.position = Vector2(80, 60 + i * 72)
		stripe.size = Vector2(800, 3)
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(stripe)
		stripe.owner = root

	# Outer walls (StaticBody2D rectangles)
	_add_wall(root, "WallTop", Vector2(480, 48), Vector2(820, 24))
	_add_wall(root, "WallBottom", Vector2(480, 492), Vector2(820, 24))
	_add_wall(root, "WallLeft", Vector2(88, 270), Vector2(24, 460))
	_add_wall(root, "WallRight", Vector2(872, 270), Vector2(24, 460))

	# Box obstacles — make corners and a secret pocket on the upper-right
	_add_box(root, "BoxA", Vector2(280, 200), Vector2(70, 70), Color(0.72, 0.58, 0.4))
	_add_box(root, "BoxB", Vector2(360, 230), Vector2(55, 55), Color(0.68, 0.54, 0.36))
	_add_box(root, "BoxC", Vector2(520, 340), Vector2(80, 60), Color(0.75, 0.6, 0.42))
	_add_box(root, "BoxD", Vector2(200, 380), Vector2(64, 64), Color(0.7, 0.56, 0.38))
	# Pocket walls near the wonder corner
	_add_box(root, "BoxPocket1", Vector2(720, 140), Vector2(90, 50), Color(0.66, 0.52, 0.35))
	_add_box(root, "BoxPocket2", Vector2(780, 200), Vector2(50, 90), Color(0.69, 0.55, 0.37))
	_add_box(root, "BoxE", Vector2(430, 150), Vector2(48, 48), Color(0.73, 0.59, 0.41))

	# Player start — bottom-left of attic
	var player := CharacterBody2D.new()
	player.name = "Player"
	player.position = Vector2(180, 420)
	player.collision_layer = 2
	player.collision_mask = 1
	player.add_to_group("player")
	player.set_script(load(PLAYER_SCRIPT))
	root.add_child(player)
	player.owner = root

	var p_shape := CollisionShape2D.new()
	p_shape.name = "CollisionShape2D"
	var p_circle := CircleShape2D.new()
	p_circle.radius = 14.0
	p_shape.shape = p_circle
	player.add_child(p_shape)
	p_shape.owner = root

	var p_body := ColorRect.new()
	p_body.name = "Body"
	p_body.color = Color(0.95, 0.82, 0.68, 1.0)
	p_body.position = Vector2(-14, -14)
	p_body.size = Vector2(28, 28)
	p_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.add_child(p_body)
	p_body.owner = root

	var p_dot := ColorRect.new()
	p_dot.name = "FaceDot"
	p_dot.color = Color(0.35, 0.28, 0.24, 1.0)
	p_dot.position = Vector2(-4, -6)
	p_dot.size = Vector2(8, 8)
	p_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.add_child(p_dot)
	p_dot.owner = root

	var cam := Camera2D.new()
	cam.name = "Camera2D"
	cam.enabled = true
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	player.add_child(cam)
	cam.owner = root

	# Wonder tucked in the upper-right pocket behind boxes
	var wonder := Area2D.new()
	wonder.name = "Wonder"
	wonder.position = Vector2(800, 120)
	wonder.collision_layer = 4
	wonder.collision_mask = 2  # detect player
	wonder.monitoring = true
	wonder.monitorable = true
	wonder.set_script(load(WONDER_SCRIPT))
	root.add_child(wonder)
	wonder.owner = root

	var w_shape := CollisionShape2D.new()
	w_shape.name = "CollisionShape2D"
	var w_circle := CircleShape2D.new()
	w_circle.radius = 16.0
	w_shape.shape = w_circle
	wonder.add_child(w_shape)
	w_shape.owner = root

	var w_body := ColorRect.new()
	w_body.name = "Body"
	w_body.color = Color(0.45, 0.72, 0.7, 1.0)
	w_body.position = Vector2(-12, -12)
	w_body.size = Vector2(24, 24)
	w_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wonder.add_child(w_body)
	w_body.owner = root

	var spark := ColorRect.new()
	spark.name = "Spark"
	spark.color = Color(0.95, 0.98, 0.85, 0.9)
	spark.position = Vector2(-20, -20)
	spark.size = Vector2(40, 40)
	spark.visible = false
	spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wonder.add_child(spark)
	spark.owner = root

	# UI overlay
	var ui := CanvasLayer.new()
	ui.name = "UI"
	root.add_child(ui)
	ui.owner = root

	var hint := Label.new()
	hint.name = "Hint"
	hint.text = "WASD or arrows — wander the attic."
	hint.position = Vector2(24, 16)
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color(0.95, 0.9, 0.82, 1.0))
	ui.add_child(hint)
	hint.owner = root

	var feedback := Label.new()
	feedback.name = "Feedback"
	feedback.text = ""
	feedback.position = Vector2(24, 48)
	feedback.add_theme_font_size_override("font_size", 26)
	feedback.add_theme_color_override("font_color", Color(0.7, 0.95, 0.9, 1.0))
	ui.add_child(feedback)
	feedback.owner = root

	var packed := PackedScene.new()
	var pack_err := packed.pack(root)
	if pack_err != OK:
		return pack_err
	return ResourceSaver.save(packed, MAIN_PATH)


func _add_wall(root: Node2D, wall_name: String, center: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.name = wall_name
	wall.position = center
	wall.collision_layer = 1
	wall.collision_mask = 0
	root.add_child(wall)
	wall.owner = root

	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	wall.add_child(shape)
	shape.owner = root

	var visual := ColorRect.new()
	visual.name = "Visual"
	visual.color = Color(0.32, 0.26, 0.22, 1.0)
	visual.position = -size * 0.5
	visual.size = size
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wall.add_child(visual)
	visual.owner = root


func _add_box(root: Node2D, box_name: String, center: Vector2, size: Vector2, color: Color) -> void:
	var box := StaticBody2D.new()
	box.name = box_name
	box.position = center
	box.collision_layer = 1
	box.collision_mask = 0
	box.set_script(load(BOX_SCRIPT))
	root.add_child(box)
	box.owner = root

	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	box.add_child(shape)
	shape.owner = root

	var visual := ColorRect.new()
	visual.name = "Visual"
	visual.color = color
	visual.position = -size * 0.5
	visual.size = size
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(visual)
	visual.owner = root

	# simple lid line
	var lid := ColorRect.new()
	lid.name = "Lid"
	lid.color = color.darkened(0.18)
	lid.position = Vector2(-size.x * 0.5, -size.y * 0.5)
	lid.size = Vector2(size.x, max(6.0, size.y * 0.18))
	lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(lid)
	lid.owner = root
