extends Control
class_name MainMenu

# Main menu for Alma Miss U.
# Handles New Game, Continue (latest save), Save / Load slots and Quit.
# The map scene can also return here via its "Main Menu" button.

@onready var new_game_button = $MenuPanel/MenuMargin/MenuLayout/ButtonContainer/NewGameButton
@onready var continue_button = $MenuPanel/MenuMargin/MenuLayout/ButtonContainer/ContinueButton
@onready var load_button = $MenuPanel/MenuMargin/MenuLayout/ButtonContainer/LoadButton
@onready var save_button = $MenuPanel/MenuMargin/MenuLayout/ButtonContainer/SaveButton
@onready var dialogue_builder_button = $MenuPanel/MenuMargin/MenuLayout/ButtonContainer/DialogueBuilderButton
@onready var quit_button = $MenuPanel/MenuMargin/MenuLayout/ButtonContainer/QuitButton

@onready var slot_panel = $SaveLoadPanel
@onready var slot_panel_title = $SaveLoadPanel/SaveLoadMargin/SaveLoadLayout/TitleLabel
@onready var back_button = $SaveLoadPanel/SaveLoadMargin/SaveLoadLayout/BackButton
@onready var slot_rows = $SaveLoadPanel/SaveLoadMargin/SaveLoadLayout/SlotRows

# "save" or "load" while the slot panel is open.
var _mode: String = ""

func _ready():
	if slot_rows == null:
		push_error("MainMenu: SlotRows node not found in SaveLoadPanel")
		return

	new_game_button.pressed.connect(_on_new_game_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	load_button.pressed.connect(_on_load_menu_pressed)
	save_button.pressed.connect(_on_save_menu_pressed)
	dialogue_builder_button.pressed.connect(_on_dialogue_builder_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_on_back_pressed)

	for slot in range(1, GameData.AUTOSAVE_SLOT + 1):
		_connect_slot_buttons(slot)

	_update_continue_button()
	_refresh_slot_info()

# Starts a brand new game and asks the player which save slot to use.
func _on_new_game_pressed():
	_mode = "new"
	slot_panel_title.text = "Choose Save Slot"
	slot_panel.show()
	_refresh_slot_info()

func _on_slot_save_pressed(slot: int):
	if _mode == "new":
		GameData.reset_game()
		GameData.save_game(slot)
		slot_panel.hide()
		Transition.call_deferred("go_to", "res://Map/map.tscn", Transition.TYPE_HEART_SPIRAL, 0.9)
		return
	GameData.save_game(slot)
	_refresh_slot_info()

# Continues from the newest save slot.
func _on_continue_pressed():
	var slot = GameData.get_latest_save_slot()
	if slot < 0:
		return
	if GameData.load_game(slot):
		Transition.call_deferred("go_to", "res://Map/map.tscn", Transition.TYPE_HEART_SPIRAL, 0.9)

# Opens the slot panel in save mode.
func _on_save_menu_pressed():
	_mode = "save"
	slot_panel_title.text = "Save Game"
	slot_panel.show()
	_refresh_slot_info()

func _on_dialogue_builder_pressed():
	Transition.call_deferred("go_to", "res://UI/DialogBuilder.tscn", Transition.TYPE_LETTER, 0.8)

# Opens the slot panel in load mode.
func _on_load_menu_pressed():
	_mode = "load"
	slot_panel_title.text = "Load Game"
	slot_panel.show()
	_refresh_slot_info()

# Hides the slot panel and returns to the main menu buttons.
func _on_back_pressed():
	slot_panel.hide()

func _on_quit_pressed():
	get_tree().quit()

# Loads the chosen slot and opens the map.
func _on_slot_load_pressed(slot: int):
	if GameData.load_game(slot):
		Transition.call_deferred("go_to", "res://Map/map.tscn", Transition.TYPE_HEART_SPIRAL, 0.9)

# Saves the current game to the chosen slot and refreshes the slot info.
# Connects the Load/Save buttons for one slot row.
func _connect_slot_buttons(slot: int):
	var row = slot_rows.get_node_or_null("Row" + str(slot))
	if row == null:
		push_error("MainMenu: Row%d not found in SlotRows" % [slot])
		return
	var slot_load_button = row.get_node_or_null("LoadButton" + str(slot))
	var slot_save_button = row.get_node_or_null("SaveButton" + str(slot))
	if slot_load_button != null:
		slot_load_button.pressed.connect(_on_slot_load_pressed.bind(slot))
	if slot_save_button != null and slot <= GameData.SAVE_SLOT_COUNT:
		slot_save_button.pressed.connect(_on_slot_save_pressed.bind(slot))

# Enables Continue only when at least one save slot exists.
func _update_continue_button():
	var latest_slot = GameData.get_latest_save_slot()
	continue_button.disabled = latest_slot < 0

# Refreshes every slot row's label (timestamp / location / empty) from disk.
func _refresh_slot_info():
	if slot_rows == null:
		return
	for slot in range(1, GameData.AUTOSAVE_SLOT + 1):
		var row = slot_rows.get_node_or_null("Row" + str(slot))
		if row == null:
			continue
		var slot_label = row.get_node_or_null("SlotLabel" + str(slot))
		var info_label = row.get_node_or_null("InfoLabel" + str(slot))
		var slot_load_button = row.get_node_or_null("LoadButton" + str(slot))
		var slot_save_button = row.get_node_or_null("SaveButton" + str(slot))
		var info = GameData.get_save_info(slot)
		if slot_label != null:
			slot_label.text = "Autosave" if slot == GameData.AUTOSAVE_SLOT else "Slot %d" % [slot]
		if slot_load_button != null:
			slot_load_button.disabled = not info.exists or _mode == "save"
		if slot_save_button != null:
			slot_save_button.disabled = _mode == "load"
		if info_label != null:
			if info.exists:
				var location: String = info.location
				if location == "":
					location = "Main Menu"
				info_label.text = "%s  ·  %s  ·  %d chars" % [info.timestamp, location, info.character_count]
			else:
				info_label.text = "Empty"
