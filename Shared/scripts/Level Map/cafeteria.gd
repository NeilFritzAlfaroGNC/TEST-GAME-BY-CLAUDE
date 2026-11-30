### SCRIPT PURPOSE: Handles a Cafeteria map button and its transition into the Level 1 story.
### HOW TO EDIT: Edit the destination path in the pressed handler if the Level 1 story moves. Map zoom behavior is handled separately by map_enlargement.gd.
### USED BY: res://Shared/scenes/level_map/level_map.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Button: this base supplies the node/resource behavior used by the script.
extends Button

### Constant CAFETERIA_STORY_SCENE_PATH = "res://Level1/scenes/story/cafeteria_story_scene.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const CAFETERIA_STORY_SCENE_PATH: String = "res://Level1/scenes/story/cafeteria_story_scene.tscn"


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Connect this signal to its callback: pressed.connect(_on_pressed). The callback runs when the event is emitted, not at connection time.
	pressed.connect(_on_pressed)


### _on_pressed: Signal/event handler for pressed. The connection (usually in _ready) decides when this runs.
func _on_pressed() -> void:
	### Only run the indented branch when not ResourceLoader.exists(CAFETERIA_STORY_SCENE_PATH). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(CAFETERIA_STORY_SCENE_PATH):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "Cafeteria story scene not found: " + CAFETERIA_STORY_SCENE_PATH ). This message alone does not change gameplay.
		push_error(
			"Cafeteria story scene not found: "
			+ CAFETERIA_STORY_SCENE_PATH
		)
		### Stop this function now; no later statements in this call run.
		return

	### Local variable error starts as get_tree().change_scene_to_file( CAFETERIA_STORY_SCENE_PATH ).
	var error: Error = get_tree().change_scene_to_file(
		CAFETERIA_STORY_SCENE_PATH
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "Failed to load cafeteria story scene. Error code: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"Failed to load cafeteria story scene. Error code: "
			+ str(error)
		)
