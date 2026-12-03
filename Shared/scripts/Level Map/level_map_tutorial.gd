### SCRIPT PURPOSE: Runs the map tour using the same guided tutorial presentation as the battle tutorials.
### HOW TO EDIT: Edit Tutorial Text on the node for messages and Dialogue Width for presentation. Target selection below controls which map element is highlighted.
### USED BY: res://Shared/scenes/level_map/level_map.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node

### Constant OVERLAY_SCENE = the resource loaded from "res://Shared/scenes/ui/guided_tutorial_overlay.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const OVERLAY_SCENE := preload("res://Shared/scenes/ui/guided_tutorial_overlay.tscn")
### Constant SAVE_PATH = "user://food_heroes_tutorials.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH := "user://food_heroes_tutorials.cfg"
### Constant SAVE_KEY = "level_map_v1". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_KEY := "level_map_v1"

### enable_tutorial: Toggle enable tutorial. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_tutorial: bool = true
### show_only_once: Toggle show only once. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_only_once: bool = true
### allow_skip_tutorial: Toggle allow skip tutorial. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var allow_skip_tutorial: bool = true
### dialogue_width: Dialogue width layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(240.0, 640.0, 1.0) var dialogue_width: float = 440.0
### Inspector heading @export_group("Tutorial Text"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial Text")
### welcome_text: Displayed welcome text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var welcome_text: String = "Welcome, Food Hero! This map is where you choose your next adventure.\n\nLet's look around!"
### level_one_text: Displayed level one text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var level_one_text: String = "Start here! Cafeteria is Level 1. Select Cafeteria to enter your first mission."
### difficulty_text: Displayed difficulty text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var difficulty_text: String = "Choose Easy or Normal before starting. The arrow shows your choice.\n\nComplete Level 1 to unlock Level 2, then Level 2 to unlock Level 3 on the same difficulty.\n\nEarn at least 1 star in Level 3 on both Easy and Normal to unlock Hard.\n\nLocked choices cannot be played yet."
### description_text: Displayed description text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var description_text: String = "Not sure which difficulty to choose? Read this box! It explains the difficulty you selected."
### character_text: Displayed character text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var character_text: String = "Select your character here to open Profile, Wardrobe, Codex, and Shop.\n\nChoose a look, then Save Look to bring it back to the map!"
### finish_text: Displayed finish text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var finish_text: String = "You're ready! Start at Cafeteria and earn stars to unlock more adventures.\n\nSelect Help any time to see this tour again."

### Runtime state overlay is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var overlay: GuidedTutorialOverlay
### Runtime state current_step starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var current_step: int = -1
### Runtime state active starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var active: bool = false
### Runtime state _owns_pause starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _owns_pause: bool = false
### Runtime state _pointer is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _pointer: Line2D
### Runtime state _arrow is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _arrow: Polygon2D


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Connect this signal to its callback: get_parent().get_node("MapHelp").pressed.connect(start_tutorial). The callback runs when the event is emitted, not at connection time.
	get_parent().get_node("MapHelp").pressed.connect(start_tutorial)
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)
	### Schedule call_deferred("_start_if_needed") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_start_if_needed")


### has_completed_tutorial: Checks has completed tutorial and returns true/false; callers use the result to allow or reject the next action.
func has_completed_tutorial() -> bool:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Return config.load(SAVE_PATH) == OK and bool(config.get_value("completed", SAVE_KEY, false)) to the caller and stop this function.
	return config.load(SAVE_PATH) == OK and bool(config.get_value("completed", SAVE_KEY, false))


### _start_if_needed: Starts if needed. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _start_if_needed() -> void:
	### Pause this function until get_tree().process_frame. Other scene processing can continue; this is not a whole-game sleep.
	await get_tree().process_frame
	### Only run the indented branch when is_inside_tree() and enable_tutorial and (not show_only_once or not has_completed_tutorial()). Comparisons/and/or below decide eligibility.
	if is_inside_tree() and enable_tutorial and (not show_only_once or not has_completed_tutorial()):
		### Run start_tutorial(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		start_tutorial()


### start_tutorial: Starts tutorial. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func start_tutorial() -> void:
	### Only run the indented branch when active or not enable_tutorial or get_tree().paused. Comparisons/and/or below decide eligibility.
	if active or not enable_tutorial or get_tree().paused:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not is_instance_valid(overlay). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(overlay):
		### Set overlay to a new node instance of OVERLAY_SCENE.
		overlay = OVERLAY_SCENE.instantiate() as GuidedTutorialOverlay
		### Run add_child(overlay). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		add_child(overlay)
		### Connect this signal to its callback: overlay.next_requested.connect(_next). The callback runs when the event is emitted, not at connection time.
		overlay.next_requested.connect(_next)
		### Connect this signal to its callback: overlay.skip_requested.connect(_skip). The callback runs when the event is emitted, not at connection time.
		overlay.skip_requested.connect(_skip)
		### Set overlay.dialogue_width to dialogue_width.
		overlay.dialogue_width = dialogue_width
		### Run overlay.set_visual_style(0.72, Color(1.0, 0.82, 0.32, 1.0)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		overlay.set_visual_style(0.72, Color(1.0, 0.82, 0.32, 1.0))
		### Set _pointer to overlay.root_control.get_node("TutorialPointer").
		_pointer = overlay.root_control.get_node("TutorialPointer")
		### Set _arrow to overlay.root_control.get_node("TutorialArrow").
		_arrow = overlay.root_control.get_node("TutorialArrow")
	### Set active to true (enabled/yes).
	active = true
	### Set _owns_pause to true (enabled/yes).
	_owns_pause = true
	### Set get_tree().paused to true (enabled/yes).
	get_tree().paused = true
	### Set current_step to 0.
	current_step = 0
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
	set_process(true)
	### Run _show_step(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_step()


### _target: Target. Follow the statements below for the exact conditions and data changes.
func _target() -> Control:
	### Local variable paths starts as [ "MapClip", "MapClip/Map/cafeteria_detection", "DifficultySetting/MenuPanel/DifficultyPanel", "DifficultySetting/MenuPanel/DescriptionPa....
	var paths := [
		"MapClip",
		"MapClip/Map/cafeteria_detection",
		"DifficultySetting/MenuPanel/DifficultyPanel",
		"DifficultySetting/MenuPanel/DescriptionPanel",
		"DifficultySetting/MenuPanel/CharacterPanel/CharacterPreview",
		"MapClip/Map/cafeteria_detection"
	]
	### Return get_parent().get_node_or_null(paths[current_step]) as Control to the caller and stop this function.
	return get_parent().get_node_or_null(paths[current_step]) as Control


### _target_rect: Target rect. Follow the statements below for the exact conditions and data changes.
func _target_rect() -> Rect2:
	### Local variable control starts as _target().
	var control := _target()
	### Only run the indented branch when control == null. Comparisons/and/or below decide eligibility.
	if control == null:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Local variable bounds starts as control.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, control.size).
	var bounds := control.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, control.size)
	### Only run the indented branch when current_step in [0, 1, 5]. Comparisons/and/or below decide eligibility.
	if current_step in [0, 1, 5]:
		### Local variable clip starts as get_parent().get_node("MapClip") as Control.
		var clip := get_parent().get_node("MapClip") as Control
		### Set bounds to bounds.intersection(clip.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, clip.size)).
		bounds = bounds.intersection(clip.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, clip.size))
	### Return bounds.grow(4.0) to the caller and stop this function.
	return bounds.grow(4.0)


### _show_step: Displays step. Follow the statements below for the exact conditions and data changes.
func _show_step() -> void:
	### Local variable texts starts as [welcome_text, level_one_text, difficulty_text, description_text, character_text, finish_text].
	var texts := [welcome_text, level_one_text, difficulty_text, description_text, character_text, finish_text]
	### Run overlay.show_message("LEVEL MAP · %d / 6" % (current_step + 1), texts[current_step], true, allow_skip_tutorial, false, "Let's play!" if c.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.show_message("LEVEL MAP · %d / 6" % (current_step + 1), texts[current_step], true, allow_skip_tutorial, false, "Let's play!" if current_step == 5 else "Next")
	### Run _update_presentation(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_presentation()


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Only run the indented branch when active. Comparisons/and/or below decide eligibility.
	if active:
		### Run _update_presentation(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_presentation()


### _update_presentation: Updates presentation. Follow the statements below for the exact conditions and data changes.
func _update_presentation() -> void:
	### Local variable target starts as _target_rect().
	var target := _target_rect()
	### Local variable view starts as get_viewport().get_visible_rect().
	var view := get_viewport().get_visible_rect()
	### Local variable dialogue_on_left starts as target.get_center().x >= view.size.x * 0.5.
	var dialogue_on_left := target.get_center().x >= view.size.x * 0.5
	### Set overlay.dialogue_position to Vector2(24.0 if dialogue_on_left else view.size.x - dialogue_width - 24.0, 64.0) (x and y coordinates).
	overlay.dialogue_position = Vector2(24.0 if dialogue_on_left else view.size.x - dialogue_width - 24.0, 64.0)
	### Local variable rects starts as an empty ordered list.
	var rects: Array[Rect2] = []
	### Only run the indented branch when target.has_area(). Comparisons/and/or below decide eligibility.
	if target.has_area():
		### Add an item to the end of this ordered list. rects.append(target)
		rects.append(target)
	### Run overlay.update_highlights(rects). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.update_highlights(rects)
	### Set _pointer.visible to target.has_area() and current_step != 0. This controls display visibility; hidden nodes are not automatically removed.
	_pointer.visible = target.has_area() and current_step != 0
	### Set _arrow.visible to _pointer.visible. This controls display visibility; hidden nodes are not automatically removed.
	_arrow.visible = _pointer.visible
	### Only run the indented branch when not _pointer.visible. Comparisons/and/or below decide eligibility.
	if not _pointer.visible:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable panel_rect starts as overlay.panel.get_global_rect().
	var panel_rect := overlay.panel.get_global_rect()
	### Local variable start starts as Vector2(panel_rect.end.x + 8.0 if dialogue_on_left else panel_rect.position.x - 8.0, panel_rect.get_center().y) (x and y coordinates).
	var start := Vector2(panel_rect.end.x + 8.0 if dialogue_on_left else panel_rect.position.x - 8.0, panel_rect.get_center().y)
	### Local variable tip starts as Vector2(target.position.x - 8.0 if dialogue_on_left else target.end.x + 8.0, target.get_center().y) (x and y coordinates).
	var tip := Vector2(target.position.x - 8.0 if dialogue_on_left else target.end.x + 8.0, target.get_center().y)
	### Local variable direction starts as (tip - start).normalized().
	var direction := (tip - start).normalized()
	### Set _pointer.points to PackedVector2Array([start, tip - direction * 10.0]).
	_pointer.points = PackedVector2Array([start, tip - direction * 10.0])
	### Local variable side starts as Vector2(-direction.y, direction.x) * 7.0 (x and y coordinates).
	var side := Vector2(-direction.y, direction.x) * 7.0
	### Set _arrow.polygon to PackedVector2Array([tip, tip - direction * 16.0 + side, tip - direction * 16.0 - side]).
	_arrow.polygon = PackedVector2Array([tip, tip - direction * 16.0 + side, tip - direction * 16.0 - side])


### _next: Next. Follow the statements below for the exact conditions and data changes.
func _next() -> void:
	### Only run the indented branch when not active. Comparisons/and/or below decide eligibility.
	if not active:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when current_step == 5. Comparisons/and/or below decide eligibility.
	if current_step == 5:
		### Run _finish(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Increase current_step by 1.
		current_step += 1
		### Run _show_step(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step()


### _skip: Skip. Follow the statements below for the exact conditions and data changes.
func _skip() -> void:
	### Only run the indented branch when active and allow_skip_tutorial. Comparisons/and/or below decide eligibility.
	if active and allow_skip_tutorial:
		### Run _finish(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish()


### _finish: Ends this flow and applies the branches below; arguments determine whether it is a skip, timeout or another completion case.
func _finish() -> void:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Local variable error starts as config.load(SAVE_PATH).
	var error := config.load(SAVE_PATH)
	### Only run the indented branch when error == OK or error == ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
	if error == OK or error == ERR_FILE_NOT_FOUND:
		### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("completed", SAVE_KEY, true)
		config.set_value("completed", SAVE_KEY, true)
		### Set error to config.save(SAVE_PATH).
		error = config.save(SAVE_PATH)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("Could not save map tutorial completion: " + error_string(error)). This message alone does not change gameplay.
		push_error("Could not save map tutorial completion: " + error_string(error))
	### Set active to false (disabled/no).
	active = false
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)
	### Run overlay.hide_overlay(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.hide_overlay()
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()


### _release_pause: Releases pause. Follow the statements below for the exact conditions and data changes.
func _release_pause() -> void:
	### Only run the indented branch when _owns_pause and is_inside_tree(). Comparisons/and/or below decide eligibility.
	if _owns_pause and is_inside_tree():
		### Set get_tree().paused to false (disabled/no).
		get_tree().paused = false
	### Set _owns_pause to false (disabled/no).
	_owns_pause = false


### _exit_tree: Runs when this node leaves the tree; release pause ownership and stop work that should not outlive this scene.
func _exit_tree() -> void:
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()
