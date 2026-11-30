### SCRIPT PURPOSE: Shows the pause button during gameplay, opens Pause and temporarily manages tutorial visibility.
### HOW TO EDIT: Edit Show Pause Button, Battle Path, Tutorial Path and running/finished property names on PauseControls. The saved button can stay hidden in the editor and be shown at runtime.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn, res://Level2/scenes/battle/battle_scene_level2_canteen.tscn, res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CanvasLayer: this base supplies the node/resource behavior used by the script.
extends CanvasLayer

### Constant PAUSE_MENU = the resource loaded from "res://Shared/scenes/ui/pause.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const PAUSE_MENU := preload("res://Shared/scenes/ui/pause.tscn")

### show_pause_button: Toggle show pause button. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_pause_button: bool = true
### battle_path: Node/scene/save path for battle. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var battle_path: NodePath = NodePath("..")
### tutorial_path: Node/scene/save path for tutorial. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var tutorial_path: NodePath
### running_property: Name of the battle boolean checked to decide whether Pause is available.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var running_property: StringName
### finished_property: Name of the battle boolean checked to prevent pausing a finished run.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var finished_property: StringName

### Runtime state pause_menu is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var pause_menu: Control
### Runtime state tutorial_was_processing starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var tutorial_was_processing: bool = false

### Wait until this node is ready, then store pause_button = the scene node $PauseButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var pause_button: Button = $PauseButton
### Wait until this node is ready, then store battle = get_node(battle_path). Keep the node path/name valid if you rename scene children.
@onready var battle: Node = get_node(battle_path)
### Wait until this node is ready, then store tutorial = the node at tutorial_path (or null if absent). Keep the node path/name valid if you rename scene children.
@onready var tutorial: Node = get_node_or_null(tutorial_path)


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set pause_button.visible to show_pause_button. This controls display visibility; hidden nodes are not automatically removed.
	pause_button.visible = show_pause_button
	### Connect this signal to its callback: pause_button.pressed.connect(_open_pause). The callback runs when the event is emitted, not at connection time.
	pause_button.pressed.connect(_open_pause)


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Set pause_button.disabled to not _can_pause().
	pause_button.disabled = not _can_pause()


### _can_pause: Checks can pause and returns true/false; callers use the result to allow or reject the next action.
func _can_pause() -> bool:
	### Return ( (running_property.is_empty() or bool(battle.get(running_property))) and (finished_property.is_empty() or not bool(battle.get(finished_p... to the caller and stop this function.
	return (
		(running_property.is_empty() or bool(battle.get(running_property)))
		and (finished_property.is_empty() or not bool(battle.get(finished_property)))
	)


### _open_pause: Opens pause. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _open_pause() -> void:
	### Only run the indented branch when get_tree().paused or not _can_pause() or is_instance_valid(pause_menu). Comparisons/and/or below decide eligibility.
	if get_tree().paused or not _can_pause() or is_instance_valid(pause_menu):
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when is_instance_valid(tutorial). Comparisons/and/or below decide eligibility.
	if is_instance_valid(tutorial):
		### Set tutorial_was_processing to tutorial.is_processing().
		tutorial_was_processing = tutorial.is_processing()
		### Run tutorial.set_process(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		tutorial.set_process(false)
	### Set pause_menu to a new node instance of PAUSE_MENU.
	pause_menu = PAUSE_MENU.instantiate()
	### Connect this signal to its callback: pause_menu.tree_exiting.connect(_restore_tutorial). The callback runs when the event is emitted, not at connection time.
	pause_menu.tree_exiting.connect(_restore_tutorial)
	### Run add_child(pause_menu). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_child(pause_menu)


### _restore_tutorial: Restores tutorial. Follow the statements below for the exact conditions and data changes.
func _restore_tutorial() -> void:
	### Only run the indented branch when is_instance_valid(tutorial). Comparisons/and/or below decide eligibility.
	if is_instance_valid(tutorial):
		### Run tutorial.set_process(tutorial_was_processing). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		tutorial.set_process(tutorial_was_processing)
