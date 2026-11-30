### SCRIPT PURPOSE: Displays level star icons, with optional custom layout for Level 3.
### HOW TO EDIT: Edit Level ID, star art/nodes and Scene3 layout settings. Saved stars come from ProgressManager; moving icons does not change ratings.
### USED BY: res://Shared/scenes/ui/level_stars.tscn, res://Shared/scenes/victory/victory_screen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

# ==================================================
# LEVEL STAR DISPLAY
# ==================================================
# Shared by Cafeteria, Canteen, Victory Screen,
# and now Scene3.
#
# NORMAL USE:
#   - CafeteriaStars
#   - CanteenStars
#   - Victory screen stars
#
# SCENE3 USE:
#   - Turn on "Use Scene3 Custom Layout"
#   - This lets you reduce spacing ONLY for Scene3
# ==================================================

### Inspector heading @export_group("Level Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Level Settings")
### level_id: Saved level key used for star lookups. Keep it consistent with ProgressManager and result screens.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var level_id: String = "cafeteria_level_1"
### show_current_run: Toggle show current run. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_current_run: bool = false

# ==================================================
# SCENE3 ONLY LAYOUT
# ==================================================
# Turn this ON only for Scene3Stars.
#
# scene3_star_group_width_ratio:
# - 1.0 = stars spread across full width
# - 0.6 = stars closer together
# - 0.5 = even closer together
# ==================================================

### Inspector heading @export_group("Scene3 Only"). This organizes fields; it does not change their values or gameplay.
@export_group("Scene3 Only")
### use_scene3_custom_layout: Toggle use scene3 custom layout. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var use_scene3_custom_layout: bool = false

### scene3_button_path: Node/scene/save path for scene3 button. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_node_path("Control")
var scene3_button_path: NodePath = NodePath("../Scene3")

### scene3_star_group_width_ratio: Fraction of the Level 3 reference width occupied by its custom star group.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.20, 1.00, 0.05)
var scene3_star_group_width_ratio: float = 0.60

### scene3_layout_offset_x: Horizontal shift of the custom Level 3 star group in pixels.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(-200.0, 200.0, 1.0)
var scene3_layout_offset_x: float = 0.0

### scene3_layout_offset_y: Vertical shift of the custom Level 3 star group in pixels.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(-200.0, 200.0, 1.0)
var scene3_layout_offset_y: float = 0.0

### scene3_star_size_factor: Multiplier for each star size in the custom Level 3 layout.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.30, 1.50, 0.05)
var scene3_star_size_factor: float = 0.75

### auto_refresh_scene3_layout: Toggle auto refresh scene3 layout. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_refresh_scene3_layout: bool = true


### Wait until this node is ready, then store stars_root = the scene node $Stars (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var stars_root: Control = $Stars
### Wait until this node is ready, then store star_1 = the scene node $Stars/Star1 (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var star_1: Label = $Stars/Star1
### Wait until this node is ready, then store star_2 = the scene node $Stars/Star2 (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var star_2: Label = $Stars/Star2
### Wait until this node is ready, then store star_3 = the scene node $Stars/Star3 (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var star_3: Label = $Stars/Star3

### Constant GOLD = Color("#E5B94B") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const GOLD: Color = Color("#E5B94B")
### Constant WHITE = Color("#FFFFFF") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const WHITE: Color = Color("#FFFFFF")

### Runtime state scene3_button starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var scene3_button: Control = null
### Runtime state _last_layout starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _last_layout: Array = []


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	# Prevent map click blocking.
	### Set mouse_filter to Control.MOUSE_FILTER_IGNORE.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	### Set stars_root.mouse_filter to Control.MOUSE_FILTER_IGNORE.
	stars_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	### Set star_1.mouse_filter to Control.MOUSE_FILTER_IGNORE.
	star_1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	### Set star_2.mouse_filter to Control.MOUSE_FILTER_IGNORE.
	star_2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	### Set star_3.mouse_filter to Control.MOUSE_FILTER_IGNORE.
	star_3.mouse_filter = Control.MOUSE_FILTER_IGNORE

	### Only run the indented branch when use_scene3_custom_layout. Comparisons/and/or below decide eligibility.
	if use_scene3_custom_layout:
		### Set scene3_button to ( get_node_or_null(scene3_button_path) as Control ).
		scene3_button = (
			get_node_or_null(scene3_button_path) as Control
		)

		### Only run the indented branch when not is_instance_valid(scene3_button). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(scene3_button):
			### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Stars] Scene3 button not found at path: " + String(scene3_button_path) ). This message alone does not change gameplay.
			push_warning(
				"[Stars] Scene3 button not found at path: "
				+ String(scene3_button_path)
			)
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run _apply_scene3_custom_layout(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_apply_scene3_custom_layout()

	### Run refresh_stars(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	refresh_stars()

	### Enable/disable the corresponding per-frame, physics or input callback: set_process( use_scene3_custom_layout and auto_refresh_scene3_layout )
	set_process(
		use_scene3_custom_layout
		and auto_refresh_scene3_layout
	)


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Only run the indented branch when not use_scene3_custom_layout. Comparisons/and/or below decide eligibility.
	if not use_scene3_custom_layout:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(scene3_button). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(scene3_button):
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _last_layout != [scene3_button.size, scene3_star_group_width_ratio, scene3_layout_offset_x, scene3_layout_offset_y, scene3_star_size_factor]. Comparisons/and/or below decide eligibility.
	if _last_layout != [scene3_button.size, scene3_star_group_width_ratio, scene3_layout_offset_x, scene3_layout_offset_y, scene3_star_size_factor]:
		### Run _apply_scene3_custom_layout(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_apply_scene3_custom_layout()


# ==================================================
# REFRESH STAR DISPLAY
# ==================================================

### refresh_stars: Refreshes stars. Follow the statements below for the exact conditions and data changes.
func refresh_stars() -> void:
	### Local variable star_count starts as 0.
	var star_count: int = 0

	### Only run the indented branch when show_current_run. Comparisons/and/or below decide eligibility.
	if show_current_run:
		### Set star_count to ProgressManager.current_run_stars.
		star_count = ProgressManager.current_run_stars

		### Write this diagnostic message to Godot Output/Debugger: print( "[Stars] Victory | Current run: ", star_count ). This message alone does not change gameplay.
		print(
			"[Stars] Victory | Current run: ",
			star_count
		)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set star_count to ProgressManager.get_level_stars( ProgressManager.current_difficulty, level_id ).
		star_count = ProgressManager.get_level_stars(
			ProgressManager.current_difficulty,
			level_id
		)

		### Write this diagnostic message to Godot Output/Debugger: print( "[Stars] Level: ", level_id, " | Difficulty: ", ProgressManager.current_difficulty, " | Saved stars: ", star_count ). This message alone does not change gameplay.
		print(
			"[Stars] Level: ",
			level_id,
			" | Difficulty: ",
			ProgressManager.current_difficulty,
			" | Saved stars: ",
			star_count
		)

	### Run set_stars(star_count). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_stars(star_count)


# ==================================================
# DISPLAY STARS
# ==================================================

### set_stars: Updates stars. Follow the statements below for the exact conditions and data changes.
### Inputs: star_count: int. Callers supply these values; a value after = is the fallback when omitted.
func set_stars(star_count: int) -> void:
	### Local variable count starts as a value constrained to the lower/upper bounds in clampi(star_count, 0, 3).
	var count: int = clampi(star_count, 0, 3)

	### Run update_star(star_1, 1, count). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	update_star(star_1, 1, count)
	### Run update_star(star_2, 2, count). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	update_star(star_2, 2, count)
	### Run update_star(star_3, 3, count). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	update_star(star_3, 3, count)


# ==================================================
# UPDATE INDIVIDUAL STAR
# ==================================================

### update_star: Updates star. Follow the statements below for the exact conditions and data changes.
### Inputs: star: Label, star_number: int, star_count: int. Callers supply these values; a value after = is the fallback when omitted.
func update_star(
	star: Label,
	star_number: int,
	star_count: int
) -> void:
	### Only run the indented branch when star_number <= star_count. Comparisons/and/or below decide eligibility.
	if star_number <= star_count:
		### Set star.text to "★".
		star.text = "★"
		### Run star.add_theme_color_override( "font_color", GOLD ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		star.add_theme_color_override(
			"font_color",
			GOLD
		)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set star.text to "☆".
		star.text = "☆"
		### Run star.add_theme_color_override( "font_color", WHITE ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		star.add_theme_color_override(
			"font_color",
			WHITE
		)


# ==================================================
# SCENE3 CUSTOM LAYOUT
# ==================================================
# Makes the 3 stars take up only part of the
# Scene3 width, so spacing becomes smaller.
# ==================================================

### _apply_scene3_custom_layout: Applies scene3 custom layout. Follow the statements below for the exact conditions and data changes.
func _apply_scene3_custom_layout() -> void:
	### Only run the indented branch when not is_instance_valid(scene3_button). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(scene3_button):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable button_size starts as scene3_button.size.
	var button_size: Vector2 = scene3_button.size

	### Only run the indented branch when button_size.x <= 0.0 or button_size.y <= 0.0. Comparisons/and/or below decide eligibility.
	if button_size.x <= 0.0 or button_size.y <= 0.0:
		### Stop this function now; no later statements in this call run.
		return

	### Set _last_layout to [button_size, scene3_star_group_width_ratio, scene3_layout_offset_x, scene3_layout_offset_y, scene3_star_size_factor].
	_last_layout = [button_size, scene3_star_group_width_ratio, scene3_layout_offset_x, scene3_layout_offset_y, scene3_star_size_factor]

	# Preserve the outer area's map position and dimensions.
	### Local variable group_width starts as button_size.x * clampf(scene3_star_group_width_ratio, 0.20, 1.00).
	var group_width := button_size.x * clampf(scene3_star_group_width_ratio, 0.20, 1.00)
	### Local variable group_height starts as button_size.y.
	var group_height := button_size.y
	### Local variable section_width starts as group_width / 3.0.
	var section_width := group_width / 3.0
	### Local variable font_size starts as the larger value from maxi(1, floori(minf(section_width, group_height) * scene3_star_size_factor)).
	var font_size := maxi(1, floori(minf(section_width, group_height) * scene3_star_size_factor))
	### Local variable font starts as star_1.get_theme_font("font").
	var font := star_1.get_theme_font("font")
	### Repeat while font_size > 1 and ( font.get_height(font_size) > group_height or font.get_string_size("★", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > ... remains true; the body must make progress or wait to avoid an endless loop.
	while font_size > 1 and (
		font.get_height(font_size) > group_height
		or font.get_string_size("★", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > section_width
		or font.get_string_size("☆", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > section_width
	):
		### Decrease font_size by 1.
		font_size -= 1

	# HBoxContainer manages its children, so narrow the container itself.
	### Local variable container starts as stars_root as Control.
	var container := stars_root as Control
	### Run container.add_theme_constant_override("separation", 0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	container.add_theme_constant_override("separation", 0)
	### Repeat the indented block for star in [star_1, star_2, star_3]. The loop variable changes on each pass.
	for star in [star_1, star_2, star_3]:
		### Set star.custom_minimum_size to Vector2.ZERO (x and y coordinates).
		star.custom_minimum_size = Vector2.ZERO
		### Set star.size_flags_horizontal to Control.SIZE_EXPAND_FILL.
		star.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		### Set star.size_flags_stretch_ratio to 1.0.
		star.size_flags_stretch_ratio = 1.0
		### Set star.horizontal_alignment to HORIZONTAL_ALIGNMENT_CENTER.
		star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		### Set star.vertical_alignment to VERTICAL_ALIGNMENT_CENTER.
		star.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		### Run star.add_theme_font_size_override("font_size", font_size). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		star.add_theme_font_size_override("font_size", font_size)

	### Run container.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	container.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	### Set container.position to Vector2( (size.x - group_width) * 0.5 + scene3_layout_offset_x, scene3_layout_offset_y ) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
	container.position = Vector2(
		(size.x - group_width) * 0.5 + scene3_layout_offset_x,
		scene3_layout_offset_y
	)
	### Set container.size to Vector2(group_width, group_height) (x and y coordinates).
	container.size = Vector2(group_width, group_height)
	### Repeat the indented block for index in range(3). The loop variable changes on each pass.
	for index in range(3):
		### Local variable star starts as [star_1, star_2, star_3][index] as Label.
		var star := [star_1, star_2, star_3][index] as Label
		### Set star.position to Vector2(index * section_width, 0.0) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		star.position = Vector2(index * section_width, 0.0)
		### Set star.size to Vector2(section_width, group_height) (x and y coordinates).
		star.size = Vector2(section_width, group_height)
