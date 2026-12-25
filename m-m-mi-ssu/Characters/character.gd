extends Resource
class_name Character

# A dateable character.
#
# - name: display name used in the dialog box.
# - college: the college they belong to (CCIS, CAFSD, COE, CAS, CVM, CBEA, CHS, COD).
# - portraits: one Texture2D per emotion, matched by the emotion strings used in
#   the dialog format ("Neutral", "Happy", "Sad", "Angry", "Embarrassed", "Flustered").
# - current_trust: 0 to 10, stored in 0.5 intervals.
# - has_met: whether the player has met this character yet.
# - plotline_unlocked: whether this character's personal story is available.

@export var name: String = ""

@export var college: String = ""

@export var birthday: String = ""

@export var course: String = ""

@export_multiline var description: String = ""

@export var likes: Array[String] = []

@export var dislikes: Array[String] = []

@export var neutral_portrait: Texture2D
@export var happy_portrait: Texture2D
@export var sad_portrait: Texture2D
@export var angry_portrait: Texture2D
@export var embarrassed_portrait: Texture2D
@export var flustered_portrait: Texture2D

@export_range(0.0, 10.0, 0.5)
var current_trust: float = 0.0

@export var has_met: bool = false

@export var plotline_unlocked: bool = false

var _portrait_resolution_attempted := false

# Returns the portrait texture for the given emotion. Falls back to neutral if
# the emotion-specific portrait is missing. Blank portraits are resolved from
# Assets/Characters using this Character's name.
func get_portrait(emotion: String) -> Texture2D:
	_resolve_missing_portraits()
	match emotion:
		"Neutral":
			return neutral_portrait
		"Happy":
			return happy_portrait if happy_portrait != null else neutral_portrait
		"Sad":
			return sad_portrait if sad_portrait != null else neutral_portrait
		"Angry":
			return angry_portrait if angry_portrait != null else neutral_portrait
		"Embarrassed":
			return embarrassed_portrait if embarrassed_portrait != null else neutral_portrait
		"Flustered":
			return flustered_portrait if flustered_portrait != null else neutral_portrait
		_:
			return neutral_portrait

func _resolve_missing_portraits() -> void:
	if neutral_portrait != null and happy_portrait != null and sad_portrait != null and angry_portrait != null and embarrassed_portrait != null and flustered_portrait != null:
		return
	if _portrait_resolution_attempted or name.strip_edges() == "":
		return
	_portrait_resolution_attempted = true

	var aliases := {"Alleccis": "Aleccis", "Cod": "Cody"}
	var asset_name: String = str(aliases.get(name, name))
	var portrait_path := "res://Assets/Characters/%s/%s.png" % [asset_name, asset_name]
	if not ResourceLoader.exists(portrait_path):
		push_error("Character '%s' has no portrait resource at %s" % [name, portrait_path])
		return
	var portrait := load(portrait_path) as Texture2D
	if portrait == null:
		push_error("Character '%s' portrait could not be loaded from %s" % [name, portrait_path])
		return

	if neutral_portrait == null:
		neutral_portrait = portrait
	if happy_portrait == null:
		happy_portrait = portrait
	if sad_portrait == null:
		sad_portrait = portrait
	if angry_portrait == null:
		angry_portrait = portrait
	if embarrassed_portrait == null:
		embarrassed_portrait = portrait
	if flustered_portrait == null:
		flustered_portrait = portrait

# Changes trust by `delta`, snapping to 0.5 intervals and clamping to [0, 10].
# Returns the new trust value.
func change_trust(delta: float) -> float:
	current_trust = clamp(round((current_trust + delta) * 2.0) / 2.0, 0.0, 10.0)
	return current_trust

# Sets trust directly, snapping to 0.5 intervals and clamping to [0, 10].
func set_trust(value: float) -> float:
	current_trust = clamp(round(value * 2.0) / 2.0, 0.0, 10.0)
	return current_trust
