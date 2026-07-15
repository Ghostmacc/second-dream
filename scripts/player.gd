extends CharacterBody2D
## You — the one walking the attic. WASD / arrows. Slow and calm.

const SPEED := 140.0


func _ready() -> void:
	add_to_group("player")


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * SPEED
	move_and_slide()
