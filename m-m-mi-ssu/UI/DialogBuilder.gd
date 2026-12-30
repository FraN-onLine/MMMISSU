extends Control
class_name DialogBuilder

const LOCATIONS := ["adminbldg", "library", "teatro", "cc", "col", "com", "cas", "coe", "ccis", "cafsd", "cvm", "cbea", "chs", "cod"]
const LOCATION_LABELS := {
	"adminbldg": "Admin Building",
	"library": "Library",
	"teatro": "Teatro",
	"cc": "Covered Court",
	"col": "College of Law",
	"com": "College of Medicine",
	"cas": "CAS",
	"coe": "COE",
	"ccis": "CCIS",
	"cafsd": "CAFSD",
	"cvm": "CVM",
	"cbea": "CBEA",
	"chs": "CHS",
	"cod": "COD",
}
const EMOTIONS := ["Neutral", "Happy", "Sad", "Angry", "Embarrassed", "Flustered"]
const CHARACTER_RESOURCES := {
	"Nicoe": "res://Characters/Nicoe/nicoe.tres",
	"Casey": "res://Characters/Casey/casey.tres",
	"Alleccis": "res://Characters/Alleccis/alleccis.tres",
	"Cafsidee": "res://Characters/Cafsidee/cafsidee.tres",
	"Vethany": "res://Characters/Vethany/vethany.tres",
	"Bea": "res://Characters/Bea/bea.tres",
	"Melchsidek": "res://Characters/Melchsidek/melchsidek.tres",
	"Cody": "res://Characters/Cod/cod.tres",
}

@onready var event_list: ItemList = $MainLayout/MainSplit/EventListPanel/EventList
@onready var new_event_btn: Button = $MainLayout/MainSplit/EventListPanel/EventButtons/NewEventButton
@onready var delete_event_btn: Button = $MainLayout/MainSplit/EventListPanel/EventButtons/DeleteEventButton
@onready var main_split: HSplitContainer = $MainLayout/MainSplit
@onready var entry_split: HSplitContainer = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit
@onready var back_button: Button = $MainLayout/TitleBar/TitleContent/BackButton
@onready var location_filter: OptionButton = $MainLayout/MainSplit/EventListPanel/FilterRow/LocationFilter
@onready var character_filter: OptionButton = $MainLayout/MainSplit/EventListPanel/FilterRow/CharacterFilter
@onready var search_filter: LineEdit = $MainLayout/MainSplit/EventListPanel/SearchFilter
@onready var sort_by_combo: OptionButton = $MainLayout/MainSplit/EventListPanel/SortRow/SortByCombo
@onready var location_combo: OptionButton = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/LocationRow/LocationCombo
@onready var event_name_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/LocationRow/EventNameEdit
@onready var prereqs_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/PrereqsRow/PrereqsEdit
@onready var required_flags_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/RequiredFlagsRow/RequiredFlagsEdit
@onready var unlock_flags_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/UnlockFlagsRow/UnlockFlagsEdit
@onready var entries_list: ItemList = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntriesPanel/EntriesList
@onready var flow_tree: Tree = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/FlowMap/FlowTree
@onready var story_graph: GraphEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/StoryMapPage/StoryMap
@onready var save_graph_layout_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/StoryMapPage/StoryMapToolbar/SaveGraphLayoutButton
@onready var priority_location_combo: OptionButton = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/PriorityPage/PriorityLocationCombo
@onready var priority_list: ItemList = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/PriorityPage/PriorityList
@onready var move_priority_up_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/PriorityPage/PriorityButtons/MovePriorityUpButton
@onready var move_priority_down_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/PriorityPage/PriorityButtons/MovePriorityDownButton
@onready var save_priority_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/PriorityPage/PriorityButtons/SavePriorityButton
@onready var draft_text_edit: TextEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/StoryDraftPage/DraftTextEdit
@onready var draft_status_label: Label = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/StoryDraftPage/DraftButtons/DraftStatusLabel
@onready var load_draft_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/StoryDraftPage/DraftButtons/LoadDraftButton
@onready var import_draft_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/StoryDraftPage/DraftButtons/ImportDraftButton
@onready var story_file_dialog: FileDialog = $StoryFileDialog
@onready var add_entry_btn: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntriesPanel/EntryButtons/AddEntryButton
@onready var remove_entry_btn: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntriesPanel/EntryButtons/RemoveEntryButton
@onready var apply_entry_btn: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntriesPanel/EntryButtons/ApplyEntryButton
@onready var move_entry_up_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntriesPanel/EntryOrderButtons/MoveEntryUpButton
@onready var move_entry_down_button: Button = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntriesPanel/EntryOrderButtons/MoveEntryDownButton
@onready var entry_type_combo: OptionButton = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/EntryTypeRow/EntryTypeCombo
@onready var spoken_fields: VBoxContainer = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields
@onready var choice_fields: VBoxContainer = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields
@onready var choice_context_label: Label = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/ChoiceContextLabel
@onready var speaker_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/SpeakerAndPortraitRow/SpeakerDetails/SpeakerEdit
@onready var portrait_preview: TextureRect = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/SpeakerAndPortraitRow/PortraitPanel/PortraitPreview
@onready var position_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/SpeakerAndPortraitRow/SpeakerDetails/PositionRow/PositionSpin
@onready var dialog_edit: TextEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/DialogSection/DialogEdit
@onready var emotion_combo: OptionButton = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/SpeakerAndPortraitRow/SpeakerDetails/EmotionRow/EmotionCombo
@onready var trust_gain_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/LineSettings/TrustNextRow/TrustGainSpin
@onready var next_index_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/LineSettings/TrustNextRow/NextIndexSpin
@onready var grey_out_check: CheckBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/LineSettings/ExtraLineRow/GreyOutCheck
@onready var audio_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/SpokenFields/LineSettings/ExtraLineRow/AudioEdit
@onready var option1_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option1Panel/Option1Edit
@onready var option1_gain_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option1Panel/Option1Settings/Option1GainSpin
@onready var option1_next_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option1Panel/Option1Settings/Option1NextSpin
@onready var option1_flags_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option1Panel/Option1FlagsEdit
@onready var option2_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option2Panel/Option2Edit
@onready var option2_gain_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option2Panel/Option2Settings/Option2GainSpin
@onready var option2_next_spin: SpinBox = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option2Panel/Option2Settings/Option2NextSpin
@onready var option2_flags_edit: LineEdit = $MainLayout/MainSplit/EditorPanel/WorkspaceTabs/Entries/EntrySplit/EntryEditorScroll/EntryEditorForm/ChoiceFields/OptionsRow/Option2Panel/Option2FlagsEdit
@onready var save_btn: Button = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/SaveRow/SaveButton
@onready var status_label: Label = $MainLayout/MainSplit/EditorPanel/EventSettings/SettingsRows/SaveRow/StatusLabel

var current_event: DialogEvent
var current_path := ""
var current_event_key := ""
var _editing_entry_index := -1
var _available_event_paths: Array[String] = []
var _priority_edit_order: Array[String] = []
var _graph_nodes: Dictionary = {}

func _ready() -> void:
	if location_combo == null:
		location_combo = find_child("LocationCombo", true, false) as OptionButton
	if location_combo == null:
		push_error("Dialog Builder: the scene is missing its LocationCombo OptionButton.")
		return

	location_filter.add_item("All locations")
	priority_location_combo.add_item("All locations")
	for location in LOCATIONS:
		location_filter.add_item(str(LOCATION_LABELS[location]))
		priority_location_combo.add_item(str(LOCATION_LABELS[location]))
	location_filter.select(0)
	priority_location_combo.select(1)
	var character_names := PackedStringArray(CHARACTER_RESOURCES.keys())
	character_names.sort()
	character_filter.add_item("All characters")
	for character_name in character_names:
		character_filter.add_item(character_name)
	character_filter.select(0)
	sort_by_combo.add_item("Priority")
	sort_by_combo.add_item("Location")
	sort_by_combo.add_item("Character")
	sort_by_combo.select(0)
	for location in LOCATIONS:
		location_combo.add_item(str(LOCATION_LABELS[location]))
	location_combo.select(0)
	entry_type_combo.add_item("Spoken Line")
	entry_type_combo.add_item("Options Branch")
	entry_type_combo.select(0)
	_update_entry_editor_visibility()
	for emotion in EMOTIONS:
		emotion_combo.add_item(emotion)
	emotion_combo.select(0)
	story_graph.add_valid_connection_type(0, 0)
	story_graph.connection_request.connect(_on_story_connection_requested)
	story_graph.disconnection_request.connect(_on_story_disconnection_requested)
	status_label.text = "Ready. Select an event on the left or create a new scene."

	new_event_btn.pressed.connect(_on_new_event)
	delete_event_btn.pressed.connect(_on_delete_event)
	back_button.pressed.connect(func(): Transition.call_deferred("go_to", "res://MainMenu/MainMenu.tscn", Transition.TYPE_LETTER, 0.8))
	add_entry_btn.pressed.connect(_on_add_entry)
	remove_entry_btn.pressed.connect(_on_remove_entry)
	apply_entry_btn.pressed.connect(_on_apply_entry)
	move_entry_up_button.pressed.connect(func(): _move_entry(-1))
	move_entry_down_button.pressed.connect(func(): _move_entry(1))
	save_btn.pressed.connect(_on_save_event)
	event_list.item_selected.connect(_on_event_selected)
	entries_list.item_selected.connect(_on_entry_selected)
	entry_type_combo.item_selected.connect(func(_index: int): _update_entry_editor_visibility())
	location_combo.item_selected.connect(func(_index: int): _refresh_flow_tree())
	speaker_edit.text_changed.connect(func(_text: String): _refresh_speaker_preview())
	emotion_combo.item_selected.connect(func(_index: int): _refresh_speaker_preview())
	event_name_edit.text_changed.connect(func(_text: String): _refresh_flow_tree())
	prereqs_edit.text_changed.connect(func(_text: String): _refresh_flow_tree())
	required_flags_edit.text_changed.connect(func(_text: String): _refresh_flow_tree())
	unlock_flags_edit.text_changed.connect(func(_text: String): _refresh_flow_tree())
	location_filter.item_selected.connect(func(_index: int): _refresh_event_list())
	character_filter.item_selected.connect(func(_index: int): _refresh_event_list())
	sort_by_combo.item_selected.connect(func(_index: int): _refresh_event_list())
	search_filter.text_changed.connect(func(_text: String): _refresh_event_list())
	priority_location_combo.item_selected.connect(func(_index: int): _refresh_priority_list())
	move_priority_up_button.pressed.connect(func(): _move_priority_item(-1))
	move_priority_down_button.pressed.connect(func(): _move_priority_item(1))
	save_priority_button.pressed.connect(_on_save_priority)
	save_graph_layout_button.pressed.connect(_on_save_graph_layout)
	load_draft_button.pressed.connect(func(): story_file_dialog.popup_centered_ratio(0.75))
	import_draft_button.pressed.connect(_on_import_draft)
	story_file_dialog.file_selected.connect(_on_draft_file_selected)
	story_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	story_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	story_file_dialog.filters = PackedStringArray(["*.txt ; Plain-text story draft"])
	_load_existing_events()
	_refresh_flow_tree()
	_refresh_priority_list()
	_refresh_story_graph()
	call_deferred("_set_initial_split_offsets")

func _set_initial_split_offsets() -> void:
	main_split.split_offset = int(250.0 - main_split.size.x * 0.5)
	entry_split.split_offset = int(210.0 - entry_split.size.x * 0.5)

func _load_existing_events() -> void:
	_available_event_paths.clear()
	var dir := DirAccess.open("res://Dialogs")
	if dir == null:
		push_error("Dialog Builder: cannot open res://Dialogs")
		_load_legacy_events()
		status_label.text = "Loaded script-based events; res://Dialogs is not available yet."
		_refresh_event_list()
		return

	dir.list_dir_begin()
	var folder := dir.get_next()
	while folder != "":
		if dir.current_is_dir() and not folder.begins_with("."):
			var location_path := "res://Dialogs".path_join(folder)
			var location_dir := DirAccess.open(location_path)
			if location_dir != null:
				location_dir.list_dir_begin()
				var file_name := location_dir.get_next()
				while file_name != "":
					if not location_dir.current_is_dir() and file_name.ends_with(".tres"):
						_add_available_event("%s/%s" % [folder, file_name.trim_suffix(".tres")])
					file_name = location_dir.get_next()
				location_dir.list_dir_end()
		folder = dir.get_next()
	dir.list_dir_end()
	_load_legacy_events()
	_refresh_event_list()

func _load_legacy_events() -> void:
	for location_name in LOCATIONS:
		var script_path := "res://Events/%s.gd" % location_name
		var location_script = load(script_path)
		if location_script == null:
			push_error("Dialog Builder: cannot load %s" % script_path)
			continue
		var location = location_script.new()
		location.locname = location_name
		location.call("_ready")
		for event_name in location.event_priority:
			if location.get_event(event_name) != null:
				_add_available_event("%s/%s" % [location_name, event_name])

func _add_available_event(event_key: String) -> void:
	if event_key not in _available_event_paths:
		_available_event_paths.append(event_key)

func _refresh_event_list() -> void:
	var visible_paths: Array[String] = []
	var selected_location := ""
	if location_filter.selected > 0 and location_filter.selected <= LOCATIONS.size():
		selected_location = LOCATIONS[location_filter.selected - 1]
	var selected_character := character_filter.get_item_text(character_filter.selected) if character_filter.selected > 0 else ""
	var query := search_filter.text.strip_edges().to_lower()
	for event_key in _available_event_paths:
		var parts := event_key.split("/", false, 1)
		if parts.size() != 2:
			continue
		if selected_location != "" and parts[0] != selected_location:
			continue
		var event := _load_event_for_key(event_key)
		if event == null:
			continue
		if selected_character != "" and not _event_has_character(event, selected_character):
			continue
		if query != "" and not _event_matches_query(event_key, event, query):
			continue
		visible_paths.append(event_key)

	var sort_mode := sort_by_combo.selected
	visible_paths.sort_custom(func(left: String, right: String) -> bool:
		if sort_mode == 1:
			return left.to_lower() < right.to_lower()
		if sort_mode == 2:
			var left_speakers := _event_speaker_key(left)
			var right_speakers := _event_speaker_key(right)
			if left_speakers != right_speakers:
				return left_speakers < right_speakers
		else:
			var left_priority := _event_priority_key(left)
			var right_priority := _event_priority_key(right)
			if left_priority != right_priority:
				return left_priority < right_priority
		return left.to_lower() < right.to_lower()
	)

	event_list.clear()
	for event_key in visible_paths:
		var parts := event_key.split("/", false, 1)
		var location_label := str(LOCATION_LABELS.get(parts[0], parts[0]))
		var speaker_summary := _event_speaker_key(event_key)
		var display_text := "%s / %s" % [location_label, parts[1]]
		if speaker_summary != "":
			display_text += "  [%s]" % speaker_summary
		var item_index := event_list.add_item(display_text)
		event_list.set_item_metadata(item_index, event_key)
		if event_key == current_event_key:
			event_list.select(item_index)

func _load_event_for_key(event_key: String) -> DialogEvent:
	var parts := event_key.split("/", false, 1)
	if parts.size() != 2:
		return null
	var resource_path := "res://Dialogs/%s/%s.tres" % [parts[0], parts[1]]
	if ResourceLoader.exists(resource_path):
		return load(resource_path) as DialogEvent
	return _load_legacy_event(parts[0], parts[1])

func _event_has_character(event: DialogEvent, character_name: String) -> bool:
	for entry in event.entries:
		if entry is DialogEntry and not entry.is_option_branch and entry.speaker == character_name:
			return true
	return false

func _event_matches_query(event_key: String, event: DialogEvent, query: String) -> bool:
	if event_key.to_lower().contains(query) or str(LOCATION_LABELS.get(event_key.get_slice("/", 0), "")).to_lower().contains(query):
		return true
	for entry in event.entries:
		if not (entry is DialogEntry):
			continue
		if entry.speaker.to_lower().contains(query) or entry.dialog.to_lower().contains(query):
			return true
		if entry.is_option_branch and (entry.option1_text.to_lower().contains(query) or entry.option2_text.to_lower().contains(query)):
			return true
	return false

func _event_speaker_key(event_key: String) -> String:
	var event := _load_event_for_key(event_key)
	if event == null:
		return ""
	var speakers: Array[String] = []
	for entry in event.entries:
		if entry is DialogEntry and not entry.is_option_branch and entry.speaker.strip_edges() != "" and entry.speaker not in speakers:
			speakers.append(entry.speaker)
	speakers.sort()
	return ", ".join(PackedStringArray(speakers)).to_lower()

func _event_priority_key(event_key: String) -> int:
	var parts := event_key.split("/", false, 1)
	if parts.size() != 2:
		return 2147483647
	var location_index := LOCATIONS.find(parts[0])
	var priority_order := _get_location_priority(parts[0])
	var event_index := priority_order.find(parts[1])
	if event_index < 0:
		event_index = priority_order.size()
	return maxi(location_index, 0) * 10000 + event_index

func _get_location_priority(location_name: String) -> Array[String]:
	var script_path := "res://Events/%s.gd" % location_name
	var location_script = load(script_path)
	var fallback_priority: Array = []
	if location_script != null:
		var location = location_script.new()
		location.locname = location_name
		location.call("_ready")
		fallback_priority = location.event_priority
	return DialogLibrary.get_location_priority(location_name, fallback_priority)

func _selected_priority_location() -> String:
	var index := priority_location_combo.selected - 1
	return LOCATIONS[index] if index >= 0 and index < LOCATIONS.size() else ""

func _refresh_priority_list() -> void:
	priority_list.clear()
	_priority_edit_order.clear()
	var location_name := _selected_priority_location()
	if location_name == "":
		return
	_priority_edit_order = _get_location_priority(location_name)
	for index in range(_priority_edit_order.size()):
		priority_list.add_item("%02d  %s" % [index + 1, _priority_edit_order[index]])

func _move_priority_item(direction: int) -> void:
	var index := _selected_index(priority_list)
	var target_index := index + direction
	if index < 0 or target_index < 0 or target_index >= _priority_edit_order.size():
		return
	var moved_event := _priority_edit_order[index]
	_priority_edit_order.remove_at(index)
	_priority_edit_order.insert(target_index, moved_event)
	_refresh_priority_items(target_index)

func _refresh_priority_items(selected_index: int = -1) -> void:
	priority_list.clear()
	for index in range(_priority_edit_order.size()):
		priority_list.add_item("%02d  %s" % [index + 1, _priority_edit_order[index]])
	if selected_index >= 0 and selected_index < priority_list.item_count:
		priority_list.select(selected_index)

func _on_save_priority() -> void:
	var location_name := _selected_priority_location()
	if location_name == "":
		status_label.text = "Choose a location before saving event order."
		return
	if not DialogLibrary.save_location_priority(location_name, _priority_edit_order):
		status_label.text = "Could not save event order. Check the Godot output for the resource error."
		return
	_refresh_priority_items(_selected_index(priority_list))
	_refresh_event_list()
	_refresh_story_graph()
	status_label.text = "Saved run order for %s." % str(LOCATION_LABELS[location_name])

func _refresh_story_graph() -> void:
	story_graph.clear_connections()
	for child in story_graph.get_children():
		if child is GraphNode:
			story_graph.remove_child(child)
			child.queue_free()
	_graph_nodes.clear()

	var event_catalog: Dictionary = {}
	var saved_positions := DialogLibrary.get_graph_positions()
	for location_index in range(LOCATIONS.size()):
		var location_name: String = LOCATIONS[location_index]
		var location_script = load("res://Events/%s.gd" % location_name)
		if location_script == null:
			push_error("Dialog Builder: cannot load location script for story map: %s" % location_name)
			continue
		var location = location_script.new()
		location.locname = location_name
		location.call("_ready")
		var ordered_events := _get_location_priority(location_name)
		for priority_index in range(ordered_events.size()):
			var event_name: String = ordered_events[priority_index]
			var event: DialogEvent = location.get_event(event_name)
			if event == null:
				continue
			var event_key := "%s/%s" % [location_name, event_name]
			event_catalog[event_key] = event
			var graph_node := GraphNode.new()
			graph_node.name = "%s__%s" % [location_name, event_name]
			graph_node.title = "%s  /  %s" % [str(LOCATION_LABELS.get(location_name, location_name)), event_name]
			var default_position := Vector2(340 + location_index * 300, 75 + priority_index * 185)
			var saved_position: Variant = saved_positions.get(event_key, default_position)
			graph_node.position_offset = saved_position if saved_position is Vector2 else default_position
			graph_node.set_meta("event_key", event_key)
			var details := Label.new()
			details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			details.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var required_events := _format_values(event.prerequisites)
			var required_flags := _format_values(event.required_flags)
			var provided_flags := _event_provided_flags(event)
			details.text = "Priority %02d\nAfter: %s\nNeeds flags: %s\nSets flags: %s" % [
				priority_index + 1,
				required_events,
				required_flags,
				_format_values(provided_flags),
			]
			graph_node.add_child(details)
			graph_node.set_slot(0, true, 0, Color(0.95, 0.66, 0.79), true, 0, Color(0.95, 0.66, 0.79))
			graph_node.gui_input.connect(_on_story_node_gui_input.bind(event_key))
			story_graph.add_child(graph_node)
			_graph_nodes[event_key] = graph_node

	var edge_keys: Dictionary = {}
	var starting_node := GraphNode.new()
	starting_node.name = "StoryStart"
	starting_node.title = "Story Start"
	var saved_start_position: Variant = saved_positions.get("StoryStart", Vector2(30, 20))
	starting_node.position_offset = saved_start_position if saved_start_position is Vector2 else Vector2(30, 20)
	var start_label := Label.new()
	start_label.text = "No event prerequisites"
	start_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	starting_node.add_child(start_label)
	starting_node.set_slot(0, false, 0, Color.WHITE, true, 0, Color(0.95, 0.66, 0.79))
	story_graph.add_child(starting_node)

	var flag_sources: Dictionary = {}
	for event_key in event_catalog:
		var event: DialogEvent = event_catalog[event_key]
		for flag_name in _event_provided_flags(event):
			var normalized_flag := str(flag_name)
			if not flag_sources.has(normalized_flag):
				flag_sources[normalized_flag] = []
			flag_sources[normalized_flag].append(event_key)

	for event_key in event_catalog:
		var event: DialogEvent = event_catalog[event_key]
		var has_dependency := false
		for prerequisite_value in event.prerequisites:
			var prerequisite := str(prerequisite_value)
			var prerequisite_parts := prerequisite.split(".", false, 1)
			var source_key := "%s/%s" % [prerequisite_parts[0], prerequisite_parts[1]] if prerequisite_parts.size() == 2 else "%s/%s" % [event_key.get_slice("/", 0), prerequisite]
			if _graph_nodes.has(source_key):
				_add_story_graph_edge(_graph_nodes[source_key], _graph_nodes[event_key], edge_keys)
				has_dependency = true
		for flag_name in event.required_flags:
			for source_key in flag_sources.get(str(flag_name), []):
				if source_key != event_key and _graph_nodes.has(source_key):
					_add_story_graph_edge(_graph_nodes[source_key], _graph_nodes[event_key], edge_keys)
					has_dependency = true
		if not has_dependency and event.prerequisites.is_empty() and event.required_flags.is_empty():
			_add_story_graph_edge(starting_node, _graph_nodes[event_key], edge_keys)

func _add_story_graph_edge(from_node: GraphNode, to_node: GraphNode, edge_keys: Dictionary) -> void:
	var edge_key := "%s->%s" % [from_node.name, to_node.name]
	if edge_keys.has(edge_key):
		return
	var result := story_graph.connect_node(from_node.name, 0, to_node.name, 0)
	if result == OK:
		edge_keys[edge_key] = true
	else:
		push_warning("Dialog Builder: could not draw story edge %s (error %d)." % [edge_key, result])

func _on_save_graph_layout() -> void:
	var positions: Dictionary = {}
	for event_key in _graph_nodes:
		var graph_node: GraphNode = _graph_nodes[event_key]
		positions[event_key] = graph_node.position_offset
	var starting_node := story_graph.get_node_or_null("StoryStart") as GraphNode
	if starting_node != null:
		positions["StoryStart"] = starting_node.position_offset
	if not DialogLibrary.save_graph_positions(positions):
		status_label.text = "Could not save Story Map layout. Check the Godot output."
		return
	status_label.text = "Saved Story Map node positions."

func _on_story_node_gui_input(event: InputEvent, event_key: String) -> void:
	var mouse_event := event as InputEventMouseButton
	if mouse_event == null or not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return
	var location_name := event_key.get_slice("/", 0)
	var location_index := LOCATIONS.find(location_name)
	if location_index < 0:
		return
	location_filter.select(location_index + 1)
	character_filter.select(0)
	search_filter.clear()
	_refresh_event_list()
	for item_index in range(event_list.item_count):
		if str(event_list.get_item_metadata(item_index)) == event_key:
			event_list.select(item_index)
			_on_event_selected(item_index)
			$MainLayout/MainSplit/EditorPanel/WorkspaceTabs.current_tab = 0
			return

func _on_story_connection_requested(_from_node: StringName, _from_port: int, _to_node: StringName, _to_port: int) -> void:
	status_label.text = "Story Map links are calculated from event prerequisites and flags. Edit those fields above, then save the event."

func _on_story_disconnection_requested(_from_node: StringName, _from_port: int, _to_node: StringName, _to_port: int) -> void:
	status_label.text = "To remove a link, edit the target event's prerequisites or flags above, then save the event."

func _event_provided_flags(event: DialogEvent) -> Array[String]:
	var provided: Array[String] = []
	for flag_name in event.unlock_flags:
		var normalized_flag := str(flag_name)
		if normalized_flag not in provided:
			provided.append(normalized_flag)
	for entry in event.entries:
		if not (entry is DialogEntry) or not entry.is_option_branch:
			continue
		for flag_name in entry.option1_flags_to_set + entry.option2_flags_to_set:
			var normalized_flag := str(flag_name)
			if normalized_flag not in provided:
				provided.append(normalized_flag)
	return provided

func _on_draft_file_selected(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Dialog Builder: could not open draft file %s." % path)
		draft_status_label.text = "Could not open the selected text file."
		return
	draft_text_edit.text = file.get_as_text()
	file.close()
	draft_status_label.text = "Loaded %s. Convert the draft when ready." % path.get_file()

func _on_import_draft() -> void:
	if current_event == null:
		draft_status_label.text = "Create or select an event before importing text."
		return
	var imported_entries: Array[DialogEntry] = []
	var lines := draft_text_edit.text.split("\n", false)
	for line_index in range(lines.size()):
		var source_line: String = lines[line_index].strip_edges()
		if source_line == "" or source_line.begins_with("#"):
			continue
		var fields := source_line.split("|", true, 3)
		if fields.size() > 0 and fields[0].strip_edges().to_upper() == "CHOICE":
			var choice_fields := source_line.split("|", true, 2)
			if choice_fields.size() != 3 or choice_fields[1].strip_edges() == "" or choice_fields[2].strip_edges() == "":
				draft_status_label.text = "Line %d: use CHOICE | first option | second option." % [line_index + 1]
				return
			var choice_entry := DialogEntry.new()
			choice_entry.index = imported_entries.size()
			choice_entry.is_option_branch = true
			choice_entry.option1_text = choice_fields[1].strip_edges()
			choice_entry.option2_text = choice_fields[2].strip_edges()
			imported_entries.append(choice_entry)
			continue
		if fields.size() != 4 or fields[0].strip_edges() == "" or fields[3].strip_edges() == "":
			draft_status_label.text = "Line %d: use Speaker | left/right | Emotion | dialogue." % [line_index + 1]
			return
		var side := fields[1].strip_edges().to_lower()
		if side not in ["left", "right", "1", "2"]:
			draft_status_label.text = "Line %d: side must be left or right." % [line_index + 1]
			return
		var emotion := fields[2].strip_edges()
		if emotion not in EMOTIONS:
			draft_status_label.text = "Line %d: unknown emotion '%s'." % [line_index + 1, emotion]
			return
		var spoken_entry := DialogEntry.new()
		spoken_entry.index = imported_entries.size()
		spoken_entry.speaker = "" if fields[0].strip_edges() == "-" else fields[0].strip_edges()
		spoken_entry.in_position = 1 if side in ["left", "1"] else 2
		spoken_entry.emotion = emotion
		spoken_entry.dialog = fields[3].strip_edges()
		imported_entries.append(spoken_entry)
	if imported_entries.is_empty():
		draft_status_label.text = "No dialogue lines or choices were found."
		return
	current_event.entries = imported_entries
	_editing_entry_index = -1
	_refresh_entries_list()
	_clear_entry_editor()
	if not imported_entries.is_empty():
		entries_list.select(0)
		_on_entry_selected(0)
	$MainLayout/MainSplit/EditorPanel/WorkspaceTabs.current_tab = 0
	draft_status_label.text = "Converted %d entries. Review branching and flags, then save the event." % imported_entries.size()

func _on_new_event() -> void:
	_apply_entry_fields()
	current_event = DialogEvent.new()
	current_event.event_name = "new_event"
	current_event.entries = []
	current_path = ""
	current_event_key = ""
	event_name_edit.text = current_event.event_name
	prereqs_edit.text = ""
	required_flags_edit.clear()
	unlock_flags_edit.clear()
	entries_list.clear()
	_clear_entry_editor()
	_refresh_flow_tree()
	_refresh_story_graph()
	status_label.text = "New event — choose a location, add entries, then save."

func _on_delete_event() -> void:
	var selected_index := _selected_index(event_list)
	if selected_index < 0:
		status_label.text = "Select an event to delete."
		return
	var event_key := str(event_list.get_item_metadata(selected_index))
	var parts := event_key.split("/", false, 1)
	if parts.size() != 2:
		status_label.text = "Invalid event path."
		return
	var path := "res://Dialogs/%s/%s.tres" % [parts[0], parts[1]]
	if not FileAccess.file_exists(path):
		status_label.text = "This event is still defined in Events/%s.gd. Save it as a resource before deleting it." % parts[0]
		return
	if DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) != OK:
		push_error("Dialog Builder: failed to delete %s" % path)
		status_label.text = "Could not delete: %s" % path
		return
	DialogLibrary.load_dialogs_from_folder("res://Dialogs")
	var cleaned_priority := _get_location_priority(parts[0])
	if not DialogLibrary.save_location_priority(parts[0], cleaned_priority):
		status_label.text = "Deleted the event, but could not save its updated priority list."
	_refresh_priority_list()
	var legacy_event_remains := _legacy_event_exists(parts[0], parts[1])
	current_event = null
	current_path = ""
	current_event_key = ""
	_editing_entry_index = -1
	entries_list.clear()
	_clear_entry_editor()
	_refresh_flow_tree()
	_refresh_story_graph()
	_load_existing_events()
	if legacy_event_remains:
		status_label.text = "Removed resource override; the legacy script event remains available."
	else:
		status_label.text = "Deleted %s." % path

func _on_event_selected(index: int) -> void:
	_apply_entry_fields()
	if index < 0:
		return
	var event_key := str(event_list.get_item_metadata(index))
	var parts := event_key.split("/", false, 1)
	if parts.size() != 2:
		return
	var path := "res://Dialogs/%s/%s.tres" % [parts[0], parts[1]]
	var is_legacy_only := not FileAccess.file_exists(path)
	var loaded_event := _load_event_for_key(event_key)
	if loaded_event == null:
		push_error("Dialog Builder: failed to load event %s/%s" % [parts[0], parts[1]])
		status_label.text = "Could not load: %s/%s" % [parts[0], parts[1]]
		return

	current_event = loaded_event
	current_path = path
	current_event_key = event_key
	_editing_entry_index = -1
	event_name_edit.text = current_event.event_name
	_select_location(parts[0])
	var priority_location_index := LOCATIONS.find(parts[0])
	if priority_location_index >= 0:
		priority_location_combo.select(priority_location_index + 1)
		_refresh_priority_list()
	var prerequisite_names := PackedStringArray()
	for prerequisite in current_event.prerequisites:
		prerequisite_names.append(str(prerequisite))
	prereqs_edit.text = ", ".join(prerequisite_names)
	required_flags_edit.text = ", ".join(PackedStringArray(current_event.required_flags))
	unlock_flags_edit.text = ", ".join(PackedStringArray(current_event.unlock_flags))
	_refresh_entries_list()
	_clear_entry_editor()
	_refresh_story_graph()
	if is_legacy_only:
		status_label.text = "Loaded legacy event; saving creates a .tres override."
	else:
		status_label.text = "Loaded %s." % path

func _load_legacy_event(location_name: String, event_name: String) -> DialogEvent:
	var script_path := "res://Events/%s.gd" % location_name
	var location_script = load(script_path)
	if location_script == null:
		push_error("Dialog Builder: cannot load %s" % script_path)
		return null
	var location = location_script.new()
	location.locname = location_name
	location.call("_ready")
	return location.get_event(event_name)

func _legacy_event_exists(location_name: String, event_name: String) -> bool:
	var script_path := "res://Events/%s.gd" % location_name
	var location_script = load(script_path)
	if location_script == null:
		return false
	var location = location_script.new()
	location.locname = location_name
	location.call("_ready")
	return event_name in location.event_priority and location.get_event(event_name) != null

func _refresh_entries_list() -> void:
	var selected_entry_index := _editing_entry_index
	entries_list.clear()
	if current_event == null:
		_refresh_flow_tree()
		return
	for entry_index in range(current_event.entries.size()):
		var entry = current_event.entries[entry_index]
		if not (entry is DialogEntry):
			entries_list.add_item("[Invalid entry]")
			continue
		if entry.is_option_branch:
			entries_list.add_item("%02d  [CHOICE] %s  |  %s" % [entry_index + 1, entry.option1_text, entry.option2_text])
		else:
			entries_list.add_item("%02d  [%s] %s: %s" % [
				entry_index + 1,
				entry.speaker,
				entry.emotion,
				entry.dialog.substr(0, mini(40, entry.dialog.length())),
			])
		if entry_index == selected_entry_index:
			entries_list.select(entry_index)
	_refresh_flow_tree()

func _refresh_flow_tree() -> void:
	flow_tree.clear()
	var root := flow_tree.create_item()
	if current_event == null:
		root.set_text(0, "Select or create an event to map its dialogue flow.")
		return

	var location_name: String = LOCATIONS[location_combo.selected] if location_combo.selected >= 0 and location_combo.selected < LOCATIONS.size() else "unknown"
	root.set_text(0, "Event: %s.%s" % [location_name, event_name_edit.text.strip_edges()])
	var prerequisites_item := flow_tree.create_item(root)
	prerequisites_item.set_text(0, "Requires completed events: %s" % _format_values(_parse_csv(prereqs_edit.text)))
	var required_flags_item := flow_tree.create_item(root)
	required_flags_item.set_text(0, "Requires flags: %s" % _format_values(_parse_csv(required_flags_edit.text)))
	var unlock_flags_item := flow_tree.create_item(root)
	unlock_flags_item.set_text(0, "Sets flags on completion: %s" % _format_values(_parse_csv(unlock_flags_edit.text)))

	var entries_item := flow_tree.create_item(root)
	entries_item.set_text(0, "Dialogue flow (%d entries)" % current_event.entries.size())
	for index in range(current_event.entries.size()):
		var entry = current_event.entries[index]
		var entry_item := flow_tree.create_item(entries_item)
		if not (entry is DialogEntry):
			entry_item.set_text(0, "Entry %d: invalid" % [index + 1])
			continue
		if entry.is_option_branch:
			entry_item.set_text(0, "Entry %d: choice" % [index + 1])
			var option1_item := flow_tree.create_item(entry_item)
			option1_item.set_text(0, "Option 1: %s → %s; trust %s; sets flags: %s" % [
				entry.option1_text,
				_flow_target(entry.option1_next, index, true),
				str(entry.option1_gain),
				_format_values(entry.option1_flags_to_set),
			])
			var option2_item := flow_tree.create_item(entry_item)
			option2_item.set_text(0, "Option 2: %s → %s; trust %s; sets flags: %s" % [
				entry.option2_text,
				_flow_target(entry.option2_next, index, true),
				str(entry.option2_gain),
				_format_values(entry.option2_flags_to_set),
			])
		else:
			var side := "left" if entry.in_position == 1 else "right"
			var grey_out_text := "; greys both" if entry.grey_out_both else ""
			entry_item.set_text(0, "Entry %d: %s (%s, %s)%s → %s; trust %s" % [
				index + 1,
				entry.speaker,
				side,
				entry.emotion,
				grey_out_text,
				_flow_target(entry.next_index, index, false),
				str(entry.trust_gain),
			])

func _flow_target(target: int, entry_index: int, is_choice: bool) -> String:
	if target >= 0:
		return "Entry %d" % [target + 1]
	if is_choice:
		return "End event"
	if entry_index + 1 < current_event.entries.size():
		return "Entry %d" % [entry_index + 2]
	return "End event"

func _parse_csv(value: String) -> Array[String]:
	var result: Array[String] = []
	for item in value.split(",", false):
		var trimmed := item.strip_edges()
		if trimmed != "":
			result.append(trimmed)
	return result

func _format_values(values: Array) -> String:
	if values.is_empty():
		return "none"
	var formatted := PackedStringArray()
	for value in values:
		formatted.append(str(value))
	return ", ".join(formatted)

func _on_entry_selected(index: int) -> void:
	_apply_entry_fields(_editing_entry_index)
	if current_event == null or index < 0 or index >= current_event.entries.size():
		return
	var entry = current_event.entries[index]
	if not (entry is DialogEntry):
		return
	_editing_entry_index = index
	entries_list.deselect_all()
	entries_list.select(index)
	entry_type_combo.select(1 if entry.is_option_branch else 0)
	_update_entry_editor_visibility()
	speaker_edit.text = entry.speaker
	position_spin.value = entry.in_position
	dialog_edit.text = entry.dialog
	var emotion_index := EMOTIONS.find(entry.emotion)
	emotion_combo.select(emotion_index if emotion_index >= 0 else 0)
	trust_gain_spin.value = entry.trust_gain
	next_index_spin.value = entry.next_index + 1 if entry.next_index >= 0 else 0
	grey_out_check.button_pressed = entry.grey_out_both
	audio_edit.text = entry.audio_file_path
	option1_edit.text = entry.option1_text
	option1_gain_spin.value = entry.option1_gain
	option1_next_spin.value = entry.option1_next + 1 if entry.option1_next >= 0 else 0
	option1_flags_edit.text = ", ".join(PackedStringArray(entry.option1_flags_to_set))
	option2_edit.text = entry.option2_text
	option2_gain_spin.value = entry.option2_gain
	option2_next_spin.value = entry.option2_next + 1 if entry.option2_next >= 0 else 0
	option2_flags_edit.text = ", ".join(PackedStringArray(entry.option2_flags_to_set))
	_refresh_choice_context(index)
	_refresh_speaker_preview()

func _clear_entry_editor() -> void:
	_editing_entry_index = -1
	entry_type_combo.select(0)
	_update_entry_editor_visibility()
	speaker_edit.clear()
	position_spin.value = 1
	dialog_edit.clear()
	emotion_combo.select(0)
	trust_gain_spin.value = 0.0
	next_index_spin.value = 0.0
	grey_out_check.button_pressed = false
	audio_edit.clear()
	option1_edit.text = "Option 1"
	option1_gain_spin.value = 0.0
	option1_next_spin.value = 0.0
	option1_flags_edit.clear()
	option2_edit.text = "Option 2"
	option2_gain_spin.value = 0.0
	option2_next_spin.value = 0.0
	option2_flags_edit.clear()
	portrait_preview.texture = null

func _refresh_speaker_preview() -> void:
	var resource_path: String = str(CHARACTER_RESOURCES.get(speaker_edit.text.strip_edges(), ""))
	if resource_path == "":
		portrait_preview.texture = null
		return
	var character: Character = load(resource_path) as Character
	if character == null:
		push_error("Dialog Builder: failed to load character resource %s" % resource_path)
		portrait_preview.texture = null
		return
	var emotion: String = EMOTIONS[emotion_combo.selected] if emotion_combo.selected >= 0 and emotion_combo.selected < EMOTIONS.size() else "Neutral"
	portrait_preview.texture = character.get_portrait(emotion)

func _update_entry_editor_visibility() -> void:
	var is_choice := entry_type_combo.selected == 1
	spoken_fields.visible = not is_choice
	choice_fields.visible = is_choice

func _refresh_choice_context(index: int) -> void:
	if choice_context_label == null:
		return
	if index <= 0 or index >= current_event.entries.size():
		choice_context_label.text = "This choice is the first entry. Add a dialogue line before it to show the character's question."
		return
	var previous_entry = current_event.entries[index - 1]
	if previous_entry is DialogEntry and not previous_entry.is_option_branch:
		var speaker: String = previous_entry.speaker if previous_entry.speaker.strip_edges() != "" else "Narrator"
		choice_context_label.text = "DIALOGUE BEFORE CHOICE\n%s: %s" % [speaker, previous_entry.dialog]
	else:
		choice_context_label.text = "The previous entry is not a spoken dialogue line."

func _on_add_entry() -> void:
	if current_event == null:
		status_label.text = "Create or select an event first."
		return
	_apply_entry_fields(_editing_entry_index)
	var entry := DialogEntry.new()
	entry.index = current_event.entries.size()
	entry.dialog = "New dialog line..."
	current_event.entries.append(entry)
	_refresh_entries_list()
	entries_list.select(current_event.entries.size() - 1)
	_on_entry_selected(current_event.entries.size() - 1)
	status_label.text = "Entry added. Edit its fields and apply."

func _on_remove_entry() -> void:
	var index := _selected_index(entries_list)
	if current_event == null or index < 0:
		status_label.text = "Select an entry to remove."
		return
	current_event.entries.remove_at(index)
	for entry_index in range(current_event.entries.size()):
		var entry = current_event.entries[entry_index]
		if entry is DialogEntry:
			entry.index = entry_index
	_editing_entry_index = -1
	_refresh_entries_list()
	_clear_entry_editor()
	status_label.text = "Entry removed."

func _move_entry(direction: int) -> void:
	var index := _selected_index(entries_list)
	var target_index := index + direction
	if current_event == null or index < 0 or target_index < 0 or target_index >= current_event.entries.size():
		return
	_apply_entry_fields(_editing_entry_index)
	var remapped_targets: Dictionary = {}
	for old_index in range(current_event.entries.size()):
		var new_index := old_index
		if old_index == index:
			new_index = target_index
		elif index < target_index and old_index > index and old_index <= target_index:
			new_index = old_index - 1
		elif target_index < index and old_index >= target_index and old_index < index:
			new_index = old_index + 1
		remapped_targets[old_index] = new_index

	var moved_entry = current_event.entries[index]
	current_event.entries.remove_at(index)
	current_event.entries.insert(target_index, moved_entry)
	for entry_index in range(current_event.entries.size()):
		var entry = current_event.entries[entry_index]
		if not (entry is DialogEntry):
			continue
		entry.index = entry_index
		if entry.is_option_branch:
			if entry.option1_next >= 0 and remapped_targets.has(entry.option1_next):
				entry.option1_next = remapped_targets[entry.option1_next]
			if entry.option2_next >= 0 and remapped_targets.has(entry.option2_next):
				entry.option2_next = remapped_targets[entry.option2_next]
		elif entry.next_index >= 0 and remapped_targets.has(entry.next_index):
			entry.next_index = remapped_targets[entry.next_index]

	_editing_entry_index = -1
	_refresh_entries_list()
	entries_list.select(target_index)
	_on_entry_selected(target_index)
	status_label.text = "Entry moved; explicit jump targets were kept attached to their entries."

func _on_apply_entry() -> void:
	if current_event == null or _editing_entry_index < 0:
		status_label.text = "Select an entry before applying changes."
		return
	_apply_entry_fields(_editing_entry_index)
	status_label.text = "Entry applied."

func _apply_entry_fields(entry_index: int = -1) -> void:
	if current_event == null:
		return
	var index := entry_index if entry_index >= 0 else _editing_entry_index
	if index < 0 or index >= current_event.entries.size():
		return
	var entry = current_event.entries[index]
	if not (entry is DialogEntry):
		return
	entry.is_option_branch = entry_type_combo.selected == 1
	entry.speaker = speaker_edit.text.strip_edges()
	entry.in_position = int(position_spin.value)
	entry.dialog = dialog_edit.text
	entry.emotion = EMOTIONS[emotion_combo.selected]
	entry.trust_gain = trust_gain_spin.value
	entry.next_index = int(next_index_spin.value) - 1
	entry.grey_out_both = grey_out_check.button_pressed
	entry.audio_file_path = audio_edit.text.strip_edges()
	entry.option1_text = option1_edit.text
	entry.option1_gain = option1_gain_spin.value
	entry.option1_next = int(option1_next_spin.value) - 1
	entry.option1_flags_to_set = _parse_csv(option1_flags_edit.text)
	entry.option2_text = option2_edit.text
	entry.option2_gain = option2_gain_spin.value
	entry.option2_next = int(option2_next_spin.value) - 1
	entry.option2_flags_to_set = _parse_csv(option2_flags_edit.text)
	_refresh_entries_list()
	entries_list.select(index)

func _on_save_event() -> void:
	if current_event == null:
		status_label.text = "Create or select an event to save."
		return
	_apply_entry_fields(_editing_entry_index)
	var event_name := event_name_edit.text.strip_edges()
	var name_regex := RegEx.new()
	name_regex.compile("^[A-Za-z0-9_-]+$")
	if name_regex.search(event_name) == null:
		status_label.text = "Event name must use letters, numbers, underscores, or hyphens."
		return
	var location_index := location_combo.selected
	if location_index < 0 or location_index >= LOCATIONS.size():
		status_label.text = "Choose a location."
		return
	var location: String = LOCATIONS[location_index]

	var entry_error := _validate_entries()
	if entry_error != "":
		status_label.text = entry_error
		return

	var event_prerequisites := _parse_csv(prereqs_edit.text)
	var event_required_flags := _parse_csv(required_flags_edit.text)
	var event_unlock_flags := _parse_csv(unlock_flags_edit.text)
	var gate_error := _validate_event_gates(location, event_name, event_prerequisites, event_required_flags, event_unlock_flags)
	if gate_error != "":
		status_label.text = gate_error
		return

	current_event.event_name = event_name
	current_event.prerequisites = event_prerequisites
	current_event.required_flags = event_required_flags
	current_event.unlock_flags = event_unlock_flags

	var previous_event_key := current_event_key
	var save_path := "res://Dialogs/%s/%s.tres" % [location, event_name]
	if current_path != save_path and FileAccess.file_exists(save_path):
		status_label.text = "That event already exists; select it to edit or use another ID."
		return
	var absolute_dir := ProjectSettings.globalize_path(save_path.get_base_dir())
	var make_dir_result := DirAccess.make_dir_recursive_absolute(absolute_dir)
	if make_dir_result != OK and make_dir_result != ERR_ALREADY_EXISTS:
		push_error("Dialog Builder: failed to create %s (error %d)" % [absolute_dir, make_dir_result])
		status_label.text = "Could not create the dialog folder."
		return
	var save_result := ResourceSaver.save(current_event, save_path)
	if save_result != OK:
		push_error("Dialog Builder: failed to save %s (error %d)" % [save_path, save_result])
		status_label.text = "Could not save event (error %d)." % save_result
		return
	if current_path != "" and current_path != save_path and FileAccess.file_exists(current_path):
		var remove_result := DirAccess.remove_absolute(ProjectSettings.globalize_path(current_path))
		if remove_result != OK:
			DialogLibrary.load_dialogs_from_folder("res://Dialogs")
			push_error("Dialog Builder: saved new event but could not remove old file %s" % current_path)
			status_label.text = "Saved new event, but old file remains: %s" % current_path
			return
	DialogLibrary.load_dialogs_from_folder("res://Dialogs")
	if previous_event_key != "" and previous_event_key != "%s/%s" % [location, event_name]:
		var old_location := previous_event_key.get_slice("/", 0)
		if old_location != location and not DialogLibrary.save_location_priority(old_location, _get_location_priority(old_location)):
			status_label.text = "Saved event, but could not update the previous location's priority list."
			return
	var location_priority := _get_location_priority(location)
	if event_name not in location_priority:
		location_priority.append(event_name)
	if not DialogLibrary.save_location_priority(location, location_priority):
		status_label.text = "Saved event, but could not save its location priority list."
		return
	current_path = save_path
	current_event_key = "%s/%s" % [location, event_name]
	_select_location(location)
	var saved_location_index := LOCATIONS.find(location)
	if saved_location_index >= 0:
		priority_location_combo.select(saved_location_index + 1)
	_refresh_priority_list()
	_load_existing_events()
	for item_index in range(event_list.item_count):
		if str(event_list.get_item_metadata(item_index)) == current_event_key:
			event_list.select(item_index)
			break
	status_label.text = "Saved %s." % save_path
	_refresh_flow_tree()
	_refresh_story_graph()

func _select_location(location: String) -> void:
	var index := LOCATIONS.find(location)
	if index >= 0:
		location_combo.select(index)

func _validate_entries() -> String:
	if current_event.entries.is_empty():
		return "Add at least one entry before saving."
	for index in range(current_event.entries.size()):
		var entry = current_event.entries[index]
		if not (entry is DialogEntry):
			return "Entry %d is invalid." % [index + 1]
		var targets: Array = []
		if entry.is_option_branch:
			if entry.option1_text.strip_edges() == "" or entry.option2_text.strip_edges() == "":
				return "Choice entry %d needs text for both options." % [index + 1]
			targets = [entry.option1_next, entry.option2_next]
		else:
			targets = [entry.next_index]
		for target in targets:
			if target != -1 and (target < 0 or target >= current_event.entries.size()):
				return "Entry %d points to missing entry %d." % [index + 1, target]
		if entry.is_option_branch:
			for flag_name in entry.option1_flags_to_set + entry.option2_flags_to_set:
				if not _is_valid_flag_name(str(flag_name)):
					return "Entry %d contains an invalid flag name." % [index + 1]
	return ""

func _validate_event_gates(location: String, event_name: String, prerequisites: Array[String], required_flags: Array[String], unlock_flags: Array[String]) -> String:
	var prerequisite_pattern := RegEx.new()
	prerequisite_pattern.compile("^[A-Za-z0-9_-]+(\\.[A-Za-z0-9_-]+)?$")
	var seen_prerequisites: Array[String] = []
	for prerequisite in prerequisites:
		if prerequisite_pattern.search(prerequisite) == null:
			return "Invalid prerequisite '%s'. Use event_id or location.event_id." % prerequisite
		if prerequisite in seen_prerequisites:
			return "Prerequisite '%s' is listed more than once." % prerequisite
		seen_prerequisites.append(prerequisite)
		var parts := prerequisite.split(".", false, 1)
		var prerequisite_location := parts[0] if parts.size() == 2 else location
		var prerequisite_event := parts[1] if parts.size() == 2 else parts[0]
		if prerequisite_location not in LOCATIONS:
			return "Unknown prerequisite location '%s'." % prerequisite_location
		if prerequisite_location == location and prerequisite_event == event_name:
			return "An event cannot require itself."
	for flag_name in required_flags + unlock_flags:
		if not _is_valid_flag_name(flag_name):
			return "Invalid flag '%s'. Use letters, numbers, underscores, or hyphens." % flag_name
	return ""

func _is_valid_flag_name(flag_name: String) -> bool:
	var flag_pattern := RegEx.new()
	flag_pattern.compile("^[A-Za-z0-9_-]+$")
	return flag_pattern.search(flag_name.strip_edges()) != null

func _selected_index(list: ItemList) -> int:
	var selected_items := list.get_selected_items()
	return int(selected_items[0]) if not selected_items.is_empty() else -1
