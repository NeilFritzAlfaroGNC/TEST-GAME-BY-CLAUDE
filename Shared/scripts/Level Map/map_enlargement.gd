### Opens available locations directly and refreshes their appearance when difficulty changes.
extends TextureRect

const LEVEL_IDS := ["cafeteria_level_1", "canteen_level_2", "scene3_level_3"]
const STYLE_STATES := ["normal", "hover", "pressed", "disabled", "hover_pressed"]

@export var enable_tanjangco := true
@export var require_canteen_completion := true
@export_range(1, 3, 1) var required_canteen_stars := 1
@export_file("*.tscn") var tanjangco_battle_path := "res://Level3/scenes/battle/battle_scene_level3.tscn"
@export_range(0.0, 1.0, 0.01) var lock_pop_duration := 0.18
@export_range(1.0, 1.5, 0.01) var lock_pop_multiplier := 1.18
@export var location_text_color := Color("#422916")
@export var unlocked_location_text_color := Color.WHITE

@onready var _artwork: Array[Button] = [$Cafeteria, $Canteen, $Tanjangco]
@onready var _detectors: Array[Button] = [$cafeteria_detection, $mess_detection, $"tanjangco detection"]
@onready var _paths := ["res://Level1/scenes/story/cafeteria_story_scene.tscn",
	"res://Level2/scenes/story/canteen_story_scene.tscn", tanjangco_battle_path]

var _normal_styles: Array[StyleBox] = []
var _locked_styles: Array[StyleBox] = []
var _scene_transition_started := false

func _ready() -> void:
	for index in _detectors.size():
		var artwork := _artwork[index]
		var detector := _detectors[index]
		_normal_styles.append(artwork.get_theme_stylebox("normal"))
		_locked_styles.append(artwork.get_theme_stylebox("disabled"))
		detector.add_theme_stylebox_override("disabled", detector.get_theme_stylebox("normal"))
		detector.pressed.connect(_open_location.bind(index))
	refresh_level_locks()

func _location_available(index: int) -> bool:
	if index == 0:
		return true
	var canteen_available := ProgressManager.is_canteen_unlocked()
	if index == 1:
		return canteen_available
	return enable_tanjangco and (not require_canteen_completion or (
		canteen_available and ProgressManager.get_level_stars(
			ProgressManager.current_difficulty, LEVEL_IDS[1]) >= required_canteen_stars))

func refresh_level_locks() -> void:
	for index in _detectors.size():
		var artwork := _artwork[index]
		var detector := _detectors[index]
		var available := _location_available(index)
		var cleared := ProgressManager.get_level_stars(ProgressManager.current_difficulty, LEVEL_IDS[index]) >= 1
		var label: Label = detector.get_node("LocationName")
		detector.disabled = not available
		detector.accessibility_name = label.text if available else label.text + " (Locked)"
		detector.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available else Control.CURSOR_ARROW
		_present_location_lock(detector.get_node("Lock"), not available and not cleared)
		var style := _normal_styles[index] if available or cleared else _locked_styles[index]
		for state in STYLE_STATES:
			artwork.add_theme_stylebox_override(state, style)
		label.add_theme_color_override("font_outline_color", Color.BLACK)
		label.add_theme_constant_override("outline_size", 3 if available or cleared else 0)
		label.add_theme_color_override("font_color",
			unlocked_location_text_color if available or cleared else location_text_color)

func _open_location(index: int) -> void:
	if _scene_transition_started or not _location_available(index):
		return
	_scene_transition_started = true
	_change_location.call_deferred(_paths[index])

func _change_location(path: String) -> void:
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		_scene_transition_started = false
		push_error("[Map] Could not open %s: %s" % [path, error_string(error)])

### Play the lock's appearance animation without moving or resizing the click area.
func _present_location_lock(overlay: Label, locked: bool) -> void:
	if overlay.visible == locked:
		return
	overlay.visible = locked
	if not overlay.has_meta("map_lock_base_font"):
		overlay.set_meta("map_lock_base_font", overlay.get_theme_font_size("font_size"))
	### Cancel a previous appearance animation if difficulty/progress changes mid-pop.
	### A null default still reports a missing metadata key in Godot; check existence before reading.
	var previous = overlay.get_meta("map_lock_tween") if overlay.has_meta("map_lock_tween") else null
	if previous is Tween and previous.is_valid():
		previous.kill()
	var base_font := int(overlay.get_meta("map_lock_base_font"))
	overlay.add_theme_font_size_override("font_size", base_font)
	if not locked or lock_pop_duration <= 0.0:
		return
	### Grow/shrink the glyph, not the Control, avoiding moving hitboxes or another zoom gesture.
	var tween := overlay.create_tween()
	overlay.set_meta("map_lock_tween", tween)
	tween.tween_method(_set_lock_font_size.bind(overlay), float(base_font) * lock_pop_multiplier, float(base_font), lock_pop_duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

### Tween helper: rounded integer font sizes return precisely to the editor's original setting.
func _set_lock_font_size(value: float, overlay: Label) -> void:
	if is_instance_valid(overlay):
		overlay.add_theme_font_size_override("font_size", roundi(value))
