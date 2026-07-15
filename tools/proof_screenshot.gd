extends SceneTree
## One-shot proof: instantiate main scene and dump a PNG.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		print("PROOF_FAIL: could not load main.tscn")
		quit(1)
		return
	var root_node: Node = packed.instantiate()
	get_root().add_child(root_node)
	# Give layout / camera a couple frames
	for i in range(8):
		await process_frame
	var img: Image = get_root().get_viewport().get_texture().get_image()
	if img == null:
		print("PROOF_FAIL: no viewport image")
		quit(1)
		return
	var path := "user://mission_001_proof.png"
	var err := img.save_png(path)
	print("PROOF_SAVE_ERR=", err)
	print("PROOF_SAVE_PATH=", ProjectSettings.globalize_path(path))
	print("PROOF_SIZE=", img.get_width(), "x", img.get_height())
	print("PROOF_RESULT: PASS")
	quit(0)
