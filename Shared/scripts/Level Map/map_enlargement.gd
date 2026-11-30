### SCRIPT PURPOSE: Uses one zoom/pan system for the map and Cafeteria, Mesa Hall and Tanjangco Hall locations, with unlock checks.
### HOW TO EDIT: Edit Map Zoom, Location Zoom, Zoom Duration and Drag Threshold on the map image. Keep button/overlay paths matched to the scene tree.
### USED BY: res://Shared/scenes/level_map/level_map.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit TextureRect: this base supplies the node/resource behavior used by the script.
extends TextureRect

# ==================================================
# FOOD HEROES - LEVEL MAP ENLARGEMENT
# GODOT 4.7.1
#
# PRESERVED:
# - Normal map
# - Whole-map zoom
# - Cafeteria zoom and navigation
# - Canteen zoom and navigation
# - Map dragging
# - Outside-click restoration
# - Canteen unlock requirements
#
# NEW:
# - Tanjangco direct entry from normal map
# - Tanjangco second zoom when map is enlarged
# - Tanjangco battle entry after second zoom
# - Level 2 completion requirement for Tanjangco
#
# All Tanjangco settings are grouped in Inspector.
# ==================================================


# ==================================================
# ZOOM STATES
# ==================================================

### Named choices: enum ZoomState { NORMAL, MAP_ENLARGED, CAFETERIA_ENLARGED, CANTEEN_ENLARGED, TANJANGCO_ENLARGED }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum ZoomState {
	NORMAL,
	MAP_ENLARGED,
	CAFETERIA_ENLARGED,
	CANTEEN_ENLARGED,
	TANJANGCO_ENLARGED
}


# ==================================================
# ORIGINAL MAP ZOOM SETTINGS
# ==================================================

### Inspector heading @export_group("Map Zoom Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Map Zoom Settings")

### map_zoom: Magnification for the overall map zoom state.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var map_zoom: float = 1.5
### location_zoom: Magnification used when focusing a map location.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var location_zoom: float = 1.5
### zoom_duration: Zoom duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var zoom_duration: float = 0.3
### drag_threshold: Pointer movement in pixels before a gesture becomes dragging instead of clicking.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var drag_threshold: float = 8.0


# ==================================================
# TANJANGCO - INSPECTOR SETTINGS
# ==================================================

### Inspector heading @export_group("Tanjangco - Level 3"). This organizes fields; it does not change their values or gameplay.
@export_group("Tanjangco - Level 3")

# Enable Tanjangco navigation.
# Keep this enabled after gameplay tests pass.
### enable_tanjangco: Toggle enable tanjangco. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_tanjangco: bool = true

# Require a Canteen completion to enter Level 3.
### require_canteen_completion: Toggle require canteen completion. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var require_canteen_completion: bool = true

# Minimum Mesa Hall stars on the currently selected difficulty.
### required_canteen_stars: Minimum Level 2 stars on the selected difficulty required by this Level 3 map-lock check.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 3, 1)
var required_canteen_stars: int = 1

# Path to the independent Level 3 battle.
### tanjangco_battle_path: Node/scene/save path for tanjangco battle. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn")
var tanjangco_battle_path: String = (
	"res://Level3/scenes/battle/"
	+ "battle_scene_level3.tscn"
)

# Retained for compatibility with saved scenes.
# Enlargement now uses the shared location_zoom, exactly like Cafeteria.
### tanjangco_location_zoom: Tanjangco focus zoom setting; check the shared zoom call below for its use.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 4.0, 0.05)
var tanjangco_location_zoom: float = 1.5

# Debug output.
### tanjangco_debug: Print Tanjangco map-lock/navigation diagnostics to Output.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var tanjangco_debug: bool = true


# ==================================================
# ORIGINAL SCENE PATHS
# ==================================================

### Constant CAFETERIA_SCENE_PATH = ( "res://Level1/scenes/story/cafeteria_story_scene.tscn" ). Used as a shared fixed value; change its definition rather than assigning it later.
const CAFETERIA_SCENE_PATH: String = (
	"res://Level1/scenes/story/cafeteria_story_scene.tscn"
)

### Constant CANTEEN_SCENE_PATH = ( "res://Level2/scenes/story/canteen_story_scene.tscn" ). Used as a shared fixed value; change its definition rather than assigning it later.
const CANTEEN_SCENE_PATH: String = (
	"res://Level2/scenes/story/canteen_story_scene.tscn"
)


# ==================================================
# ORIGINAL NODE REFERENCES
# ==================================================

### Wait until this node is ready, then store cafeteria_overlay = ( get_node_or_null("enlarging_cafeteria") as Control ). Keep the node path/name valid if you rename scene children.
@onready var cafeteria_overlay: Control = (
	get_node_or_null("enlarging_cafeteria") as Control
)

### Wait until this node is ready, then store cafeteria_button = ( get_node_or_null("Cafeteria") as Button ). Keep the node path/name valid if you rename scene children.
@onready var cafeteria_button: Button = (
	get_node_or_null("Cafeteria") as Button
)

### Wait until this node is ready, then store canteen_overlay = ( get_node_or_null("enlarging_canteen") as Control ). Keep the node path/name valid if you rename scene children.
@onready var canteen_overlay: Control = (
	get_node_or_null("enlarging_canteen") as Control
)

### Wait until this node is ready, then store canteen_button = ( get_node_or_null("Canteen") as Button ). Keep the node path/name valid if you rename scene children.
@onready var canteen_button: Button = (
	get_node_or_null("Canteen") as Button
)


# ==================================================
# TANJANGCO - NEW NODE REFERENCES
# ==================================================

### Wait until this node is ready, then store tanjangco_overlay = ( get_node_or_null("enlarging_tanjangco") as Control ). Keep the node path/name valid if you rename scene children.
@onready var tanjangco_overlay: Control = (
	get_node_or_null("enlarging_tanjangco") as Control
)

### Wait until this node is ready, then store tanjangco_button = ( get_node_or_null("Tanjangco") as Button ). Keep the node path/name valid if you rename scene children.
@onready var tanjangco_button: Button = (
	get_node_or_null("Tanjangco") as Button
)

# Legacy button from the first Level 3 integration.
# It must not compete with the new zoom system.
### Wait until this node is ready, then store old_tanjangco_play_button = ( get_node_or_null("TanjangcoPlayButton") as Control ). Keep the node path/name valid if you rename scene children.
@onready var old_tanjangco_play_button: Control = (
	get_node_or_null("TanjangcoPlayButton") as Control
)


# ==================================================
# MAP STATE
# ==================================================

### Runtime state zoom_state starts as ZoomState.NORMAL. A normal var is not an Inspector setting; functions below update it during play.
var zoom_state: ZoomState = ZoomState.NORMAL

### Runtime state original_scale starts as Vector2.ONE (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var original_scale: Vector2 = Vector2.ONE
### Runtime state original_position starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var original_position: Vector2 = Vector2.ZERO
### Runtime state original_pivot starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var original_pivot: Vector2 = Vector2.ZERO

### Runtime state busy starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var busy: bool = false
### Runtime state is_dragging starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var is_dragging: bool = false
### Only a press on the map background can arm panning. Button presses must never reuse stale drag coordinates.
var _background_drag_armed: bool = false

### Runtime state press_start_mouse starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var press_start_mouse: Vector2 = Vector2.ZERO
### Runtime state drag_start_mouse starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var drag_start_mouse: Vector2 = Vector2.ZERO
### Runtime state drag_start_position starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var drag_start_position: Vector2 = Vector2.ZERO

### Runtime state zoom_tween starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var zoom_tween: Tween = null

### Runtime state scene_transition_started starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var scene_transition_started: bool = false
### Runtime state saved_scene_tree starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var saved_scene_tree: SceneTree = null


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
### Cleared location appearance: edit these on MapClip/Map in level_map.tscn.
### At least one star on the CURRENT difficulty colors that location; unlocking alone does not.
@export_group("Cleared Location Colors")
### Locked locations are transparent with a lock icon; available locations use dark grey.
### Edit these on MapClip/Map in level_map.tscn; actual unlocking still uses saved progress.
### Animate only the enlargement button font, keeping its bounds and click target stationary.
@export_range(0.0,1.0,0.01,"suffix:s") var lock_pop_duration: float = 0.18
@export_range(1.0,1.5,0.01) var lock_pop_multiplier: float = 1.18
@export var locked_location_color := Color(0, 0, 0, 0)
@export var available_location_color := Color("#484848")
@export var locked_location_text_color := Color("#aaaaaa")
@export var available_location_text_color := Color(1, 0.99, 0.92, 1)
@export var cleared_location_color := Color(0.025, 0.45, 0.19, 1)
### Match the unlocked Easy/Normal green background and cream-white text from shared_menu_theme.tres.
@export var cleared_location_text_color := Color(1, 0.99, 0.92, 1)
### Cache each original style/override so switching difficulty or resetting restores uncleared boxes.
var _location_button_themes: Dictionary = {}

func _ready() -> void:

	### Set saved_scene_tree to get_tree().
	saved_scene_tree = get_tree()

	### Set original_scale to scale.
	original_scale = scale
	### Set original_position to position.
	original_position = position
	### Set original_pivot to pivot_offset.
	original_pivot = pivot_offset

	### Set mouse_filter to Control.MOUSE_FILTER_STOP.
	mouse_filter = Control.MOUSE_FILTER_STOP

	# Disable all location buttons initially.
	### Run _set_all_buttons_enabled(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_buttons_enabled(false)

	# Enable map overlays.
	### Run _set_all_overlays_enabled(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_overlays_enabled(true)

	# IMPORTANT:
	# The old separate Level 3 map button is
	# no longer used. Prevent click conflicts.
	### Only run the indented branch when old_tanjangco_play_button != null. Comparisons/and/or below decide eligibility.
	if old_tanjangco_play_button != null:
		### Set old_tanjangco_play_button.visible to false (disabled/no). This controls display visibility; hidden nodes are not automatically removed.
		old_tanjangco_play_button.visible = false
		### Set old_tanjangco_play_button.mouse_filter to ( Control.MOUSE_FILTER_IGNORE ).
		old_tanjangco_play_button.mouse_filter = (
			Control.MOUSE_FILTER_IGNORE
		)

	# Original cafeteria signals.
	### Run _connect_overlay( cafeteria_overlay, _on_cafeteria_overlay_pressed ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_overlay(
		cafeteria_overlay,
		_on_cafeteria_overlay_pressed
	)

	### Run _connect_button( cafeteria_button, _on_cafeteria_button_pressed ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_button(
		cafeteria_button,
		_on_cafeteria_button_pressed
	)

	# Original canteen signals.
	### Run _connect_overlay( canteen_overlay, _on_canteen_overlay_pressed ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_overlay(
		canteen_overlay,
		_on_canteen_overlay_pressed
	)

	### Run _connect_button( canteen_button, _on_canteen_button_pressed ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_button(
		canteen_button,
		_on_canteen_button_pressed
	)

	# ==================================================
	# TANJANGCO - SIGNAL CONNECTIONS
	# ==================================================

	### Run _connect_overlay( tanjangco_overlay, _on_tanjangco_overlay_pressed ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_overlay(
		tanjangco_overlay,
		_on_tanjangco_overlay_pressed
	)

	### Run _connect_button( tanjangco_button, _on_tanjangco_button_pressed ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_button(
		tanjangco_button,
		_on_tanjangco_button_pressed
	)

	### Only run the indented branch when tanjangco_overlay == null. Comparisons/and/or below decide eligibility.
	if tanjangco_overlay == null:
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Map] enlarging_tanjangco not found." ). This message alone does not change gameplay.
		push_warning(
			"[Map] enlarging_tanjangco not found."
		)

	### Only run the indented branch when tanjangco_button == null. Comparisons/and/or below decide eligibility.
	if tanjangco_button == null:
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Map] Tanjangco button not found." ). This message alone does not change gameplay.
		push_warning(
			"[Map] Tanjangco button not found."
		)

	### Run _refresh_canteen_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_canteen_lock()
	### Run _refresh_tanjangco_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_tanjangco_lock()
	### Refresh completion colors after the buttons and saved progress are ready.
	_refresh_cleared_locations()

	### Write this diagnostic message to Godot Output/Debugger: print("[Map] Map enlargement ready."). This message alone does not change gameplay.
	print("[Map] Map enlargement ready.")
	### Write this diagnostic message to Godot Output/Debugger: print( "[Map] Tanjangco battle path: ", tanjangco_battle_path ). This message alone does not change gameplay.
	print(
		"[Map] Tanjangco battle path: ",
		tanjangco_battle_path
	)


# ==================================================
# SIGNAL HELPERS
# ==================================================

### _connect_overlay: Connects overlay. Follow the statements below for the exact conditions and data changes.
### Inputs: overlay: Control, callback: Callable. Callers supply these values; a value after = is the fallback when omitted.
func _connect_overlay(
	overlay: Control,
	callback: Callable
) -> void:

	### Only run the indented branch when overlay == null. Comparisons/and/or below decide eligibility.
	if overlay == null:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not overlay is BaseButton. Comparisons/and/or below decide eligibility.
	if not overlay is BaseButton:
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Map] Overlay must be a Button: " + overlay.name ). This message alone does not change gameplay.
		push_warning(
			"[Map] Overlay must be a Button: "
			+ overlay.name
		)
		### Stop this function now; no later statements in this call run.
		return

	### Local variable overlay_button starts as ( overlay as BaseButton ).
	var overlay_button: BaseButton = (
		overlay as BaseButton
	)

	### Only run the indented branch when not overlay_button.pressed.is_connected( callback ). Comparisons/and/or below decide eligibility.
	if not overlay_button.pressed.is_connected(
		callback
	):
		### Connect this signal to its callback: overlay_button.pressed.connect( callback ). The callback runs when the event is emitted, not at connection time.
		overlay_button.pressed.connect(
			callback
		)


### _connect_button: Connects button. Follow the statements below for the exact conditions and data changes.
### Inputs: button: Button, callback: Callable. Callers supply these values; a value after = is the fallback when omitted.
func _connect_button(
	button: Button,
	callback: Callable
) -> void:

	### Only run the indented branch when button == null. Comparisons/and/or below decide eligibility.
	if button == null:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not button.pressed.is_connected( callback ). Comparisons/and/or below decide eligibility.
	### Legacy Cafeteria/Mesa scripts connect _on_pressed themselves; remove that duplicate in this managed map.
	### The callback below enforces the zoom stage and the one-transition guard for every location.
	var legacy_callback := Callable(button, "_on_pressed")
	if button.pressed.is_connected(legacy_callback):
		button.pressed.disconnect(legacy_callback)
	if not button.pressed.is_connected(
		callback
	):
		### Connect this signal to its callback: button.pressed.connect( callback ). The callback runs when the event is emitted, not at connection time.
		button.pressed.connect(
			callback
		)


# ==================================================
# CANTEEN UNLOCK - SELECTED DIFFICULTY
# ==================================================

### _is_canteen_unlocked: Checks is canteen unlocked and returns true/false; callers use the result to allow or reject the next action.
func _is_canteen_unlocked() -> bool:
	### Return ProgressManager.is_canteen_unlocked() to the caller and stop this function.
	return ProgressManager.is_canteen_unlocked()


### _refresh_canteen_lock: Refreshes canteen lock. Follow the statements below for the exact conditions and data changes.
func _refresh_canteen_lock() -> void:

	### Local variable unlocked starts as _is_canteen_unlocked().
	var unlocked: bool = _is_canteen_unlocked()

	# Refresh enlargement availability; the helper blocks locked locations.
	### Run _set_overlay_enabled( canteen_overlay, true ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_overlay_enabled(
		canteen_overlay,
		true
	)

	# Like Cafeteria, the level-entry button is active only after its location zoom.
	### Run _set_button_enabled( canteen_button, unlocked and zoom_state == ZoomState.CANTEEN_ENLARGED and not busy ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_button_enabled(
		canteen_button,
		unlocked and zoom_state == ZoomState.CANTEEN_ENLARGED and not busy
	)

	### Write this diagnostic message to Godot Output/Debugger: print( "[Map] Canteen unlocked: ", unlocked ). This message alone does not change gameplay.
	print(
		"[Map] Canteen unlocked: ",
		unlocked
	)


### _show_canteen_locked_message: Displays canteen locked message. Follow the statements below for the exact conditions and data changes.
func _show_canteen_locked_message() -> void:

	### Write this diagnostic message to Godot Output/Debugger: print( "[Map] Canteen is locked! " + "Earn at least 1 Cafeteria star " + "on " + ProgressManager.current_difficulty.capitalize() + "." ). This message alone does not change gameplay.
	print(
		"[Map] Canteen is locked! "
		+ "Earn at least 1 Cafeteria star "
		+ "on " + ProgressManager.current_difficulty.capitalize() + "."
	)


# ==================================================
# TANJANGCO - LEVEL 3 UNLOCK
# ==================================================

### _is_tanjangco_unlocked: Checks is tanjangco unlocked and returns true/false; callers use the result to allow or reject the next action.
func _is_tanjangco_unlocked() -> bool:
	### Only run the indented branch when not enable_tanjangco. Comparisons/and/or below decide eligibility.
	if not enable_tanjangco:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Only run the indented branch when not require_canteen_completion. Comparisons/and/or below decide eligibility.
	if not require_canteen_completion:
		### Return true (enabled/yes) to the caller and stop this function.
		return true
	### Return ProgressManager.is_canteen_unlocked() and ProgressManager.get_level_stars( ProgressManager.current_difficulty, "canteen_level_2" ) >= req... to the caller and stop this function.
	return ProgressManager.is_canteen_unlocked() and ProgressManager.get_level_stars(
		ProgressManager.current_difficulty,
		"canteen_level_2"
	) >= required_canteen_stars


### refresh_level_locks: Refreshes level locks. Follow the statements below for the exact conditions and data changes.
func refresh_level_locks() -> void:
	### Run _refresh_canteen_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_canteen_lock()
	### Run _refresh_tanjangco_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_tanjangco_lock()
	### Difficulty selection calls this too, so Easy stars never color Normal boxes.
	_refresh_cleared_locations()


### _refresh_tanjangco_lock: Refreshes tanjangco lock. Follow the statements below for the exact conditions and data changes.
func _refresh_tanjangco_lock() -> void:

	# Refresh enlargement availability; the helper blocks locked locations.
	### Run _set_overlay_enabled( tanjangco_overlay, true ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_overlay_enabled(
		tanjangco_overlay,
		true
	)

	### Only run the indented branch when tanjangco_button != null. Comparisons/and/or below decide eligibility.
	if tanjangco_button != null:

		### Local variable allow_button starts as ( _is_tanjangco_unlocked() and zoom_state == ZoomState.TANJANGCO_ENLARGED and not busy ).
		var allow_button: bool = (
			_is_tanjangco_unlocked()
			and zoom_state == ZoomState.TANJANGCO_ENLARGED
			and not busy
		)

		### Run _set_button_enabled( tanjangco_button, allow_button ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_button_enabled(
			tanjangco_button,
			allow_button
		)


### _show_tanjangco_locked_message: Displays tanjangco locked message. Follow the statements below for the exact conditions and data changes.
func _show_tanjangco_locked_message() -> void:

	### Run _tanjangco_log( "Tanjangco locked! Earn at least " + str(required_canteen_stars) + " Mesa Hall star(s) on " + ProgressManager.current_dif.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_tanjangco_log(
		"Tanjangco locked! Earn at least "
		+ str(required_canteen_stars)
		+ " Mesa Hall star(s) on "
		+ ProgressManager.current_difficulty.capitalize()
		+ "."
	)


# ==================================================
# TANJANGCO - DEBUG
# ==================================================

### _tanjangco_log: Tanjangco log. Follow the statements below for the exact conditions and data changes.
### Inputs: message: String. Callers supply these values; a value after = is the fallback when omitted.
func _tanjangco_log(message: String) -> void:

	### Only run the indented branch when tanjangco_debug. Comparisons/and/or below decide eligibility.
	if tanjangco_debug:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Tanjangco] ", message ). This message alone does not change gameplay.
		print(
			"[Tanjangco] ",
			message
		)


# ==================================================
# MAP INPUT - ORIGINAL BEHAVIOR
# ==================================================

### _gui_input: Receives pointer/key input aimed at this Control. accept_event prevents the same GUI event continuing to other controls.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _gui_input(event: InputEvent) -> void:
	### Button input is handled by the buttons themselves. This callback only arms background gestures.
	if busy or scene_transition_started:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_background_drag_armed = true
			is_dragging = false
			### GUI positions are local; convert to the same canvas coordinates used by global input below.
			press_start_mouse = get_global_transform() * event.position
			drag_start_mouse = press_start_mouse
			drag_start_position = global_position
		accept_event()

### Global input observes releases outside the background, but never starts a drag for a level button.
func _input(event: InputEvent) -> void:
	if busy or scene_transition_started:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if zoom_state != ZoomState.NORMAL:
				var map_clip := get_parent() as Control
				if map_clip != null:
					### Compare viewport input in the clip local space, including any window/canvas scaling.
					var clip_point: Vector2 = map_clip.get_global_transform_with_canvas().affine_inverse() * event.position
					if not Rect2(Vector2.ZERO, map_clip.size).has_point(clip_point):
						_background_drag_armed = false
						is_dragging = false
						_restore_map()
			return
		### A button-origin gesture never arms the background, so its release stays with the button.
		if not _background_drag_armed:
			return
		var pointer: Vector2 = get_canvas_transform().affine_inverse() * event.position
		var moved := is_dragging or press_start_mouse.distance_to(pointer) >= drag_threshold
		_background_drag_armed = false
		is_dragging = false
		if not moved and zoom_state == ZoomState.NORMAL:
			_zoom_to_map()
		return
	if event is InputEventMouseMotion and _background_drag_armed:
		if (event.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			_background_drag_armed = false
			is_dragging = false
			return
		### Keep the initial normal map stationary; its click opens the existing overall zoom.
		if zoom_state == ZoomState.NORMAL:
			return
		var pointer: Vector2 = get_canvas_transform().affine_inverse() * event.position
		if not is_dragging and press_start_mouse.distance_to(pointer) >= drag_threshold:
			is_dragging = true
		if is_dragging:
			global_position = drag_start_position + pointer - drag_start_mouse


func _on_cafeteria_overlay_pressed() -> void:
	### Normal map: enter directly. Enlarged map: zoom to the location, then use its name button to enter.
	if busy or scene_transition_started:
		return
	### Direct selection on the normal map enters the unlocked level immediately.
	if zoom_state == ZoomState.NORMAL:
		_open_scene(CAFETERIA_SCENE_PATH)
	### Only the already-enlarged map uses the second, location-specific zoom.
	elif zoom_state == ZoomState.MAP_ENLARGED:
		await _zoom_to_location(cafeteria_overlay, ZoomState.CAFETERIA_ENLARGED)


func _on_canteen_overlay_pressed() -> void:
	### Normal map: enter directly. Enlarged map: zoom to the location, then use its name button to enter.
	if busy or scene_transition_started:
		return
	### Recheck progress here too: even a manual signal call must not zoom a locked location.
	if not _is_canteen_unlocked():
		return
	### Direct selection on the normal map enters the unlocked level immediately.
	if zoom_state == ZoomState.NORMAL:
		_open_scene(CANTEEN_SCENE_PATH)
	### Only the already-enlarged map uses the second, location-specific zoom.
	elif zoom_state == ZoomState.MAP_ENLARGED:
		await _zoom_to_location(canteen_overlay, ZoomState.CANTEEN_ENLARGED)


func _on_tanjangco_overlay_pressed() -> void:
	### Normal map: enter directly. Enlarged map: zoom to the location, then use its name button to enter.
	if busy or scene_transition_started:
		return
	### Recheck progress here too: even a manual signal call must not zoom a locked location.
	if not _is_tanjangco_unlocked():
		return
	### Direct selection on the normal map enters the unlocked level immediately.
	if zoom_state == ZoomState.NORMAL:
		_open_scene(tanjangco_battle_path)
	### Only the already-enlarged map uses the second, location-specific zoom.
	elif zoom_state == ZoomState.MAP_ENLARGED:
		await _zoom_to_location(tanjangco_overlay, ZoomState.TANJANGCO_ENLARGED)


func _on_cafeteria_button_pressed() -> void:

	### Only run the indented branch when busy or scene_transition_started. Comparisons/and/or below decide eligibility.
	if busy or scene_transition_started:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when zoom_state == ZoomState.CAFETERIA_ENLARGED. Comparisons/and/or below decide eligibility.
	if zoom_state == ZoomState.CAFETERIA_ENLARGED:
		### Run _open_scene(CAFETERIA_SCENE_PATH). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_open_scene(CAFETERIA_SCENE_PATH)


### _on_canteen_button_pressed: Signal/event handler for canteen button pressed. The connection (usually in _ready) decides when this runs.
func _on_canteen_button_pressed() -> void:

	### Only run the indented branch when busy or scene_transition_started. Comparisons/and/or below decide eligibility.
	if busy or scene_transition_started:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not _is_canteen_unlocked(). Comparisons/and/or below decide eligibility.
	if not _is_canteen_unlocked():
		### Run _show_canteen_locked_message(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_canteen_locked_message()
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when zoom_state == ZoomState.CANTEEN_ENLARGED. Comparisons/and/or below decide eligibility.
	if zoom_state == ZoomState.CANTEEN_ENLARGED:
		### Run _open_scene(CANTEEN_SCENE_PATH). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_open_scene(CANTEEN_SCENE_PATH)


# ==================================================
# TANJANGCO - LOCATION BUTTON
#
# Only works after the second Tanjangco zoom.
# ==================================================

### _on_tanjangco_button_pressed: Signal/event handler for tanjangco button pressed. The connection (usually in _ready) decides when this runs.
func _on_tanjangco_button_pressed() -> void:

	### Only run the indented branch when busy or scene_transition_started. Comparisons/and/or below decide eligibility.
	if busy or scene_transition_started:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not _is_tanjangco_unlocked(). Comparisons/and/or below decide eligibility.
	if not _is_tanjangco_unlocked():
		### Run _show_tanjangco_locked_message(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_tanjangco_locked_message()
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when zoom_state != ZoomState.TANJANGCO_ENLARGED. Comparisons/and/or below decide eligibility.
	if zoom_state != ZoomState.TANJANGCO_ENLARGED:
		### Stop this function now; no later statements in this call run.
		return

	### Run _tanjangco_log( "Tanjangco enlarged: opening Level 3." ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_tanjangco_log(
		"Tanjangco enlarged: opening Level 3."
	)

	### Run _open_scene(tanjangco_battle_path). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_open_scene(tanjangco_battle_path)


# ==================================================
# OPEN SCENE
# ==================================================

### _open_scene: Opens scene. Follow the statements below for the exact conditions and data changes.
### Inputs: scene_path: String. Callers supply these values; a value after = is the fallback when omitted.
func _open_scene(scene_path: String) -> void:

	### Only run the indented branch when scene_transition_started. Comparisons/and/or below decide eligibility.
	if scene_transition_started:
		### Stop this function now; no later statements in this call run.
		return

	# Preserve Canteen lock.
	### Only run the indented branch when scene_path == CANTEEN_SCENE_PATH. Comparisons/and/or below decide eligibility.
	if scene_path == CANTEEN_SCENE_PATH:

		### Only run the indented branch when not _is_canteen_unlocked(). Comparisons/and/or below decide eligibility.
		if not _is_canteen_unlocked():
			### Run _show_canteen_locked_message(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_show_canteen_locked_message()
			### Stop this function now; no later statements in this call run.
			return

	# Protect Level 3 independently.
	### Only run the indented branch when scene_path == tanjangco_battle_path. Comparisons/and/or below decide eligibility.
	if scene_path == tanjangco_battle_path:

		### Only run the indented branch when not _is_tanjangco_unlocked(). Comparisons/and/or below decide eligibility.
		if not _is_tanjangco_unlocked():
			### Run _show_tanjangco_locked_message(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_show_tanjangco_locked_message()
			### Stop this function now; no later statements in this call run.
			return

	### Write this diagnostic message to Godot Output/Debugger: print( "[Map] Attempting to open: ", scene_path ). This message alone does not change gameplay.
	print(
		"[Map] Attempting to open: ",
		scene_path
	)

	### Only run the indented branch when scene_path.is_empty(). Comparisons/and/or below decide eligibility.
	if scene_path.is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Map] Scene path is empty."). This message alone does not change gameplay.
		push_error("[Map] Scene path is empty.")
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not ResourceLoader.exists(scene_path). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(scene_path):

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Map] Scene file does not exist: " + scene_path ). This message alone does not change gameplay.
		push_error(
			"[Map] Scene file does not exist: "
			+ scene_path
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when saved_scene_tree == null. Comparisons/and/or below decide eligibility.
	if saved_scene_tree == null:

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Map] SceneTree is unavailable." ). This message alone does not change gameplay.
		push_error(
			"[Map] SceneTree is unavailable."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Set scene_transition_started to true (enabled/yes).
	scene_transition_started = true

	### Schedule saved_scene_tree.call_deferred( "change_scene_to_file", scene_path ) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	saved_scene_tree.call_deferred(
		"change_scene_to_file",
		scene_path
	)


# ==================================================
# ZOOM TO WHOLE MAP
# ==================================================

### _zoom_to_map: Zoom to map. Follow the statements below for the exact conditions and data changes.
func _zoom_to_map() -> void:

	### Only run the indented branch when busy or zoom_state != ZoomState.NORMAL. Comparisons/and/or below decide eligibility.
	if busy or zoom_state != ZoomState.NORMAL:
		### Stop this function now; no later statements in this call run.
		return

	### Set busy to true (enabled/yes).
	### A scene/map zoom starts a new interaction; discard any previous background drag gesture.
	_background_drag_armed = false
	is_dragging = false
	busy = true

	### Set pivot_offset to size / 2.0.
	pivot_offset = size / 2.0

	### Set zoom_tween to create_tween().
	zoom_tween = create_tween()

	### Animate this property toward a target over the specified duration. zoom_tween.tween_property( self, "scale", original_scale * map_zoom, zoom_duration ).set_trans( Tween.TRANS_CUBIC ).set_ease( Tween.EASE_...
	zoom_tween.tween_property(
		self,
		"scale",
		original_scale * map_zoom,
		zoom_duration
	).set_trans(
		Tween.TRANS_CUBIC
	).set_ease(
		Tween.EASE_OUT
	)

	### Pause this function until zoom_tween.finished. Other scene processing can continue; this is not a whole-game sleep.
	await zoom_tween.finished

	### Only run the indented branch when not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return

	### Set zoom_state to ZoomState.MAP_ENLARGED.
	zoom_state = ZoomState.MAP_ENLARGED

	### Run _set_all_overlays_enabled(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_overlays_enabled(true)

	### Run _refresh_canteen_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_canteen_lock()
	### Run _refresh_tanjangco_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_tanjangco_lock()

	### Set busy to false (disabled/no).
	busy = false


# ==================================================
# ZOOM TO LOCATION
# ==================================================

### _zoom_to_location: Zoom to location. Follow the statements below for the exact conditions and data changes.
### Inputs: overlay: Control, destination: ZoomState. Callers supply these values; a value after = is the fallback when omitted.
func _zoom_to_location(
	overlay: Control,
	destination: ZoomState
) -> void:

	### Only run the indented branch when overlay == null or busy. Comparisons/and/or below decide eligibility.
	if overlay == null or busy:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when destination == ZoomState.CANTEEN_ENLARGED. Comparisons/and/or below decide eligibility.
	if destination == ZoomState.CANTEEN_ENLARGED:

		### Only run the indented branch when not _is_canteen_unlocked(). Comparisons/and/or below decide eligibility.
		if not _is_canteen_unlocked():
			### Run _show_canteen_locked_message(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_show_canteen_locked_message()
			### Stop this function now; no later statements in this call run.
			return

	# ==================================================
	# TANJANGCO - ENLARGEMENT PROTECTION
	# ==================================================

	### Only run the indented branch when destination == ZoomState.TANJANGCO_ENLARGED. Comparisons/and/or below decide eligibility.
	if destination == ZoomState.TANJANGCO_ENLARGED:

		### Only run the indented branch when not _is_tanjangco_unlocked(). Comparisons/and/or below decide eligibility.
		if not _is_tanjangco_unlocked():
			### Run _show_tanjangco_locked_message(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_show_tanjangco_locked_message()
			### Stop this function now; no later statements in this call run.
			return

	### Set busy to true (enabled/yes).
	### A scene/map zoom starts a new interaction; discard any previous background drag gesture.
	_background_drag_armed = false
	is_dragging = false
	busy = true

	### Run _set_all_overlays_enabled(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_overlays_enabled(false)
	### Run _set_all_buttons_enabled(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_buttons_enabled(false)

	# Zoom around selected location's center.
	### Set pivot_offset to ( overlay.position + overlay.size / 2.0 ).
	pivot_offset = (
		overlay.position
		+ overlay.size / 2.0
	)

	### Local variable target_location_zoom starts as location_zoom.
	var target_location_zoom: float = location_zoom

	### Set zoom_tween to create_tween().
	zoom_tween = create_tween()

	### Animate this property toward a target over the specified duration. zoom_tween.tween_property( self, "scale", original_scale * map_zoom * target_location_zoom, zoom_duration ).set_trans( Tween.TRANS_CUBIC ...
	zoom_tween.tween_property(
		self,
		"scale",
		original_scale
		* map_zoom
		* target_location_zoom,
		zoom_duration
	).set_trans(
		Tween.TRANS_CUBIC
	).set_ease(
		Tween.EASE_OUT
	)

	### Pause this function until zoom_tween.finished. Other scene processing can continue; this is not a whole-game sleep.
	await zoom_tween.finished

	### Only run the indented branch when not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return

	### Set zoom_state to destination.
	zoom_state = destination

	### Only run the indented branch when destination == ZoomState.CAFETERIA_ENLARGED. Comparisons/and/or below decide eligibility.
	if destination == ZoomState.CAFETERIA_ENLARGED:

		### Run _set_button_enabled( cafeteria_button, true ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_button_enabled(
			cafeteria_button,
			true
		)

	### Otherwise, try this condition: destination == ZoomState.CANTEEN_ENLARGED. Comparisons/and/or below decide eligibility.
	elif destination == ZoomState.CANTEEN_ENLARGED:

		### Run _set_button_enabled( canteen_button, _is_canteen_unlocked() ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_button_enabled(
			canteen_button,
			_is_canteen_unlocked()
		)

	### Otherwise, try this condition: destination == ZoomState.TANJANGCO_ENLARGED. Comparisons/and/or below decide eligibility.
	elif destination == ZoomState.TANJANGCO_ENLARGED:

		### Run _set_button_enabled( tanjangco_button, _is_tanjangco_unlocked() ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_button_enabled(
			tanjangco_button,
			_is_tanjangco_unlocked()
		)

		### Run _tanjangco_log( "Second zoom completed. " + "Tanjangco button enabled." ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_tanjangco_log(
			"Second zoom completed. "
			+ "Tanjangco button enabled."
		)

	### Set busy to false (disabled/no).
	busy = false


# ==================================================
# RESTORE ORIGINAL MAP
# ==================================================

### _restore_map: Restores map. Follow the statements below for the exact conditions and data changes.
func _restore_map() -> void:

	### Only run the indented branch when busy or scene_transition_started. Comparisons/and/or below decide eligibility.
	if busy or scene_transition_started:
		### Stop this function now; no later statements in this call run.
		return

	### Set busy to true (enabled/yes).
	### A scene/map zoom starts a new interaction; discard any previous background drag gesture.
	_background_drag_armed = false
	is_dragging = false
	busy = true

	### Run _set_all_buttons_enabled(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_buttons_enabled(false)

	### Set zoom_tween to create_tween().
	zoom_tween = create_tween()
	### Run zoom_tween.set_parallel(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	zoom_tween.set_parallel(true)

	### Animate this property toward a target over the specified duration. zoom_tween.tween_property( self, "scale", original_scale, zoom_duration )
	zoom_tween.tween_property(
		self,
		"scale",
		original_scale,
		zoom_duration
	)

	### Animate this property toward a target over the specified duration. zoom_tween.tween_property( self, "position", original_position, zoom_duration )
	zoom_tween.tween_property(
		self,
		"position",
		original_position,
		zoom_duration
	)

	### Animate this property toward a target over the specified duration. zoom_tween.tween_property( self, "pivot_offset", original_pivot, zoom_duration )
	zoom_tween.tween_property(
		self,
		"pivot_offset",
		original_pivot,
		zoom_duration
	)

	### Pause this function until zoom_tween.finished. Other scene processing can continue; this is not a whole-game sleep.
	await zoom_tween.finished

	### Only run the indented branch when not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return

	### Set zoom_state to ZoomState.NORMAL.
	zoom_state = ZoomState.NORMAL

	### Run _set_all_overlays_enabled(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_all_overlays_enabled(true)

	### Run _refresh_canteen_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_canteen_lock()
	### Run _refresh_tanjangco_lock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_tanjangco_lock()

	### Set busy to false (disabled/no).
	busy = false


# ==================================================
# ENABLE / DISABLE ALL LOCATION BUTTONS
# ==================================================

### _set_all_buttons_enabled: Updates all buttons enabled. Follow the statements below for the exact conditions and data changes.
### Inputs: enabled: bool. Callers supply these values; a value after = is the fallback when omitted.
func _set_all_buttons_enabled(
	enabled: bool
) -> void:

	### Run _set_button_enabled( cafeteria_button, enabled ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_button_enabled(
		cafeteria_button,
		enabled
	)

	### Run _set_button_enabled( canteen_button, enabled and _is_canteen_unlocked() ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_button_enabled(
		canteen_button,
		enabled and _is_canteen_unlocked()
	)

	# NEW - Tanjangco button.
	### Run _set_button_enabled( tanjangco_button, enabled and _is_tanjangco_unlocked() ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_button_enabled(
		tanjangco_button,
		enabled and _is_tanjangco_unlocked()
	)


# ==================================================
# ENABLE / DISABLE ALL OVERLAYS
# ==================================================

### _set_all_overlays_enabled: Updates all overlays enabled. Follow the statements below for the exact conditions and data changes.
### Inputs: enabled: bool. Callers supply these values; a value after = is the fallback when omitted.
func _set_all_overlays_enabled(
	enabled: bool
) -> void:

	### Run _set_overlay_enabled( cafeteria_overlay, enabled ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_overlay_enabled(
		cafeteria_overlay,
		enabled
	)

	### Run _set_overlay_enabled( canteen_overlay, enabled ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_overlay_enabled(
		canteen_overlay,
		enabled
	)

	# NEW - Tanjangco overlay.
	### Run _set_overlay_enabled( tanjangco_overlay, enabled ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_overlay_enabled(
		tanjangco_overlay,
		enabled
	)


# ==================================================
# BUTTON HELPER
# ==================================================

### _set_button_enabled: Updates button enabled. Follow the statements below for the exact conditions and data changes.
### Inputs: button: Button, enabled: bool. Callers supply these values; a value after = is the fallback when omitted.
func _set_button_enabled(
	button: Button,
	enabled: bool
) -> void:

	### Only run the indented branch when button == null. Comparisons/and/or below decide eligibility.
	if button == null:
		### Stop this function now; no later statements in this call run.
		return

	### Set button.disabled to not enabled.
	button.disabled = not enabled

	### Set button.mouse_filter to ( Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE ); choose the first value when the condition is true, otherwise the second.
	button.mouse_filter = (
		Control.MOUSE_FILTER_STOP
		if enabled
		else Control.MOUSE_FILTER_IGNORE
	)


# ==================================================
# OVERLAY HELPER
# ==================================================

### _set_overlay_enabled: Updates overlay enabled. Follow the statements below for the exact conditions and data changes.
### Inputs: overlay: Control, enabled: bool. Callers supply these values; a value after = is the fallback when omitted.
func _set_overlay_enabled(overlay: Control, enabled: bool) -> void:
	if overlay == null:
		return
	### Gate enlargement by saved progress, not by the current temporary zoom/button state.
	var unlocked := true
	if overlay == canteen_overlay:
		unlocked = _is_canteen_unlocked()
	elif overlay == tanjangco_overlay:
		unlocked = _is_tanjangco_unlocked()
	if overlay is BaseButton:
		### Keep the enlargement hit area transparent when disabled instead of using Godot default grey box.
		overlay.add_theme_stylebox_override("disabled", overlay.get_theme_stylebox("normal"))
		(overlay as BaseButton).disabled = not (enabled and unlocked)
	### A locked area consumes clicks so they cannot fall through and enlarge the background map.
	### Temporarily inactive unlocked overlays ignore input, letting the zoomed name button work.
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP if (enabled or not unlocked) else Control.MOUSE_FILTER_IGNORE

### Apply completion colors without changing unlock rules, button input, positions or map zoom.
func _refresh_cleared_locations() -> void:
	### Use the same persistent level IDs as the map star display and ProgressManager.
	var buttons: Array[Button] = [cafeteria_button, canteen_button, tanjangco_button]
	### Locks belong to enlargement overlays; the named level buttons remain visible separately.
	var overlays: Array[Control] = [cafeteria_overlay, canteen_overlay, tanjangco_overlay]
	var level_ids: Array[String] = ["cafeteria_level_1", "canteen_level_2", "scene3_level_3"]
	### Availability means the location can be entered using the existing map zoom flow.
	### Do not use button.disabled: overview entry buttons are temporarily disabled until zoomed.
	var available: Array[bool] = [true, _is_canteen_unlocked(), _is_tanjangco_unlocked()]
	for index in range(buttons.size()):
		var button := buttons[index]
		if button == null:
			continue
		### Snapshot the original theme only once, before adding any completion overrides.
		if not _location_button_themes.has(button):
			var saved: Dictionary = {}
			### Remember the location caption so it can return when the lock disappears.
			saved["location_caption"] = button.text
			for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
				saved[state] = [button.get_theme_stylebox(state), button.has_theme_stylebox_override(state)]
			for key in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
				saved[key] = [button.get_theme_color(key), button.has_theme_color_override(key)]
			_location_button_themes[button] = saved
		var original: Dictionary = _location_button_themes[button]
		var cleared := ProgressManager.get_level_stars(ProgressManager.current_difficulty, level_ids[index]) >= 1
		### Use the existing enlargement Button text; no child lock Label is created or needed.
		if overlays[index] is Button:
			_present_location_lock(overlays[index] as Button, button, not cleared and not available[index])
		### Always retain the location name; the enlargement overlay positions its lock above it.
		button.text = String(original["location_caption"])
		### Completion has priority. Otherwise show available dark grey or transparent locked boxes.
		var box_color := cleared_location_color if cleared else (available_location_color if available[index] else locked_location_color)
		var text_color := cleared_location_text_color if cleared else (available_location_text_color if available[index] else locked_location_text_color)
		for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			### Copy the saved box so its rounded corners/margins stay intact in every state.
			var base: StyleBox = original[state][0]
			var style := base.duplicate() as StyleBoxFlat if base is StyleBoxFlat else StyleBoxFlat.new()
			style.bg_color = box_color
			### Make the entire locked box transparent, including any inherited border/shadow.
			if not cleared and not available[index]:
				style.border_color.a = 0.0
				style.shadow_color.a = 0.0
			button.add_theme_stylebox_override(state, style)
		for key in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			### Keep the semantic color visible in the overview too, without enabling locked input.
			button.add_theme_color_override(key, text_color)

### Keep a locked symbol in front of the name using the user's existing enlargement button.
func _present_location_lock(overlay: Button, name_button: Button, locked: bool) -> void:
	### Cache the editor's chosen symbol/font once; repeated status refreshes must not restart the pop.
	if not overlay.has_meta("map_lock_base_font"):
		overlay.set_meta("map_lock_base_font", overlay.get_theme_font_size("font_size"))
		overlay.set_meta("map_lock_caption", overlay.text if not overlay.text.is_empty() else "🔒")
	var was_locked := bool(overlay.get_meta("map_lock_shown", false))
	overlay.set_meta("map_lock_shown", locked)
	### Rendering order changes only: the scene tree, offsets, scale and button size are untouched.
	overlay.z_index = maxi(overlay.z_index, name_button.z_index + 1)
	overlay.text = String(overlay.get_meta("map_lock_caption")) if locked else ""
	if locked == was_locked:
		return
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
func _set_lock_font_size(value: float, overlay: Button) -> void:
	if is_instance_valid(overlay):
		overlay.add_theme_font_size_override("font_size", roundi(value))
