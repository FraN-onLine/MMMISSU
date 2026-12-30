extends Control
class_name Map

# Preload class_name scripts so their types are registered (map is the main scene).
var _character_script = preload("res://Characters/character.gd")
const CHARACTER_DIARY_SCENE = preload("res://UI/CharacterDiary.tscn")
const MAP_CURSOR_TEXTURE: Texture2D = preload("res://Assets/UI/map_cursor.svg")

@onready var unlock_popup_container: VBoxContainer = $UnlockPopupContainer

var _unlock_popups: Array[Control] = []
var _arrow_base_positions: Dictionary = {}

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
	unlock_popup_container.hide()
	for button in get_children():
		if button is Button:
			var arrow: TextureRect = button.get_node_or_null("AvailableArrow")
			if arrow != null:
				_arrow_base_positions[arrow] = arrow.position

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

	# Wire up every Button child of the Map.
	for child in get_children():
		if child is Button:
			_setup_button(child)

	_refresh_buttons()
	if not GameData.pending_route_unlock_popups.is_empty():
		_show_route_unlock_popups()

func _process(_delta: float) -> void:
	for arrow in _arrow_base_positions:
		if not arrow.visible:
			continue
		var phase := float(_arrow_base_positions.keys().find(arrow)) * 0.7
		var bob := sin(Time.get_ticks_msec() * 0.0018 + phase) * 3.0
		arrow.position = _arrow_base_positions[arrow] + Vector2(0.0, bob)

func _show_route_unlock_popups() -> void:
	for popup in _unlock_popups:
		popup.queue_free()
	_unlock_popups.clear()
	unlock_popup_container.show()
	for index in GameData.pending_route_unlock_popups.size():
		var popup := Label.new()
		popup.text = GameData.pending_route_unlock_popups[index]
		popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		popup.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		popup.add_theme_font_size_override("font_size", 22)
		popup.add_theme_color_override("font_color", Color(1, 0.88, 0.58, 1))
		popup.modulate.a = 0.0
		popup.position = Vector2(0, 28.0 * index)
		unlock_popup_container.add_child(popup)
		_unlock_popups.append(popup)
		var tween := create_tween()
		tween.tween_property(popup, "modulate:a", 1.0, 0.45).set_delay(0.12 * index)
		tween.tween_property(popup, "position:y", popup.position.y - 22.0, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_interval(1.2)
		tween.tween_property(popup, "modulate:a", 0.0, 0.6)
		tween.finished.connect(popup.queue_free)
	GameData.pending_route_unlock_popups.clear()
	get_tree().create_timer(4.5).timeout.connect(func():
		unlock_popup_container.hide()
	)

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

	var background_texture: Texture2D = button.get_meta("background_texture", null)
	button.pressed.connect(func(): _enter_location(location, config["loc_name"], background_texture))
	_button_set_available(button, false, location, config["loc_name"], config.get("character_name", ""), config.get("unlock_flag", ""))

func _button_set_available(button: Button, available: bool, location = null, loc_name: String = "", character_name: String = "", unlock_flag: String = ""):
	button.disabled = not available
	button.tooltip_text = str(button.get_meta("display_name", button.text))

	var locked_art: TextureRect = button.get_node_or_null("BuildingLocked")
	var available_art: TextureRect = button.get_node_or_null("BuildingAvailable")
	var arrow: TextureRect = button.get_node_or_null("AvailableArrow")
	if locked_art != null and available_art != null:
		locked_art.visible = not available
		available_art.visible = available
	if arrow != null:
		arrow.visible = available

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
					character_unlocked = GameData.has_flag(unlock_flag)
					if character != null:
						character_unlocked = character_unlocked or character.plotline_unlocked
				available = character_unlocked and GameData.has_runnable_events(location)
			_button_set_available(child, available, location, loc_name, character_name, unlock_flag)

func _restore_unlocked_routes() -> void:
	for character_name in ["Nicoe", "Casey", "Alleccis", "Cafsidee", "Vethany", "Bea", "Melchsidek", "Cody"]:
		var character: Character = GameData.characters.get(character_name, null)
		if character == null:
			continue
		var route_flag := "route_%s_unlocked" % character_name.to_snake_case()
		if character.plotline_unlocked or GameData.has_flag(route_flag):
			character.plotline_unlocked = true
			GameData.set_flag(route_flag)

func _enter_location(location, loc_name: String, background_texture: Texture2D = null):
	GameData.current_location = location
	GameData.current_location_name = loc_name
	GameData.current_location_background = background_texture
	Transition.call_deferred("go_to", "res://UI/dialog.tscn", Transition.TYPE_HEART_SPIRAL, 0.9)

func _open_character_diary():
	add_child(CHARACTER_DIARY_SCENE.instantiate())

# Returns to the main menu. Progress in GameData (trust, completed events) is
# preserved so the player can continue later.
func _go_to_main_menu():
	Transition.call_deferred("go_to", "res://MainMenu/MainMenu.tscn", Transition.TYPE_LETTER, 0.9)
