extends Resource
class_name DialogEntry

# A single line of dialog inside a DialogEvent.
#
# Format mirrors the classic array style but as editable properties:
#   [index, speaker, in_position, dialog, emotion, trust_gain, next_index, audiofilepath]
# or an options branch:
#   ["opt1_text", gain1, next1, "opt2_text", gain2, next2]

# If true, this entry is an options branch rather than a spoken line.
@export var is_option_branch: bool = false

# --- Spoken line fields ---
@export var index: int = 0
@export var speaker: String = ""
@export var in_position: int = 1  # 1 = left slot, 2 = right slot
@export var dialog: String = ""
@export var emotion: String = "Neutral"  # Neutral / Happy / Sad / Angry / Embarrassed / Flustered
@export var trust_gain: float = 0.0
@export var next_index: int = -1  # Explicit line index; -1 advances to the following entry.
@export var audio_file_path: String = ""

# --- Option branch fields ---
@export var option1_text: String = "Option 1"
@export var option1_gain: float = 0.0
@export var option1_next: int = -1  # Entry index to jump to; -1 ends the event.
@export var option1_flags_to_set: Array[String] = []
@export var option2_text: String = "Option 2"
@export var option2_gain: float = 0.0
@export var option2_next: int = -1  # Entry index to jump to; -1 ends the event.
@export var option2_flags_to_set: Array[String] = []

# When true, both speaker sprites are greyed out (no active speaker).
@export var grey_out_both: bool = false