extends Node2D

# Fullscreen transition overlay for Alma Miss U.
# Provides date-themed scene transitions: heart spiral, letter open, and sparkle fade.
# Register as an autoload named "Transition" in Project Settings.

@onready var overlay = $Overlay
@onready var fade_rect = $Overlay/FadeRect
@onready var heart = $Overlay/HeartLabel
@onready var letter = $Overlay/LetterLabel
@onready var sparkle_container = $Overlay/Sparkles

# Tween is created fresh for each transition (Godot 4 Tweens can't be reused after completion).
# var _tween: Tween

# Transition types.
const TYPE_HEART_SPIRAL := "heart_spiral"
const TYPE_LETTER := "letter"
const TYPE_SPARKLE_FADE := "sparkle_fade"

func _ready():
	# Start hidden.
	overlay.visible = false
	fade_rect.modulate = Color(0, 0, 0, 0)
	heart.modulate = Color(1, 0.2, 0.4, 0)
	letter.modulate = Color(0.9, 0.7, 0.4, 0)
	heart.visible = false
	letter.visible = false

# Call this from any scene to transition to a new scene file.
#   scene_path: "res://UI/dialog.tscn" etc.
#   type: one of the TYPE_* constants above.
func go_to(scene_path: String, type: String = TYPE_HEART_SPIRAL, duration: float = 0.8):
	if overlay.visible:
		return  # already transitioning
	var current_scene = get_tree().current_scene
	overlay.visible = true

	# Create a fresh tween for this transition.
	var tween = get_tree().create_tween()

	# Play chosen transition style.
	match type:
		TYPE_HEART_SPIRAL:
			_play_heart_spiral(tween, duration)
		TYPE_LETTER:
			_play_letter(tween, duration)
		TYPE_SPARKLE_FADE:
			_play_sparkle_fade(tween, duration)

	# Change scene after the first half of the transition.
	tween.tween_callback(func():
		if current_scene != null and current_scene.is_inside_tree():
			current_scene.queue_free()
		get_tree().change_scene_to_file(scene_path)
	)
	tween.tween_interval(duration * 0.5)

	# Play the reverse/outro animation after the scene swap.
	tween.tween_callback(func():
		_play_outro(tween, type, duration)
	)
	tween.tween_interval(duration * 0.5)

	tween.tween_callback(func():
		overlay.visible = false
	)

func _play_heart_spiral(tween: Tween, duration: float):
	heart.visible = true
	heart.text = "❤"
	heart.modulate = Color(1, 0.2, 0.4, 0)
	heart.position = overlay.size / 2
	heart.rotation = 0
	heart.scale = Vector2(0, 0)

	var sequence = tween.parallel()
	sequence.tween_property(fade_rect, "modulate:a", 0.85, duration * 0.5)
	sequence.tween_property(heart, "modulate:a", 1.0, duration * 0.25)
	sequence.tween_property(heart, "scale", Vector2(1, 1) * 4.0, duration * 0.4)
	sequence.tween_property(heart, "rotation", TAU * 3, duration * 0.5, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	sequence.tween_property(heart, "position", heart.position + Vector2(120, -80), duration * 0.5, Tween.TRANS_BOUNCE, Tween.EASE_OUT)

	# Sparkles around the heart.
	for i in range(8):
		var spark = sparkle_container.get_child(i) if sparkle_container.get_child_count() > i else null
		if spark == null:
			spark = Label.new()
			spark.text = "✨"
			sparkle_container.add_child(spark)
		spark.position = overlay.size / 2 + Vector2(cos(i * PI / 4) * 60, sin(i * PI / 4) * 60)
		spark.modulate = Color(1, 0.9, 0.6, 0)
		tween.tween_property(spark, "modulate:a", 1.0, duration * 0.2)
		tween.tween_property(spark, "scale", Vector2(1, 1) * 1.5, duration * 0.3)
		tween.tween_property(spark, "position", spark.position + Vector2(randf_range(-40, 40), randf_range(-40, 40)), duration * 0.5)

func _play_letter(tween: Tween, duration: float):
	letter.visible = true
	letter.text = "✉"
	letter.modulate = Color(0.9, 0.7, 0.4, 0)
	letter.position = overlay.size / 2
	letter.rotation = -PI / 4
	letter.scale = Vector2(0, 0)

	var sequence = tween.parallel()
	sequence.tween_property(fade_rect, "modulate:a", 0.9, duration * 0.5)
	sequence.tween_property(letter, "modulate:a", 1.0, duration * 0.3)
	sequence.tween_property(letter, "scale", Vector2(1, 1) * 5.0, duration * 0.5, Tween.TRANS_BACK, Tween.EASE_OUT)
	sequence.tween_property(letter, "rotation", 0, duration * 0.6, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	sequence.tween_property(letter, "position", overlay.size / 2, duration * 0.6)

func _play_sparkle_fade(tween: Tween, duration: float):
	fade_rect.modulate = Color(0, 0, 0, 0)
	tween.tween_property(fade_rect, "modulate:a", 0.8, duration * 0.5)
	for i in range(12):
		var spark = sparkle_container.get_child(i) if sparkle_container.get_child_count() > i else null
		if spark == null:
			spark = Label.new()
			spark.text = "✨"
			sparkle_container.add_child(spark)
		spark.position = Vector2(randf_range(0, overlay.size.x), randf_range(0, overlay.size.y))
		spark.modulate = Color(1, 1, 1, 0)
		tween.tween_property(spark, "modulate:a", 1.0, randf_range(0.1, 0.4))
		tween.tween_property(spark, "scale", Vector2(1, 1) * randf_range(1.0, 2.5), randf_range(0.3, 0.6))

func _play_outro(tween: Tween, type: String, duration: float):
	# Reverse animations after scene swap.
	match type:
		TYPE_HEART_SPIRAL:
			tween.tween_property(heart, "scale", Vector2(0, 0), duration * 0.4, Tween.TRANS_BACK, Tween.EASE_IN)
			tween.tween_property(heart, "modulate:a", 0, duration * 0.4)
			tween.tween_property(fade_rect, "modulate:a", 0, duration * 0.5)
		TYPE_LETTER:
			tween.tween_property(letter, "scale", Vector2(0, 0), duration * 0.4, Tween.TRANS_BACK, Tween.EASE_IN)
			tween.tween_property(letter, "modulate:a", 0, duration * 0.4)
			tween.tween_property(fade_rect, "modulate:a", 0, duration * 0.5)
		TYPE_SPARKLE_FADE:
			tween.tween_property(fade_rect, "modulate:a", 0, duration * 0.5)