### SCRIPT PURPOSE: Applies the game base resolution, window adaptation and stretch choices across scenes.
### HOW TO EDIT: Open Shared/scenes/ui/dynamic_resolution_controller.tscn. Edit base width/height and scaling/adaptation settings; check different aspect ratios before changing layout behavior.
### USED BY: res://Shared/scenes/ui/dynamic_resolution_controller.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node

# ==================================================
# FOOD HEROES - AUTO DYNAMIC RESOLUTION CONTROLLER
# GODOT 4.7.1
#
# GLOBAL DISPLAY SYSTEM
#
# Automatically scales the game to different
# screen and window sizes.
#
# The original game design remains 956 x 440.
#
# IMPORTANT:
# All dynamic resolution settings are located
# under "AUTO DYNAMIC RESOLUTION" in Inspector.
#
# This script does NOT resize the device screen.
# Godot automatically adjusts the game's content
# based on the actual window or device display.
#
# Works across:
# - Main Menu
# - Story Scenes
# - Level 1
# - Level 2
# - Level 3
# - Victory / Game Over
# ==================================================


# ==================================================
# AUTO DYNAMIC RESOLUTION - MAIN SWITCH
# ==================================================

### Inspector heading @export_group("AUTO DYNAMIC RESOLUTION"). This organizes fields; it does not change their values or gameplay.
@export_group("AUTO DYNAMIC RESOLUTION")

# Enable automatic scaling across different screens.
### auto_dynamic_resolution_enabled: Toggle auto dynamic resolution enabled. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_dynamic_resolution_enabled: bool = true


# ==================================================
# AUTO DYNAMIC RESOLUTION - BASE SIZE
# ==================================================

### Inspector heading @export_group("AUTO DYNAMIC - Base Resolution"). This organizes fields; it does not change their values or gameplay.
@export_group("AUTO DYNAMIC - Base Resolution")

# Original game design width.
# This is NOT the physical device screen width.
### base_resolution_width: Base resolution width layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(320, 7680, 1)
var base_resolution_width: int = 956

# Original game design height.
# This is NOT the physical device screen height.
### base_resolution_height: Base resolution height layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(240, 4320, 1)
var base_resolution_height: int = 440


# ==================================================
# AUTO DYNAMIC RESOLUTION - ASPECT MODE
# ==================================================

### Inspector heading @export_group("AUTO DYNAMIC - Screen Adaptation"). This organizes fields; it does not change their values or gameplay.
@export_group("AUTO DYNAMIC - Screen Adaptation")

# KEEP:
# - Preserves the original gameplay area
# - May add letterboxing
# - Safest for existing levels
#
# EXPAND:
# - Expands the visible gameplay area
# - Reduces letterboxing
# - May expose space outside the original layout
#
# Start with KEEP for your current project.
### screen_adaptation_mode: Choose the screen adaptation option listed by the export enum; _apply_dynamic_resolution applies it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum(
	"Keep (Letterbox):0",
	"Expand (Show More):1"
)
var screen_adaptation_mode: int = 0


# ==================================================
# AUTO DYNAMIC RESOLUTION - SCALING
# ==================================================

### Inspector heading @export_group("AUTO DYNAMIC - Scaling"). This organizes fields; it does not change their values or gameplay.
@export_group("AUTO DYNAMIC - Scaling")

# CANVAS ITEMS:
# Recommended for your Food Heroes 2D gameplay.
#
# VIEWPORT:
# Scales a fixed rendering resolution.
### scaling_mode: Choose the viewport/canvas scaling option listed by the export enum.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum(
	"Canvas Items:0",
	"Viewport:1"
)
var scaling_mode: int = 0

# Additional user interface scaling.
# 1.0 = normal.
### additional_scale_factor: Extra multiplier on the computed resolution/stretch scale.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.5, 2.0, 0.05)
var additional_scale_factor: float = 1.0


# ==================================================
# AUTO DYNAMIC RESOLUTION - DEBUG
# ==================================================

### Inspector heading @export_group("AUTO DYNAMIC - Debug"). This organizes fields; it does not change their values or gameplay.
@export_group("AUTO DYNAMIC - Debug")

# Prints the detected window size.
### show_resolution_debug: Toggle show resolution debug. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_resolution_debug: bool = false


# ==================================================
# INTERNAL VARIABLES
# ==================================================

### Runtime state game_window starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var game_window: Window = null

### Runtime state last_detected_size starts as Vector2i.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var last_detected_size: Vector2i = Vector2i.ZERO


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:

	### Set game_window to get_tree().root.
	game_window = get_tree().root

	### Only run the indented branch when not is_instance_valid(game_window). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(game_window):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[DynamicResolution] Root window missing." ). This message alone does not change gameplay.
		push_error(
			"[DynamicResolution] Root window missing."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not auto_dynamic_resolution_enabled. Comparisons/and/or below decide eligibility.
	if not auto_dynamic_resolution_enabled:
		### Run _debug("Automatic resolution disabled."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_debug("Automatic resolution disabled.")
		### Stop this function now; no later statements in this call run.
		return

	# ==================================================
	# AUTO DYNAMIC RESOLUTION - APPLY SETTINGS
	# ==================================================

	### Run _apply_dynamic_resolution(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_apply_dynamic_resolution()

	# ==================================================
	# AUTO DYNAMIC RESOLUTION - WATCH WINDOW CHANGES
	# ==================================================

	# Godot performs automatic content scaling
	# internally whenever the window changes size.
	#
	# This signal is only used to detect changes
	# for debugging. We do NOT manually resize
	# the window every frame.

	### Only run the indented branch when not game_window.size_changed.is_connected( _on_window_size_changed ). Comparisons/and/or below decide eligibility.
	if not game_window.size_changed.is_connected(
		_on_window_size_changed
	):
		### Connect this signal to its callback: game_window.size_changed.connect( _on_window_size_changed ). The callback runs when the event is emitted, not at connection time.
		game_window.size_changed.connect(
			_on_window_size_changed
		)

	### Set last_detected_size to game_window.size.
	last_detected_size = game_window.size

	### Run _debug( "Automatic resolution system initialized." ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Automatic resolution system initialized."
	)


# ==================================================
# AUTO DYNAMIC RESOLUTION - APPLY
# ==================================================

### _apply_dynamic_resolution: Applies dynamic resolution. Follow the statements below for the exact conditions and data changes.
func _apply_dynamic_resolution() -> void:

	### Only run the indented branch when not is_instance_valid(game_window). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(game_window):
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not auto_dynamic_resolution_enabled. Comparisons/and/or below decide eligibility.
	if not auto_dynamic_resolution_enabled:
		### Stop this function now; no later statements in this call run.
		return

	# ==================================================
	# 1. BASE DESIGN RESOLUTION
	#
	# The game's original coordinate system.
	# Change these values in the Inspector.
	# ==================================================

	### Local variable base_size starts as Vector2i( maxi(base_resolution_width, 320), maxi(base_resolution_height, 240) ) (x and y coordinates).
	var base_size: Vector2i = Vector2i(
		maxi(base_resolution_width, 320),
		maxi(base_resolution_height, 240)
	)

	### Set game_window.content_scale_size to base_size.
	game_window.content_scale_size = base_size

	# ==================================================
	# 2. AUTO DYNAMIC SCALING MODE
	#
	# Canvas Items scales 2D game content
	# automatically based on window dimensions.
	# ==================================================

	### Only run the indented branch when scaling_mode == 0. Comparisons/and/or below decide eligibility.
	if scaling_mode == 0:

		### Set game_window.content_scale_mode to ( Window.CONTENT_SCALE_MODE_CANVAS_ITEMS ).
		game_window.content_scale_mode = (
			Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		)

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:

		### Set game_window.content_scale_mode to ( Window.CONTENT_SCALE_MODE_VIEWPORT ).
		game_window.content_scale_mode = (
			Window.CONTENT_SCALE_MODE_VIEWPORT
		)

	# ==================================================
	# 3. AUTO DYNAMIC SCREEN ADAPTATION
	#
	# KEEP:
	# Preserves aspect ratio and adds letterboxing.
	#
	# EXPAND:
	# Adapts the visible area to different ratios.
	# ==================================================

	### Only run the indented branch when screen_adaptation_mode == 0. Comparisons/and/or below decide eligibility.
	if screen_adaptation_mode == 0:

		### Set game_window.content_scale_aspect to ( Window.CONTENT_SCALE_ASPECT_KEEP ).
		game_window.content_scale_aspect = (
			Window.CONTENT_SCALE_ASPECT_KEEP
		)

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:

		### Set game_window.content_scale_aspect to ( Window.CONTENT_SCALE_ASPECT_EXPAND ).
		game_window.content_scale_aspect = (
			Window.CONTENT_SCALE_ASPECT_EXPAND
		)

	# ==================================================
	# 4. ADDITIONAL DISPLAY SCALING
	#
	# Normal value = 1.0.
	# Godot still calculates automatic scaling.
	# ==================================================

	### Set game_window.content_scale_factor to ( additional_scale_factor ).
	game_window.content_scale_factor = (
		additional_scale_factor
	)

	### Run _debug( "Base design resolution: " + str(base_size) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Base design resolution: "
		+ str(base_size)
	)

	### Run _debug( "Current device/window resolution: " + str(game_window.size) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Current device/window resolution: "
		+ str(game_window.size)
	)

	### Run _debug( "Screen adaptation: " + ( "KEEP" if screen_adaptation_mode == 0 else "EXPAND" ) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Screen adaptation: "
		+ (
			"KEEP"
			if screen_adaptation_mode == 0
			else "EXPAND"
		)
	)


# ==================================================
# AUTO DYNAMIC RESOLUTION - WINDOW DETECTION
# ==================================================

### _on_window_size_changed: Signal/event handler for window size changed. The connection (usually in _ready) decides when this runs.
func _on_window_size_changed() -> void:

	### Only run the indented branch when not auto_dynamic_resolution_enabled. Comparisons/and/or below decide eligibility.
	if not auto_dynamic_resolution_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(game_window). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(game_window):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable new_size starts as game_window.size.
	var new_size: Vector2i = game_window.size

	### Only run the indented branch when new_size == last_detected_size. Comparisons/and/or below decide eligibility.
	if new_size == last_detected_size:
		### Stop this function now; no later statements in this call run.
		return

	### Set last_detected_size to new_size.
	last_detected_size = new_size

	# IMPORTANT:
	# Do not set the window size here.
	#
	# Godot automatically recalculates the
	# content scaling whenever the window changes.
	#
	# This method only reports the new size.

	### Run _debug( "Screen/window changed to: " + str(new_size.x) + " x " + str(new_size.y) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Screen/window changed to: "
		+ str(new_size.x)
		+ " x "
		+ str(new_size.y)
	)


# ==================================================
# AUTO DYNAMIC RESOLUTION - PUBLIC REFRESH
# ==================================================

# Can be called if you change the configuration
# during gameplay and want to reapply settings.

### refresh_dynamic_resolution: Refreshes dynamic resolution. Follow the statements below for the exact conditions and data changes.
func refresh_dynamic_resolution() -> void:

	### Only run the indented branch when not auto_dynamic_resolution_enabled. Comparisons/and/or below decide eligibility.
	if not auto_dynamic_resolution_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Run _apply_dynamic_resolution(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_apply_dynamic_resolution()


# ==================================================
# AUTO DYNAMIC RESOLUTION - GET CURRENT SIZE
# ==================================================

### get_current_screen_size: Returns current screen size. Follow the statements below for the exact conditions and data changes.
func get_current_screen_size() -> Vector2i:

	### Only run the indented branch when not is_instance_valid(game_window). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(game_window):
		### Return Vector2i.ZERO (x and y coordinates) to the caller and stop this function.
		return Vector2i.ZERO

	### Return game_window.size to the caller and stop this function.
	return game_window.size


# ==================================================
# AUTO DYNAMIC RESOLUTION - GET DESIGN SIZE
# ==================================================

### get_base_resolution: Returns base resolution. Follow the statements below for the exact conditions and data changes.
func get_base_resolution() -> Vector2i:

	### Return Vector2i( base_resolution_width, base_resolution_height ) (x and y coordinates) to the caller and stop this function.
	return Vector2i(
		base_resolution_width,
		base_resolution_height
	)


# ==================================================
# DEBUG
# ==================================================

### _debug: Logs . Follow the statements below for the exact conditions and data changes.
### Inputs: message: String. Callers supply these values; a value after = is the fallback when omitted.
func _debug(message: String) -> void:

	### Only run the indented branch when show_resolution_debug. Comparisons/and/or below decide eligibility.
	if show_resolution_debug:

		### Write this diagnostic message to Godot Output/Debugger: print( "[DynamicResolution] ", message ). This message alone does not change gameplay.
		print(
			"[DynamicResolution] ",
			message
		)
