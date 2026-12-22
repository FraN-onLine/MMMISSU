extends RefCounted
class_name dialogs

# Ordered list of event names for this location. The dialog runner plays them in
# this order, skipping any whose prerequisites are not yet met.
var event_priority = []

# Location identifier (e.g. "adminbldg"). Used to persist completed events.
var locname: String = ""

# Returns the name of the first event in event_priority whose prerequisites are
# all met and which has not been completed yet. Returns "" if none is available.
func get_next_runnable_event() -> String:
	var completed = GameData.get_location_completed(locname)
	for event_name in event_priority:
		if event_name in completed:
			continue
		var event = DialogLibrary.get_event(locname, event_name)
		if event == null:
			continue
		var prerequisites = event.prerequisites
		var all_met = true
		for prereq in prerequisites:
			if prereq not in completed:
				all_met = false
				break
		if all_met:
			return event_name
	return ""

# Marks an event as completed so it won't be offered again (persisted via GameData).
func mark_event_completed(event_name: String):
	GameData.mark_event_completed(locname, event_name)

# Looks up a DialogEvent from the DialogLibrary by name.
func get_event(event_name: String) -> DialogEvent:
	return DialogLibrary.get_event(locname, event_name)
