extends Control
class_name Map

# Preload class_name scripts so their types are registered (map is the main scene).
var _character_script = preload("res://Characters/character.gd")
const CHARACTER_DIARY_SCENE = preload("res://UI/CharacterDiary.tscn")
const MAP_CURSOR_TEXTURE: Texture2D = preload("res://Assets/UI/map_cursor.svg")

# Location configs: button node name -> location script and its route character.
var location_configs: Dictionary = {
	"AdminBldgButton": {
		"script_path": "res://Events/adminbldg.gd",
		"loc_name": "adminbldg",
	},
	"CASButton": {
		"script_path": "res://Events/cas.gd",
		"loc_name": "cas",
		"character_name": "Casey",
		"unlock_flag": "route_casey_unlocked",
	},
	"COEButton": {
		"script_path": "res://Events/coe.gd",
		"loc_name": "coe",
		"character_name": "Nicoe",
		"unlock_flag": "route_nicoe_unlocked",
	},
	"CCISButton": {
		"script_path": "res://Events/ccis.gd",
		"loc_name": "ccis",
		"character_name": "Alleccis",
		"unlock_flag": "route_alleccis_unlocked",
	},
	"CAFSDButton": {
		"script_path": "res://Events/cafsd.gd",
		"loc_name": "cafsd",
		"character_name": "Cafsidee",
		"unlock_flag": "route_cafsidee_unlocked",
	},
	"CVMButton": {
		"script_path": "res://Events/cvm.gd",
		"loc_name": "cvm",
		"character_name": "Vethany",
		"unlock_flag": "route_vethany_unlocked",
	},
	"CBEAButton": {
		"script_path": "res://Events/cbea.gd",
		"loc_name": "cbea",
		"character_name": "Bea",
		"unlock_flag": "route_bea_unlocked",
	},
	"CHSButton": {
		"script_path": "res://Events/chs.gd",
		"loc_name": "chs",
		"character_name": "Melchsidek",
		"unlock_flag": "route_melchsidek_unlocked",
	},
	"CODButton": {
		"script_path": "res://Events/cod.gd",
		"loc_name": "cod",
		"character_name": "Cody",
		"unlock_flag": "route_cody_unlocked",
	},
	"LibraryButton": {
		"script_path": "res://Events/library.gd",
		"loc_name": "library",
	},
	"TeatroButton": {
		"script_path": "res://Events/teatro.gd",
		"loc_name": "teatro",
	},
	"CoveredCourtButton": {
		"script_path": "res://Events/cc.gd",
		"loc_name": "cc",
	},
	"COLButton": {
		"script_path": "res://Events/col.gd",
		"loc_name": "col",
	},
	"COMButton": {
		"script_path": "res://Events/com.gd",
		"loc_name": "com",
	},
}

func _ready():
	Input.set_custom_mouse_cursor(MAP_CURSOR_TEXTURE, Input.CURSOR_ARROW, Vector2(5, 3))

	# Keep character state (trust/has_met) across map <-> dialog scene changes.
	# Load Character resources from disk so portraits are properly assigned.
	var character_paths = [
		{"name": "Nicoe", "path": "res://Characters/Nicoe/nicoe.tres"},
		{"name": "Casey", "path": "res://Characters/Casey/casey.tres"},
		{"name": "Alleccis", "path": "res://Characters/Alleccis/alleccis.tres"},
		{"name": "Vethany", "path": "res://Characters/Vethany/vethany.tres"},
		{"name": "Bea", "path": "res://Characters/Bea/bea.tres"},
		{"name": "Melchsidek", "path": "res://Characters/Melchsidek/melchsidek.tres"},
		{"name": "Cody", "path": "res://Characters/Cod/cod.tres"},
		{"name": "Cafsidee", "path": "res://Characters/Cafsidee/cafsidee.tres"},
	]
	for char_data in character_paths:
		var name: String = char_data["name"]
		var character_resource = load(char_data["path"])
		if not character_resource is Character:
			push_error("Map: failed to load character resource at %s" % [char_data["path"]])
			continue
		if not GameData.characters.has(name):
			var character = character_resource.duplicate()
			character.name = name
			GameData.characters[name] = character
		else:
			# Profile details belong to the character resource, not save data.
			var character: Character = GameData.characters[name]
			character.birthday = character_resource.birthday
			character.course = character_resource.course
			character.description = character_resource.description
			character.likes = character_resource.likes.duplicate()
			character.dislikes = character_resource.dislikes.duplicate()

	_restore_unlocked_routes()

	var diary_button := Button.new()
	diary_button.name = "DiaryButton"
	diary_button.text = "Character Diary"
	diary_button.position = Vector2(140, 1)
	diary_button.custom_minimum_size = Vector2(150, 40)
	add_child(diary_button)

	# Wire up every Button child of the Map.
	for child in get_children():
		if child is Button:
			_setup_button(child)

	_refresh_buttons()

func _setup_button(button: Button):
	if button.name == "DiaryButton":
		button.pressed.connect(_open_character_diary)
		return

	# The Main Menu button always takes the player back to the title screen.
	if button.name == "MainMenuButton":
		button.pressed.connect(func(): _go_to_main_menu())
		return

	var config = location_configs.get(button.name, null)

	if config == null:
		# No location script for this button -> nothing accessible yet.
		_button_set_available(button, false, null, "")
		return

	var display_name: String = button.text.strip_edges()
	button.set_meta("display_name", display_name)
	button.text = ""
	button.flat = true
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	# Instance the location script (extends dialogs -> RefCounted).
	var location_script = load(config["script_path"])
	if location_script == null:
		push_error("Map: failed to load location script %s" % config["script_path"])
		_button_set_available(button, false, null, config["loc_name"])
		return
	var location = location_script.new()
	location.locname = config["loc_name"]
	# _ready sets event_priority; call it manually since we don't add to tree.
	location.call("_ready")

	button.pressed.connect(func(): _enter_location(location, config["loc_name"]))
	_button_set_available(button, false, location, config["loc_name"], config.get("character_name", ""), config.get("unlock_flag", ""))

func _button_set_available(button: Button, available: bool, location = null, loc_name: String = "", character_name: String = "", unlock_flag: String = ""):
	button.disabled = not available
	button.tooltip_text = str(button.get_meta("display_name", button.text))
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available else Control.CURSOR_ARROW

	var locked_art: TextureRect = button.get_node_or_null("BuildingLocked")
	var available_art: TextureRect = button.get_node_or_null("BuildingAvailable")
	if locked_art != null and available_art != null:
		locked_art.visible = not available
		available_art.visible = available

	# Stash location data on the button for refresh.
	button.set_meta("location", location)
	button.set_meta("loc_name", loc_name)
	button.set_meta("character_name", character_name)
	button.set_meta("unlock_flag", unlock_flag)

func _refresh_buttons():
	for child in get_children():
		if child is Button:
			if child.name in ["MainMenuButton", "DiaryButton"]:
				# Navigation controls are not gated by location availability.
				continue
			var location = child.get_meta("location") if child.has_meta("location") else null
			var loc_name: String = child.get_meta("loc_name") if child.has_meta("loc_name") else ""
			var character_name: String = child.get_meta("character_name") if child.has_meta("character_name") else ""
			var unlock_flag: String = child.get_meta("unlock_flag") if child.has_meta("unlock_flag") else ""
			var available := false
			if location != null:
				var character_unlocked := true
				if character_name != "":
					var character: Character = GameData.characters.get(character_name, null)
					character_unlocked = character != null and (character.plotline_unlocked or GameData.has_flag(unlock_flag))
				available = character_unlocked and GameData.has_runnable_events(location)
			_button_set_available(child, available, location, loc_name, character_name, unlock_flag)

func _restore_unlocked_routes() -> void:
	var admin_completed := GameData.get_location_completed("adminbldg")
	var intro_finished := GameData.has_flag("intro_complete") or "intro" in admin_completed
	for character_name in ["Nicoe", "Casey", "Alleccis"]:
		var character: Character = GameData.characters.get(character_name, null)
		if character != null and character.plotline_unlocked:
			intro_finished = true
	if intro_finished:
		GameData.set_flag("intro_complete")
		for character_name in ["Nicoe", "Casey", "Alleccis"]:
			GameData.set_flag("route_%s_unlocked" % character_name.to_snake_case())

	for character_name in ["Nicoe", "Casey", "Alleccis", "Cafsidee", "Vethany", "Bea", "Melchsidek", "Cody"]:
		var character: Character = GameData.characters.get(character_name, null)
		if character == null:
			continue
		var route_flag := "route_%s_unlocked" % character_name.to_snake_case()
		if character.plotline_unlocked or GameData.has_flag(route_flag):
			character.plotline_unlocked = true
			GameData.set_flag(route_flag)

func _enter_location(location, loc_name: String):
	GameData.current_location = location
	GameData.current_location_name = loc_name
	Transition.call_deferred("go_to", "res://UI/dialog.tscn", Transition.TYPE_HEART_SPIRAL, 0.9)

func _open_character_diary():
	add_child(CHARACTER_DIARY_SCENE.instantiate())

# Returns to the main menu. Progress in GameData (trust, completed events) is
# preserved so the player can continue later.
func _go_to_main_menu():
	Transition.call_deferred("go_to", "res://MainMenu/MainMenu.tscn", Transition.TYPE_LETTER, 0.9)
