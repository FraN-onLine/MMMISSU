extends CanvasLayer

const TYPE_HEART_SPIRAL := "heart_spiral"
const TYPE_LETTER := "letter"
const TYPE_SPARKLE_FADE := "sparkle_fade"

@export_group("Transition Art")
@export var main_sprite_texture: Texture2D
@export var heart_texture: Texture2D
@export var letter_texture: Texture2D
@export var sparkle_texture: Texture2D
@export var heart_symbol := "♥"
@export var letter_symbol := "✉"
@export var main_sprite_target_scale := Vector2(0.35, 0.35)
@export var letter_sprite_target_scale := Vector2(0.35, 0.35)

@export_group("Sparkle Circle")
@export_range(4, 32, 1) var sparkle_count := 12
@export_range(50.0, 500.0, 1.0) var sparkle_circle_radius := 205.0
@export_range(0.1, 1.0, 0.05) var sparkle_start_radius_ratio := 0.55
@export_range(-360.0, 360.0, 1.0) var sparkle_orbit_degrees := 180.0
@export var sparkle_size := Vector2(48.0, 48.0)
@export var sparkle_tint := Color(1.0, 0.82, 0.9, 1.0)

@onready var overlay: Control = $Overlay
@onready var fade_rect: ColorRect = $Overlay/FadeRect
@onready var heart: Label = $Overlay/HeartLabel
@onready var letter: Label = $Overlay/LetterLabel
@onready var main_sprite: Sprite2D = $Overlay/MainSprite
@onready var letter_sprite: Sprite2D = $Overlay/LetterSprite
@onready var sparkle_container: Node2D = $Overlay/Sparkles

var _transitioning := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.hide()
	fade_rect.color = Color(0.08, 0.025, 0.07, 0.0)
	heart.visible = false
	letter.visible = false
	main_sprite.hide()
	letter_sprite.hide()

func go_to(scene_path: String, type: String = TYPE_HEART_SPIRAL, duration: float = 0.8) -> void:
	if _transitioning:
		return
	if not ResourceLoader.exists(scene_path, "PackedScene"):
		push_error("Transition: scene does not exist: %s" % scene_path)
		return

	_transitioning = true
	var style := type
	if style not in [TYPE_HEART_SPIRAL, TYPE_LETTER, TYPE_SPARKLE_FADE]:
		push_warning("Transition: unknown style '%s'; using heart spiral." % style)
		style = TYPE_HEART_SPIRAL

	var half_duration := maxf(duration, 0.2) * 0.5
	overlay.show()
	_clear_sparkles()
	heart.hide()
	letter.hide()
	main_sprite.hide()
	letter_sprite.hide()
	fade_rect.color = Color(0.08, 0.025, 0.07, 0.0)
	_position_centerpiece(heart)
	_position_centerpiece(letter)

	var cover := _create_cover_tween(style, half_duration)
	await cover.finished

	var change_result := get_tree().change_scene_to_file(scene_path)
	if change_result != OK:
		push_error("Transition: failed to change scene to %s (error %d)" % [scene_path, change_result])
		await _reveal(half_duration)
		return

	await get_tree().process_frame
	await _reveal(half_duration)

func _create_cover_tween(style: String, duration: float) -> Tween:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(fade_rect, "color:a", 0.94, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	match style:
		TYPE_HEART_SPIRAL:
			if main_sprite_texture != null or heart_texture != null:
				_show_sprite(main_sprite, main_sprite_texture if main_sprite_texture != null else heart_texture)
				tween.tween_property(main_sprite, "scale", main_sprite_target_scale, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(main_sprite, "rotation", TAU * 2.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			else:
				heart.text = heart_symbol
				heart.modulate = Color(1.0, 0.28, 0.48, 1.0)
				heart.scale = Vector2.ZERO
				heart.rotation = 0.0
				heart.show()
				tween.tween_property(heart, "scale", Vector2.ONE * 5.5, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(heart, "rotation", TAU * 2.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_add_sparkles(tween, duration, true)
		TYPE_LETTER:
			if letter_texture != null:
				_show_sprite(letter_sprite, letter_texture)
				letter_sprite.rotation = -PI / 5.0
				tween.tween_property(letter_sprite, "scale", letter_sprite_target_scale, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(letter_sprite, "rotation", 0.0, duration).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			else:
				letter.text = letter_symbol
				letter.modulate = Color(1.0, 0.82, 0.58, 1.0)
				letter.scale = Vector2.ZERO
				letter.rotation = -PI / 5.0
				letter.show()
				tween.tween_property(letter, "scale", Vector2.ONE * 5.0, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tween.tween_property(letter, "rotation", 0.0, duration).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		TYPE_SPARKLE_FADE:
			_add_sparkles(tween, duration, false)

	return tween

func _add_sparkles(tween: Tween, duration: float, spiral: bool) -> void:
	var center := overlay.size * 0.5
	var count: int = maxi(sparkle_count, 4)
	for index in range(count):
		var is_heart := spiral and index % 3 == 0
		var texture: Texture2D = heart_texture if is_heart and heart_texture != null else sparkle_texture
		var sparkle := _create_sparkle(texture, heart_symbol if is_heart else "✦")
		var start_angle := TAU * float(index) / float(count) - PI * 0.5
		var end_angle := start_angle + deg_to_rad(sparkle_orbit_degrees if spiral else 0.0)
		var start_radius := sparkle_circle_radius * (sparkle_start_radius_ratio if spiral else 1.0)
		var start_position := center + Vector2(cos(start_angle), sin(start_angle)) * start_radius - sparkle.size * 0.5
		var end_position := center + Vector2(cos(end_angle), sin(end_angle)) * sparkle_circle_radius - sparkle.size * 0.5
		sparkle.position = start_position
		var tint := sparkle_tint
		tint.a = 0.0
		sparkle.modulate = tint
		sparkle.scale = Vector2.ZERO
		sparkle_container.add_child(sparkle)
		tween.tween_property(sparkle, "modulate:a", 1.0, duration * 0.65)
		tween.tween_property(sparkle, "scale", Vector2.ONE * 1.5, duration * 0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(sparkle, "position", end_position, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _create_sparkle(texture: Texture2D, fallback_text: String) -> Control:
	if texture != null:
		var texture_rect := TextureRect.new()
		texture_rect.texture = texture
		texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture_rect.size = sparkle_size
		texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return texture_rect

	var label := Label.new()
	label.text = fallback_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = sparkle_size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _show_sprite(sprite: Sprite2D, texture: Texture2D) -> void:
	sprite.texture = texture
	sprite.position = overlay.size * 0.5
	sprite.rotation = 0.0
	sprite.scale = Vector2.ZERO
	sprite.modulate = Color.WHITE
	sprite.show()

func _reveal(duration: float) -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(fade_rect, "color:a", 0.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if heart.visible:
		tween.tween_property(heart, "scale", Vector2.ZERO, duration * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(heart, "modulate:a", 0.0, duration * 0.8)
	if main_sprite.visible:
		tween.tween_property(main_sprite, "scale", Vector2.ZERO, duration * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(main_sprite, "modulate:a", 0.0, duration * 0.8)
	if letter.visible:
		tween.tween_property(letter, "scale", Vector2.ZERO, duration * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(letter, "modulate:a", 0.0, duration * 0.8)
	if letter_sprite.visible:
		tween.tween_property(letter_sprite, "scale", Vector2.ZERO, duration * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(letter_sprite, "modulate:a", 0.0, duration * 0.8)
	for sparkle in sparkle_container.get_children():
		tween.tween_property(sparkle, "modulate:a", 0.0, duration * 0.6)
	await tween.finished
	overlay.hide()
	heart.hide()
	letter.hide()
	main_sprite.hide()
	letter_sprite.hide()
	_clear_sparkles()
	_transitioning = false

func _position_centerpiece(label: Label) -> void:
	label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	label.size = Vector2(220.0, 180.0)
	label.pivot_offset = label.size * 0.5
	label.position = (overlay.size - label.size) * 0.5
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _clear_sparkles() -> void:
	for sparkle in sparkle_container.get_children():
		sparkle_container.remove_child(sparkle)
		sparkle.queue_free()
