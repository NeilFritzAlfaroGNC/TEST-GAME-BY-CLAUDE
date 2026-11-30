### SCRIPT PURPOSE: Runs the Level 1 student transformation and feeding practice with the shared tutorial style.
### HOW TO EDIT: Edit Tutorial Text, opacity/width and practice settings on Level1Tutorial. The first student heads to the nearest wall; feeding highlights the monster and belt separately.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CanvasLayer: this base supplies the node/resource behavior used by the script.
extends CanvasLayer
## Guided Level 1 onboarding. Observes existing gameplay; owns no combat or scoring state.
### Declare step_changed(step_index: int), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal step_changed(step_index: int)
### Declare tutorial_completed(skipped: bool), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal tutorial_completed(skipped: bool)

### Constant SAVE_PATH = "user://food_heroes_tutorials.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH := "user://food_heroes_tutorials.cfg"
### Constant SAVE_KEY = "level1_cafeteria_v1". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_KEY := "level1_cafeteria_v1"
### Named choices: enum Phase { WAIT_STUDENT, EXPLANATION, WAIT_TRANSFORMATION, PRACTICE, FINISHED }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum Phase { WAIT_STUDENT, EXPLANATION, WAIT_TRANSFORMATION, PRACTICE, FINISHED }

### Inspector heading @export_group("Tutorial"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial")
### enable_tutorial: Toggle enable tutorial. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_tutorial: bool = true
### show_only_once: Toggle show only once. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_only_once: bool = true
### pause_during_explanation: Freeze gameplay during explanatory tutorial steps; interactive practice releases the owned pause.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var pause_during_explanation: bool = true
### highlight_tutorial_target: Enable tutorial target borders.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var highlight_tutorial_target: bool = true
### require_first_successful_rescue: Toggle require first successful rescue. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var require_first_successful_rescue: bool = true
### allow_skip_tutorial: Toggle allow skip tutorial. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var allow_skip_tutorial: bool = true
### Inspector heading @export_group("Tutorial Presentation"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial Presentation")
### dialogue_width: Dialogue width layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(240.0,640.0,1.0) var dialogue_width: float = 440.0
### auto_fit_dialogue: Toggle auto fit dialogue. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_fit_dialogue: bool = true
### auto_place_dialogue: Toggle auto place dialogue. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_place_dialogue: bool = true
### dialogue_position: Tutorial dialogue top-left position in canvas coordinates when manual positioning applies.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var dialogue_position := Vector2(16,64)
### explanation_opacity: Shade opacity for explanation steps: 0 is transparent, 1 opaque.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,1.0,0.01) var explanation_opacity: float = 0.72
### interactive_opacity: Shade opacity during interactive practice: lower values let gameplay show more clearly.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,1.0,0.01) var interactive_opacity: float = 0.12
### Inspector heading @export_group("Tutorial Text"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial Text")
### student_appears_text: Displayed student appears text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var student_appears_text: String = "These students are buying junk food from the school cafeteria. Let's see what happens when they eat too much!"
### transformation_text: Displayed transformation text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var transformation_text: String = "Oh no! The student has turned into a monster after eating too much junk food!"
### objective_text: Displayed objective text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var objective_text: String = "Feed the monsters healthy food before the timer runs out! Careful drops help your accuracy, too."
### conveyor_text: Displayed conveyor text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var conveyor_text: String = "Look at the conveyor belt! It carries healthy foods that you can use to rescue the students."
### dragging_text: Displayed dragging text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var dragging_text: String = "Drag a healthy food from the conveyor belt and drop it onto the monster to rescue the student!"
### rescue_complete_text: Displayed rescue complete text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var rescue_complete_text: String = "Great job! Keep feeding healthy foods to the monsters and watch the time left!"

### Runtime state phase starts as Phase.WAIT_STUDENT. A normal var is not an Inspector setting; functions below update it during play.
var phase: Phase = Phase.WAIT_STUDENT
### Runtime state current_step starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var current_step: int = -1
### Runtime state target is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var target: Level1EnemyRoaming
### Runtime state _owns_pause starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _owns_pause: bool = false
### Runtime state _previously_fed starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _previously_fed: Dictionary = {}
### Runtime state _completion_recorded starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _completion_recorded: bool = false
### Runtime state battle is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var battle: Node
### Runtime state enemies is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var enemies: Node
### Runtime state food_items is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var food_items: Node
### Runtime state conveyor is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var conveyor: AnimatedSprite2D
### Runtime state ui_root is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var ui_root: Control
### Runtime state shade is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var shade: ColorRect
### Runtime state panel is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var panel: Panel
### Runtime state message_label is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var message_label: Label
### Runtime state step_label is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var step_label: Label
### Runtime state next_button is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var next_button: Button
### Runtime state skip_button is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var skip_button: Button
### Runtime state _texture_bounds starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _texture_bounds: Dictionary = {}
### Runtime state _material is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _material: ShaderMaterial

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Set layer to 1000.
	layer = 1000
	### Hide this CanvasItem; it remains in the scene tree. $TutorialOverlay.hide()
	$TutorialOverlay.hide()
	### Set battle to get_parent().get_node_or_null("Level1BattleController").
	battle = get_parent().get_node_or_null("Level1BattleController")
	### Set enemies to get_parent().get_node_or_null("Level1Enemies").
	enemies = get_parent().get_node_or_null("Level1Enemies")
	### Set food_items to get_parent().get_node_or_null("FoodItems").
	food_items = get_parent().get_node_or_null("FoodItems")
	### Set conveyor to get_parent().get_node_or_null("Conveyer Belt") as AnimatedSprite2D.
	conveyor = get_parent().get_node_or_null("Conveyer Belt") as AnimatedSprite2D
	### Only run the indented branch when not enable_tutorial or (show_only_once and has_completed_tutorial()). Comparisons/and/or below decide eligibility.
	if not enable_tutorial or (show_only_once and has_completed_tutorial()):
		### Set phase to Phase.FINISHED.
		phase = Phase.FINISHED
		### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
		set_process(false)
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when battle == null or enemies == null. Comparisons/and/or below decide eligibility.
	if battle == null or enemies == null:
		### Write this diagnostic message to Godot Output/Debugger: push_warning("[Level1 Tutorial] Gameplay nodes are missing; continuing without tutorial."). This message alone does not change gameplay.
		push_warning("[Level1 Tutorial] Gameplay nodes are missing; continuing without tutorial.")
		### Set phase to Phase.FINISHED.
		phase = Phase.FINISHED
		### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
		set_process(false)
		### Stop this function now; no later statements in this call run.
		return
	### Repeat the indented block for actor in enemies.get_children(). The loop variable changes on each pass.
	for actor in enemies.get_children():
		### Run _watch_rescue(actor). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_watch_rescue(actor)
	### Connect this signal to its callback: enemies.child_entered_tree.connect(_watch_rescue). The callback runs when the event is emitted, not at connection time.
	enemies.child_entered_tree.connect(_watch_rescue)
	### Run _build_overlay(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build_overlay()
	### Hide this CanvasItem; it remains in the scene tree. ui_root.hide()
	ui_root.hide()

### is_spawn_limit_active: Checks is spawn limit active and returns true/false; callers use the result to allow or reject the next action.
func is_spawn_limit_active() -> bool:
	### Return phase != Phase.FINISHED to the caller and stop this function.
	return phase != Phase.FINISHED


### has_completed_tutorial: Checks has completed tutorial and returns true/false; callers use the result to allow or reject the next action.
func has_completed_tutorial() -> bool:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Only run the indented branch when config.load(SAVE_PATH) != OK. Comparisons/and/or below decide eligibility.
	if config.load(SAVE_PATH) != OK:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Return bool(config.get_value("completed",SAVE_KEY,false)) to the caller and stop this function.
	return bool(config.get_value("completed",SAVE_KEY,false))

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Only run the indented branch when phase == Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if phase == Phase.FINISHED:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not is_instance_valid(battle) or battle.battle_finished or battle.game_over_triggered. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(battle) or battle.battle_finished or battle.game_over_triggered:
		### Run _cancel_for_scene_end(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_cancel_for_scene_end()
		### Stop this function now; no later statements in this call run.
		return
	### Choose a branch by comparing phase with the patterns below; _ is the default pattern.
	match phase:
		### Match this case/pattern Phase.WAIT_STUDENT, then run its indented block.
		Phase.WAIT_STUDENT:
			### Repeat the indented block for node in enemies.get_children(). The loop variable changes on each pass.
			for node in enemies.get_children():
				### Local variable student starts as node as Level1EnemyRoaming.
				var student := node as Level1EnemyRoaming
				### Only run the indented branch when student != null and student.character_state == Level1EnemyRoaming.CharacterState.STUDENT. Comparisons/and/or below decide eligibility.
				if student != null and student.character_state == Level1EnemyRoaming.CharacterState.STUDENT:
					### Set target to student.
					target = student
					### Run _direct_student_to_nearest_wall(student). Arguments supply this call inputs; see the named function definition for its detailed behavior.
					_direct_student_to_nearest_wall(student)
					### Run _show_step(0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
					_show_step(0)
					### Leave this loop immediately, then continue after the loop.
					break
		### Match this case/pattern Phase.WAIT_TRANSFORMATION, then run its indented block.
		Phase.WAIT_TRANSFORMATION:
			### Only run the indented branch when not is_instance_valid(target) or target.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
			if not is_instance_valid(target) or target.is_queued_for_deletion():
				# If the original target disappears, watch another actor without blocking gameplay.
				### Repeat the indented block for node in enemies.get_children(). The loop variable changes on each pass.
				for node in enemies.get_children():
					### Only run the indented branch when node is Level1EnemyRoaming and node.character_state in [Level1EnemyRoaming.CharacterState.STUDENT,Level1EnemyRoaming.CharacterState.MONSTER]. Comparisons/and/or below decide eligibility.
					if node is Level1EnemyRoaming and node.character_state in [Level1EnemyRoaming.CharacterState.STUDENT,Level1EnemyRoaming.CharacterState.MONSTER]:
						### Set target to node.
						target = node
						### Run _direct_student_to_nearest_wall(target). Arguments supply this call inputs; see the named function definition for its detailed behavior.
						_direct_student_to_nearest_wall(target)
						### Leave this loop immediately, then continue after the loop.
						break
			### Only run the indented branch when is_instance_valid(target) and target.character_state == Level1EnemyRoaming.CharacterState.MONSTER. Comparisons/and/or below decide eligibility.
			if is_instance_valid(target) and target.character_state == Level1EnemyRoaming.CharacterState.MONSTER:
				### Run _show_step(1). Arguments supply this call inputs; see the named function definition for its detailed behavior.
				_show_step(1)
		### Match this case/pattern Phase.PRACTICE, then run its indented block.
		Phase.PRACTICE:
			### Data/expression pass # Completion comes from rescue_finished after the poof, not a student state.. Keep its ordering/keys consistent with the code that reads it.
			pass # Completion comes from rescue_finished after the poof, not a student state.
	### Only run the indented branch when is_instance_valid(ui_root) and ui_root.visible. Comparisons/and/or below decide eligibility.
	if is_instance_valid(ui_root) and ui_root.visible:
		### Run _update_highlights(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_highlights()

### _watch_rescue: Watch rescue. Follow the statements below for the exact conditions and data changes.
### Inputs: node: Node. Callers supply these values; a value after = is the fallback when omitted.
func _watch_rescue(node: Node) -> void:
	### Local variable actor starts as node as Level1EnemyRoaming.
	var actor := node as Level1EnemyRoaming
	### Only run the indented branch when actor != null and not actor.rescue_finished.is_connected(_on_rescue_finished). Comparisons/and/or below decide eligibility.
	if actor != null and not actor.rescue_finished.is_connected(_on_rescue_finished):
		### Connect this signal to its callback: actor.rescue_finished.connect(_on_rescue_finished). The callback runs when the event is emitted, not at connection time.
		actor.rescue_finished.connect(_on_rescue_finished)

### _on_rescue_finished: Signal/event handler for rescue finished. The connection (usually in _ready) decides when this runs.
### Inputs: actor: Level1EnemyRoaming. Callers supply these values; a value after = is the fallback when omitted.
func _on_rescue_finished(actor: Level1EnemyRoaming) -> void:
	### Only run the indented branch when not is_instance_valid(battle) or battle.battle_finished or battle.game_over_triggered. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(battle) or battle.battle_finished or battle.game_over_triggered:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when phase != Phase.PRACTICE or not is_instance_valid(actor). Comparisons/and/or below decide eligibility.
	if phase != Phase.PRACTICE or not is_instance_valid(actor):
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when _previously_fed.has(actor.get_instance_id()). Comparisons/and/or below decide eligibility.
	if _previously_fed.has(actor.get_instance_id()):
		### Stop this function now; no later statements in this call run.
		return
	# The actor has vanished; the final message must not highlight a stale body.
	### Set target to null (no object/value assigned).
	target = null
	### Run _show_step(5). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_step(5)

### _show_step: Displays step. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func _show_step(index: int) -> void:
	### Set current_step to index.
	current_step = index
	### Set phase to Phase.PRACTICE if index == 4 else Phase.EXPLANATION; choose the first value when the condition is true, otherwise the second.
	phase = Phase.PRACTICE if index == 4 else Phase.EXPLANATION
	### Local variable texts starts as [student_appears_text,transformation_text,objective_text,conveyor_text,dragging_text,rescue_complete_text].
	var texts := [student_appears_text,transformation_text,objective_text,conveyor_text,dragging_text,rescue_complete_text]
	### Set message_label.text to texts[index].
	message_label.text = texts[index]
	### Set step_label.text to "LEVEL 1 · TUTORIAL %d / 6" % (index+1).
	step_label.text = "LEVEL 1 · TUTORIAL    %d / 6" % (index+1)
	### Set next_button.text to "Continue" if index in [4,5] else "Next"; choose the first value when the condition is true, otherwise the second.
	next_button.text = "Continue" if index in [4,5] else "Next"
	### Set next_button.visible to index != 4 or not require_first_successful_rescue. This controls display visibility; hidden nodes are not automatically removed.
	next_button.visible = index != 4 or not require_first_successful_rescue
	### Set skip_button.visible to allow_skip_tutorial. This controls display visibility; hidden nodes are not automatically removed.
	skip_button.visible = allow_skip_tutorial
	### Set shade.mouse_filter to Control.MOUSE_FILTER_IGNORE if index == 4 else Control.MOUSE_FILTER_STOP; choose the first value when the condition is true, otherwise the second.
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE if index == 4 else Control.MOUSE_FILTER_STOP
	### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter("dim_amount",interactive_opacity if index == 4 else explanation_opacity)
	_material.set_shader_parameter("dim_amount",interactive_opacity if index == 4 else explanation_opacity)
	### Only run the indented branch when index == 4. Comparisons/and/or below decide eligibility.
	if index == 4:
		### Empty this list/dictionary before rebuilding it. _previously_fed.clear()
		_previously_fed.clear()
		### Repeat the indented block for node in enemies.get_children(). The loop variable changes on each pass.
		for node in enemies.get_children():
			### Only run the indented branch when node is Level1EnemyRoaming and (node.get_meta("level1_being_consumed",false) or node.character_state in [Level1EnemyRoaming.CharacterStat.... Comparisons/and/or below decide eligibility.
			if node is Level1EnemyRoaming and (node.get_meta("level1_being_consumed",false) or node.character_state in [Level1EnemyRoaming.CharacterState.DEFEAT_POOF,Level1EnemyRoaming.CharacterState.RETURNED_STUDENT]):
				### Set _previously_fed[node.get_instance_id()] to true (enabled/yes).
				_previously_fed[node.get_instance_id()] = true
		### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_release_pause()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _request_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_request_pause()
	### Show this CanvasItem again. ui_root.show()
	ui_root.show()
	### Run _update_highlights(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_highlights()
	### Only run the indented branch when next_button.visible. Comparisons/and/or below decide eligibility.
	if next_button.visible:
		### Run next_button.grab_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		next_button.grab_focus()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run get_viewport().gui_release_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		get_viewport().gui_release_focus()
	### Broadcast this event to connected listeners: step_changed.emit(index). Listeners may update UI, count progress or finish the run.
	step_changed.emit(index)

### _on_next: Signal/event handler for next. The connection (usually in _ready) decides when this runs.
func _on_next() -> void:
	### Only run the indented branch when phase == Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if phase == Phase.FINISHED:
		### Stop this function now; no later statements in this call run.
		return
	### Choose a branch by comparing current_step with the patterns below; _ is the default pattern.
	match current_step:
		### Match this case/pattern 0, then run its indented block.
		0:
			### Set phase to Phase.WAIT_TRANSFORMATION.
			phase = Phase.WAIT_TRANSFORMATION
			### Hide this CanvasItem; it remains in the scene tree. ui_root.hide()
			ui_root.hide()
			### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_release_pause()
		### Match this case/pattern 1,2,3, then run its indented block.
		1,2,3:
			### Run _show_step(current_step+1). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_show_step(current_step+1)
		### Match this case/pattern 4, then run its indented block.
		4:
			### Only run the indented branch when not require_first_successful_rescue. Comparisons/and/or below decide eligibility.
			if not require_first_successful_rescue:
				### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
				_finish(false)
		### Match this case/pattern 5, then run its indented block.
		5:
			### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_finish(false)

### _on_skip: Signal/event handler for skip. The connection (usually in _ready) decides when this runs.
func _on_skip() -> void:
	### Only run the indented branch when allow_skip_tutorial and phase != Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if allow_skip_tutorial and phase != Phase.FINISHED:
		### Run _finish(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(true)

### _request_pause: Request pause. Follow the statements below for the exact conditions and data changes.
func _request_pause() -> void:
	### Only run the indented branch when pause_during_explanation and not get_tree().paused. Comparisons/and/or below decide eligibility.
	if pause_during_explanation and not get_tree().paused:
		### Set get_tree().paused to true (enabled/yes).
		get_tree().paused = true
		### Set _owns_pause to true (enabled/yes).
		_owns_pause = true

### _release_pause: Releases pause. Follow the statements below for the exact conditions and data changes.
func _release_pause() -> void:
	### Only run the indented branch when _owns_pause and is_inside_tree(). Comparisons/and/or below decide eligibility.
	if _owns_pause and is_inside_tree():
		### Set get_tree().paused to false (disabled/no).
		get_tree().paused = false
	### Set _owns_pause to false (disabled/no).
	_owns_pause = false

### _finish: Ends this flow and applies the branches below; arguments determine whether it is a skip, timeout or another completion case.
### Inputs: skipped: bool. Callers supply these values; a value after = is the fallback when omitted.
func _finish(skipped: bool) -> void:
	### Only run the indented branch when phase == Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if phase == Phase.FINISHED:
		### Stop this function now; no later statements in this call run.
		return
	### Set phase to Phase.FINISHED.
	phase = Phase.FINISHED
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()
	### Hide this CanvasItem; it remains in the scene tree. ui_root.hide()
	ui_root.hide()
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Run config.load(SAVE_PATH). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	config.load(SAVE_PATH)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("completed",SAVE_KEY,true)
	config.set_value("completed",SAVE_KEY,true)
	### Local variable error starts as config.save(SAVE_PATH).
	var error := config.save(SAVE_PATH)
	### Set _completion_recorded to error == OK.
	_completion_recorded = error == OK
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_warning("[Level1 Tutorial] Could not save completion: %s" % error). This message alone does not change gameplay.
		push_warning("[Level1 Tutorial] Could not save completion: %s" % error)
	### Broadcast this event to connected listeners: tutorial_completed.emit(skipped). Listeners may update UI, count progress or finish the run.
	tutorial_completed.emit(skipped)

### _cancel_for_scene_end: Cancel for scene end. Follow the statements below for the exact conditions and data changes.
func _cancel_for_scene_end() -> void:
	### Set phase to Phase.FINISHED.
	phase = Phase.FINISHED
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()
	### Only run the indented branch when is_instance_valid(ui_root). Comparisons/and/or below decide eligibility.
	if is_instance_valid(ui_root):
		### Hide this CanvasItem; it remains in the scene tree. ui_root.hide()
		ui_root.hide()
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)

### _exit_tree: Runs when this node leaves the tree; release pause ownership and stop work that should not outlive this scene.
func _exit_tree() -> void:
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()

### _sprite_bounds: Sprite bounds. Follow the statements below for the exact conditions and data changes.
### Inputs: sprite: AnimatedSprite2D. Callers supply these values; a value after = is the fallback when omitted.
func _sprite_bounds(sprite: AnimatedSprite2D) -> Rect2:
	### Only run the indented branch when not is_instance_valid(sprite) or not sprite.is_visible_in_tree() or sprite.sprite_frames == null. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(sprite) or not sprite.is_visible_in_tree() or sprite.sprite_frames == null:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Only run the indented branch when not sprite.sprite_frames.has_animation(sprite.animation) or sprite.sprite_frames.get_frame_count(sprite.animation) <= sprite.frame. Comparisons/and/or below decide eligibility.
	if not sprite.sprite_frames.has_animation(sprite.animation) or sprite.sprite_frames.get_frame_count(sprite.animation) <= sprite.frame:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame).
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	### Only run the indented branch when texture == null. Comparisons/and/or below decide eligibility.
	if texture == null:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Local variable dimensions starts as texture.get_size().
	var dimensions := texture.get_size()
	### Local variable corner starts as sprite.offset - (dimensions*0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second.
	var corner := sprite.offset - (dimensions*0.5 if sprite.centered else Vector2.ZERO)
	### Local variable texture_id starts as texture.get_instance_id().
	var texture_id := texture.get_instance_id()
	### Only run the indented branch when not _texture_bounds.has(texture_id). Comparisons/and/or below decide eligibility.
	if not _texture_bounds.has(texture_id):
		### Local variable image starts as texture.get_image().
		var image := texture.get_image()
		### Set _texture_bounds[texture_id] to Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,dimensions); choose the first value when the condition is true, otherwise the second.
		_texture_bounds[texture_id] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,dimensions)
	### Local variable used starts as _texture_bounds[texture_id].
	var used: Rect2 = _texture_bounds[texture_id]
	### Increase corner by used.position.
	corner += used.position
	### Set dimensions to used.size.
	dimensions = used.size
	### Only run the indented branch when sprite.flip_h. Comparisons/and/or below decide eligibility.
	if sprite.flip_h:
		### Set corner.x to -(corner.x+dimensions.x).
		corner.x = -(corner.x+dimensions.x)
	### Only run the indented branch when sprite.flip_v. Comparisons/and/or below decide eligibility.
	if sprite.flip_v:
		### Set corner.y to -(corner.y+dimensions.y).
		corner.y = -(corner.y+dimensions.y)
	### Return sprite.get_global_transform_with_canvas()*Rect2(corner,dimensions) to the caller and stop this function.
	return sprite.get_global_transform_with_canvas()*Rect2(corner,dimensions)

### _target_bounds: Target bounds. Follow the statements below for the exact conditions and data changes.
func _target_bounds() -> Rect2:
	### Only run the indented branch when not is_instance_valid(target). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(target):
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Repeat the indented block for sprite_node_name in ["StudentSprite","AnimatedSprite2D"]. The loop variable changes on each pass.
	for sprite_node_name in ["StudentSprite","AnimatedSprite2D"]:
		### Local variable bounds starts as _sprite_bounds(target.get_node_or_null(sprite_node_name) as AnimatedSprite2D).
		var bounds := _sprite_bounds(target.get_node_or_null(sprite_node_name) as AnimatedSprite2D)
		### Only run the indented branch when bounds.has_area(). Comparisons/and/or below decide eligibility.
		if bounds.has_area():
			### Return bounds.grow(12) to the caller and stop this function.
			return bounds.grow(12)
	### Return Rect2(target.get_global_transform_with_canvas().origin-Vector2(32,48),Vector2(64,96)) to the caller and stop this function.
	return Rect2(target.get_global_transform_with_canvas().origin-Vector2(32,48),Vector2(64,96))

### _belt_bounds: Belt bounds. Follow the statements below for the exact conditions and data changes.
func _belt_bounds() -> Rect2:
	# The spotlight belongs to the belt, not to a food being dragged away from it.
	### Local variable bounds starts as _sprite_bounds(conveyor).
	var bounds := _sprite_bounds(conveyor)
	### Return bounds.grow(8) if bounds.has_area() else Rect2(); choose the first value when the condition is true, otherwise the second to the caller and stop this function.
	return bounds.grow(8) if bounds.has_area() else Rect2()

### _update_highlights: Computes the tutorial target rectangles; keep multiple targets as separate rectangles to avoid a merged highlight.
func _update_highlights() -> void:
	### Local variable size starts as get_viewport().get_visible_rect().size.
	var size := get_viewport().get_visible_rect().size
	### Only run the indented branch when size.x <= 0 or size.y <= 0. Comparisons/and/or below decide eligibility.
	if size.x <= 0 or size.y <= 0:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable actor_rect starts as _target_bounds().
	var actor_rect := _target_bounds()
	### Local variable belt_rect starts as _belt_bounds().
	var belt_rect := _belt_bounds()
	### Local variable first starts as belt_rect if current_step == 3 else actor_rect; choose the first value when the condition is true, otherwise the second.
	var first := belt_rect if current_step == 3 else actor_rect
	### Local variable second starts as belt_rect if current_step == 4 else Rect2(); choose the first value when the condition is true, otherwise the second.
	var second := belt_rect if current_step == 4 else Rect2()
	### Repeat the indented block for pair in [["spot_one",first],["spot_two",second]]. The loop variable changes on each pass.
	for pair in [["spot_one",first],["spot_two",second]]:
		### Local variable rect starts as pair[1].
		var rect: Rect2 = pair[1]
		### Local variable value starts as Vector4(-2,-2,0,0).
		var value := Vector4(-2,-2,0,0)
		### Only run the indented branch when highlight_tutorial_target and rect.has_area(). Comparisons/and/or below decide eligibility.
		if highlight_tutorial_target and rect.has_area():
			### Set rect to rect.intersection(Rect2(Vector2.ZERO,size)).
			rect = rect.intersection(Rect2(Vector2.ZERO,size))
			### Set value to Vector4(rect.position.x/size.x,rect.position.y/size.y,rect.size.x/size.x,rect.size.y/size.y).
			value = Vector4(rect.position.x/size.x,rect.position.y/size.y,rect.size.x/size.x,rect.size.y/size.y)
		### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter(pair[0],value)
		_material.set_shader_parameter(pair[0],value)
	### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter("viewport_pixels",size)
	_material.set_shader_parameter("viewport_pixels",size)
	# Put dialogue on the opposite side from its target, leaving the belt unobstructed.
	### Local variable width starts as the smaller value from minf(dialogue_width,size.x-32).
	var width := minf(dialogue_width,size.x-32)
	### Set panel.size.x to width.
	panel.size.x = width
	### Only run the indented branch when auto_fit_dialogue:preload("res://Shared/scripts/ui/tutorial_dialogue_layout.gd").fit(panel). Comparisons/and/or below decide eligibility.
	if auto_fit_dialogue:preload("res://Shared/scripts/ui/tutorial_dialogue_layout.gd").fit(panel)
	### Set panel.position to Vector2(16.0 if first.get_center().x > size.x*0.5 else maxf(16.0,size.x-width-16.0),64.0) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
	panel.position = Vector2(16.0 if first.get_center().x > size.x*0.5 else maxf(16.0,size.x-width-16.0),64.0)
	### Only run the indented branch when current_step == 4. Comparisons/and/or below decide eligibility.
	if current_step == 4:
		### Set panel.position.y to 52.
		panel.position.y = 52
	### Only run the indented branch when not auto_place_dialogue:panel.position = dialogue_position. Comparisons/and/or below decide eligibility.
	if not auto_place_dialogue:panel.position = dialogue_position

### _build_overlay: Prepares overlay. Follow the statements below for the exact conditions and data changes.
func _build_overlay() -> void:
	### Set ui_root to the scene node $TutorialOverlay (% uses a scene-unique name; $ uses a node path).
	ui_root = $TutorialOverlay
	### Set shade to the scene node $TutorialOverlay/Spotlight (% uses a scene-unique name; $ uses a node path).
	shade = $TutorialOverlay/Spotlight
	### Set panel to the scene node $TutorialOverlay/TutorialDialogue (% uses a scene-unique name; $ uses a node path).
	panel = $TutorialOverlay/TutorialDialogue
	### Set step_label to the scene node $TutorialOverlay/TutorialDialogue/VBox/Label (% uses a scene-unique name; $ uses a node path).
	step_label = $TutorialOverlay/TutorialDialogue/VBox/Label
	### Set message_label to the scene node $TutorialOverlay/TutorialDialogue/VBox/Label2 (% uses a scene-unique name; $ uses a node path).
	message_label = $TutorialOverlay/TutorialDialogue/VBox/Label2
	### Set skip_button to the scene node $TutorialOverlay/TutorialDialogue/VBox/HBox/SkipTutorial (% uses a scene-unique name; $ uses a node path).
	skip_button = $TutorialOverlay/TutorialDialogue/VBox/HBox/SkipTutorial
	### Set next_button to the scene node $TutorialOverlay/TutorialDialogue/VBox/HBox/Next (% uses a scene-unique name; $ uses a node path).
	next_button = $TutorialOverlay/TutorialDialogue/VBox/HBox/Next
	### Set _material to shade.material.duplicate() as ShaderMaterial.
	_material = shade.material.duplicate() as ShaderMaterial
	### Set shade.material to _material.
	shade.material = _material
	### Connect this signal to its callback: skip_button.pressed.connect(_on_skip). The callback runs when the event is emitted, not at connection time.
	skip_button.pressed.connect(_on_skip)
	### Connect this signal to its callback: next_button.pressed.connect(_on_next). The callback runs when the event is emitted, not at connection time.
	next_button.pressed.connect(_on_next)

### _direct_student_to_nearest_wall: Direct student to nearest wall. Follow the statements below for the exact conditions and data changes.
### Inputs: student: Level1EnemyRoaming. Callers supply these values; a value after = is the fallback when omitted.
func _direct_student_to_nearest_wall(student: Level1EnemyRoaming) -> void:
	### Only run the indented branch when not is_instance_valid(student) or student.character_state != Level1EnemyRoaming.CharacterState.STUDENT. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(student) or student.character_state != Level1EnemyRoaming.CharacterState.STUDENT:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when student.has_meta("tutorial_nearest_wall"). Comparisons/and/or below decide eligibility.
	if student.has_meta("tutorial_nearest_wall"):
		### Stop this function now; no later statements in this call run.
		return
	### Local variable floors starts as get_parent().get_node_or_null("Level1Floors").
	var floors := get_parent().get_node_or_null("Level1Floors")
	### Local variable nearest_floor is declared here; its type constrains values assigned later.
	var nearest_floor: Node
	### Local variable nearest_distance starts as INF.
	var nearest_distance := INF
	### Local variable feet_y starts as student.global_position.y.
	var feet_y := student.global_position.y
	### Only run the indented branch when is_instance_valid(student.student_sprite). Comparisons/and/or below decide eligibility.
	if is_instance_valid(student.student_sprite):
		### Set feet_y to student.student_sprite.global_position.y.
		feet_y = student.student_sprite.global_position.y
	### Only run the indented branch when floors != null. Comparisons/and/or below decide eligibility.
	if floors != null:
		### Repeat the indented block for floor_node in floors.get_children(). The loop variable changes on each pass.
		for floor_node in floors.get_children():
			### Only run the indented branch when floor_node is Level1Floor and not floor_node.floor_enabled. Comparisons/and/or below decide eligibility.
			if floor_node is Level1Floor and not floor_node.floor_enabled:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable platform starts as floor_node.get_node_or_null("Platform/CollisionShape2D") as CollisionShape2D.
			var platform := floor_node.get_node_or_null("Platform/CollisionShape2D") as CollisionShape2D
			### Only run the indented branch when platform == null. Comparisons/and/or below decide eligibility.
			if platform == null:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable distance starts as absf(feet_y - platform.global_position.y).
			var distance := absf(feet_y - platform.global_position.y)
			### Only run the indented branch when distance < nearest_distance. Comparisons/and/or below decide eligibility.
			if distance < nearest_distance:
				### Set nearest_distance to distance.
				nearest_distance = distance
				### Set nearest_floor to floor_node.
				nearest_floor = floor_node
	### Local variable left_x starts as 0.0.
	var left_x := 0.0
	### Local variable right_x starts as get_viewport().get_visible_rect().size.x.
	var right_x := get_viewport().get_visible_rect().size.x
	### Only run the indented branch when nearest_floor != null. Comparisons/and/or below decide eligibility.
	if nearest_floor != null:
		### Local variable left starts as nearest_floor.get_node_or_null("LeftWall/CollisionShape2D") as CollisionShape2D.
		var left := nearest_floor.get_node_or_null("LeftWall/CollisionShape2D") as CollisionShape2D
		### Local variable right starts as nearest_floor.get_node_or_null("RightWall/CollisionShape2D") as CollisionShape2D.
		var right := nearest_floor.get_node_or_null("RightWall/CollisionShape2D") as CollisionShape2D
		### Only run the indented branch when left != null and right != null. Comparisons/and/or below decide eligibility.
		if left != null and right != null:
			### Set left_x to left.global_position.x.
			left_x = left.global_position.x
			### Set right_x to right.global_position.x.
			right_x = right.global_position.x
	### Set student.movement_direction to -1 if absf(student.global_position.x-left_x) <= absf(right_x-student.global_position.x) else 1; choose the first value when the condition is true, otherwise the second.
	student.movement_direction = -1 if absf(student.global_position.x-left_x) <= absf(right_x-student.global_position.x) else 1
	### Set student.starting_direction to student.movement_direction.
	student.starting_direction = student.movement_direction
	### Store runtime metadata on this object for another callback/system to read. student.set_meta("tutorial_nearest_wall", true)
	student.set_meta("tutorial_nearest_wall", true)
	### Run student._update_sprite_direction(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	student._update_sprite_direction()
	### Run student._fit_student_frame(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	student._fit_student_frame()
