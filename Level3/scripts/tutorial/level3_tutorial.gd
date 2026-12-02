### SCRIPT PURPOSE: Guides Level 3 selection, nutrition bars and feeding while limiting practice to one sick child.
### HOW TO EDIT: Edit Tutorial Messages and appearance/settings on Level3Tutorial. _update_highlights keeps conveyor and child highlights separate; completion releases the practice restriction.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node
## Level3-only guide over the existing rescue system; gameplay configuration is never rewritten.
### Declare step_changed(step_index: int), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal step_changed(step_index: int)
### Declare tutorial_completed(skipped: bool), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal tutorial_completed(skipped: bool)
### Constant OVERLAY_SCENE = the resource loaded from "res://Shared/scenes/ui/guided_tutorial_overlay.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const OVERLAY_SCENE = preload("res://Shared/scenes/ui/guided_tutorial_overlay.tscn")
### Constant SAVE_PATH = "user://food_heroes_tutorials.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH := "user://food_heroes_tutorials.cfg"
### Constant SAVE_KEY = "level3_nutrition_rescue_v2". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_KEY := "level3_nutrition_rescue_v2"
### Named choices: enum Phase { FINISHED, WAIT_MONSTER, EXPLANATION, PRACTICE, COMPLETE }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum Phase { FINISHED, WAIT_MONSTER, EXPLANATION, PRACTICE, COMPLETE }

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
### highlight_tutorial_targets: Enable tutorial target borders.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var highlight_tutorial_targets: bool = true
### allow_skip_tutorial: Toggle allow skip tutorial. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var allow_skip_tutorial: bool = true
### require_first_successful_cure: Toggle require first successful cure. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var require_first_successful_cure: bool = true
### Inspector heading @export_group("Tutorial Appearance"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial Appearance")
### tutorial_overlay_opacity: Tutorial shade opacity expressed as a percentage from 0 to 100.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,100.0,1.0,"suffix:%") var tutorial_overlay_opacity: float = 72.0
### tutorial_highlight_color: Color of the highlighted tutorial target border.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var tutorial_highlight_color: Color = Color(1.0, 0.82, 0.32, 1.0)
### Inspector heading @export_group("Tutorial Messages"). This organizes fields; it does not change their values or gameplay.
@export_group("Tutorial Messages")
### monster_text: Displayed monster text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var monster_text: String = "Some children are feeling sick. Let’s help them become healthy with GO, GLOW, and GROW foods!"
### bars_text: Displayed bars text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var bars_text: String = "Select a sick child to see their three nutrition bars: GO, GLOW, and GROW."
### depletion_text: Displayed depletion text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var depletion_text: String = "Bars that are not full slowly drain. A sick child leaves only when at least one bar reaches 0%.\n\nKeep feeding all three kinds of healthy food."
### conveyor_text: Displayed conveyor text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var conveyor_text: String = "The conveyor prioritizes any missing category. Look for GO, GLOW, and GROW foods."
### feeding_text: Displayed feeding text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var feeding_text: String = "Drag a food onto the sick child to fill the matching GO, GLOW, or GROW bar."
### locks_text: Displayed locks text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var locks_text: String = "A full bar stays at 100%.\n\nFill all three to make the child healthy! They may join nearby friends to play."
### spawn_limit_text: Displayed spawn limit text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var spawn_limit_text: String = "Only one sick child appears during practice.\n\nAfterwards, fewer can be on screen as you get closer to the cure goal."
### practice_text: Displayed practice text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var practice_text: String = "Your turn! Feed the sick child until all three nutrition bars are full."
### complete_text: Displayed complete text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var complete_text: String = "You helped your first child! Congratulations!\n\nNow Continue helping other sick child and let's make the school lively again."

### Runtime state battle is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var battle: Node
### Runtime state monster_container is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var monster_container: Node
### Runtime state overlay is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var overlay: GuidedTutorialOverlay
### Runtime state target is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var target: Level3NutritionMonster
### Runtime state current_step starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var current_step: int = -1
### Runtime state phase starts as Phase.FINISHED. A normal var is not an Inspector setting; functions below update it during play.
var phase: Phase = Phase.FINISHED
### Runtime state _owns_pause starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _owns_pause: bool = false
### Runtime state _escape_suspended starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _escape_suspended: bool = false
### Runtime state _saved_escape_enabled starts as true (enabled/yes). A normal var is not an Inspector setting; functions below update it during play.
var _saved_escape_enabled: bool = true
### Runtime state _practice_succeeded starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _practice_succeeded: bool = false
### Runtime state _texture_bounds starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _texture_bounds: Dictionary = {}

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Set battle to get_parent().
	battle = get_parent()
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)
	### Only run the indented branch when not enable_tutorial or (show_only_once and has_completed_tutorial()). Comparisons/and/or below decide eligibility.
	if not enable_tutorial or (show_only_once and has_completed_tutorial()):
		### Stop this function now; no later statements in this call run.
		return
	### Set monster_container to battle.get_node("MonsterContainer").
	monster_container = battle.get_node("MonsterContainer")
	### Repeat the indented block for actor in monster_container.get_children(). The loop variable changes on each pass.
	for actor in monster_container.get_children():
		### Run _watch_monster(actor). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_watch_monster(actor)
	### Connect this signal to its callback: monster_container.child_entered_tree.connect(_watch_monster). The callback runs when the event is emitted, not at connection time.
	monster_container.child_entered_tree.connect(_watch_monster)
	### Set phase to Phase.WAIT_MONSTER.
	phase = Phase.WAIT_MONSTER
	### Schedule call_deferred("_begin") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_begin")


### is_spawn_limit_active: Checks is spawn limit active and returns true/false; callers use the result to allow or reject the next action.
func is_spawn_limit_active() -> bool:
	### Return phase != Phase.FINISHED to the caller and stop this function.
	return phase != Phase.FINISHED


### has_completed_tutorial: Checks has completed tutorial and returns true/false; callers use the result to allow or reject the next action.
func has_completed_tutorial() -> bool:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Return config.load(SAVE_PATH)==OK and bool(config.get_value("completed",SAVE_KEY,false)) to the caller and stop this function.
	return config.load(SAVE_PATH)==OK and bool(config.get_value("completed",SAVE_KEY,false))

### _begin: Begins . Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _begin() -> void:
	### Only run the indented branch when battle.battle_finished. Comparisons/and/or below decide eligibility.
	if battle.battle_finished:
		### Stop this function now; no later statements in this call run.
		return
	### Set overlay to a new node instance of OVERLAY_SCENE.
	overlay = OVERLAY_SCENE.instantiate() as GuidedTutorialOverlay
	### Set overlay.dialogue_position to Vector2(320,70) (x and y coordinates).
	overlay.dialogue_position = Vector2(320,70)
	### Set overlay.dialogue_width to 440.
	overlay.dialogue_width = 440
	### Run add_child(overlay). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_child(overlay)
	### Connect this signal to its callback: overlay.next_requested.connect(_on_next). The callback runs when the event is emitted, not at connection time.
	overlay.next_requested.connect(_on_next)
	### Connect this signal to its callback: overlay.skip_requested.connect(_on_skip). The callback runs when the event is emitted, not at connection time.
	overlay.skip_requested.connect(_on_skip)
	### Set phase to Phase.WAIT_MONSTER.
	phase = Phase.WAIT_MONSTER
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
	set_process(true)
	### Run _follow_target(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_follow_target()
	### Only run the indented branch when _is_active(target). Comparisons/and/or below decide eligibility.
	if _is_active(target):
		### Run _show_step(0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step(0)

### _watch_monster: Watch monster. Follow the statements below for the exact conditions and data changes.
### Inputs: node: Node. Callers supply these values; a value after = is the fallback when omitted.
func _watch_monster(node: Node) -> void:
	### Local variable monster starts as node as Level3NutritionMonster.
	var monster := node as Level3NutritionMonster
	### Only run the indented branch when monster != null and not monster.cured.is_connected(_on_monster_cured). Comparisons/and/or below decide eligibility.
	if monster != null and not monster.cured.is_connected(_on_monster_cured):
		### Connect this signal to its callback: monster.cured.connect(_on_monster_cured). The callback runs when the event is emitted, not at connection time.
		monster.cured.connect(_on_monster_cured)

### _is_active: Checks is active and returns true/false; callers use the result to allow or reject the next action.
### Inputs: monster: Variant. Callers supply these values; a value after = is the fallback when omitted.
func _is_active(monster: Variant) -> bool:
	### Return is_instance_valid(monster) and monster is Level3NutritionMonster and not monster.is_queued_for_deletion() and monster.is_active and not m... to the caller and stop this function.
	return is_instance_valid(monster) and monster is Level3NutritionMonster and not monster.is_queued_for_deletion() and monster.is_active and not monster.is_cured

### _follow_target: Follow target. Follow the statements below for the exact conditions and data changes.
func _follow_target() -> void:
	# Let the player select any monster during practice; the real UI stays bound to it.
	### Only run the indented branch when phase==Phase.PRACTICE and _is_active(battle.selected_monster). Comparisons/and/or below decide eligibility.
	if phase==Phase.PRACTICE and _is_active(battle.selected_monster):
		### Set target to battle.selected_monster.
		target = battle.selected_monster
	### Only run the indented branch when not _is_active(target). Comparisons/and/or below decide eligibility.
	if not _is_active(target):
		### Set target to null (no object/value assigned).
		target = null
		### Repeat the indented block for actor in monster_container.get_children(). The loop variable changes on each pass.
		for actor in monster_container.get_children():
			### Only run the indented branch when actor is Level3NutritionMonster and _is_active(actor). Comparisons/and/or below decide eligibility.
			if actor is Level3NutritionMonster and _is_active(actor):
				### Set target to actor.
				target = actor
				### Leave this loop immediately, then continue after the loop.
				break
	### Only run the indented branch when _is_active(target) and battle.selected_monster != target. Comparisons/and/or below decide eligibility.
	if _is_active(target) and battle.selected_monster != target:
		### Run battle._on_monster_selected(target). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		battle._on_monster_selected(target)

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Only run the indented branch when not is_instance_valid(battle) or battle.battle_finished. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(battle) or battle.battle_finished:
		### Only run the indented branch when _practice_succeeded. Comparisons/and/or below decide eligibility.
		if _practice_succeeded:
			### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_finish(false)
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run _cancel(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_cancel()
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when phase!=Phase.COMPLETE. Comparisons/and/or below decide eligibility.
	if phase!=Phase.COMPLETE:
		### Run _follow_target(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_follow_target()
	### Only run the indented branch when phase==Phase.WAIT_MONSTER and _is_active(target). Comparisons/and/or below decide eligibility.
	if phase==Phase.WAIT_MONSTER and _is_active(target):
		### Run _show_step(0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step(0)
	### Only run the indented branch when is_instance_valid(overlay) and phase not in [Phase.FINISHED,Phase.WAIT_MONSTER]. Comparisons/and/or below decide eligibility.
	if is_instance_valid(overlay) and phase not in [Phase.FINISHED,Phase.WAIT_MONSTER]:
		### Run _update_highlights(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_highlights()

### _show_step: Displays step. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func _show_step(index: int) -> void:
	### Set current_step to index.
	current_step=index
	### Set phase to Phase.PRACTICE if index==7 else (Phase.COMPLETE if index==8 else Phase.EXPLANATION); choose the first value when the condition is true, otherwise the second.
	phase=Phase.PRACTICE if index==7 else (Phase.COMPLETE if index==8 else Phase.EXPLANATION)
	### Local variable texts starts as [monster_text,bars_text,depletion_text,conveyor_text,feeding_text,locks_text,spawn_limit_text,practice_text,complete_text].
	var texts := [monster_text,bars_text,depletion_text,conveyor_text,feeding_text,locks_text,spawn_limit_text,practice_text,complete_text]
	### Run overlay.set_visual_style(tutorial_overlay_opacity/100.0,tutorial_highlight_color). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.set_visual_style(tutorial_overlay_opacity/100.0,tutorial_highlight_color)
	### Run overlay.show_message("LEVEL 3 · TUTORIAL %d / 9"%(index+1),texts[index],index!=7 or not require_first_successful_cure,allow_skip_tutorial.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.show_message("LEVEL 3 · TUTORIAL    %d / 9"%(index+1),texts[index],index!=7 or not require_first_successful_cure,allow_skip_tutorial,index==7,"Continue" if index>=7 else "Next")
	### Only run the indented branch when index==7. Comparisons/and/or below decide eligibility.
	if index==7:
		### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_release_pause()
		### Run _restore_escape_detection(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_restore_escape_detection()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _pause_explanation(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pause_explanation()
	### Run _update_highlights(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_highlights()
	### Broadcast this event to connected listeners: step_changed.emit(index). Listeners may update UI, count progress or finish the run.
	step_changed.emit(index)

### _on_next: Signal/event handler for next. The connection (usually in _ready) decides when this runs.
func _on_next() -> void:
	### Only run the indented branch when phase==Phase.EXPLANATION. Comparisons/and/or below decide eligibility.
	if phase==Phase.EXPLANATION:
		### Run _show_step(current_step+1). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step(current_step+1)
	### Otherwise, try this condition: phase==Phase.COMPLETE or (phase==Phase.PRACTICE and not require_first_successful_cure). Comparisons/and/or below decide eligibility.
	elif phase==Phase.COMPLETE or (phase==Phase.PRACTICE and not require_first_successful_cure):
		### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(false)

### _on_monster_cured: Signal/event handler for monster cured. The connection (usually in _ready) decides when this runs.
### Inputs: monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _on_monster_cured(monster: Level3NutritionMonster) -> void:
	### Only run the indented branch when phase!=Phase.PRACTICE or not is_instance_valid(monster) or not monster.is_cured. Comparisons/and/or below decide eligibility.
	if phase!=Phase.PRACTICE or not is_instance_valid(monster) or not monster.is_cured:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when battle.battle_finished and (battle.cured_count < battle.required_cures or battle.escaped_count >= battle.maximum_escapes). Comparisons/and/or below decide eligibility.
	if battle.battle_finished and (battle.cured_count < battle.required_cures or battle.escaped_count >= battle.maximum_escapes):
		### Run _cancel(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_cancel()
		### Stop this function now; no later statements in this call run.
		return
	### Set _practice_succeeded to true (enabled/yes).
	_practice_succeeded=true
	### Set target to null (no object/value assigned).
	target=null
	# A one-cure victory is allowed to use the existing Victory transition immediately.
	### Only run the indented branch when battle.battle_finished. Comparisons/and/or below decide eligibility.
	if battle.battle_finished:
		### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(false)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _show_step(8). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_step(8)

### _pause_explanation: Pause explanation. Follow the statements below for the exact conditions and data changes.
func _pause_explanation() -> void:
	### Only run the indented branch when not pause_during_explanation. Comparisons/and/or below decide eligibility.
	if not pause_during_explanation:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not _escape_suspended. Comparisons/and/or below decide eligibility.
	if not _escape_suspended:
		### Set _saved_escape_enabled to battle.escape_zone.enable_escape_detection.
		_saved_escape_enabled=battle.escape_zone.enable_escape_detection
		### Set battle.escape_zone.enable_escape_detection to false (disabled/no).
		battle.escape_zone.enable_escape_detection=false
		### Set _escape_suspended to true (enabled/yes).
		_escape_suspended=true
	### Only run the indented branch when not get_tree().paused. Comparisons/and/or below decide eligibility.
	if not get_tree().paused:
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

### _restore_escape_detection: Restores escape detection. Follow the statements below for the exact conditions and data changes.
func _restore_escape_detection() -> void:
	### Only run the indented branch when not _escape_suspended. Comparisons/and/or below decide eligibility.
	if not _escape_suspended:
		### Stop this function now; no later statements in this call run.
		return
	### Set _escape_suspended to false (disabled/no).
	_escape_suspended=false
	### Only run the indented branch when is_instance_valid(battle) and is_instance_valid(battle.escape_zone). Comparisons/and/or below decide eligibility.
	if is_instance_valid(battle) and is_instance_valid(battle.escape_zone):
		### Set battle.escape_zone.enable_escape_detection to _saved_escape_enabled.
		battle.escape_zone.enable_escape_detection=_saved_escape_enabled
		### Only run the indented branch when _saved_escape_enabled and not battle.battle_finished and is_inside_tree(). Comparisons/and/or below decide eligibility.
		if _saved_escape_enabled and not battle.battle_finished and is_inside_tree():
			### Schedule call_deferred("_flush_escape_overlaps") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
			call_deferred("_flush_escape_overlaps")

### _flush_escape_overlaps: Flush escape overlaps. Follow the statements below for the exact conditions and data changes.
func _flush_escape_overlaps() -> void:
	### Only run the indented branch when not is_inside_tree() or get_tree().paused or not is_instance_valid(battle) or battle.battle_finished. Comparisons/and/or below decide eligibility.
	if not is_inside_tree() or get_tree().paused or not is_instance_valid(battle) or battle.battle_finished:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not battle.escape_zone.enable_escape_detection. Comparisons/and/or below decide eligibility.
	if not battle.escape_zone.enable_escape_detection:
		### Stop this function now; no later statements in this call run.
		return
	### Repeat the indented block for actor in battle.escape_zone.get_overlapping_bodies(). The loop variable changes on each pass.
	for actor in battle.escape_zone.get_overlapping_bodies():
		### Run battle.escape_zone._on_monster_body_entered(actor). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		battle.escape_zone._on_monster_body_entered(actor)

### _on_skip: Signal/event handler for skip. The connection (usually in _ready) decides when this runs.
func _on_skip() -> void:
	### Only run the indented branch when allow_skip_tutorial and phase!=Phase.FINISHED. Comparisons/and/or below decide eligibility.
	if allow_skip_tutorial and phase!=Phase.FINISHED:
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
		### Write this diagnostic message to Godot Output/Debugger: push_warning("[Level3 Tutorial] Could not save completion: %s"%error). This message alone does not change gameplay.
		push_warning("[Level3 Tutorial] Could not save completion: %s"%error)
	### Broadcast this event to connected listeners: tutorial_completed.emit(skipped). Listeners may update UI, count progress or finish the run.
	tutorial_completed.emit(skipped)

### _cancel: Cancel. Follow the statements below for the exact conditions and data changes.
func _cancel() -> void:
	### Set phase to Phase.FINISHED.
	phase=Phase.FINISHED
	### Run _release_pause(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_release_pause()
	### Run _restore_escape_detection(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_restore_escape_detection()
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
	### Run _restore_escape_detection(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_restore_escape_detection()

### _sprite_bounds: Sprite bounds. Follow the statements below for the exact conditions and data changes.
### Inputs: sprite: AnimatedSprite2D. Callers supply these values; a value after = is the fallback when omitted.
func _sprite_bounds(sprite: AnimatedSprite2D) -> Rect2:
	### Only run the indented branch when not is_instance_valid(sprite) or not sprite.is_visible_in_tree() or sprite.sprite_frames==null. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(sprite) or not sprite.is_visible_in_tree() or sprite.sprite_frames==null:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Only run the indented branch when not sprite.sprite_frames.has_animation(sprite.animation) or sprite.sprite_frames.get_frame_count(sprite.animation)<=sprite.frame. Comparisons/and/or below decide eligibility.
	if not sprite.sprite_frames.has_animation(sprite.animation) or sprite.sprite_frames.get_frame_count(sprite.animation)<=sprite.frame:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame).
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
	### Only run the indented branch when texture==null. Comparisons/and/or below decide eligibility.
	if texture==null:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Local variable dimensions starts as texture.get_size().
	var dimensions := texture.get_size()
	### Local variable corner starts as sprite.offset-(dimensions*0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second.
	var corner := sprite.offset-(dimensions*0.5 if sprite.centered else Vector2.ZERO)
	### Local variable texture_id starts as texture.get_instance_id().
	var texture_id := texture.get_instance_id()
	### Only run the indented branch when not _texture_bounds.has(texture_id). Comparisons/and/or below decide eligibility.
	if not _texture_bounds.has(texture_id):
		### Local variable image starts as texture.get_image().
		var image := texture.get_image()
		### Set _texture_bounds[texture_id] to Rect2(image.get_used_rect()) if image!=null else Rect2(Vector2.ZERO,dimensions); choose the first value when the condition is true, otherwise the second.
		_texture_bounds[texture_id]=Rect2(image.get_used_rect()) if image!=null else Rect2(Vector2.ZERO,dimensions)
	### Local variable used starts as _texture_bounds[texture_id].
	var used: Rect2 = _texture_bounds[texture_id]
	### Increase corner by used.position.
	corner+=used.position
	### Set dimensions to used.size.
	dimensions=used.size
	### Only run the indented branch when sprite.flip_h:corner.x=-(corner.x+dimensions.x). Comparisons/and/or below decide eligibility.
	if sprite.flip_h:corner.x=-(corner.x+dimensions.x)
	### Only run the indented branch when sprite.flip_v:corner.y=-(corner.y+dimensions.y). Comparisons/and/or below decide eligibility.
	if sprite.flip_v:corner.y=-(corner.y+dimensions.y)
	### Return sprite.get_global_transform_with_canvas()*Rect2(corner,dimensions) to the caller and stop this function.
	return sprite.get_global_transform_with_canvas()*Rect2(corner,dimensions)

### _monster_bounds: Monster bounds. Follow the statements below for the exact conditions and data changes.
func _monster_bounds() -> Rect2:
	### Return _sprite_bounds(target.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D).grow(10) if _is_active(target) else Rect2(); choose the first value when the condition is true, otherwise the second to the caller and stop this function.
	return _sprite_bounds(target.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D).grow(10) if _is_active(target) else Rect2()

### _bar_bounds: Bar bounds. Follow the statements below for the exact conditions and data changes.
func _bar_bounds() -> Rect2:
	### Only run the indented branch when not battle.liquid_ui.root_control.visible. Comparisons/and/or below decide eligibility.
	if not battle.liquid_ui.root_control.visible:
		### Return Rect2() to the caller and stop this function.
		return Rect2()
	### Local variable row starts as battle.liquid_ui.root_control.get_node("LiquidBars").
	var row: Control = battle.liquid_ui.root_control.get_node("LiquidBars")
	### Return (row.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,row.size)).grow(8) to the caller and stop this function.
	return (row.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,row.size)).grow(8)

### _belt_bounds: Belt bounds. Follow the statements below for the exact conditions and data changes.
func _belt_bounds() -> Rect2:
	# Keep the spotlight attached to the belt, excluding food dragged toward a child.
	### Local variable bounds starts as _sprite_bounds(battle.conveyor as AnimatedSprite2D).
	var bounds := _sprite_bounds(battle.conveyor as AnimatedSprite2D)
	### Return bounds.grow(6) if bounds.has_area() else Rect2(); choose the first value when the condition is true, otherwise the second to the caller and stop this function.
	return bounds.grow(6) if bounds.has_area() else Rect2()


### _update_highlights: Computes the tutorial target rectangles; keep multiple targets as separate rectangles to avoid a merged highlight.
func _update_highlights() -> void:
	### Local variable bounds starts as an empty ordered list.
	var bounds: Array[Rect2]=[]
	### Only run the indented branch when highlight_tutorial_targets. Comparisons/and/or below decide eligibility.
	if highlight_tutorial_targets:
		### Choose a branch by comparing current_step with the patterns below; _ is the default pattern.
		match current_step:
			### Add an item to the end of this ordered list. 0:bounds.append(_monster_bounds())
			0:bounds.append(_monster_bounds())
			### Add an item to the end of this ordered list. 1,2,5:bounds.append(_bar_bounds())
			1,2,5:bounds.append(_bar_bounds())
			### Add an item to the end of this ordered list. 3:bounds.append(_belt_bounds())
			3:bounds.append(_belt_bounds())
			### Append all items from the supplied list. 4,7:bounds.append_array([_monster_bounds(),_belt_bounds(),_bar_bounds()])
			4,7:bounds.append_array([_monster_bounds(),_belt_bounds(),_bar_bounds()])
			### Add an item to the end of this ordered list. 6:bounds.append(_monster_bounds())
			6:bounds.append(_monster_bounds())
	### Run overlay.update_highlights(bounds). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	overlay.update_highlights(bounds)
