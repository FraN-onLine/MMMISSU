extends CanvasLayer

const CHARACTER_ORDER := [
	"Nicoe",
	"Casey",
	"Alleccis",
	"Cafsidee",
	"Vethany",
	"Bea",
	"Melchsidek",
	"Cody",
]

@onready var cards: VBoxContainer = $Window/Margin/Content/Scroll/Cards

func _ready() -> void:
	$Window/Margin/Content/Header/CloseButton.pressed.connect(queue_free)
	for index in CHARACTER_ORDER.size():
		var character_name: String = CHARACTER_ORDER[index]
		var character: Character = GameData.characters.get(character_name)
		if character == null:
			push_error("Character Diary: missing character data for '%s'." % character_name)
			continue
		cards.add_child(_build_card(character, index + 1))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		queue_free()
		get_viewport().set_input_as_handled()

func _build_card(character: Character, entry_number: int) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 188)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.91, 0.84, 0.68, 1)
	card_style.border_color = Color(0.66, 0.48, 0.25, 1)
	card_style.set_border_width_all(2)
	card_style.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", card_style)

	var margins := MarginContainer.new()
	margins.add_theme_constant_override("margin_left", 14)
	margins.add_theme_constant_override("margin_top", 12)
	margins.add_theme_constant_override("margin_right", 14)
	margins.add_theme_constant_override("margin_bottom", 12)
	card.add_child(margins)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	margins.add_child(row)

	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(132, 150)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.texture = character.get_portrait("Neutral")
	row.add_child(portrait)

	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 5)
	row.add_child(details)

	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 12)
	details.add_child(heading)

	var name_label := Label.new()
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.text = "#%02d  |  %s" % [entry_number, character.name]
	name_label.add_theme_color_override("font_color", Color(0.25, 0.16, 0.1, 1))
	name_label.add_theme_font_size_override("font_size", 22)
	heading.add_child(name_label)

	var status := Label.new()
	status.text = "MET" if character.has_met else "NOT MET YET"
	status.add_theme_color_override("font_color", Color(0.48, 0.34, 0.16, 1))
	status.add_theme_font_size_override("font_size", 13)
	heading.add_child(status)

	var profile := Label.new()
	profile.text = "College: %s\nBirthday: %s\nCourse: %s\nAbout: %s\nLikes: %s\nDislikes: %s" % [
		_display_value(character.college),
		_display_value(character.birthday),
		_display_value(character.course),
		_display_value(character.description),
		_display_list(character.likes),
		_display_list(character.dislikes),
	]
	profile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	profile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile.add_theme_color_override("font_color", Color(0.29, 0.22, 0.15, 1))
	profile.add_theme_font_size_override("font_size", 15)
	details.add_child(profile)
	return card

func _display_value(value: String) -> String:
	var trimmed_value := value.strip_edges()
	return trimmed_value if trimmed_value != "" else "Not shared yet"

func _display_list(values: Array[String]) -> String:
	return ", ".join(values) if not values.is_empty() else "Not shared yet"
