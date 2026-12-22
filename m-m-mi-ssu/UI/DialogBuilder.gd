extends Control
class_name DialogBuilder

# Dialog Builder for Alma Miss U.
# A visual editor to create, edit, and save DialogEvent resources as .tres files.
# Usage: open DialogBuilder.tscn, create events with entries, save to res://Dialogs/<location>/<event>.tres

@onready var event_list = $MainSplit/EventListPanel/EventList
@onready var new_event_btn = $MainSplit/EventListPanel/EventButtons/NewEventButton
@onready var delete_event_btn = $MainSplit/EventListPanel/EventButtons/DeleteEventButton

@onready var event_name_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/EventNameEdit
@onready var prereqs_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/PrereqsEdit

@onready var entries_list = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntriesList
@onready var add_entry_btn = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryButtons/AddEntryButton
@onready var remove_entry_btn = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryButtons/RemoveEntryButton

@onready var entry_type_combo = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/EntryTypeCombo
@onready var speaker_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/SpeakerEdit
@onready var position_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/PositionSpin
@onready var dialog_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/DialogEdit
@onready var emotion_combo = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/EmotionCombo
@onready var trust_gain_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/TrustGainSpin
@onready var next_index_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/NextIndexSpin
@onready var grey_out_check = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/GreyOutCheck
@onready var audio_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/AudioEdit

@onready var option1_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/Option1Edit
@onready var option1_gain_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/Option1GainSpin
@onready var option1_next_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/Option1NextSpin
@onready var option2_edit = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/Option2Edit
@onready var option2_gain_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/Option2GainSpin
@onready var option2_next_spin = $MainSplit/EditorPanel/EditorScroll/EditorForm/EntryEditor/EntryEditorForm/Option2NextSpin

@onready var save_btn = $MainSplit/EditorPanel/EditorScroll/EditorForm/SaveButton
@onready var status_label = $MainSplit/EditorPanel/EditorScroll/EditorForm/StatusLabel

# Currently open DialogEvent resource.
var current_event: DialogEvent = null
# Path where current_event is saved.
var current_path: String = ""

func _load_existing_events():
	event_list.clear()
	var dir = DirAccess.open("res://Dialogs")
	if dir == null:
		DirAccess.make_dir("res://Dialogs")
		dir = DirAccess.open("res://Dialogs")
		if dir == null:
			return
		dir.list_dir_begin()
		var folder = dir.get_next()
		while folder != "":
			if folder != "." and folder != "..":
				var sub = DirAccess.open("res://Dialogs/" + folder)
				if sub != null:
					sub.list_dir_begin()
					var f = sub.get_next()
					while f != "":
						if f.ends_with(".tres"):
							event_list.add_item(folder + "/" + f.replace(".tres", ""))
						f = sub.get_next()
					sub.list_dir_end()
			folder = dir.get_next()
		dir.list_dir_end()

func _on_new_event():
	var d = DialogEvent.new()
	d.event_name = "new_event"
	d.entries = []
	current_event = d
	current_path = ""
	event_name_edit.text = d.event_name
	prereqs_edit.text = ""
	_refresh_entries_list()
	_clear_entry_editor()
	status_label.text = "New event created (unsaved)"

func _on_delete_event():
	var idx = event_list.get_selected_index()
	if idx < 0:
		return
	var full_name = event_list.get_item_text(idx)
	var parts = full_name.split("/")
	if parts.size() >= 2:
		var location = parts[0]
		var event_name = parts[1]
		var path: String = "res://Dialogs/%s/%s.tres" % [location, event_name]
		if FileAccess.file_exists(path):
			FileAccess.remove(path)
	status_label.text = "Deleted event"
	_load_existing_events()
	current_event = null
	_refresh_entries_list()
	_clear_entry_editor()

func _on_event_selected(idx: int):
	if idx < 0:
		return
	var full_name = event_list.get_item_text(idx)
	var parts = full_name.split("/")
	if parts.size() < 2:
		return
	var location = parts[0]
	var event_name = parts[1]
	var path: String = "res://Dialogs/%s/%s.tres" % [location, event_name]
	var res = load(path)
	if res is DialogEvent:
		current_event = res
		current_path = path
		event_name_edit.text = res.event_name
		var prereqs = ""
		for p in res.prerequisites:
			if prereqs != "":
				prereqs += ", "
			prereqs += str(p)
		prereqs_edit.text = prereqs
		_refresh_entries_list()
		status_label.text = "Loaded: %s" % [path]
	else:
		status_label.text = "Failed to load: %s" % [path]

func _refresh_entries_list():
	entries_list.clear()
	if current_event == null:
		return
	for entry in current_event.entries:
		if entry is DialogEntry:
			var label: String
			if entry.is_option_branch:
				label = "[OPTIONS] %s / %s" % [entry.option1_text, entry.option2_text]
			else:
				label = "[%s] %s: %s" % [entry.speaker, entry.emotion, entry.dialog.substr(0, min(40, entry.dialog.length()))]
			entries_list.add_item(label)

func _on_entry_selected(idx: int):
	if current_event == null or idx < 0 or idx >= current_event.entries.size():
		return
	var entry = current_event.entries[idx]
	if entry is null:
		return
	entry_type_combo.select(entry.is_option_branch ? 1 : 0)
	speaker_edit.text = entry.speaker
	position_spin.value = entry.in_position
	dialog_edit.text = entry.dialog
	var emotions = ["Neutral", "Happy", "Sad", "Angry", "Embarrassed", "Flustered"]
	var emo_idx = emotions.find(entry.emotion)
	emotion_combo.select(emo_idx if emo_idx >= 0 else 0)
	trust_gain_spin.value = entry.trust_gain
	next_index_spin.value = entry.next_index
	grey_out_check.pressed = entry.grey_out_both
	audio_edit.text = entry.audio_file_path

	option1_edit.text = entry.option1_text
	option1_gain_spin.value = entry.option1_gain
	option1_next_spin.value = entry.option1_next
	option2_edit.text = entry.option2_text
	option2_gain_spin.value = entry.option2_gain
	option2_next_spin.value = entry.option2_next

func _clear_entry_editor():
	entry_type_combo.select(0)
	speaker_edit.text = ""
	position_spin.value = 1
	dialog_edit.text = ""
	emotion_combo.select(0)
	trust_gain_spin.value = 0.0
	next_index_spin.value = -1
	grey_out_check.pressed = false
	audio_edit.text = ""
	option1_edit.text = "Option 1"
	option1_gain_spin.value = 0.0
	option1_next_spin.value = -1
	option2_edit.text = "Option 2"
	option2_gain_spin.value = 0.0
	option2_next_spin.value = -1

func _on_add_entry():
	if current_event == null:
		return
	var entry = DialogEntry.new()
	entry.index = current_event.entries.size()
	entry.speaker = ""
	entry.in_position = 1
	entry.dialog = "New dialog line..."
	entry.emotion = "Neutral"
	entry.trust_gain = 0.0
	entry.next_index = current_event.entries.size() + 1
	entry.grey_out_both = false
	current_event.entries.append(entry)
	_refresh_entries_list()
	status_label.text = "Entry added"

func _on_save_event():
	if current_event == null:
		status_label.text = "No event to save"
		return
	_apply_entry_fields()

	current_event.event_name = event_name_edit.text
	var prereqs_raw = prereqs_edit.text
	current_event.prerequisites = []
	if prereqs_raw != "":
		for p in prereqs_raw.split(","):
			var t = p.strip()
			if t != "":
				current_event.prerequisites.append(t)

	var save_path: String = current_path
	if save_path == "":
		var location = "adminbldg"
		DirAccess.make_dir("res://Dialogs/%s" % [location])
		save_path = "res://Dialogs/%s/%s.tres" % [location, current_event.event_name]

	var dir_path = save_path.get_base_dir()
	DirAccess.make_dir(dir_path)

	ResourceSaver.save(save_path, current_event)
	current_path = save_path
	status_label.text = "Saved: %s" % [save_path]
	_load_existing_events()

func _notification(p0):
	pass

func _ready_live_wiring():
	speaker_edit.text_changed.connect(func(): _apply_entry_fields())
	dialog_edit.text_changed.connect(func(): _apply_entry_fields())
	audio_edit.text_changed.connect(func(): _apply_entry_fields())
	option1_edit.text_changed.connect(func(): _apply_entry_fields())
	option2_edit.text_changed.connect(func(): _apply_entry_fields())
	position_spin.value_changed.connect(func(): _apply_entry_fields())
	emotion_combo.item_selected.connect(func(): _apply_entry_fields())
	trust_gain_spin.value_changed.connect(func(): _apply_entry_fields())
	next_index_spin.value_changed.connect(func(): _apply_entry_fields())
	grey_out_check.toggled.connect(func(): _apply_entry_fields())
	option1_gain_spin.value_changed.connect(func(): _apply_entry_fields())
	option1_next_spin.value_changed.connect(func(): _apply_entry_fields())
	option2_gain_spin.value_changed.connect(func(): _apply_entry_fields())
	option2_next_spin.value_changed.connect(func(): _apply_entry_fields())
	entry_type_combo.item_selected.connect(func(): _apply_entry_fields())
func _on_remove_entry():
	var idx = entries_list.get_selected_index()
	if current_event == null or idx < 0:
		return
	current_event.entries.remove_at(idx)
	for i in range(current_event.entries.size()):
		var e = current_event.entries.get(i)
		if e is DialogEntry:
			e.index = i
	_refresh_entries_list()
	status_label.text = "Entry removed"

func _apply_entry_fields():
	var idx = entries_list.get_selected_index()
	if current_event == null or idx < 0 or idx >= current_event.entries.size():
		return
	var entry = current_event.entries.get(idx)
	if entry is null:
		return
	entry.is_option_branch = entry_type_combo.selected_index == 1
	entry.speaker = speaker_edit.text
	entry.in_position = int(position_spin.value)
	entry.dialog = dialog_edit.text
	var emotions = ["Neutral", "Happy", "Sad", "Angry", "Embarrassed", "Flustered"]
	entry.emotion = emotions[emotion_combo.selected_index]
	entry.trust_gain = float(trust_gain_spin.value)
	entry.next_index = int(next_index_spin.value)
	entry.grey_out_both = grey_out_check.pressed
	entry.audio_file_path = audio_edit.text

	entry.option1_text = option1_edit.text
	entry.option1_gain = float(option1_gain_spin.value)
	entry.option1_next = int(option1_next_spin.value)
	entry.option2_text = option2_edit.text
	entry.option2_gain = float(option2_gain_spin.value)
	entry.option2_next = int(option2_next_spin.value)

	_refresh_entries_list()
	status_label.text = "Entry updated"

func _ready():
	new_event_btn.pressed.connect(_on_new_event)
	delete_event_btn.pressed.connect(_on_delete_event)
	add_entry_btn.pressed.connect(_on_add_entry)
	remove_entry_btn.pressed.connect(_on_remove_entry)
	save_btn.pressed.connect(_on_save_event)
	event_list.item_selected.connect(_on_event_selected)
	entries_list.item_selected.connect(_on_entry_selected)

	# Populate entry type combo.
	entry_type_combo.add_item("Spoken Line")
	entry_type_combo.add_item("Options Branch")

	# Populate emotion combo.
	var emotions = ["Neutral", "Happy", "Sad", "Angry", "Embarrassed", "Flustered"]
	for e in emotions:
		emotion_combo.add_item(e)

	# Load existing events from disk.
	_load_existing_events()
	_ready_live_wiring()