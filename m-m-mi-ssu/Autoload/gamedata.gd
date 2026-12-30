extends Node

# Autoload singleton, registered as GameData in project.godot.
# Persistent data that survives scene changes (Map <-> Dialog).

# Maps speaker name -> Character resource.
var characters: Dictionary[String, Character] = {}
var completed_events: Dictionary = {}
var flags: Dictionary[String, bool] = {}

# The location currently being played (set by Map before switching to Dialog).
var current_location = null
var current_location_name: String = ""
var current_location_background: Texture2D = null
var pending_route_unlock_popups: Array[String] = []

func _ready():
	# Load all dialog events from Dialogs/ so locations can look them up.
	DialogLibrary.load_dialogs_from_folder("res://Dialogs")

# Returns the list of completed event names for a location.
func get_location_completed(location_name: String) -> Array:
	var events = completed_events.get(location_name, [])
	return events.duplicate()

# Marks an event as completed for a location and persists it.
func mark_event_completed(location_name: String, event_name: String):
	var events = get_location_completed(location_name)
	if event_name not in events:
		events.append(event_name)
		completed_events[location_name] = events

# Returns true if the location has at least one event whose prerequisites are
# all met and which hasn't been completed yet.
func has_runnable_events(location: dialogs) -> bool:
	if location == null:
		return false
	return location.get_next_runnable_event() != ""

# Prerequisites may be local event names or qualified as "location.event".
func are_event_prerequisites_met(prerequisites: Array, default_location: String) -> bool:
	for prerequisite_value in prerequisites:
		var prerequisite := str(prerequisite_value)
		var parts := prerequisite.split(".", false, 1)
		var location_name := default_location
		var event_name := prerequisite
		if parts.size() == 2:
			location_name = parts[0]
			event_name = parts[1]
		if event_name not in get_location_completed(location_name):
			return false
	return true

func are_flags_met(required_flags: Array) -> bool:
	for flag_name in required_flags:
		if not has_flag(str(flag_name)):
			return false
	return true

func has_flag(flag_name: String) -> bool:
	return flags.get(flag_name, false)

func set_flag(flag_name: String, value: bool = true) -> void:
	var normalized_name := flag_name.strip_edges()
	if normalized_name == "":
		push_warning("GameData: ignoring an empty flag name.")
		return
	var was_set: bool = bool(flags.get(normalized_name, false))
	flags[normalized_name] = value
	if value and not was_set:
		var route_label: String = ""
		match normalized_name:
			"route_nicoe_unlocked":
				route_label = "COE unlocked"
			"route_casey_unlocked":
				route_label = "CAS unlocked"
			"route_alleccis_unlocked":
				route_label = "CCIS unlocked"
		if route_label != "" and route_label not in pending_route_unlock_popups:
			pending_route_unlock_popups.append(route_label)

func set_flags(flag_names: Array) -> void:
	for flag_name in flag_names:
		set_flag(str(flag_name))


# Persistent save / load.
# Save games are stored as JSON in user:// (one file per slot).
const SAVE_VERSION := 1
const SAVE_SLOT_COUNT := 3
const AUTOSAVE_SLOT := SAVE_SLOT_COUNT + 1

# Saves the current game state (characters, completed events, location) to
# slot `slot` (1..SAVE_SLOT_COUNT). Returns true on success.
func save_game(slot: int) -> bool:
	if slot < 1 or slot > SAVE_SLOT_COUNT:
		return false
	return _write_save_file(_save_path_for_slot(slot))

func save_autosave() -> bool:
	return _write_save_file(_save_path_for_slot(AUTOSAVE_SLOT))

func _write_save_file(path: String) -> bool:
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing: %s" % [path])
		return false
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"timestamp": Time.get_datetime_string_from_system(),
		"current_location_name": current_location_name,
		"characters": {},
		"completed_events": completed_events,
		"flags": flags,
	}
	for name in characters:
		var character: Character = characters[name]
		data["characters"][name] = {
			"name": character.name,
			"college": character.college,
			"current_trust": character.current_trust,
			"has_met": character.has_met,
			"plotline_unlocked": character.plotline_unlocked,
		}
	var json_text: String = JSON.stringify(data)
	file.store_string(json_text)
	file.flush()
	var write_error: Error = file.get_error()
	file.close()
	if write_error != OK:
		push_error("Could not finish writing save file %s (error %d)." % [path, write_error])
		return false
	return true

# Loads save slot `slot` (1..SAVE_SLOT_COUNT) into GameData, replacing the
# current in-memory state. Returns true on success.
func load_game(slot: int) -> bool:
	if slot < 1 or slot > AUTOSAVE_SLOT:
		return false
	var path := _save_path_for_slot(slot)
	if not FileAccess.file_exists(path):
		return false
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open save file for reading: %s" % [path])
		return false
	var text: String = file.get_as_text()
	file.close()
	var json = JSON.new()
	var parse_error = json.parse(text)
	if parse_error != OK:
		push_error("Failed to parse save file %s: %s" % [path, json.get_error_message()])
		return false
	var parsed_data: Variant = json.data
	if not (parsed_data is Dictionary):
		push_error("Save file %s must contain a JSON object." % [path])
		return false
	var data: Dictionary = parsed_data
	if data.get("version") != SAVE_VERSION:
		push_error("Save file %s has an incompatible version" % [path])
		return false
	var saved_flags: Variant = data.get("flags", {})
	if not (saved_flags is Dictionary):
		push_error("Save file %s contains invalid flag data" % [path])
		return false
	var saved_events: Variant = data.get("completed_events", {})
	if not (saved_events is Dictionary):
		push_error("Save file %s contains invalid completed-event data" % [path])
		return false
	var saved_characters: Variant = data.get("characters", {})
	if not (saved_characters is Dictionary):
		push_error("Save file %s contains invalid character data" % [path])
		return false

	# Restore character state as fresh Character resources.
	var loaded_characters: Dictionary = {}
	for saved_name in saved_characters:
		var cdata: Variant = saved_characters[saved_name]
		if not (cdata is Dictionary):
			push_error("Save file %s contains invalid data for character '%s'." % [path, str(saved_name)])
			return false
		var character: Character = Character.new()
		var character_name: Variant = cdata.get("name", str(saved_name))
		var trust_value: Variant = cdata.get("current_trust", 0.0)
		if not (character_name is String) or not (typeof(trust_value) in [TYPE_INT, TYPE_FLOAT]):
			push_error("Save file %s contains invalid character fields for '%s'." % [path, str(saved_name)])
			return false
		character.name = character_name
		character.college = str(cdata.get("college", ""))
		character.current_trust = float(trust_value)
		character.has_met = bool(cdata.get("has_met", false))
		character.plotline_unlocked = bool(cdata.get("plotline_unlocked", false))
		loaded_characters[character.name] = character

	var loaded_events: Dictionary = {}
	for location_name in saved_events:
		var location_events: Variant = saved_events[location_name]
		if not (location_events is Array):
			push_error("Save file %s contains invalid event list for '%s'." % [path, str(location_name)])
			return false
		var completed_names: Array[String] = []
		for event_name in location_events:
			completed_names.append(str(event_name))
		loaded_events[str(location_name)] = completed_names

	var loaded_flags: Dictionary[String, bool] = {}
	for flag_name in saved_flags:
		if not (saved_flags[flag_name] is bool):
			push_error("Save file %s contains invalid flag '%s'." % [path, str(flag_name)])
			return false
		loaded_flags[str(flag_name)] = saved_flags[flag_name]

	characters = loaded_characters
	completed_events = loaded_events
	flags = loaded_flags
	current_location = null
	current_location_name = str(data.get("current_location_name", ""))
	return true

# Returns information about save slot `slot` for displaying in save/load UIs.
func get_save_info(slot: int) -> Dictionary:
	var info: Dictionary = {
		"exists": false,
		"timestamp": "",
		"location": "",
		"character_count": 0,
	}
	if slot < 1 or slot > AUTOSAVE_SLOT:
		return info
	var path := _save_path_for_slot(slot)
	if not FileAccess.file_exists(path):
		return info
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open save file for reading: %s" % [path])
		return info
	var text: String = file.get_as_text()
	file.close()
	var json = JSON.new()
	var parse_error = json.parse(text)
	if parse_error != OK:
		push_error("Failed to parse save file %s: %s" % [path, json.get_error_message()])
		return info
	var parsed_data: Variant = json.data
	if not (parsed_data is Dictionary) or parsed_data.get("version") != SAVE_VERSION:
		push_error("Save file %s contains invalid or incompatible data." % [path])
		return info
	var data: Dictionary = parsed_data
	info["exists"] = true
	info["timestamp"] = str(data.get("timestamp", ""))
	info["location"] = str(data.get("current_location_name", ""))
	var chars = data.get("characters", {})
	if chars is Dictionary:
		info["character_count"] = chars.size()
	return info

# Returns the index of the newest save slot that exists, or -1 if none exist.
func get_latest_save_slot() -> int:
	var latest_slot: int = -1
	var latest_timestamp: String = ""
	for slot in range(1, AUTOSAVE_SLOT + 1):
		var info = get_save_info(slot)
		if info.exists and (info.timestamp > latest_timestamp or (info.timestamp == latest_timestamp and slot == AUTOSAVE_SLOT)):
			latest_timestamp = info.timestamp
			latest_slot = slot
	return latest_slot

func _save_path_for_slot(slot: int) -> String:
	if slot == AUTOSAVE_SLOT:
		return "user://autosave.json"
	return "user://save_slot_%d.json" % slot

# Clears all progress so a new game starts from scratch.
func reset_game():
	characters = {}
	completed_events = {}
	flags.clear()
	current_location = null
	current_location_name = ""
	current_location_background = null
	pending_route_unlock_popups.clear()
	var autosave_path := ProjectSettings.globalize_path(_save_path_for_slot(AUTOSAVE_SLOT))
	if FileAccess.file_exists(_save_path_for_slot(AUTOSAVE_SLOT)) and DirAccess.remove_absolute(autosave_path) != OK:
		push_error("GameData: failed to remove the previous autosave at %s." % autosave_path)
