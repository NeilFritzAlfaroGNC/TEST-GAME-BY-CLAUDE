### SCRIPT PURPOSE: Presents Level 3 story pages with typewriter text, image fades, click-to-advance and hold-to-fast-forward.
### HOW TO EDIT: Edit Story Pages resources for art/text and timing exports for speed. _load_battle_scene chooses the destination when dialogue finishes or is skipped.
### USED BY: res://Level3/scenes/story/story_scene_level3.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

# Level 3 story. Independent copy of the preserved Canteen dialogue controller.


### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

# =====================================================
# CANTEEN STORY SCENE â€” LEVEL 2
# =====================================================

### Constant NEXT_SCENE = "res://Level3/scenes/battle/battle_scene_level3.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const NEXT_SCENE := "res://Level3/scenes/battle/battle_scene_level3.tscn"

### story_pages: Ordered StoryPage resources; each supplies an illustration and dialogue lines.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var story_pages: Array[StoryPage] = []

### characters_per_second: Story typewriter rate; higher values reveal dialogue faster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var characters_per_second: float = 35.0
### fade_duration: Fade duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var fade_duration: float = 0.20

# Hold settings.
### hold_delay: Hold delay timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var hold_delay: float = 0.25
### fast_forward_multiplier: Multiplier applied when holding input long enough to fast-forward the story.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var fast_forward_multiplier: float = 8.0


# =====================================================
# NODE REFERENCES
# =====================================================

### Wait until this node is ready, then store background = the scene node $Background (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var background: TextureRect = $Background
### Wait until this node is ready, then store dialogue_panel = the scene node $DialoguePanel (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var dialogue_panel: Panel = $DialoguePanel
### Wait until this node is ready, then store speaker_label = the scene node $DialoguePanel/SpeakerName (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var speaker_label: Label = $DialoguePanel/SpeakerName
### Wait until this node is ready, then store dialogue_text = the scene node $DialoguePanel/DialogueText (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var dialogue_text: RichTextLabel = $DialoguePanel/DialogueText
### Wait until this node is ready, then store skip_story_button = the scene node $DialoguePanel/SkipStoryButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var skip_story_button: StorySkipButton = $DialoguePanel/SkipStoryButton


# =====================================================
# STORY VARIABLES
# =====================================================

### Runtime state current_page starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var current_page: int = 0
### Runtime state current_dialogue starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var current_dialogue: int = 0

### Runtime state current_image_page starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var current_image_page: int = -1

### Runtime state is_typing starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var is_typing: bool = false
### Runtime state is_transitioning starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var is_transitioning: bool = false
### Runtime state _story_exit_started starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _story_exit_started: bool = false

### Runtime state typing_progress starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var typing_progress: float = 0.0

### Runtime state continue_label is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var continue_label: Label
### Runtime state page_tween is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var page_tween: Tween


# =====================================================
# HOLD VARIABLES
# =====================================================

### Runtime state is_pointer_held starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var is_pointer_held: bool = false
### Runtime state is_fast_forwarding starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var is_fast_forwarding: bool = false
### Runtime state hold_timer starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var hold_timer: float = 0.0


# =====================================================
# INITIALIZATION
# =====================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Write this diagnostic message to Godot Output/Debugger: print("CANTEEN STORY SCRIPT IS RUNNING"). This message alone does not change gameplay.
	print("CANTEEN STORY SCRIPT IS RUNNING")

	### Only run the indented branch when story_pages.is_empty(). Comparisons/and/or below decide eligibility.
	if story_pages.is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_error("Canteen Story: No story pages assigned."). This message alone does not change gameplay.
		push_error("Canteen Story: No story pages assigned.")
		### Stop this function now; no later statements in this call run.
		return

	### Repeat the indented block for page_index in range(story_pages.size()). The loop variable changes on each pass.
	for page_index in range(story_pages.size()):
		### Local variable page starts as story_pages[page_index].
		var page := story_pages[page_index]

		### Only run the indented branch when page == null. Comparisons/and/or below decide eligibility.
		if page == null:
			### Write this diagnostic message to Godot Output/Debugger: push_error("Story Page %d is empty." % (page_index + 1)). This message alone does not change gameplay.
			push_error("Story Page %d is empty." % (page_index + 1))
			### Stop this function now; no later statements in this call run.
			return

		### Only run the indented branch when page.story_image == null. Comparisons/and/or below decide eligibility.
		if page.story_image == null:
			### Write this diagnostic message to Godot Output/Debugger: push_error("Story Page %d has no image assigned." % (page_index + 1)). This message alone does not change gameplay.
			push_error("Story Page %d has no image assigned." % (page_index + 1))
			### Stop this function now; no later statements in this call run.
			return

		### Only run the indented branch when page.dialogues.is_empty(). Comparisons/and/or below decide eligibility.
		if page.dialogues.is_empty():
			### Write this diagnostic message to Godot Output/Debugger: push_error("Story Page %d has no dialogue entries." % (page_index + 1)). This message alone does not change gameplay.
			push_error("Story Page %d has no dialogue entries." % (page_index + 1))
			### Stop this function now; no later statements in this call run.
			return

		### Repeat the indented block for dialogue_index in range(page.dialogues.size()). The loop variable changes on each pass.
		for dialogue_index in range(page.dialogues.size()):
			### Local variable entry starts as page.dialogues[dialogue_index].
			var entry := page.dialogues[dialogue_index]

			### Only run the indented branch when entry == null. Comparisons/and/or below decide eligibility.
			if entry == null:
				### Write this diagnostic message to Godot Output/Debugger: push_error( "Page %d, Dialogue %d is empty." % [page_index + 1, dialogue_index + 1] ). This message alone does not change gameplay.
				push_error(
					"Page %d, Dialogue %d is empty."
					% [page_index + 1, dialogue_index + 1]
				)
				### Stop this function now; no later statements in this call run.
				return

			### Only run the indented branch when entry.speaker_name.strip_edges().is_empty(). Comparisons/and/or below decide eligibility.
			if entry.speaker_name.strip_edges().is_empty():
				### Write this diagnostic message to Godot Output/Debugger: push_error( "Missing speaker name on Page %d, Dialogue %d." % [page_index + 1, dialogue_index + 1] ). This message alone does not change gameplay.
				push_error(
					"Missing speaker name on Page %d, Dialogue %d."
					% [page_index + 1, dialogue_index + 1]
				)
				### Stop this function now; no later statements in this call run.
				return

			### Only run the indented branch when entry.dialogue_line.strip_edges().is_empty(). Comparisons/and/or below decide eligibility.
			if entry.dialogue_line.strip_edges().is_empty():
				### Write this diagnostic message to Godot Output/Debugger: push_error( "Missing dialogue line on Page %d, Dialogue %d." % [page_index + 1, dialogue_index + 1] ). This message alone does not change gameplay.
				push_error(
					"Missing dialogue line on Page %d, Dialogue %d."
					% [page_index + 1, dialogue_index + 1]
				)
				### Stop this function now; no later statements in this call run.
				return

	### Set dialogue_panel.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	dialogue_panel.visible = true
	### Set dialogue_panel.modulate to Color.WHITE.
	dialogue_panel.modulate = Color.WHITE
	### Set background.modulate to Color.WHITE.
	background.modulate = Color.WHITE

	### Set continue_label to dialogue_panel.get_node("ContinueIndicator").
	continue_label = dialogue_panel.get_node("ContinueIndicator")
	### Hide this CanvasItem; it remains in the scene tree. continue_label.hide()
	continue_label.hide()

	### Run show_dialogue(0, 0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	show_dialogue(0, 0)


# =====================================================
# PROCESS
# =====================================================

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:
	# Check whether the player is holding the screen or mouse.
	### Only run the indented branch when is_pointer_held and not is_fast_forwarding. Comparisons/and/or below decide eligibility.
	if is_pointer_held and not is_fast_forwarding:
		### Increase hold_timer by delta.
		hold_timer += delta

		### Only run the indented branch when hold_timer >= hold_delay. Comparisons/and/or below decide eligibility.
		if hold_timer >= hold_delay:
			### Run _activate_fast_forward(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_activate_fast_forward()

	### Only run the indented branch when not is_typing. Comparisons/and/or below decide eligibility.
	if not is_typing:
		### Holding after a fully revealed line must advance too; otherwise fast-forward gets stuck.
		if is_fast_forwarding and not is_transitioning:
			advance_story()
		return

	### Local variable typing_speed starts as characters_per_second.
	var typing_speed := characters_per_second

	### Only run the indented branch when is_fast_forwarding. Comparisons/and/or below decide eligibility.
	if is_fast_forwarding:
		### Multiply typing_speed using fast_forward_multiplier.
		typing_speed *= fast_forward_multiplier

	### Increase typing_progress by typing_speed * delta; delta converts a per-second rate to this frame/tick.
	typing_progress += typing_speed * delta
	### Set dialogue_text.visible_characters to int(typing_progress).
	dialogue_text.visible_characters = int(typing_progress)

	### Only run the indented branch when dialogue_text.visible_characters >= dialogue_text.get_total_character_count(). Comparisons/and/or below decide eligibility.
	if dialogue_text.visible_characters >= dialogue_text.get_total_character_count():
		### Run finish_typing(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		finish_typing()

		# Automatically advance while the player is holding.
		### Only run the indented branch when is_fast_forwarding. Comparisons/and/or below decide eligibility.
		if is_fast_forwarding:
			### Run advance_story(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			advance_story()


# =====================================================
# MOUSE, TOUCH AND KEYBOARD INPUT
# =====================================================

### _input: Receives input before GUI handling; check event type and pressed state before changing gameplay.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _input(event: InputEvent) -> void:
	### Only run the indented branch when skip_story_button.contains_pointer_event(event). Comparisons/and/or below decide eligibility.
	if skip_story_button.contains_pointer_event(event):
		### Set is_pointer_held to false (disabled/no).
		is_pointer_held = false
		### Set is_fast_forwarding to false (disabled/no).
		is_fast_forwarding = false
		### Set hold_timer to 0.0.
		hold_timer = 0.0
		### Stop this function now; no later statements in this call run.
		return
	# Always release a held pointer, even while the page illustration is fading.
	# Otherwise a release during a transition can leave fast-forward latched on.
	### Only run the indented branch when (event is InputEventScreenTouch and not event.pressed) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and.... Comparisons/and/or below decide eligibility.
	if (event is InputEventScreenTouch and not event.pressed) or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed):
		### Run _end_pointer_hold(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_end_pointer_hold()
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when is_transitioning or story_pages.is_empty(). Comparisons/and/or below decide eligibility.
	if is_transitioning or story_pages.is_empty():
		### Stop this function now; no later statements in this call run.
		return

	# Mobile touchscreen press.
	### Only run the indented branch when event is InputEventScreenTouch. Comparisons/and/or below decide eligibility.
	if event is InputEventScreenTouch:
		### Only run the indented branch when event.pressed. Comparisons/and/or below decide eligibility.
		if event.pressed:
			### Run _begin_pointer_hold(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_begin_pointer_hold()
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run _end_pointer_hold(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_end_pointer_hold()
		### Stop this function now; no later statements in this call run.
		return

	# Desktop mouse press and release.
	### Only run the indented branch when event is InputEventMouseButton. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton:
		### Only run the indented branch when event.button_index == MOUSE_BUTTON_LEFT. Comparisons/and/or below decide eligibility.
		if event.button_index == MOUSE_BUTTON_LEFT:
			### Only run the indented branch when event.pressed. Comparisons/and/or below decide eligibility.
			if event.pressed:
				### Run _begin_pointer_hold(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
				_begin_pointer_hold()
			### Fallback branch: run this only when the preceding if/elif conditions did not match.
			else:
				### Run _end_pointer_hold(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
				_end_pointer_hold()
			### Stop this function now; no later statements in this call run.
			return

	# Keyboard remains available for desktop testing.
	### Only run the indented branch when event.is_action_pressed("ui_accept"). Comparisons/and/or below decide eligibility.
	if event.is_action_pressed("ui_accept"):
		### Run advance_story(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		advance_story()


# =====================================================
# HOLD CONTROLS
# =====================================================

### _begin_pointer_hold: Begins pointer hold. Follow the statements below for the exact conditions and data changes.
func _begin_pointer_hold() -> void:
	### Only run the indented branch when is_pointer_held. Comparisons/and/or below decide eligibility.
	if is_pointer_held:
		### Stop this function now; no later statements in this call run.
		return

	### Set is_pointer_held to true (enabled/yes).
	is_pointer_held = true
	### Set is_fast_forwarding to false (disabled/no).
	is_fast_forwarding = false
	### Set hold_timer to 0.0.
	hold_timer = 0.0


### _end_pointer_hold: Ends pointer hold. Follow the statements below for the exact conditions and data changes.
func _end_pointer_hold() -> void:
	### Releasing returns to normal speed without skipping another dialogue after a long hold.
	if continue_label != null:
		continue_label.text = "TAP TO CONTINUE\nHOLD TO FAST-FORWARD"
	### Only run the indented branch when not is_pointer_held. Comparisons/and/or below decide eligibility.
	if not is_pointer_held:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable was_fast_forwarding starts as is_fast_forwarding.
	var was_fast_forwarding := is_fast_forwarding

	### Set is_pointer_held to false (disabled/no).
	is_pointer_held = false
	### Set is_fast_forwarding to false (disabled/no).
	is_fast_forwarding = false
	### Set hold_timer to 0.0.
	hold_timer = 0.0

	# A quick tap performs the normal dialogue action.
	### Only run the indented branch when not was_fast_forwarding. Comparisons/and/or below decide eligibility.
	if not was_fast_forwarding:
		### Run advance_story(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		advance_story()


### _activate_fast_forward: Activate fast forward. Follow the statements below for the exact conditions and data changes.
func _activate_fast_forward() -> void:
	### Only run the indented branch when is_fast_forwarding. Comparisons/and/or below decide eligibility.
	if is_fast_forwarding:
		### Stop this function now; no later statements in this call run.
		return

	### Set is_fast_forwarding to true (enabled/yes).
	is_fast_forwarding = true

	### Only run the indented branch when continue_label != null. Comparisons/and/or below decide eligibility.
	if continue_label != null:
		### Set continue_label.visible to false (disabled/no). This controls display visibility; hidden nodes are not automatically removed.
		continue_label.text = "FAST-FORWARDING..."
		continue_label.show()

	### Write this diagnostic message to Godot Output/Debugger: print("CANTEEN STORY FAST-FORWARD ACTIVATED"). This message alone does not change gameplay.
	print("CANTEEN STORY FAST-FORWARD ACTIVATED")


# =====================================================
# SHOW DIALOGUE
# =====================================================

### show_dialogue: Displays dialogue. Follow the statements below for the exact conditions and data changes.
### Inputs: page_index: int, dialogue_index: int. Callers supply these values; a value after = is the fallback when omitted.
func show_dialogue(page_index: int, dialogue_index: int) -> void:
	### Only run the indented branch when is_transitioning. Comparisons/and/or below decide eligibility.
	if is_transitioning:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when page_index < 0 or page_index >= story_pages.size(). Comparisons/and/or below decide eligibility.
	if page_index < 0 or page_index >= story_pages.size():
		### Stop this function now; no later statements in this call run.
		return

	### Local variable page starts as story_pages[page_index].
	var page := story_pages[page_index]

	### Only run the indented branch when dialogue_index < 0 or dialogue_index >= page.dialogues.size(). Comparisons/and/or below decide eligibility.
	if dialogue_index < 0 or dialogue_index >= page.dialogues.size():
		### Stop this function now; no later statements in this call run.
		return

	### Set current_page to page_index.
	current_page = page_index
	### Set current_dialogue to dialogue_index.
	current_dialogue = dialogue_index

	### Only run the indented branch when current_image_page == page_index. Comparisons/and/or below decide eligibility.
	if current_image_page == page_index:
		### Run _set_dialogue_content(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_dialogue_content()
		### Run _start_dialogue(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_start_dialogue()
		### Stop this function now; no later statements in this call run.
		return

	### Set is_transitioning to true (enabled/yes).
	is_transitioning = true

	### Only run the indented branch when continue_label != null. Comparisons/and/or below decide eligibility.
	if continue_label != null:
		### Set continue_label.visible to false (disabled/no). This controls display visibility; hidden nodes are not automatically removed.
		continue_label.visible = false

	### Only run the indented branch when page_tween != null and page_tween.is_running(). Comparisons/and/or below decide eligibility.
	if page_tween != null and page_tween.is_running():
		### Cancel the running tween so it no longer changes the animated properties. page_tween.kill()
		page_tween.kill()

	### Only run the indented branch when current_image_page == -1. Comparisons/and/or below decide eligibility.
	if current_image_page == -1:
		### Set background.texture to page.story_image.
		background.texture = page.story_image
		### Set current_image_page to page_index.
		current_image_page = page_index

		### Run _set_dialogue_content(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_dialogue_content()
		### Set background.modulate.a to 0.0.
		background.modulate.a = 0.0

		### Set page_tween to create_tween().
		page_tween = create_tween()

		### Animate this property toward a target over the specified duration. page_tween.tween_property( background, "modulate:a", 1.0, fade_duration )
		page_tween.tween_property(
			background,
			"modulate:a",
			1.0,
			fade_duration
		)

		### Run the callback when this tween reaches this step. page_tween.tween_callback(_start_dialogue)
		page_tween.tween_callback(_start_dialogue)
		### Stop this function now; no later statements in this call run.
		return

	### Set page_tween to create_tween().
	page_tween = create_tween()

	### Animate this property toward a target over the specified duration. page_tween.tween_property( background, "modulate:a", 0.0, fade_duration )
	page_tween.tween_property(
		background,
		"modulate:a",
		0.0,
		fade_duration
	)

	### Run the callback when this tween reaches this step. page_tween.tween_callback(func(): background.texture = page.story_image current_image_page = page_index _set_dialogue_content() )
	page_tween.tween_callback(func():
		background.texture = page.story_image
		current_image_page = page_index
		_set_dialogue_content()
	)

	### Animate this property toward a target over the specified duration. page_tween.tween_property( background, "modulate:a", 1.0, fade_duration )
	page_tween.tween_property(
		background,
		"modulate:a",
		1.0,
		fade_duration
	)

	### Run the callback when this tween reaches this step. page_tween.tween_callback(_start_dialogue)
	page_tween.tween_callback(_start_dialogue)


# =====================================================
# SET SPEAKER AND DIALOGUE CONTENT
# =====================================================

### _set_dialogue_content: Updates dialogue content. Follow the statements below for the exact conditions and data changes.
func _set_dialogue_content() -> void:
	### Local variable entry starts as story_pages[current_page].dialogues[current_dialogue].
	var entry := story_pages[current_page].dialogues[current_dialogue]

	### Set speaker_label.text to entry.speaker_name.
	speaker_label.text = entry.speaker_name

	### Empty this list/dictionary before rebuilding it. dialogue_text.clear()
	dialogue_text.clear()
	### Run dialogue_text.append_text(entry.dialogue_line). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	dialogue_text.append_text(entry.dialogue_line)

	### Set dialogue_text.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	dialogue_text.visible = true
	### Set dialogue_text.modulate to Color.WHITE.
	dialogue_text.modulate = Color.WHITE
	### Set dialogue_text.visible_characters to 0.
	dialogue_text.visible_characters = 0

	### Set speaker_label.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	speaker_label.visible = true
	### Set speaker_label.modulate to Color.WHITE.
	speaker_label.modulate = Color.WHITE

	### Set dialogue_panel.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	dialogue_panel.visible = true
	### Set dialogue_panel.modulate to Color.WHITE.
	dialogue_panel.modulate = Color.WHITE

	### Set typing_progress to 0.0.
	typing_progress = 0.0


# =====================================================
# START DIALOGUE
# =====================================================

### _start_dialogue: Starts dialogue. Follow the statements below for the exact conditions and data changes.
func _start_dialogue() -> void:
	### ContinueIndicator is an editable label in this story's DialoguePanel.
	if continue_label != null:
		continue_label.text = "FAST-FORWARDING..." if is_fast_forwarding else "TAP TO CONTINUE\nHOLD TO FAST-FORWARD"
		continue_label.show()
	### Set is_typing to true (enabled/yes).
	is_typing = true
	### Set is_transitioning to false (disabled/no).
	is_transitioning = false

	### Write this diagnostic message to Godot Output/Debugger: print("Page: ", current_page + 1). This message alone does not change gameplay.
	print("Page: ", current_page + 1)
	### Write this diagnostic message to Godot Output/Debugger: print("Dialogue: ", current_dialogue + 1). This message alone does not change gameplay.
	print("Dialogue: ", current_dialogue + 1)
	### Write this diagnostic message to Godot Output/Debugger: print("Speaker: ", speaker_label.text). This message alone does not change gameplay.
	print("Speaker: ", speaker_label.text)
	### Write this diagnostic message to Godot Output/Debugger: print("Dialogue: ", dialogue_text.get_parsed_text()). This message alone does not change gameplay.
	print("Dialogue: ", dialogue_text.get_parsed_text())


# =====================================================
# FINISH TYPING
# =====================================================

### finish_typing: Finishes typing. Follow the statements below for the exact conditions and data changes.
func finish_typing() -> void:
	### Set dialogue_text.visible_characters to -1.
	dialogue_text.visible_characters = -1
	### Set is_typing to false (disabled/no).
	is_typing = false

	### Only run the indented branch when continue_label != null. Comparisons/and/or below decide eligibility.
	if continue_label != null:
		### Set continue_label.visible to not is_fast_forwarding. This controls display visibility; hidden nodes are not automatically removed.
		continue_label.visible = true


# =====================================================
# ADVANCE STORY
# =====================================================

### advance_story: Advance story. Follow the statements below for the exact conditions and data changes.
func advance_story() -> void:
	### Only run the indented branch when is_transitioning or story_pages.is_empty(). Comparisons/and/or below decide eligibility.
	if is_transitioning or story_pages.is_empty():
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when is_typing. Comparisons/and/or below decide eligibility.
	if is_typing:
		### Run finish_typing(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		finish_typing()
		### Stop this function now; no later statements in this call run.
		return

	### Local variable page starts as story_pages[current_page].
	var page := story_pages[current_page]

	### Only run the indented branch when current_dialogue < page.dialogues.size() - 1. Comparisons/and/or below decide eligibility.
	if current_dialogue < page.dialogues.size() - 1:
		### Run show_dialogue(current_page, current_dialogue + 1). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		show_dialogue(current_page, current_dialogue + 1)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when current_page < story_pages.size() - 1. Comparisons/and/or below decide eligibility.
	if current_page < story_pages.size() - 1:
		### Run show_dialogue(current_page + 1, 0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		show_dialogue(current_page + 1, 0)
		### Stop this function now; no later statements in this call run.
		return

	### Run _finish_story(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_finish_story()


# =====================================================
# FINISH STORY
# =====================================================

### _finish_story: Finishes story. Follow the statements below for the exact conditions and data changes.
func _finish_story() -> void:
	### Only run the indented branch when _story_exit_started. Comparisons/and/or below decide eligibility.
	if _story_exit_started:
		### Stop this function now; no later statements in this call run.
		return
	### Set _story_exit_started to true (enabled/yes).
	_story_exit_started = true
	### Set skip_story_button.disabled to true (enabled/yes).
	skip_story_button.disabled = true
	### Stop the first-view delay and remember natural completion/confirmed skipping.
	skip_story_button.mark_story_finished()
	### Set is_pointer_held to false (disabled/no).
	is_pointer_held = false
	### Set is_fast_forwarding to false (disabled/no).
	is_fast_forwarding = false
	### Set hold_timer to 0.0.
	hold_timer = 0.0

	### Set is_transitioning to true (enabled/yes).
	is_transitioning = true
	### Set is_typing to false (disabled/no).
	is_typing = false

	### Only run the indented branch when continue_label != null. Comparisons/and/or below decide eligibility.
	if continue_label != null:
		### Set continue_label.visible to false (disabled/no). This controls display visibility; hidden nodes are not automatically removed.
		continue_label.visible = false

	### Only run the indented branch when page_tween != null and page_tween.is_running(). Comparisons/and/or below decide eligibility.
	if page_tween != null and page_tween.is_running():
		### Cancel the running tween so it no longer changes the animated properties. page_tween.kill()
		page_tween.kill()

	### Set page_tween to create_tween().
	page_tween = create_tween()

	### Animate this property toward a target over the specified duration. page_tween.tween_property( background, "modulate:a", 0.0, fade_duration )
	page_tween.tween_property(
		background,
		"modulate:a",
		0.0,
		fade_duration
	)

	### Run the callback when this tween reaches this step. page_tween.tween_callback(_load_battle_scene)
	page_tween.tween_callback(_load_battle_scene)


# =====================================================
# LOAD CANTEEN BATTLE â€” LEVEL 2
# =====================================================

### _load_battle_scene: Loads battle scene. Follow the statements below for the exact conditions and data changes.
func _load_battle_scene() -> void:
	### Only run the indented branch when not ResourceLoader.exists(NEXT_SCENE). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(NEXT_SCENE):
		### Set is_transitioning to false (disabled/no).
		is_transitioning = false
		### Set _story_exit_started to false (disabled/no).
		_story_exit_started = false
		### Set skip_story_button.disabled to not skip_story_button.skip_enabled.
		skip_story_button.resume_after_failed_exit()
		### Write this diagnostic message to Godot Output/Debugger: push_error( "Canteen battle scene not found: " + NEXT_SCENE ). This message alone does not change gameplay.
		push_error(
			"Canteen battle scene not found: " + NEXT_SCENE
		)
		### Stop this function now; no later statements in this call run.
		return

	### Write this diagnostic message to Godot Output/Debugger: print("[Canteen Story] Opening Canteen battle."). This message alone does not change gameplay.
	print("[Canteen Story] Opening Canteen battle.")
	### Write this diagnostic message to Godot Output/Debugger: print("[Canteen Story] Battle path: ", NEXT_SCENE). This message alone does not change gameplay.
	print("[Canteen Story] Battle path: ", NEXT_SCENE)

	### Local variable error starts as get_tree().change_scene_to_file( NEXT_SCENE ).
	var error: Error = get_tree().change_scene_to_file(
		NEXT_SCENE
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set is_transitioning to false (disabled/no).
		is_transitioning = false
		### Set _story_exit_started to false (disabled/no).
		_story_exit_started = false
		### Set skip_story_button.disabled to not skip_story_button.skip_enabled.
		skip_story_button.resume_after_failed_exit()

		### Write this diagnostic message to Godot Output/Debugger: push_error( "Could not load Canteen battle scene. Error: %s" % error ). This message alone does not change gameplay.
		push_error(
			"Could not load Canteen battle scene. Error: %s"
			% error
		)

### Losing focus cancels a hold so switching apps cannot keep the story fast-forwarding.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		is_pointer_held = false
		is_fast_forwarding = false
		hold_timer = 0.0
		if is_instance_valid(continue_label):
			continue_label.text = "TAP TO CONTINUE\nHOLD TO FAST-FORWARD"
