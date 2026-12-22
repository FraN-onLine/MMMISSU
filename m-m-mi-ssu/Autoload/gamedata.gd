extends Node

# Autoload singleton, registered as GameData in project.godot.
# Persistent data that survives scene changes (Map <-> Dialog).

# Maps speaker name -> Character resource.
var characters: Dictionary[String, Character] = {}
var completed_events: Dictionary = {}

# The location currently being played (set by Map before switching to Dialog).
var current_location = null
var current_location_name: String = ""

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
	var loc_name: String = location.locname
	if loc_name == "":
		loc_name = current_location_name
	var completed = get_location_completed(loc_name)

	for event_name in location.event_priority:
		if event_name in completed:
			continue
		var event = location.get_event(event_name)
		if event == null:
			continue
		var prerequisites = event.prerequisites
		var all_met = true
		for prereq in prerequisites:
			if prereq not in completed:
				all_met = false
				break
		if all_met:
			return true
	return false


# Persistent save / load.
# Save games are stored as JSON in user:// (one file per slot).
const SAVE_VERSION := 1
const SAVE_SLOT_COUNT := 3

# Saves the current game state (characters, completed events, location) to
# slot `slot` (1..SAVE_SLOT_COUNT). Returns true on success.
func save_game(slot: int) -> bool:
	if slot < 1 or slot > SAVE_SLOT_COUNT:
		return false
	var path: String = "user://save_slot_" + str(slot) + ".json"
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
	file.close()
	return true

# Loads save slot `slot` (1..SAVE_SLOT_COUNT) into GameData, replacing the
# current in-memory state. Returns true on success.
func load_game(slot: int) -> bool:
	if slot < 1 or slot > SAVE_SLOT_COUNT:
		return false
	var path: String = "user://save_slot_" + str(slot) + ".json"
	if not FileAccess.file_exists(path):
		return false
	var file = FileAccess.open(path, FileAccess.READ)
	var text: String = file.get_as_text()
	file.close()
	var json = JSON.new()
	var parse_error = json.parse(text)
	if parse_error != OK:
		push_error("Failed to parse save file %s: %s" % [path, json.get_error_message() if json.has_method("get_error_message") else str(parse_error)])
		return false
	var data: Dictionary = json.result
	if data.get("version") != SAVE_VERSION:
		push_error("Save file %s has an incompatible version" % [path])
		return false
	# Restore character state as fresh Character resources.
	var loaded_characters: Dictionary = {}
	for name in data.get("characters", {}):
		var cdata = data["characters"][name]
		var character: Character = Character.new()
		character.name = cdata.get("name", name)
		character.college = cdata.get("college", "")
		character.current_trust = cdata.get("current_trust", 0.0)
		character.has_met = cdata.get("has_met", false)
		character.plotline_unlocked = cdata.get("plotline_unlocked", false)
		loaded_characters[character.name] = character
	characters = loaded_characters
	completed_events = data.get("completed_events", {})
	current_location = null
	current_location_name = data.get("current_location_name", "")
	return true

# Returns information about save slot `slot` for displaying in save/load UIs.
func get_save_info(slot: int) -> Dictionary:
	var info: Dictionary = {
		"exists": false,
		"timestamp": "",
		"location": "",
		"character_count": 0,
	}
	var path: String = "user://save_slot_" + str(slot) + ".json"
	if not FileAccess.file_exists(path):
		return info
	var file = FileAccess.open(path, FileAccess.READ)
	var text: String = file.get_as_text()
	file.close()
	var json = JSON.new()
	var parse_error = json.parse(text)
	if parse_error != OK:
		return info
	var data: Dictionary = json.result
	info["exists"] = true
	info["timestamp"] = data.get("timestamp", "")
	info["location"] = data.get("current_location_name", "")
	var chars = data.get("characters", {})
	if chars is Dictionary:
		info["character_count"] = chars.size()
	return info

# Returns the index of the newest save slot that exists, or -1 if none exist.
func get_latest_save_slot() -> int:
	var latest_slot: int = -1
	var latest_timestamp: String = ""
	for slot in range(1, SAVE_SLOT_COUNT + 1):
		var info = get_save_info(slot)
		if info.exists and info.timestamp > latest_timestamp:
			latest_timestamp = info.timestamp
			latest_slot = slot
	return latest_slot

# Clears all progress so a new game starts from scratch.
func reset_game():
	characters = {}
	completed_events = {}
	current_location = null
	current_location_name = ""
