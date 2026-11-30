### SCRIPT PURPOSE: Pauses gameplay and connects Continue and Map, restoring pause state when closed.
### HOW TO EDIT: Edit Shared/scenes/ui/pause_menu.tscn for appearance; _continue resumes and _return_to_map chooses the map scene.
### USED BY: res://Shared/scenes/ui/pause.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### Constant LEVEL_MAP = "res://Shared/scenes/level_map/level_map.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_MAP := "res://Shared/scenes/level_map/level_map.tscn"

### Wait until this node is ready, then store continue_button = the scene node $Background/CenterContainer/VBoxContainer/ContinueButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var continue_button: Button = $Background/CenterContainer/VBoxContainer/ContinueButton
### Wait until this node is ready, then store map_button = the scene node $Background/CenterContainer/VBoxContainer/MainMenuButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var map_button: Button = $Background/CenterContainer/VBoxContainer/MainMenuButton


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Run set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	### Connect this signal to its callback: continue_button.pressed.connect(_continue). The callback runs when the event is emitted, not at connection time.
	continue_button.pressed.connect(_continue)
	### Connect this signal to its callback: map_button.pressed.connect(_return_to_map). The callback runs when the event is emitted, not at connection time.
	map_button.pressed.connect(_return_to_map)
	### Set get_tree().paused to true (enabled/yes).
	get_tree().paused = true
	### Run continue_button.grab_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	continue_button.grab_focus()


### _continue: Continue. Follow the statements below for the exact conditions and data changes.
func _continue() -> void:
	### Set get_tree().paused to false (disabled/no).
	get_tree().paused = false
	### Run hide(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	hide()
	### Run queue_free(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	queue_free()


### _return_to_map: Returns to map. Follow the statements below for the exact conditions and data changes.
func _return_to_map() -> void:
	### Local variable tree starts as get_tree().
	var tree := get_tree()
	### Set tree.paused to false (disabled/no).
	tree.paused = false
	### Local variable error starts as tree.change_scene_to_file(LEVEL_MAP).
	var error := tree.change_scene_to_file(LEVEL_MAP)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set tree.paused to true (enabled/yes).
		tree.paused = true
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Pause] Could not open the level map: " + error_string(error)). This message alone does not change gameplay.
		push_error("[Pause] Could not open the level map: " + error_string(error))


### _exit_tree: Runs when this node leaves the tree; release pause ownership and stop work that should not outlive this scene.
func _exit_tree() -> void:
	### Set get_tree().paused to false (disabled/no).
	get_tree().paused = false
