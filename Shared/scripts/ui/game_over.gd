### SCRIPT PURPOSE: Configures the shared game-over screen and connects retry and map navigation.
### HOW TO EDIT: Edit Shared/scenes/ui/game_over.tscn for appearance. Failure Message overrides the default text. Battle controllers can supply their own retry callback/message.
### USED BY: res://Shared/scenes/ui/game_over.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### Constant LEVEL_MAP_SCENE_PATH = "res://Shared/scenes/level_map/level_map.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_MAP_SCENE_PATH: String = "res://Shared/scenes/level_map/level_map.tscn"

### failure_message: Displayed failure message. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var failure_message: String = ""

### Choose a sitting animation from the saved Profile student.
const SHOP_LOOK := preload("res://Shared/scripts/shop/shop_look.gd")
@onready var sitting_student: AnimatedSprite2D = $Background/CenterContainer/VBoxContainer/SittingStudent

### Wait until this node is ready, then store retry_button = the scene node $Background/CenterContainer/VBoxContainer/RetryButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var retry_button: Button = $Background/CenterContainer/VBoxContainer/RetryButton
### Wait until this node is ready, then store main_menu_button = the scene node $Background/CenterContainer/VBoxContainer/MainMenuButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var main_menu_button: Button = $Background/CenterContainer/VBoxContainer/MainMenuButton


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Only run the indented branch when not failure_message.is_empty(). Comparisons/and/or below decide eligibility.
	if not failure_message.is_empty():
		### Set $Background/CenterContainer/VBoxContainer/Message.text to failure_message.
		$Background/CenterContainer/VBoxContainer/Message.text = failure_message
	### Run set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_play_sitting_animation()

	### Only run the indented branch when not retry_button.pressed.is_connected(_on_retry_pressed). Comparisons/and/or below decide eligibility.
	if not retry_button.pressed.is_connected(_on_retry_pressed):
		### Connect this signal to its callback: retry_button.pressed.connect(_on_retry_pressed). The callback runs when the event is emitted, not at connection time.
		retry_button.pressed.connect(_on_retry_pressed)

	### Only run the indented branch when not main_menu_button.pressed.is_connected(_on_main_menu_pressed). Comparisons/and/or below decide eligibility.
	if not main_menu_button.pressed.is_connected(_on_main_menu_pressed):
		### Connect this signal to its callback: main_menu_button.pressed.connect(_on_main_menu_pressed). The callback runs when the event is emitted, not at connection time.
		main_menu_button.pressed.connect(_on_main_menu_pressed)

	### Write this diagnostic message to Godot Output/Debugger: print("[GameOver] Screen initialized."). This message alone does not change gameplay.
	print("[GameOver] Screen initialized.")


### _close_game_over_screen: Close game over screen. Follow the statements below for the exact conditions and data changes.
func _close_game_over_screen() -> void:
	### Local variable scene_root starts as get_tree().root.
	var scene_root := get_tree().root

	### Only run the indented branch when get_parent() == scene_root. Comparisons/and/or below decide eligibility.
	if get_parent() == scene_root:
		### Run scene_root.remove_child(self). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		scene_root.remove_child(self)

	### Run queue_free(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	queue_free()


### _on_retry_pressed: Signal/event handler for retry pressed. The connection (usually in _ready) decides when this runs.
func _on_retry_pressed() -> void:
	### Write this diagnostic message to Godot Output/Debugger: print("[GameOver] Restarting battle..."). This message alone does not change gameplay.
	print("[GameOver] Restarting battle...")

	### Local variable tree starts as get_tree().
	var tree := get_tree()
	### Set tree.paused to false (disabled/no).
	tree.paused = false

	### Run _close_game_over_screen(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_close_game_over_screen()

	### Local variable error starts as tree.reload_current_scene().
	var error := tree.reload_current_scene()

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[GameOver] Could not reload battle. Error: %s" % error). This message alone does not change gameplay.
		push_error("[GameOver] Could not reload battle. Error: %s" % error)


### _on_main_menu_pressed: Signal/event handler for main menu pressed. The connection (usually in _ready) decides when this runs.
func _on_main_menu_pressed() -> void:
	### Only run the indented branch when not ResourceLoader.exists(LEVEL_MAP_SCENE_PATH). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(LEVEL_MAP_SCENE_PATH):
		### Write this diagnostic message to Godot Output/Debugger: push_error("[GameOver] Level Map scene does not exist."). This message alone does not change gameplay.
		push_error("[GameOver] Level Map scene does not exist.")
		### Stop this function now; no later statements in this call run.
		return

	### Write this diagnostic message to Godot Output/Debugger: print("[GameOver] Returning to Level Map..."). This message alone does not change gameplay.
	print("[GameOver] Returning to Level Map...")

	### Local variable tree starts as get_tree().
	var tree := get_tree()
	### Set tree.paused to false (disabled/no).
	tree.paused = false

	### Run _close_game_over_screen(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_close_game_over_screen()

	### Local variable error starts as tree.change_scene_to_file(LEVEL_MAP_SCENE_PATH).
	var error := tree.change_scene_to_file(LEVEL_MAP_SCENE_PATH)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[GameOver] Could not load Level Map. Error: %s" % error). This message alone does not change gameplay.
		push_error("[GameOver] Could not load Level Map. Error: %s" % error)

### Use the same default student as Profile when no look has been saved.
func _play_sitting_animation() -> void:
	var look := SHOP_LOOK.load_look()
	var student := "boy" if look.get("student") == &"student_male" else "girl"
	var direction := "south" if randi_range(0, 1) == 0 else "south-west"
	var animation_name := StringName("%s_%s" % [student, direction])
	var frame := sitting_student.sprite_frames.get_frame_texture(animation_name, 0)
	### Give all four poses the same height and align their feet.
	sitting_student.scale = Vector2.ONE * (158.0 / frame.get_height())
	sitting_student.offset.y = -frame.get_height() * 0.5
	sitting_student.play(animation_name)
