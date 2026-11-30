### SCRIPT PURPOSE: Emits a Skip Story request and checks whether input was aimed at the skip button.
### HOW TO EDIT: Edit Button Text and Skip Enabled on the node. The story controller decides which battle scene to open after skipping.
### USED BY: res://Level3/scenes/story/story_scene_level3.tscn, res://Level2/scenes/story/canteen_story_scene.tscn, res://Level1/scenes/story/cafeteria_story_scene.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Button: this base supplies the node/resource behavior used by the script.
extends Button
### Register the type StorySkipButton so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name StorySkipButton

### Declare skip_requested, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal skip_requested

### Inspector heading @export_group("Skip Story Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Skip Story Settings")
### button_text: Displayed button text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var button_text: String = "Skip Story"
### skip_enabled: Whether the Skip Story button can request early completion.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var skip_enabled: bool = true

### Before this level has been cleared, wait this many seconds on each visit before enabling Skip.
### Select DialoguePanel/SkipStoryButton in each story scene to edit the delay in the Inspector.
@export_range(0.0,120.0,0.5,"suffix:s") var first_view_skip_delay: float = 10.0
### Optional story identity; empty uses the containing story scene path.
@export var story_id: String = ""
### Optional level save key override for a renamed/custom story. Empty maps the three standard story paths.
@export var completed_level_id: String = ""
var _story_key: String = ""
var _skip_wait_remaining: float = 0.0
var _leaving_story: bool = false


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set text to button_text.
	text = button_text
	### Set disabled to not skip_enabled.
	disabled = not skip_enabled
	### Resolve the saved story identity before enabling the first-viewing countdown.
	_initialize_first_view_delay()
	### Set focus_mode to Control.FOCUS_NONE.
	focus_mode = Control.FOCUS_NONE
	### Only run the indented branch when not pressed.is_connected(_on_skip_pressed). Comparisons/and/or below decide eligibility.
	if not pressed.is_connected(_on_skip_pressed):
		### Connect this signal to its callback: pressed.connect(_on_skip_pressed). The callback runs when the event is emitted, not at connection time.
		pressed.connect(_on_skip_pressed)

### _on_skip_pressed: Signal/event handler for skip pressed. The connection (usually in _ready) decides when this runs.
func _on_skip_pressed() -> void:
	### Only run the indented branch when not skip_enabled or disabled. Comparisons/and/or below decide eligibility.
	if not skip_enabled or disabled or _skip_wait_remaining > 0.0 or _leaving_story:
		### Stop this function now; no later statements in this call run.
		return
	### Broadcast this event to connected listeners: skip_requested.emit(). Listeners may update UI, count progress or finish the run.
	skip_requested.emit()

# Story-wide tap/hold input runs before GUI input. Reserve this button's area
# so a Skip press, hold or release cannot also advance/fast-forward the story.
### contains_pointer_event: Contains pointer event. Follow the statements below for the exact conditions and data changes.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func contains_pointer_event(event: InputEvent) -> bool:
	### Only run the indented branch when not is_visible_in_tree(). Comparisons/and/or below decide eligibility.
	if not is_visible_in_tree():
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable point is declared here; its type constrains values assigned later.
	var point: Vector2
	### Only run the indented branch when event is InputEventMouseButton. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton:
		### Set point to event.position.
		point = event.position
	### Otherwise, try this condition: event is InputEventScreenTouch. Comparisons/and/or below decide eligibility.
	elif event is InputEventScreenTouch:
		### Set point to event.position.
		point = event.position
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Return Rect2(Vector2.ZERO,size).has_point(get_global_transform_with_canvas().affine_inverse()*point) to the caller and stop this function.
	return Rect2(Vector2.ZERO,size).has_point(get_global_transform_with_canvas().affine_inverse()*point)

### Identify this story without relying on SceneTree.current_scene being assigned during child _ready.
func _initialize_first_view_delay() -> void:
	_story_key = story_id
	if _story_key.is_empty():
		var ancestor := get_parent()
		while ancestor != null:
			if not ancestor.scene_file_path.is_empty():
				_story_key = ancestor.scene_file_path
				break
			ancestor = ancestor.get_parent()
	### One star or more on this level (any difficulty) permanently allows immediate story skipping.
	_skip_wait_remaining = 0.0 if _has_cleared_level() else maxf(first_view_skip_delay, 0.0)
	_apply_skip_availability()
	set_process(_skip_wait_remaining > 0.0)

### Count only time while the story is running. This never advances or automatically skips dialogue.
func _process(delta: float) -> void:
	if _leaving_story:
		return
	_skip_wait_remaining = maxf(0.0, _skip_wait_remaining - delta)
	_apply_skip_availability()
	if _skip_wait_remaining <= 0.0:
		set_process(false)

### A short countdown fits inside the existing button without changing its layout.
func _apply_skip_availability() -> void:
	disabled = not skip_enabled or _skip_wait_remaining > 0.0 or _leaving_story
	text = "Skip in %ds" % ceili(_skip_wait_remaining) if _skip_wait_remaining > 0.0 else button_text

### Stop interaction during the story exit. Finishing the story does NOT count as beating the level.
func mark_story_finished() -> void:
	_leaving_story = true
	_skip_wait_remaining = 0.0
	set_process(false)
	_apply_skip_availability()

### If loading the next scene fails, re-enable the button instead of keeping an unusable exit latch.
func resume_after_failed_exit() -> void:
	_leaving_story = false
	_apply_skip_availability()

### Read real saved star ratings. Old story-viewing flags are deliberately ignored.
### Story content is shared across difficulties, so clearing this level on any difficulty is sufficient.
func _has_cleared_level() -> bool:
	var level_id := completed_level_id
	if level_id.is_empty():
		match _story_key.get_file():
			"cafeteria_story_scene.tscn": level_id = "cafeteria_level_1"
			"canteen_story_scene.tscn": level_id = "canteen_level_2"
			"story_scene_level3.tscn": level_id = "scene3_level_3"
	var progress := get_node_or_null("/root/ProgressManager")
	if level_id.is_empty() or progress == null:
		return false
	for difficulty in ["easy", "normal", "hard"]:
		if int(progress.call("get_level_stars", difficulty, level_id)) >= 1:
			return true
	return false
