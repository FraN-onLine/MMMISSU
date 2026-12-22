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
@export var next_index: int = -1  # index into the parent event's entries array (-1 = end event)
@export var audio_file_path: String = ""

# --- Option branch fields ---
@export var option1_text: String = "Option 1"
@export var option1_gain: float = 0.0
@export var option1_next: int = -1
@export var option2_text: String = "Option 2"
@export var option2_gain: float = 0.0
@export var option2_next: int = -1

# When true, both speaker sprites are greyed out (no active speaker).
@export var grey_out_both: bool = false