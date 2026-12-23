extends Node

# Central registry for all dialog events in Alma Miss U.
# Events are stored as DialogEvent resources under res://Dialogs/<location>/<event_name>.tres
# This autoload caches them in memory so locations can look them up quickly.

var events: Dictionary = {}  # "location.event_name" -> DialogEvent
const LOCATION_ORDER_PATH := "res://Dialogs/location_order.tres"
var _location_order_resource: Resource
var _location_orders: Dictionary = {}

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

# Return resource-backed event names in a stable order.
func get_event_names(location: String) -> Array[String]:
	return get_ordered_event_names(location)

func get_ordered_event_names(location: String, legacy_priority: Array = []) -> Array[String]:
	var names: Array[String] = []
	var configured_order: Variant = _location_orders.get(location, [])
	if configured_order is Array:
		for raw_name in configured_order:
			var event_name := str(raw_name)
			if (has_event(location, event_name) or event_name in legacy_priority) and event_name not in names:
				names.append(event_name)
	for raw_name in legacy_priority:
		var legacy_name := str(raw_name)
		if legacy_name not in names:
			names.append(legacy_name)

	var prefix := location + "."
	var resource_names: Array[String] = []
	for key in events:
		var event_key := str(key)
		if event_key.begins_with(prefix):
			resource_names.append(event_key.trim_prefix(prefix))
	resource_names.sort()
	for event_name in resource_names:
		if event_name not in names:
			names.append(event_name)
	return names

func get_location_priority(location: String, legacy_priority: Array = []) -> Array[String]:
	return get_ordered_event_names(location, legacy_priority)

func get_graph_positions() -> Dictionary:
	if _location_order_resource == null:
		_location_order_resource = load(LOCATION_ORDER_PATH) as Resource
	if _location_order_resource == null:
		return {}
	var positions: Variant = _location_order_resource.get("graph_positions")
	if positions is Dictionary:
		return positions.duplicate()
	return {}

func save_graph_positions(positions: Dictionary) -> bool:
	if _location_order_resource == null:
		_location_order_resource = load(LOCATION_ORDER_PATH) as Resource
	if _location_order_resource == null:
		push_error("DialogLibrary: cannot load location order resource at %s" % LOCATION_ORDER_PATH)
		return false
	var saved_positions: Variant = _location_order_resource.get("graph_positions")
	if not (saved_positions is Dictionary):
		push_error("DialogLibrary: location order resource contains invalid graph-layout data.")
		return false
	_location_order_resource.set("graph_positions", positions.duplicate())
	var save_result := ResourceSaver.save(_location_order_resource, LOCATION_ORDER_PATH)
	if save_result != OK:
		push_error("DialogLibrary: failed to save story-map layout (error %d)." % save_result)
		return false
	return true

func save_location_priority(location: String, order: Array[String]) -> bool:
	var unique_order: Array[String] = []
	for raw_name in order:
		var event_name := raw_name.strip_edges()
		if event_name == "" or event_name in unique_order:
			push_error("DialogLibrary: priority order for '%s' contains an empty or duplicate event." % location)
			return false
		unique_order.append(event_name)

	if _location_order_resource == null:
		_location_order_resource = load(LOCATION_ORDER_PATH) as Resource
	if _location_order_resource == null:
		push_error("DialogLibrary: cannot load location order resource at %s" % LOCATION_ORDER_PATH)
		return false

	var saved_orders: Variant = _location_order_resource.get("event_order")
	if not (saved_orders is Dictionary):
		push_error("DialogLibrary: location order resource contains invalid priority data.")
		return false
	var all_orders: Dictionary = saved_orders
	all_orders[location] = unique_order
	_location_order_resource.set("event_order", all_orders)
	var save_result := ResourceSaver.save(_location_order_resource, LOCATION_ORDER_PATH)
	if save_result != OK:
		push_error("DialogLibrary: failed to save location priority (error %d)." % save_result)
		return false
	_load_location_orders()
	return true

func _load_location_orders() -> void:
	_location_orders.clear()
	if not ResourceLoader.exists(LOCATION_ORDER_PATH):
		push_warning("DialogLibrary: location order resource is missing; using script priorities.")
		_location_order_resource = null
		return
	_location_order_resource = load(LOCATION_ORDER_PATH) as Resource
	if _location_order_resource == null:
		push_error("DialogLibrary: failed to load location order resource.")
		return
	var saved_orders: Variant = _location_order_resource.get("event_order")
	if not (saved_orders is Dictionary):
		push_error("DialogLibrary: location order resource contains invalid data.")
		return
	for location in saved_orders:
		var raw_order: Variant = saved_orders[location]
		if not (raw_order is Array):
			push_error("DialogLibrary: priority order for '%s' is not an array." % str(location))
			continue
		var normalized_order: Array[String] = []
		for event_name in raw_order:
			var normalized_name := str(event_name).strip_edges()
			if normalized_name != "" and normalized_name not in normalized_order:
				normalized_order.append(normalized_name)
		_location_orders[str(location)] = normalized_order

# Load all .tres DialogEvent resources from a folder and its subfolders.
# Each subfolder under folder_path is treated as a location (e.g. "adminbldg", "cas").
func load_dialogs_from_folder(folder_path: String):
	events.clear()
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
					if f.ends_with(".tres") and not f.begins_with("."):
						var path: String = sub_path.path_join(f)
						var res = load(path)
						if res is DialogEvent:
							register_event(location, res)
						else:
							push_error("DialogLibrary: expected a DialogEvent at %s" % path)
					f = sub.get_next()
				sub.list_dir_end()
		folder_name = dir.get_next()
	dir.list_dir_end()
	_load_location_orders()

# Register events exposed by a location script, including adapted legacy arrays.
func register_from_script(location: String, script_object):
	var event_names = script_object.get_event_names() if script_object.has_method("get_event_names") else []
	for name in event_names:
		var event = script_object.get_event(name) if script_object.has_method("get_event") else null
		if event is DialogEvent:
			register_event(location, event)
