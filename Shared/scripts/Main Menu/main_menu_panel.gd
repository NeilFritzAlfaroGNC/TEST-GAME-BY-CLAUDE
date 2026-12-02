### SCRIPT PURPOSE: Connects Play and Quit, reveals Reset after the student is clicked repeatedly and confirms progress reset.
### HOW TO EDIT: Edit the saved button nodes for placement/art. The reset reveal counter and reset handler below control the hidden reset mechanic; reset really removes saved progress.
### USED BY: res://Shared/scenes/main_menu/main_menu_screen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.


### Inherit Panel: this base supplies the node/resource behavior used by the script.
extends Panel

### Constant SHOP_STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP_STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### Constant TOKEN_UNLOCKS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_UNLOCKS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")

### Constant TUTORIAL_SAVE_PATH = "user://food_heroes_tutorials.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const TUTORIAL_SAVE_PATH: String = "user://food_heroes_tutorials.cfg"

### Wait until this node is ready, then store play_button = the scene node $main_menu_button_container/Play (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var play_button: TextureButton = $main_menu_button_container/Play
### Wait until this node is ready, then store reset_button = the scene node $main_menu_button_container/Reset (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var reset_button: TextureButton = $main_menu_button_container/Reset
### Wait until this node is ready, then store quit_button = the scene node $main_menu_button_container/Quit (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var quit_button: TextureButton = $main_menu_button_container/Quit

### Runtime state reset_confirmation is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var reset_confirmation: ConfirmationDialog
### Runtime state _student_reset_clicks starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _student_reset_clicks: int = 0
### Runtime state _button_spacing starts as 5.0. A normal var is not an Inspector setting; functions below update it during play.
var _button_spacing: float = 5.0


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Pressed displays Sound_OFF. The master bus includes music, effects, and food voices.
	var sound_button := get_node_or_null("main_menu_button_container/SoundButton") as TextureButton
	if sound_button:
		sound_button.set_pressed_no_signal(AudioServer.is_bus_mute(0))
		_update_sound_art(sound_button, sound_button.button_pressed)
		sound_button.toggled.connect(func(muted: bool) -> void:
			GameAudio.set_sound_muted(muted)
			_update_sound_art(sound_button, muted)
		)
	### Set _button_spacing to the larger value from maxf(0.0, reset_button.position.y - play_button.position.y - play_button.size.y).
	if sound_button:
		_button_spacing = sound_button.position.y - play_button.position.y - play_button.size.y
	### Hide this CanvasItem; it remains in the scene tree. reset_button.hide()
	reset_button.hide()
	### Run _update_reset_button_layout(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_reset_button_layout()
	### Set _student_reset_clicks to 0.
	_student_reset_clicks = 0
	### Local variable student_area starts as the node at "../StudentResetReveal" (or null if absent).
	var student_area := get_node_or_null("../StudentResetReveal") as Button
	### Only run the indented branch when student_area != null. Comparisons/and/or below decide eligibility.
	if student_area != null:
		### Connect this signal to its callback: student_area.pressed.connect(_on_student_reset_reveal_pressed). The callback runs when the event is emitted, not at connection time.
		student_area.pressed.connect(_on_student_reset_reveal_pressed)
	### Connect this signal to its callback: play_button.pressed.connect(_on_play_pressed). The callback runs when the event is emitted, not at connection time.
	play_button.pressed.connect(_on_play_pressed)
	### Connect this signal to its callback: reset_button.pressed.connect(_on_reset_pressed). The callback runs when the event is emitted, not at connection time.
	reset_button.pressed.connect(_on_reset_pressed)
	### Connect this signal to its callback: quit_button.pressed.connect(_on_quit_pressed). The callback runs when the event is emitted, not at connection time.
	quit_button.pressed.connect(_on_quit_pressed)

	### Set reset_confirmation to the scene node $ResetConfirmation (% uses a scene-unique name; $ uses a node path).
	reset_confirmation = $ResetConfirmation
	### Connect this signal to its callback: reset_confirmation.confirmed.connect(_on_reset_confirmed). The callback runs when the event is emitted, not at connection time.
	reset_confirmation.confirmed.connect(_on_reset_confirmed)
	### Only the confirmation button exits the game. Cancel closes the dialog.
	$QuitConfirmation.confirmed.connect(_on_quit_confirmed)


### _on_play_pressed: Signal/event handler for play pressed. The connection (usually in _ready) decides when this runs.
func _on_play_pressed() -> void:
	### Run get_tree().change_scene_to_file( "res://Shared/scenes/level_map/level_map.tscn" ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	get_tree().change_scene_to_file(
		"res://Shared/scenes/level_map/level_map.tscn"
	)


### _on_reset_pressed: Signal/event handler for reset pressed. The connection (usually in _ready) decides when this runs.
func _on_reset_pressed() -> void:
	### Only run the indented branch when reset_button.is_visible_in_tree(). Comparisons/and/or below decide eligibility.
	if reset_button.is_visible_in_tree():
		### Run reset_confirmation.popup_centered(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		reset_confirmation.popup_centered()


### _on_reset_confirmed: Signal/event handler for reset confirmed. The connection (usually in _ready) decides when this runs.
func _on_reset_confirmed() -> void:
	### Local variable codex_result starts as TOKEN_UNLOCKS.reset_all().
	var codex_result := TOKEN_UNLOCKS.reset_all()
	### Only run the indented branch when codex_result != OK. Comparisons/and/or below decide eligibility.
	if codex_result != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Main Menu] Could not reset Codex tokens: " + error_string(codex_result)). This message alone does not change gameplay.
		push_error("[Main Menu] Could not reset Codex tokens: " + error_string(codex_result))
	### Only run the indented branch when ProgressManager.has_meta(TOKEN_UNLOCKS.REWARD_META). Comparisons/and/or below decide eligibility.
	if ProgressManager.has_meta(TOKEN_UNLOCKS.REWARD_META):
		### Clear this runtime metadata key. ProgressManager.remove_meta(TOKEN_UNLOCKS.REWARD_META)
		ProgressManager.remove_meta(TOKEN_UNLOCKS.REWARD_META)

	### Only run the indented branch when ProgressManager.has_meta(SHOP_STATE.VICTORY_META). Comparisons/and/or below decide eligibility.
	if ProgressManager.has_meta(SHOP_STATE.VICTORY_META):
		### Clear this runtime metadata key. ProgressManager.remove_meta(SHOP_STATE.VICTORY_META)
		ProgressManager.remove_meta(SHOP_STATE.VICTORY_META)
	### Local variable shop_error starts as SHOP_STATE.reset_all().
	var shop_error := SHOP_STATE.reset_all()
	### Only run the indented branch when shop_error != OK. Comparisons/and/or below decide eligibility.
	if shop_error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Shop] Could not reset shop progress: " + error_string(shop_error)). This message alone does not change gameplay.
		push_error("[Shop] Could not reset shop progress: " + error_string(shop_error))

	### Set ProgressManager.progress to { "easy": {}, "normal": {}, "hard": {} }.
	ProgressManager.progress = {
		"easy": {},
		"normal": {},
		"hard": {}
	}

	### Set ProgressManager.current_run_stars to 0.
	ProgressManager.current_run_stars = 0
	### Set ProgressManager.last_completed_level_id to "".
	ProgressManager.last_completed_level_id = ""
	### Set ProgressManager.current_difficulty to "easy".
	ProgressManager.current_difficulty = "easy"
	### Run ProgressManager.save_progress(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	ProgressManager.save_progress()

	# Tutorial completion belongs to saved progress too. Removing only this
	# dedicated store restores all tutorial defaults, including Show Only Once.
	### Only run the indented branch when FileAccess.file_exists(TUTORIAL_SAVE_PATH). Comparisons/and/or below decide eligibility.
	if FileAccess.file_exists(TUTORIAL_SAVE_PATH):
		### Local variable error starts as DirAccess.remove_absolute(ProjectSettings.globalize_path(TUTORIAL_SAVE_PATH)).
		var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(TUTORIAL_SAVE_PATH))
		### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
		if error != OK:
			### Write this diagnostic message to Godot Output/Debugger: push_error("[Main Menu] Could not reset tutorial completion. Error: %s" % error). This message alone does not change gameplay.
			push_error("[Main Menu] Could not reset tutorial completion. Error: %s" % error)

	### Write this diagnostic message to Godot Output/Debugger: print("[Main Menu] All progress has been reset."). This message alone does not change gameplay.
	print("[Main Menu] All progress has been reset.")


### _on_quit_pressed: Signal/event handler for quit pressed. The connection (usually in _ready) decides when this runs.
func _on_quit_pressed() -> void:
	$QuitConfirmation.popup_centered()
	$QuitConfirmation.get_cancel_button().grab_focus()


func _on_quit_confirmed() -> void:
	get_tree().quit()


### _on_student_reset_reveal_pressed: Signal/event handler for student reset reveal pressed. The connection (usually in _ready) decides when this runs.
func _on_student_reset_reveal_pressed() -> void:
	### Only run the indented branch when reset_button.visible. Comparisons/and/or below decide eligibility.
	if reset_button.visible:
		### Stop this function now; no later statements in this call run.
		return
	### Increase _student_reset_clicks by 1.
	_student_reset_clicks += 1
	### Only run the indented branch when _student_reset_clicks >= 5. Comparisons/and/or below decide eligibility.
	if _student_reset_clicks >= 5:
		### Show this CanvasItem again. reset_button.show()
		reset_button.show()
		### Run _update_reset_button_layout(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_reset_button_layout()


### _update_reset_button_layout: Updates reset button layout. Follow the statements below for the exact conditions and data changes.
func _update_reset_button_layout() -> void:
	var sound := get_node_or_null("main_menu_button_container/SoundButton") as TextureButton
	var step := play_button.size.y + _button_spacing
	### Move the expanded stack up one row so Quit stays inside the screen.
	play_button.position.y = -step if sound and reset_button.visible else 0.0
	var next_y := play_button.position.y + step
	if sound:
		sound.position.y = next_y
		next_y += step
	reset_button.position.y = next_y
	quit_button.position.y = next_y + step if reset_button.visible else next_y


### Edit SoundOnImage and SoundOffImage in the scene to customize either state.
func _update_sound_art(button: TextureButton, muted: bool) -> void:
	button.get_node("SoundOnImage").visible = not muted
	button.get_node("SoundOffImage").visible = muted
	button.accessibility_name = "Enable all sound" if muted else "Mute all sound"
