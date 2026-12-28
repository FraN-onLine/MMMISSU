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
const UNKNOWN_STUDENT_TEXTURE: Texture2D = preload("res://Assets/UI/unknown_student.svg")

@onready var entries: VBoxContainer = $Window/BookMargin/Content/Body/EntryPage/PageMargin/PageContent/Entries
@onready var profile_name: Label = $Window/BookMargin/Content/Body/ProfilePage/PageMargin/PageContent/ProfileHeader/ProfileName
@onready var profile_status: Label = $Window/BookMargin/Content/Body/ProfilePage/PageMargin/PageContent/ProfileHeader/ProfileStatus
@onready var profile_portrait: TextureRect = $Window/BookMargin/Content/Body/ProfilePage/PageMargin/PageContent/ProfileBody/PortraitFrame/Portrait
@onready var profile_facts: Label = $Window/BookMargin/Content/Body/ProfilePage/PageMargin/PageContent/ProfileBody/Facts
@onready var profile_hint: Label = $Window/BookMargin/Content/Body/ProfilePage/PageMargin/PageContent/ProfileHint

var _characters: Array[Character] = []
var _entry_buttons: Array[Button] = []
var _selected_index: int = -1

func _ready() -> void:
	$Window/BookMargin/Content/Header/CloseButton.pressed.connect(queue_free)
	var button_group := ButtonGroup.new()
	button_group.allow_unpress = false

	for index in CHARACTER_ORDER.size():
		var character_name: String = CHARACTER_ORDER[index]
		var character: Character = GameData.characters.get(character_name)
		if character == null:
			push_error("Character Diary: missing character data for '%s'." % character_name)
		_characters.append(character)

		var entry := Button.new()
		entry.custom_minimum_size = Vector2(0, 44)
		entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.toggle_mode = true
		entry.button_group = button_group
		entry.focus_mode = Control.FOCUS_ALL
		entry.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		entry.add_theme_font_size_override("font_size", 17)
		entry.add_theme_color_override("font_color", Color(0.24, 0.16, 0.1, 1))
		entry.add_theme_color_override("font_hover_color", Color(0.18, 0.12, 0.08, 1))
		entry.add_theme_color_override("font_pressed_color", Color(0.18, 0.12, 0.08, 1))
		entry.add_theme_stylebox_override("normal", _entry_style(Color(0.94, 0.86, 0.68, 1), Color(0.68, 0.52, 0.32, 1)))
		entry.add_theme_stylebox_override("hover", _entry_style(Color(0.98, 0.91, 0.73, 1), Color(0.74, 0.48, 0.25, 1)))
		entry.add_theme_stylebox_override("pressed", _entry_style(Color(0.84, 0.73, 0.51, 1), Color(0.48, 0.32, 0.2, 1)))
		entry.add_theme_stylebox_override("focus", _entry_style(Color(0.98, 0.91, 0.73, 1), Color(0.74, 0.48, 0.25, 1)))
		entry.pressed.connect(_select_entry.bind(index))
		_entry_buttons.append(entry)
		entries.add_child(entry)

	_refresh_entries()
	_show_empty_page()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		queue_free()
		get_viewport().set_input_as_handled()

func _entry_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	return style

func _refresh_entries() -> void:
	for index in _entry_buttons.size():
		var character: Character = _characters[index]
		var name := character.name if character != null and character.has_met else "???"
		_entry_buttons[index].text = "%02d   %s" % [index + 1, name]

func _select_entry(index: int) -> void:
	_selected_index = index
	_refresh_entries()
	var character: Character = _characters[index]
	if character == null:
		_show_unknown_page()
	elif character.has_met:
		_show_character_page(character)
	else:
		_show_unknown_page()

func _show_empty_page() -> void:
	profile_name.text = "Choose a student"
	profile_status.text = "FIELD NOTES"
	profile_portrait.texture = UNKNOWN_STUDENT_TEXTURE
	profile_facts.text = "Select a numbered entry on the left page.\n\nStudents' names and profiles appear here after you meet them."
	profile_hint.text = "Meet students around campus to fill the book."

func _show_unknown_page() -> void:
	profile_name.text = "???"
	profile_status.text = "NOT MET"
	profile_portrait.texture = UNKNOWN_STUDENT_TEXTURE
	profile_facts.text = "College: ???\nBirthday: ???\nCourse: ???\n\nAbout: ???\n\nLikes: ???\nDislikes: ???"
	profile_hint.text = "Meet this student on campus to fill this page."

func _show_character_page(character: Character) -> void:
	profile_name.text = character.name
	profile_status.text = "MET"
	profile_portrait.texture = character.get_portrait("Neutral")
	profile_facts.text = "College: %s\nBirthday: %s\nCourse: %s\n\nAbout: %s\n\nLikes: %s\nDislikes: %s" % [
		_display_value(character.college),
		_display_value(character.birthday),
		_display_value(character.course),
		_display_value(character.description),
		_display_list(character.likes),
		_display_list(character.dislikes),
	]
	profile_hint.text = "A new friend, added to your campus field guide."

func _display_value(value: String) -> String:
	var trimmed_value := value.strip_edges()
	return trimmed_value if trimmed_value != "" else "Not shared yet"

func _display_list(values: Array[String]) -> String:
	return ", ".join(values) if not values.is_empty() else "Not shared yet"
