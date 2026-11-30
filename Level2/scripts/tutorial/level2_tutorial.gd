### SCRIPT PURPOSE: Introduces Level 2 food cards and category baskets and watches the practice answer.
### HOW TO EDIT: Edit tutorial settings and text on Level2Tutorial; the common guided overlay controls its appearance.
### USED BY: res://Level2/scenes/battle/battle_scene_level2_canteen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node
## Observe actual accepted classifications; preserve all existing round/scoring rules.
### Declare step_changed(step_index: int), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal step_changed(step_index: int)
### Declare tutorial_completed(skipped: bool), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal tutorial_completed(skipped: bool)
### Constant OVERLAY_SCENE = the resource loaded from "res://Shared/scenes/ui/guided_tutorial_overlay.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const OVERLAY_SCENE = preload("res://Shared/scenes/ui/guided_tutorial_overlay.tscn")
### Constant SAVE_PATH = "user://food_heroes_tutorials.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH := "user://food_heroes_tutorials.cfg"
### Constant SAVE_KEY = "level2_canteen_v1". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_KEY := "level2_canteen_v1"
### Named choices: enum Phase { FINISHED, EXPLANATION, PRACTICE, COMPLETE }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum Phase { FINISHED, EXPLANATION, PRACTICE, COMPLETE }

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
### highlight_go_glow_grow: Enable category basket highlight feedback for GO/GLOW/GROW.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var highlight_go_glow_grow: bool = true
### require_correct_sorting: Toggle require correct sorting. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var require_correct_sorting: bool = true
### allow_skip_tutorial: Toggle allow skip tutorial. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var allow_skip_tutorial: bool = true
### Inspector heading @export_group("Tutorial Messages"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial Messages")
### welcome_text: Displayed welcome text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var welcome_text: String = "Welcome to the Canteen! Your task is to sort foods into the correct nutrition categories."
### go_text: Displayed go text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var go_text: String = "GO foods give our bodies energy for studying, playing, and everyday activities!"
### glow_text: Displayed glow text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var glow_text: String = "GLOW foods help keep our bodies healthy and support normal body functions!"
### grow_text: Displayed grow text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var grow_text: String = "GROW foods help our bodies grow and repair muscles and other tissues!"
### sorting_text: Displayed sorting text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var sorting_text: String = "Look at the food provided. Drag it into the correct GO, GLOW, or GROW basket!"
### practice_text: Displayed practice text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var practice_text: String = "Now it's your turn! Sort a food correctly to complete the tutorial."
### complete_text: Displayed complete text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var complete_text: String = "Great job! Keep sorting the foods correctly to complete the challenge!"

### Runtime state battle is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var battle: Node
### Runtime state overlay is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var overlay: GuidedTutorialOverlay
### Runtime state phase starts as Phase.FINISHED. A normal var is not an Inspector setting; functions below update it during play.
var phase: Phase = Phase.FINISHED
### Runtime state current_step starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var current_step: int = -1
### Runtime state _owns_pause starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _owns_pause: bool = false
### Runtime state _round_serial starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _round_serial: int = 0

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Set battle to get_parent().
	battle = get_parent()
	### Connect this signal to its callback: battle.round_started.connect(_on_round_started). The callback runs when the event is emitted, not at connection time.
	battle.round_started.connect(_on_round_started)
	### Connect this signal to its callback: battle.answer_classified.connect(_on_answer_classified). The callback runs when the event is emitted, not at connection time.
	battle.answer_classified.connect(_on_answer_classified)
	### Connect this signal to its callback: battle.round_finished.connect(_on_round_finished). The callback runs when the event is emitted, not at connection time.
	battle.round_finished.connect(_on_round_finished)
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)

### has_completed_tutorial: Checks has completed tutorial and returns true/false; callers use the result to allow or reject the next action.
func has_completed_tutorial() -> bool:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Return config.load(SAVE_PATH)==OK and bool(config.get_value("completed",SAVE_KEY,false)) to the caller and stop this function.
	return config.load(SAVE_PATH)==OK and bool(config.get_value("completed",SAVE_KEY,false))

### _on_round_started: Signal/event handler for round started. The connection (usually in _ready) decides when this runs.
func _on_round_started() -> void:
	### Increase _round_serial by 1.
	_round_serial += 1
	### Schedule call_deferred("_begin_round",_round_serial) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_begin_round",_round_serial)

### _begin_round: Begins round. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: serial: int. Callers supply these values; a value after = is the fallback when omitted.
func _begin_round(serial: int) -> void:
	### Only run the indented branch when serial != _round_serial or not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if serial != _round_serial or not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return
	### Run _cancel(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_cancel()
	### Only run the indented branch when not enable_tutorial or (show_only_once and has_completed_tutorial()) or not battle.running. Comparisons/and/or below decide eligibility.
	if not enable_tutorial or (show_only_once and has_completed_tutorial()) or not battle.running:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not is_instance_valid(overlay). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(overlay):
		### Set overlay to a new node instance of OVERLAY_SCENE.
		overlay = OVERLAY_SCENE.instantiate() as GuidedTutorialOverlay
		### Run add_child(overlay). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		add_child(overlay)
		### Connect this signal to its callback: overlay.next_requested.connect(_on_next). The callback runs when the event is emitted, not at connection time.
		overlay.next_requested.connect(_on_next)
		### Connect this signal to its callback: overlay.skip_requested.connect(_on_skip). The callback runs when the event is emitted, not at connection time.
		overlay.skip_requested.connect(_on_skip)
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
	set_process(true)
	### Run _show_step(0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_step(0)

### _show_step: Displays step. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func _show_step(index: int) -> void:
	### Set current_step to index.
	current_step = index
	### Set phase to Phase.PRACTICE if index==5 else (Phase.COMPLETE if index==6 else Phase.EXPLANATION); choose the first value when the condition is true, otherwise the second.
	phase = Phase.PRACTICE if index==5 else (Phase.COMPLETE if index==6 else Phase.EXPLANATION)
	### Local variable texts starts as [welcome_text,go_text,glow_text,grow_text,sorting_text,practice_text,complete_text].
	var texts := [welcome_text,go_text,glow_text,grow_text,sorting_text,practice_text,complete_text]
	### Local variable interactive starts as index==5.
	var interactive := index==5
	### Run overlay.show_message("LEVEL 2 · TUTORIAL %d / 7"%(index+1),texts[index],not interactive or not require_correct_sorting,allow_skip_tutoria.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.show_message("LEVEL 2 · TUTORIAL    %d / 7"%(index+1),texts[index],not interactive or not require_correct_sorting,allow_skip_tutorial,interactive,"Continue" if index>=5 else "Next")
	### Only run the indented branch when interactive. Comparisons/and/or below decide eligibility.
	if interactive:
		### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_release_pause()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _request_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_request_pause()
	### Run _update_highlights(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_highlights()
	### Broadcast this event to connected listeners: step_changed.emit(index). Listeners may update UI, count progress or finish the run.
	step_changed.emit(index)

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Only run the indented branch when phase != Phase.FINISHED and is_instance_valid(overlay). Comparisons/and/or below decide eligibility.
	if phase != Phase.FINISHED and is_instance_valid(overlay):
		### Run _update_highlights(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_highlights()

### _screen_rect: Screen rect. Follow the statements below for the exact conditions and data changes.
### Inputs: control: Control. Callers supply these values; a value after = is the fallback when omitted.
func _screen_rect(control: Control) -> Rect2:
	### Return control.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,control.size) to the caller and stop this function.
	return control.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,control.size)

### _update_highlights: Computes the tutorial target rectangles; keep multiple targets as separate rectangles to avoid a merged highlight.
func _update_highlights() -> void:
	### Local variable rects starts as an empty ordered list.
	var rects: Array[Rect2] = []
	### Only run the indented branch when highlight_go_glow_grow. Comparisons/and/or below decide eligibility.
	if highlight_go_glow_grow:
		### Only run the indented branch when current_step in [1,2,3]. Comparisons/and/or below decide eligibility.
		if current_step in [1,2,3]:
			### Add an item to the end of this ordered list. rects.append(_screen_rect(battle.baskets.get_child(current_step-1)).grow(6))
			rects.append(_screen_rect(battle.baskets.get_child(current_step-1)).grow(6))
		### Otherwise, try this condition: current_step in [4,5]. Comparisons/and/or below decide eligibility.
		elif current_step in [4,5]:
			### Add an item to the end of this ordered list. rects.append(_screen_rect(battle.card).grow(6))
			rects.append(_screen_rect(battle.card).grow(6))
			### Repeat the indented block for basket in battle.baskets.get_children(). The loop variable changes on each pass.
			for basket in battle.baskets.get_children():
				### Add an item to the end of this ordered list. rects.append(_screen_rect(basket).grow(6))
				rects.append(_screen_rect(basket).grow(6))
	### Run overlay.update_highlights(rects). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.update_highlights(rects)

### _on_next: Signal/event handler for next. The connection (usually in _ready) decides when this runs.
func _on_next() -> void:
	### Only run the indented branch when phase == Phase.EXPLANATION. Comparisons/and/or below decide eligibility.
	if phase == Phase.EXPLANATION:
		### Run _show_step(current_step+1). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step(current_step+1)
	### Otherwise, try this condition: phase == Phase.COMPLETE or (phase==Phase.PRACTICE and not require_correct_sorting). Comparisons/and/or below decide eligibility.
	elif phase == Phase.COMPLETE or (phase==Phase.PRACTICE and not require_correct_sorting):
		### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(false)

### _on_answer_classified: Signal/event handler for answer classified. The connection (usually in _ready) decides when this runs.
### Inputs: is_correct: bool. Callers supply these values; a value after = is the fallback when omitted.
func _on_answer_classified(is_correct: bool) -> void:
	### Only run the indented branch when phase==Phase.PRACTICE and is_correct. Comparisons/and/or below decide eligibility.
	if phase==Phase.PRACTICE and is_correct:
		### Run _show_step(6). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step(6)

### _on_round_finished: Signal/event handler for round finished. The connection (usually in _ready) decides when this runs.
func _on_round_finished() -> void:
	### Schedule call_deferred("_check_round_end",_round_serial) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_check_round_end",_round_serial)

### _check_round_end: Check round end. Follow the statements below for the exact conditions and data changes.
### Inputs: serial: int. Callers supply these values; a value after = is the fallback when omitted.
func _check_round_end(serial: int) -> void:
	### Only run the indented branch when serial==_round_serial and phase!=Phase.COMPLETE and not battle.running. Comparisons/and/or below decide eligibility.
	if serial==_round_serial and phase!=Phase.COMPLETE and not battle.running:
		### Run _cancel(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_cancel()

### _on_skip: Signal/event handler for skip. The connection (usually in _ready) decides when this runs.
func _on_skip() -> void:
	### Only run the indented branch when allow_skip_tutorial and phase != Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if allow_skip_tutorial and phase != Phase.FINISHED:
		### Run _finish(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(true)

### _finish: Ends this flow and applies the branches below; arguments determine whether it is a skip, timeout or another completion case.
### Inputs: skipped: bool. Callers supply these values; a value after = is the fallback when omitted.
func _finish(skipped: bool) -> void:
	### Only run the indented branch when phase==Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if phase==Phase.FINISHED:
		### Stop this function now; no later statements in this call run.
		return
	### Run _cancel(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_cancel()
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Run config.load(SAVE_PATH). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	config.load(SAVE_PATH)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("completed",SAVE_KEY,true)
	config.set_value("completed",SAVE_KEY,true)
	### Local variable error starts as config.save(SAVE_PATH).
	var error := config.save(SAVE_PATH)
	### Only run the indented branch when error!=OK. Comparisons/and/or below decide eligibility.
	if error!=OK:
		### Write this diagnostic message to Godot Output/Debugger: push_warning("[Level2 Tutorial] Could not save completion: %s"%error). This message alone does not change gameplay.
		push_warning("[Level2 Tutorial] Could not save completion: %s"%error)
	### Broadcast this event to connected listeners: tutorial_completed.emit(skipped). Listeners may update UI, count progress or finish the run.
	tutorial_completed.emit(skipped)

### _request_pause: Request pause. Follow the statements below for the exact conditions and data changes.
func _request_pause() -> void:
	### Only run the indented branch when pause_during_explanation and not get_tree().paused. Comparisons/and/or below decide eligibility.
	if pause_during_explanation and not get_tree().paused:
		### Set get_tree().paused to true (enabled/yes).
		get_tree().paused=true
		### Set _owns_pause to true (enabled/yes).
		_owns_pause=true

### _release_pause: Releases pause. Follow the statements below for the exact conditions and data changes.
func _release_pause() -> void:
	### Only run the indented branch when _owns_pause and is_inside_tree(). Comparisons/and/or below decide eligibility.
	if _owns_pause and is_inside_tree():
		### Set get_tree().paused to false (disabled/no).
		get_tree().paused=false
	### Set _owns_pause to false (disabled/no).
	_owns_pause=false

### _cancel: Cancel. Follow the statements below for the exact conditions and data changes.
func _cancel() -> void:
	### Set phase to Phase.FINISHED.
	phase=Phase.FINISHED
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()
	### Only run the indented branch when is_instance_valid(overlay). Comparisons/and/or below decide eligibility.
	if is_instance_valid(overlay):
		### Run overlay.hide_overlay(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		overlay.hide_overlay()
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)

### _exit_tree: Runs when this node leaves the tree; release pause ownership and stop work that should not outlive this scene.
func _exit_tree() -> void:
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()
