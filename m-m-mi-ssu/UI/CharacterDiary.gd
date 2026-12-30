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
const CHARACTER_RESOURCE_PATHS := {
	"Nicoe": "res://Characters/Nicoe/nicoe.tres",
	"Casey": "res://Characters/Casey/casey.tres",
	"Alleccis": "res://Characters/Alleccis/alleccis.tres",
	"Cafsidee": "res://Characters/Cafsidee/cafsidee.tres",
	"Vethany": "res://Characters/Vethany/vethany.tres",
	"Bea": "res://Characters/Bea/bea.tres",
	"Melchsidek": "res://Characters/Melchsidek/melchsidek.tres",
	"Cody": "res://Characters/Cod/cod.tres",
}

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
	for child in entries.get_children():
		if child is Button:
			_entry_buttons.append(child)

	for index in CHARACTER_ORDER.size():
		var character_name: String = CHARACTER_ORDER[index]
		var character: Character = GameData.characters.get(character_name)
		if character == null:
			character = load(str(CHARACTER_RESOURCE_PATHS[character_name])) as Character
		if character == null:
			push_error("Character Diary: missing character data for '%s'." % character_name)
		_characters.append(character)

		_entry_buttons[index].pressed.connect(_select_entry.bind(index))

	_refresh_entries()
	_show_empty_page()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		queue_free()
		get_viewport().set_input_as_handled()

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
	profile_name.text = "FIELD GUIDE"
	profile_status.text = "FIELD NOTES"
	profile_portrait.texture = UNKNOWN_STUDENT_TEXTURE
	profile_facts.text = "Campus record.\n\nStudent names and profiles appear after you meet them."
	profile_hint.text = "Meet students around campus to fill the book."

func _show_unknown_page() -> void:
	profile_name.text = "???"
	profile_status.text = "NOT MET"
	profile_portrait.texture = UNKNOWN_STUDENT_TEXTURE
	profile_facts.text = "College: ???\nBirthday: ???\nCourse: ???\nTrust: ---\n\nAbout: ???\n\nLikes: ???\nDislikes: ???"
	profile_hint.text = "Meet this student on campus to fill this page."

func _show_character_page(character: Character) -> void:
	profile_name.text = character.name
	profile_status.text = "MET"
	profile_portrait.texture = character.get_portrait("Neutral")
	profile_facts.text = "College: %s\nBirthday: %s\nCourse: %s\nTrust: %.1f / 10\n\nAbout: %s\n\nLikes: %s\nDislikes: %s" % [
		_display_value(character.college),
		_display_value(character.birthday),
		_display_value(character.course),
		character.current_trust,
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
