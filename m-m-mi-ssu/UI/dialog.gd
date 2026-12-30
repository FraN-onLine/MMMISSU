extends Node2D
class_name DialogUI

# Preload dependencies so their class_name types resolve when this scene is
# loaded on its own (via change_scene_to_file).
var _character_script = preload("res://Characters/character.gd")

# Signals
signal location_finished  # Emitted when a location visit ends; the player returns to the map.

# UI nodes
@onready var name_label = $Name
@onready var dialog_label = $Dialog
@onready var speaker1 = $Speaker1
@onready var speaker2 = $Speaker2
@onready var background = $Background
@onready var option_button_1 = $OptionButton1
@onready var option_button_2 = $OptionButton2

var _speaker_base_positions: Dictionary = {}
var _active_speaker_slot := 0

# Dialog state
var location: dialogs  # The location script (e.g. adminbldg) providing events.
var characters: Dictionary = {}  # Maps speaker name -> Character resource.
var current_event_name: String = ""
var current_event: DialogEvent = null
var current_entry_index: int = 0
var waiting_for_input: bool = false  # Set true while a regular entry is on screen.
var _last_speaker: String = ""  # Speaker of the most recent line, for option trust gains.
var _full_dialog_text := ""
var _visible_dialog_chars := 0
var _typewriter_elapsed := 0.0
var _is_typing := false

const TYPEWRITER_CHAR_SECONDS := 0.035

# Stored option-button callables so they can be disconnected cleanly.
var _opt1_callable: Callable
var _opt2_callable: Callable

# Map emotion strings to the speaker sprite that should display them.
var emotion_to_sprite: Dictionary = {
	"Neutral": "Neutral",
	"Happy": "Happy",
	"Sad": "Sad",
	"Angry": "Angry",
	"Embarrassed": "Embarrassed",
	"Flustered": "Flustered",
}

# Brightness of the speaking slot vs. an occupied idle slot.
const ACTIVE_SPEAKER_COLOR := Color(1, 1, 1, 1)
const INACTIVE_SPEAKER_COLOR := Color(0.6, 0.6, 0.6, 1.0)
const PORTRAIT_ASSET_NAMES := {"Alleccis": "Aleccis", "Cod": "Cody"}

# Current occupant of each speaker slot ("" when empty) and their last emotion.
var _slot_speakers := {1: "", 2: ""}
var _slot_emotions := {1: "Neutral", 2: "Neutral"}
var _portrait_cache: Dictionary = {}

func _ready():
	_speaker_base_positions = {
		speaker1: speaker1.position,
		speaker2: speaker2.position,
	}
	if GameData.current_location_background != null:
		background.texture = GameData.current_location_background
	# When this scene is loaded standalone, GameData tells us which location to run.
	if GameData.current_location != null:
		run_location(GameData.current_location, GameData.characters)

func _process(_delta: float):
	if _is_typing:
		_typewriter_elapsed += _delta
		var chars_to_show := mini(
			_full_dialog_text.length(),
			int(_typewriter_elapsed / TYPEWRITER_CHAR_SECONDS)
		)
		if chars_to_show > _visible_dialog_chars:
			_visible_dialog_chars = chars_to_show
			dialog_label.text = _full_dialog_text.substr(0, _visible_dialog_chars)
		if _visible_dialog_chars >= _full_dialog_text.length():
			_is_typing = false

	var active_sprite: Sprite2D = null
	if _active_speaker_slot == 1:
		active_sprite = speaker1
	elif _active_speaker_slot == 2:
		active_sprite = speaker2
	if active_sprite == null or not active_sprite.visible:
		return
	var bob := sin(Time.get_ticks_msec() * 0.0022) * 1.5
	active_sprite.position = _speaker_base_positions[active_sprite] + Vector2(0.0, bob)

# Call this to start a location. Runnable events play in priority order before
# the scene returns to the map.
func run_location(loc: dialogs, chars: Dictionary = {}):
	location = loc
	characters = chars
	option_button_1.hide()
	option_button_2.hide()
	_show()
	_play_next_event()

# Plays the next runnable event, or finishes the location if none remain.
func _play_next_event():
	var event_name = location.get_next_runnable_event()
	if event_name == "":
		_location_done()
		return
	current_event_name = event_name
	current_event = location.get_event(event_name)
	if current_event == null:
		# No dialog data found; skip to done.
		location.mark_event_completed(current_event_name)
		_location_done()
		return
	current_entry_index = 0
	_last_speaker = ""
	_show_entry()

# Displays the entry at current_entry_index inside current_event.
# Entries are DialogEntry resources starting at index 0 (no prerequisite header).
func _show_entry():
	if current_event == null:
		_location_done()
		return
	var entries = current_event.entries
	if current_entry_index >= entries.size():
		# Continue through any later events whose prerequisites are now met.
		_complete_current_event()
		_play_next_event()
		return

	var entry = entries[current_entry_index]
	if entry == null:
		current_entry_index += 1
		_show_entry()
		return

	# Options branch.
	if entry.is_option_branch:
		_show_options(entry)
		return

	# Regular dialog entry.
	var speaker: String = entry.speaker
	var in_position: int = entry.in_position
	var text: String = entry.dialog
	var emotion: String = entry.emotion
	var trust_gain: float = entry.trust_gain
	var next_index: int = entry.next_index
	var narrative_speaker := speaker.to_lower() in ["narrator", "narration", "thought", "thoughts"]

	name_label.text = speaker
	_start_typewriter(text)
	option_button_1.hide()
	option_button_2.hide()
	_last_speaker = speaker
	_apply_trust_gain(speaker, trust_gain)
	if narrative_speaker:
		_active_speaker_slot = 0
		speaker1.modulate = INACTIVE_SPEAKER_COLOR
		speaker2.modulate = INACTIVE_SPEAKER_COLOR
	else:
		_set_speaker_portrait(speaker, emotion, in_position)

	# Grey out both characters if requested.
	if entry.grey_out_both or narrative_speaker:
		speaker1.modulate = INACTIVE_SPEAKER_COLOR
		speaker2.modulate = INACTIVE_SPEAKER_COLOR

	# Store where to go next once the player advances.
	var pending_next: int = next_index
	if pending_next >= 0 and pending_next < entries.size():
		pending_next = pending_next  # DialogEntry indices are direct array positions
	else:
		pending_next = current_entry_index + 1

	# Wait for the player to click / press a key before advancing.
	waiting_for_input = true
	_set_next_target(pending_next)

# Stores the index to jump to when the player advances the current entry.
var _next_target_index: int = 0
func _set_next_target(idx: int):
	_next_target_index = idx

# Called by _input when the player advances a regular entry.
func _advance_entry():
	if _is_typing:
		_finish_typewriter()
		return
	waiting_for_input = false
	current_entry_index = _next_target_index
	_show_entry()

func _start_typewriter(text: String) -> void:
	_full_dialog_text = text
	_visible_dialog_chars = 0
	_typewriter_elapsed = 0.0
	_is_typing = true
	dialog_label.text = ""
	waiting_for_input = true

func _finish_typewriter() -> void:
	_visible_dialog_chars = _full_dialog_text.length()
	dialog_label.text = _full_dialog_text
	_is_typing = false

func _input(event: InputEvent):
	if not waiting_for_input:
		return
	var key_event := event as InputEventKey
	if key_event != null and key_event.echo:
		return
	if event.is_pressed() and (event is InputEventKey or event is InputEventMouseButton):
		get_viewport().set_input_as_handled()
		_advance_entry()

# Shows the two option buttons for an options entry.
# DialogEntry option branch fields: option1_text, option1_gain, option1_next, option2_text, option2_gain, option2_next
func _show_options(entry: DialogEntry):
	waiting_for_input = false

	var opt1_text: String = entry.option1_text if entry.option1_text != "" else "Option 1"
	var opt1_gain: float = entry.option1_gain
	var opt1_next: int = entry.option1_next
	var opt1_flags: Array = entry.option1_flags_to_set
	var opt2_text: String = entry.option2_text if entry.option2_text != "" else "Option 2"
	var opt2_gain: float = entry.option2_gain
	var opt2_next: int = entry.option2_next
	var opt2_flags: Array = entry.option2_flags_to_set

	option_button_1.text = opt1_text
	option_button_2.text = opt2_text
	option_button_1.show()
	option_button_2.show()

	# Reconnect the option buttons with the new targets.
	if _opt1_callable.is_valid() and option_button_1.pressed.is_connected(_opt1_callable):
		option_button_1.pressed.disconnect(_opt1_callable)
	if _opt2_callable.is_valid() and option_button_2.pressed.is_connected(_opt2_callable):
		option_button_2.pressed.disconnect(_opt2_callable)
	_opt1_callable = Callable(self, "_on_option_picked").bind(opt1_gain, opt1_next, opt1_flags)
	_opt2_callable = Callable(self, "_on_option_picked").bind(opt2_gain, opt2_next, opt2_flags)
	option_button_1.pressed.connect(_opt1_callable)
	option_button_2.pressed.connect(_opt2_callable)

func _on_option_picked(trust_gain: float, next_index: int, flags_to_set: Array):
	option_button_1.hide()
	option_button_2.hide()
	waiting_for_input = false
	_is_typing = false
	_apply_trust_gain(_last_speaker, trust_gain)
	GameData.set_flags(flags_to_set)
	var entries = current_event.entries if current_event != null else []
	if next_index >= 0 and next_index < entries.size():
		current_entry_index = next_index
		_show_entry()
	else:
		# No next index: finish this event and continue to the next eligible one.
		_complete_current_event()
		_play_next_event()

func _set_speaker_portrait(speaker: String, emotion: String, in_position: int):
	var position: int = in_position if in_position == 1 or in_position == 2 else 1
	_active_speaker_slot = position
	var character: Character = characters.get(speaker, null)
	if character:
		character.has_met = true

	var other_position: int = 2 if position == 1 else 1
	if _slot_speakers[other_position] == speaker:
		# The speaker moved slots; don't leave a dimmed duplicate behind.
		_slot_speakers[other_position] = ""
	_slot_speakers[position] = speaker
	_slot_emotions[position] = emotion

	_update_speaker_slot(1, position == 1)
	_update_speaker_slot(2, position == 2)

# Refreshes one speaker slot. The active slot is fully lit; an occupied idle
# slot stays visible but dimmed so the player sees who else is present.
func _update_speaker_slot(slot: int, active: bool):
	var sprite: Sprite2D = speaker1 if slot == 1 else speaker2
	var slot_speaker: String = _slot_speakers[slot]
	var texture: Texture2D = _get_portrait_texture(slot_speaker, _slot_emotions[slot])
	sprite.texture = texture
	if texture == null:
		sprite.hide()
		return
	sprite.show()
	sprite.modulate = ACTIVE_SPEAKER_COLOR if active else INACTIVE_SPEAKER_COLOR

func _get_portrait_texture(speaker: String, emotion: String) -> Texture2D:
	if speaker == "":
		return null
	var character: Character = characters.get(speaker, null)
	if character != null:
		var character_portrait := character.get_portrait(emotion)
		if character_portrait != null:
			return character_portrait
	if _portrait_cache.has(speaker):
		return _portrait_cache[speaker]

	var asset_name: String = str(PORTRAIT_ASSET_NAMES.get(speaker, speaker))
	var portrait_path := "res://Assets/Characters/%s/%s.png" % [asset_name, asset_name]
	if not ResourceLoader.exists(portrait_path):
		push_error("Dialogue: no portrait found for '%s' at %s" % [speaker, portrait_path])
		_portrait_cache[speaker] = null
		return null
	var portrait := load(portrait_path) as Texture2D
	if portrait == null:
		push_error("Dialogue: failed to load portrait for '%s' from %s" % [speaker, portrait_path])
	_portrait_cache[speaker] = portrait
	return portrait

func _apply_trust_gain(speaker: String, gain: float):
	if gain == 0:
		return
	var character: Character = characters.get(speaker, null)
	if character:
		character.change_trust(gain)

func _show():
	visible = true
	speaker1.hide()
	speaker2.hide()
	option_button_1.hide()
	option_button_2.hide()

func _hide():
	visible = false
	_is_typing = false
	_active_speaker_slot = 0
	speaker1.position = _speaker_base_positions.get(speaker1, speaker1.position)
	speaker2.position = _speaker_base_positions.get(speaker2, speaker2.position)
	speaker1.texture = null
	speaker2.texture = null
	speaker1.hide()
	speaker2.hide()
	option_button_1.hide()
	option_button_2.hide()
	_slot_speakers = {1: "", 2: ""}
	_slot_emotions = {1: "Neutral", 2: "Neutral"}

func _complete_current_event() -> void:
	location.mark_event_completed(current_event_name)
	if current_event != null:
		GameData.set_flags(current_event.unlock_flags)
	if GameData.current_location_name == "adminbldg" and current_event_name in ["intro", "first_meeting"]:
		GameData.set_flag("intro_complete")
	GameData.save_autosave()

func _location_done():
	_hide()
	waiting_for_input = false
	location_finished.emit()
	if GameData.current_location_name == "adminbldg" and GameData.has_flag("intro_complete"):
		for name in ["Nicoe", "Casey", "Alleccis"]:
			var char: Character = GameData.characters.get(name, null)
			if char:
				GameData.set_flag("route_%s_unlocked" % name.to_snake_case())
				char.plotline_unlocked = true
		GameData.pending_route_unlock_popups = ["COE unlocked", "CAS unlocked", "CCIS unlocked"]
	GameData.save_autosave()
	GameData.current_location = null
	GameData.current_location_name = ""
	# Return to the map screen with a heart spiral transition.
	Transition.call_deferred("go_to", "res://Map/map.tscn", Transition.TYPE_HEART_SPIRAL, 0.9)




