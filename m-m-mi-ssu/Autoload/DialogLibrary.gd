extends Node

# Central registry for all dialog events in Alma Miss U.
# Events are stored as DialogEvent resources under res://Dialogs/<location>/<event_name>.tres
# This autoload caches them in memory so locations can look them up quickly.

var events: Dictionary = {}  # "location.event_name" -> DialogEvent

# Register a DialogEvent under a location key.
func register_event(location: String, event: DialogEvent):
	if event == null:
		return
	var key: String = location + "." + event.event_name
	events[key] = event

# Look up an event. Returns null if not found.
func get_event(location: String, event_name: String) -> DialogEvent:
	var key: String = location + "." + event_name
	return events.get(key, null)

# Check if an event exists.
func has_event(location: String, event_name: String) -> bool:
	var key: String = location + "." + event_name
	return events.has(key)

# Load all .tres DialogEvent resources from a folder and its subfolders.
# Each subfolder under folder_path is treated as a location (e.g. "adminbldg", "cas").
func load_dialogs_from_folder(folder_path: String):
	var dir = DirAccess.open(folder_path)
	if dir == null:
		push_error("DialogLibrary: cannot open folder %s" % [folder_path])
		return
	dir.list_dir_begin()
	var folder_name = dir.get_next()
	while folder_name != "":
		if folder_name != "." and folder_name != "..":
			var sub_path: String = folder_path.path_join(folder_name)
			var sub = DirAccess.open(sub_path)
			if sub != null:
				# The subfolder name is the location key (e.g. "adminbldg")
				var location: String = folder_name
				sub.list_dir_begin()
				var f = sub.get_next()
				while f != "":
					if f.ends_with(".tres") and not f.startswith("."):
						var path: String = sub_path.path_join(f)
						var res = load(path)
						if res is DialogEvent:
							register_event(location, res)
					f = sub.get_next()
				sub.list_dir_end()
		folder_name = dir.get_next()
	dir.list_dir_end()

# Convenience: register events manually from code (used by legacy Events/*.gd scripts).
func register_from_script(location: String, script_object):
	var event_names = script_object.get_event_names() if script_object.has_method("get_event_names") else []
	for name in event_names:
		var event = script_object.get_event(name) if script_object.has_method("get_event") else null
		if event is DialogEvent:
			register_event(location, event)