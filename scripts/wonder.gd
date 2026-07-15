extends Area2D
## One small weird thing tucked in a corner. Touching it is finding it.

signal found

var _collected := false

@onready var body_visual: ColorRect = $Body
@onready var spark: ColorRect = $Spark


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	spark.visible = false


func _on_body_entered(body: Node2D) -> void:
	if _collected:
		return
	if not body.is_in_group("player"):
		return
	_collected = true
	_play_found_feedback()
	found.emit()


func _play_found_feedback() -> void:
	# Soft visual cue — no scare, no rush. Just a little glow.
	body_visual.color = Color(0.55, 0.9, 0.85, 1.0)
	spark.visible = true
	spark.modulate = Color(1, 1, 1, 1)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.35, 1.35), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(spark, "modulate:a", 0.0, 0.55)
	tween.chain().tween_property(self, "scale", Vector2(1.1, 1.1), 0.2)
