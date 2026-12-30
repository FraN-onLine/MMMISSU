extends Resource
class_name DialogEvent

# A complete dialog event (one scene/encounter).
#
# - event_name: unique identifier used for completion tracking / prerequisites.
# - prerequisites: list of event names that must be completed before this event can run.
# - entries: the dialog lines / options in order.

@export var event_name: String = ""
@export var prerequisites: Array = []
@export var required_flags: Array[String] = []
@export var unlock_flags: Array[String] = []
@export var entries: Array = []  # Array[DialogEntry]

# Looks up a DialogEntry by its index field.
func get_entry_by_index(idx: int) -> DialogEntry:
	for entry in entries:
		if entry is DialogEntry and entry.index == idx:
			return entry
	return null

# Returns the entry at array position `pos`.
func get_entry_at(pos: int) -> DialogEntry:
	if pos < 0 or pos >= entries.size():
		return null
	return entries[pos]
