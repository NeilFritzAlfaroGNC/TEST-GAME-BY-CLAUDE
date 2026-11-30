### SCRIPT PURPOSE: Handles a Canteen map button, checks its unlock and opens the configured Level 2 scene.
### HOW TO EDIT: Edit Canteen Scene Path in the Inspector. Unlock rules come from ProgressManager; changing the button art does not unlock a level.
### USED BY: res://Shared/scenes/level_map/level_map.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.


### Inherit Button: this base supplies the node/resource behavior used by the script.
extends Button

### canteen_scene_path: Node/scene/save path for canteen scene. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn") var canteen_scene_path: String = ""


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Only run the indented branch when not pressed.is_connected(_on_pressed). Comparisons/and/or below decide eligibility.
	if not pressed.is_connected(_on_pressed):
		### Connect this signal to its callback: pressed.connect(_on_pressed). The callback runs when the event is emitted, not at connection time.
		pressed.connect(_on_pressed)


### _on_pressed: Signal/event handler for pressed. The connection (usually in _ready) decides when this runs.
func _on_pressed() -> void:
	### Only run the indented branch when canteen_scene_path.is_empty(). Comparisons/and/or below decide eligibility.
	if canteen_scene_path.is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_error("Canteen scene path has not been assigned."). This message alone does not change gameplay.
		push_error("Canteen scene path has not been assigned.")
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not ResourceLoader.exists(canteen_scene_path). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(canteen_scene_path):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "Canteen scene not found: " + canteen_scene_path ). This message alone does not change gameplay.
		push_error(
			"Canteen scene not found: "
			+ canteen_scene_path
		)
		### Stop this function now; no later statements in this call run.
		return

	### Local variable error starts as get_tree().change_scene_to_file( canteen_scene_path ).
	var error: Error = get_tree().change_scene_to_file(
		canteen_scene_path
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "Failed to load Canteen scene. Error code: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"Failed to load Canteen scene. Error code: "
			+ str(error)
		)
