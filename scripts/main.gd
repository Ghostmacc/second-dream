extends Node2D
## Mission 001 attic: walk, bump into boxes, find one small wonder.

@onready var feedback: Label = $UI/Feedback
@onready var hint: Label = $UI/Hint
@onready var wonder: Area2D = $Wonder


func _ready() -> void:
	feedback.text = ""
	hint.text = "WASD or arrows — wander the attic."
	if wonder.has_signal("found"):
		wonder.found.connect(_on_wonder_found)


func _on_wonder_found() -> void:
	feedback.text = "You found something weird."
	hint.text = "No rush. The attic will keep its secrets."
	print("MISSION_001_SUCCESS: wonder found")
