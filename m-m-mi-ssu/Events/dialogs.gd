extends RefCounted
class_name dialogs

var event_priority: Array = []
var locname: String = ""

func get_next_runnable_event() -> String:
	var completed := GameData.get_location_completed(locname)
	for event_name in get_event_names():
		if event_name in completed:
			continue
		var event := get_event(event_name)
		if event == null:
			continue
		if GameData.are_event_prerequisites_met(event.prerequisites, locname):
			if GameData.are_flags_met(event.required_flags):
				return event_name
	return ""

func get_event(event_name: String) -> DialogEvent:
	var resource_event := DialogLibrary.get_event(locname, event_name)
	if resource_event != null:
		return resource_event
	var resource_path := "res://Dialogs/%s/%s.tres" % [locname, event_name]
	if ResourceLoader.exists(resource_path):
		var loaded_event := load(resource_path) as DialogEvent
		if loaded_event != null:
			return loaded_event
		push_error("Location '%s': failed to load DialogEvent resource %s" % [locname, resource_path])

	var legacy_data: Variant = null
	if has_method(event_name):
		legacy_data = call(event_name)
	else:
		for property in get_property_list():
			if property.name == event_name:
				legacy_data = get(event_name)
				break
	if legacy_data == null:
		return null
	return _convert_legacy_event(event_name, legacy_data)

func mark_event_completed(event_name: String) -> void:
	GameData.mark_event_completed(locname, event_name)

func get_event_names() -> Array[String]:
	return DialogLibrary.get_ordered_event_names(locname, event_priority)

func _convert_legacy_event(event_name: String, legacy_data: Variant) -> DialogEvent:
	if not (legacy_data is Array) or legacy_data.is_empty() or not (legacy_data[0] is Array):
		push_error("Location '%s': legacy event '%s' must start with a prerequisite array." % [locname, event_name])
		return null

	var event := DialogEvent.new()
	event.event_name = event_name
	for prerequisite in legacy_data[0]:
		event.prerequisites.append(str(prerequisite))

	for raw_entry in legacy_data.slice(1):
		if not (raw_entry is Array) or raw_entry.is_empty():
			push_error("Location '%s': legacy event '%s' contains an invalid entry." % [locname, event_name])
			return null
		var entry := DialogEntry.new()
		entry.index = event.entries.size()
		if raw_entry[0] is String:
			entry.is_option_branch = true
			entry.option1_text = str(raw_entry[0])
			if raw_entry.size() > 1:
				entry.option1_gain = float(raw_entry[1])
			if raw_entry.size() > 2:
				entry.option1_next = _legacy_next_index(int(raw_entry[2]))
			if raw_entry.size() > 3:
				entry.option2_text = str(raw_entry[3])
			if raw_entry.size() > 4:
				entry.option2_gain = float(raw_entry[4])
			if raw_entry.size() > 5:
				entry.option2_next = _legacy_next_index(int(raw_entry[5]))
		else:
			if raw_entry.size() > 1:
				entry.speaker = str(raw_entry[1])
			if raw_entry.size() > 2:
				entry.in_position = int(raw_entry[2])
			if raw_entry.size() > 3:
				entry.dialog = str(raw_entry[3])
			if raw_entry.size() > 4:
				entry.emotion = str(raw_entry[4])
			if raw_entry.size() > 5:
				entry.trust_gain = float(raw_entry[5])
			if raw_entry.size() > 6:
				entry.next_index = _legacy_next_index(int(raw_entry[6]))
			if raw_entry.size() > 7:
				entry.audio_file_path = str(raw_entry[7])
		event.entries.append(entry)
	return event

# The legacy format counted its prerequisite array as entry zero.
func _legacy_next_index(legacy_index: int) -> int:
	return legacy_index - 1 if legacy_index > 0 else -1
