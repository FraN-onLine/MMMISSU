extends Control
class_name Map

# Preload class_name scripts so their types are registered (map is the main scene).
var _character_script = preload("res://Characters/character.gd")

# Location configs: button node name -> (location script path, loc name).
# Only add locations that have an Events/*.gd script. Others stay disabled.
var location_configs: Dictionary = {
	"AdminBldgButton": {
		"script_path": "res://Events/adminbldg.gd",
		"loc_name": "adminbldg",
	},
	"CasButton": {
		"script_path": "res://Events/cas.gd",
		"loc_name": "cas",
	},
	"CoeButton": {
		"script_path": "res://Events/coe.gd",
		"loc_name": "coe",
	},
	"CcisButton": {
		"script_path": "res://Events/ccis.gd",
		"loc_name": "ccis",
	},
}

func _ready():
	# Keep character state (trust/has_met) across map <-> dialog scene changes.
	# Load Character resources from disk so portraits are properly assigned.
	var character_paths = [
		{"name": "Nicoe", "path": "res://Characters/Nicoe/nicoe.tres", "college": "COE"},
		{"name": "Casey", "path": "res://Characters/Casey/casey.tres", "college": "CAS"},
		{"name": "Alleccis", "path": "res://Characters/Alleccis/alleccis.tres", "college": "CCIS"},
		{"name": "Vethany", "path": "res://Characters/Vethany/vethany.tres", "college": "CVM"},
		{"name": "Bea", "path": "res://Characters/Bea/bea.tres", "college": "CBEA"},
		{"name": "Melchsidek", "path": "res://Characters/Melchsidek/melchsidek.tres", "college": "CHS"},
		{"name": "Cod", "path": "res://Characters/Cod/cod.tres", "college": "COD"},
		{"name": "Cafsidee", "path": "res://Characters/Cafsidee/cafsidee.tres", "college": "CAFSD"},
	]
	for char_data in character_paths:
		var name: String = char_data["name"]
		if not GameData.characters.has(name):
			var character_resource = load(char_data["path"])
			if character_resource is Character:
				var character = character_resource.duplicate()
				character.college = char_data["college"]
				GameData.characters[name] = character
			else:
				push_error("Map: failed to load character resource at %s" % [char_data["path"]])

	# Wire up every Button child of the Map.
	for child in get_children():
		if child is Button:
			_setup_button(child)

	_refresh_buttons()

func _setup_button(button: Button):
	# The Main Menu button always takes the player back to the title screen.
	if button.name == "MainMenuButton":
		button.pressed.connect(func(): _go_to_main_menu())
		return

	var config = location_configs.get(button.name, null)

	if config == null:
		# No location script for this button -> nothing accessible yet.
		_button_set_available(button, false, null, "")
		return

	# Instance the location script (extends dialogs -> RefCounted).
	var location_script = load(config["script_path"])
	var location = location_script.new()
	location.locname = config["loc_name"]
	# _ready sets event_priority; call it manually since we don't add to tree.
	location.call("_ready")

	button.pressed.connect(func(): _enter_location(location, config["loc_name"]))
	_button_set_available(button, false, location, config["loc_name"])

func _button_set_available(button: Button, available: bool, location = null, loc_name: String = ""):
	button.disabled = not available

	# Toggle/refresh the glow ColorRect child.
	var glow = button.get_node_or_null("Glow")
	if glow == null:
		glow = ColorRect.new()
		glow.name = "Glow"
		glow.z_index = -1
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(glow)

	if available:
		glow.size = button.size + Vector2(24, 24)
		glow.position = Vector2(-12, -12)
		glow.color = Color(1.0, 0.85, 0.2, 0.7)  # yellow glow
		glow.visible = true
		button.modulate = Color(1, 1, 1, 1)
	else:
		glow.visible = false
		button.modulate = Color(0.45, 0.45, 0.45, 1)

	# Stash location data on the button for refresh.
	button.set_meta("location", location)
	button.set_meta("loc_name", loc_name)

func _refresh_buttons():
	for child in get_children():
		if child is Button:
			if child.name == "MainMenuButton":
				# Not a location button: keep it enabled at all times.
				continue
			var location = child.get_meta("location") if child.has_meta("location") else null
			var loc_name: String = child.get_meta("loc_name") if child.has_meta("loc_name") else ""
			var available = false
			if location != null:
				available = GameData.has_runnable_events(location)
			_button_set_available(child, available, location, loc_name)

func _enter_location(location, loc_name: String):
	GameData.current_location = location
	GameData.current_location_name = loc_name
	get_tree().call_deferred("Transition.go_to", "res://UI/dialog.tscn", Transition.TYPE_HEART_SPIRAL, 0.8)

# Returns to the main menu. Progress in GameData (trust, completed events) is
# preserved so the player can continue later.
func _go_to_main_menu():
	get_tree().call_deferred("Transition.go_to", "res://MainMenu/MainMenu.tscn", Transition.TYPE_LETTER, 0.8)
