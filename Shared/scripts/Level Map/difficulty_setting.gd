### SCRIPT PURPOSE: Shows difficulty choices, selected character, lock styling and saved star ratings on the map.
### HOW TO EDIT: Edit difficulty panel nodes for appearance. ProgressManager owns persistent unlock rules; the level battle controllers own time and quota settings.
### USED BY: res://Shared/scenes/level_map/difficulty_setting.tscn, res://Shared/scenes/level_map/level_map.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

# ==================================================
# DIFFICULTY SELECTION
# ==================================================
# EASY, NORMAL, HARD
#
# Hard unlock:
# Complete Level 3 on both Easy and Normal
# with at least 1 star in each.
# ==================================================

### Constant SHOP_LOOK = the resource loaded from "res://Shared/scripts/shop/shop_look.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const CHARACTER_MENU_PAGES := preload("res://Shared/scripts/character_codex/character_menu_pages.gd")
const SHOP_LOOK := preload("res://Shared/scripts/shop/shop_look.gd")
### Constant CHARACTER_EQUIPMENT = the resource loaded from "res://Shared/scripts/character_codex/character_equipment.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const CHARACTER_EQUIPMENT := preload("res://Shared/scripts/character_codex/character_equipment.gd")

### Constant MAIN_MENU_SCENE_PATH = "res://Shared/scenes/main_menu/main_menu_screen.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const MAIN_MENU_SCENE_PATH: String = "res://Shared/scenes/main_menu/main_menu_screen.tscn"

### Constant CAFETERIA_LEVEL_ID = "cafeteria_level_1". Used as a shared fixed value; change its definition rather than assigning it later.
const CAFETERIA_LEVEL_ID: String = "cafeteria_level_1"
### Constant CANTEEN_LEVEL_ID = "canteen_level_2". Used as a shared fixed value; change its definition rather than assigning it later.
const CANTEEN_LEVEL_ID: String = "canteen_level_2"

### Constant DESCRIPTIONS = { "easy": "Recommended for beginners. Enemies are weaker, making battles easier.", "normal": "A balanced experience with standard enemies.... Used as a shared fixed value; change its definition rather than assigning it later.
const DESCRIPTIONS := {
	"easy": "Recommended for beginners. Enemies are weaker, making battles easier.",
	"normal": "A balanced experience with standard enemies and a greater challenge.",
	"hard": "A tougher Food Heroes challenge with stronger enemies.",
}
### Constant HARD_UNLOCK_HINT = "Earn at least one star in Tanjangco Hall (Level 3) on both Easy and Normal to unlock Hard.". Used as a shared fixed value; change its definition rather than assigning it later.
const HARD_UNLOCK_HINT := "Earn at least one star in Tanjangco Hall (Level 3) on both Easy and Normal to unlock Hard."

### Constant BUTTON_STATES = [ "normal", "hover", "pressed", "focus", "disabled" ]. Used as a shared fixed value; change its definition rather than assigning it later.
const BUTTON_STATES = [
	"normal",
	"hover",
	"pressed",
	"focus",
	"disabled"
]

### Constant OUTLINE_COLOR = Color("#FFCA28") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const OUTLINE_COLOR: Color = Color("#FFCA28")
### Constant OUTLINE_WIDTH = 2. Used as a shared fixed value; change its definition rather than assigning it later.
const OUTLINE_WIDTH: int = 2

### Constant LOCKED_COLOR = Color("#746069") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const LOCKED_COLOR: Color = Color("#746069")
### Constant LOCKED_FONT_COLOR = Color("#dfd0bd") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const LOCKED_FONT_COLOR: Color = Color("#dfd0bd")


# ==================================================
# BUTTON REFERENCES
# ==================================================

### Wait until this node is ready, then store easy_button = the scene node $MenuPanel/DifficultyPanel/EasyButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var easy_button: BaseButton = $MenuPanel/DifficultyPanel/EasyButton
### Wait until this node is ready, then store normal_button = the scene node $MenuPanel/DifficultyPanel/NormalButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var normal_button: BaseButton = $MenuPanel/DifficultyPanel/NormalButton
### Wait until this node is ready, then store hard_button = the scene node $MenuPanel/DifficultyPanel/HardButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var hard_button: BaseButton = $MenuPanel/DifficultyPanel/HardButton
### Wait until this node is ready, then store endless_button = the scene node $MenuPanel/DifficultyPanel/EndlessButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var endless_button: BaseButton = $MenuPanel/DifficultyPanel/EndlessButton
### Wait until this node is ready, then store main_menu_button = the scene node $MenuPanel/MainMenuButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var main_menu_button: Button = $MenuPanel/MainMenuButton


# ==================================================
# ORIGINAL BUTTON STYLES
# ==================================================

### Wait until this node is ready, then store character_button = the scene node $MenuPanel/CharacterPanel/CharacterPreview/CharacterButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var character_button: Button = $MenuPanel/CharacterPanel/CharacterPreview/CharacterButton
### Wait until this node is ready, then store character_select_panel = the scene node $CharacterSelectPanel (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var character_select_panel: Panel = $CharacterSelectPanel
### Wait until this node is ready, then store close_button = the scene node $CharacterSelectPanel/CloseButton (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var close_button: Button = $CharacterSelectPanel/CloseButton

### Wait until this node is ready, then store description_label = the scene node $MenuPanel/DescriptionPanel/DescriptionLabel (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var description_label: Label = $MenuPanel/DescriptionPanel/DescriptionLabel

### Runtime state viewed_difficulty is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var viewed_difficulty: String
### Runtime state easy_original_styles starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var easy_original_styles: Dictionary = {}
### Runtime state normal_original_styles starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var normal_original_styles: Dictionary = {}
### Runtime state hard_original_styles starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var hard_original_styles: Dictionary = {}


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Run _show_equipped_character(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_equipped_character()
	### Run _save_original_styles(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_save_original_styles()
	### Run _connect_buttons(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_connect_buttons()
	### Run _style_locked_buttons(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_style_locked_buttons()

	### Run _refresh_hard_unlock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hard_unlock()
	### Set viewed_difficulty to ProgressManager.current_difficulty.
	viewed_difficulty = ProgressManager.current_difficulty
	### Run _update_difficulty_indicator(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_difficulty_indicator()

	### Schedule call_deferred("_refresh_map_stars") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_refresh_map_stars")

	### Write this diagnostic message to Godot Output/Debugger: print("[Difficulty] Selection system ready."). This message alone does not change gameplay.
	print("[Difficulty] Selection system ready.")


# ==================================================
# SAVE ORIGINAL STYLES
# ==================================================

### _save_original_styles: Saves original styles. Follow the statements below for the exact conditions and data changes. Saving writes player state; changing a default does not automatically erase an existing save.
func _save_original_styles() -> void:
	if easy_button is TextureButton:
		return
	### Repeat the indented block for state in BUTTON_STATES. The loop variable changes on each pass.
	for state in BUTTON_STATES:
		### Set easy_original_styles[state] to ( easy_button.get_theme_stylebox(state).duplicate() ).
		easy_original_styles[state] = (
			easy_button.get_theme_stylebox(state).duplicate()
		)

		### Set normal_original_styles[state] to ( normal_button.get_theme_stylebox(state).duplicate() ).
		normal_original_styles[state] = (
			normal_button.get_theme_stylebox(state).duplicate()
		)

		### Set hard_original_styles[state] to ( hard_button.get_theme_stylebox(state).duplicate() ).
		hard_original_styles[state] = (
			hard_button.get_theme_stylebox(state).duplicate()
		)


# ==================================================
# CONNECT BUTTONS
# ==================================================

### _connect_buttons: Connects buttons. Follow the statements below for the exact conditions and data changes.
func _connect_buttons() -> void:
	### Connect this signal to its callback: easy_button.pressed.connect(_on_easy_pressed). The callback runs when the event is emitted, not at connection time.
	easy_button.pressed.connect(_on_easy_pressed)
	### Connect this signal to its callback: normal_button.pressed.connect(_on_normal_pressed). The callback runs when the event is emitted, not at connection time.
	normal_button.pressed.connect(_on_normal_pressed)
	### Connect this signal to its callback: hard_button.pressed.connect(_on_hard_pressed). The callback runs when the event is emitted, not at connection time.
	hard_button.pressed.connect(_on_hard_pressed)
	### Connect this signal to its callback: main_menu_button.pressed.connect(_on_main_menu_pressed). The callback runs when the event is emitted, not at connection time.
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	### Connect this signal to its callback: character_button.pressed.connect(_open_character_selection). The callback runs when the event is emitted, not at connection time.
	character_button.pressed.connect(_open_character_selection)
	### Connect this signal to its callback: close_button.pressed.connect(character_select_panel.hide). The callback runs when the event is emitted, not at connection time.
	close_button.pressed.connect(character_select_panel.hide)


### _show_equipped_character: Displays equipped character. Follow the statements below for the exact conditions and data changes.
func _show_equipped_character() -> void:
	### Local variable equipped_id starts as CHARACTER_EQUIPMENT.load_id().
	var equipped_id := CHARACTER_EQUIPMENT.load_id()
	### Fetch the saved preview node safely; the map and standalone difficulty scenes both contain it.
	var sprite := get_node_or_null("MenuPanel/CharacterPanel/CharacterPreview/CharacterSprite") as AnimatedSprite2D
	### Local variable question starts as the scene node $MenuPanel/CharacterPanel/CharacterPreview/EquipmentQuestion (% uses a scene-unique name; $ uses a node path).
	var question := get_node_or_null("MenuPanel/CharacterPanel/CharacterPreview/EquipmentQuestion") as Label
	### Scene editing may temporarily remove a preview child. Keep the fallback usable without null calls.
	if sprite == null or question == null:
		if question != null:
			question.show()
		return
	### Hide this CanvasItem; it remains in the scene tree. sprite.hide()
	sprite.hide()
	### Stop this player/timer; this does not free its node. sprite.stop()
	sprite.stop()
	### Run SHOP_LOOK.clear_layers(sprite). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	SHOP_LOOK.clear_layers(sprite)
	### Show this CanvasItem again. question.show()
	question.show()
	### Only run the indented branch when SHOP_LOOK.apply_saved(sprite, Vector2(110, 66)). Comparisons/and/or below decide eligibility.
	if SHOP_LOOK.apply_saved(sprite, Vector2(110, 66)):
		### Show this CanvasItem again. sprite.show()
		sprite.show()
		### Hide this CanvasItem; it remains in the scene tree. question.hide()
		question.hide()
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when equipped_id == &"". Comparisons/and/or below decide eligibility.
	if equipped_id == &"":
		### Stop this function now; no later statements in this call run.
		return
	### Repeat the indented block for entry in CHARACTER_EQUIPMENT.unlocked_characters(). The loop variable changes on each pass.
	for entry in CHARACTER_EQUIPMENT.unlocked_characters():
		### Only run the indented branch when entry.id == equipped_id. Comparisons/and/or below decide eligibility.
		if entry.id == equipped_id:
			### Only run the indented branch when CHARACTER_EQUIPMENT.apply_preview(sprite, entry, Vector2(110, 66)). Comparisons/and/or below decide eligibility.
			if CHARACTER_EQUIPMENT.apply_preview(sprite, entry, Vector2(110, 66)):
				### Show this CanvasItem again. sprite.show()
				sprite.show()
				### Hide this CanvasItem; it remains in the scene tree. question.hide()
				question.hide()
			### Stop this function now; no later statements in this call run.
			return


### _open_character_selection: Opens character selection. Follow the statements below for the exact conditions and data changes.
func _open_character_selection() -> void:
	### Local variable equipped_id starts as CHARACTER_EQUIPMENT.load_id().
	var equipped_id := CHARACTER_EQUIPMENT.load_id()
	### Repeat the indented block for entry in CHARACTER_EQUIPMENT.unlocked_characters(). The loop variable changes on each pass.
	for entry in CHARACTER_EQUIPMENT.unlocked_characters():
		### Only run the indented branch when entry.id == equipped_id. Comparisons/and/or below decide eligibility.
		if entry.id == equipped_id:
			### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", entry)
			get_node("/root/FoodVoice").call("play_entry", entry)
			### Leave this loop immediately, then continue after the loop.
			break
	### Local variable result starts as get_tree().change_scene_to_file(CHARACTER_MENU_PAGES.PROFILE).
	var result := get_tree().change_scene_to_file(CHARACTER_MENU_PAGES.PROFILE)
	### Only run the indented branch when result == OK. Comparisons/and/or below decide eligibility.
	if result == OK:
		### Stop this function now; no later statements in this call run.
		return
	### Write this diagnostic message to Godot Output/Debugger: push_error("Could not open Profile: %s" % error_string(result)). This message alone does not change gameplay.
	push_error("Could not open Profile: %s" % error_string(result))
	### Show this CanvasItem again. character_select_panel.show()
	character_select_panel.show()
	### Run close_button.grab_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	close_button.grab_focus()


# ==================================================
# LOCKED BUTTON STYLES
# ==================================================

### _style_locked_buttons: Style locked buttons. Follow the statements below for the exact conditions and data changes.
func _style_locked_buttons() -> void:
	### Run _apply_locked_style(endless_button). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	### Endless uses its locked artwork until its button is enabled.
	if endless_button is TextureButton:
		$MenuPanel/DifficultyPanel/EndlessButton/EndlessImage.texture = (
			preload("res://Shared/assets/New Update/Difficulty/endless locked.png") if endless_button.disabled
			else preload("res://Shared/assets/New Update/Difficulty/Endless.png")
		)
	elif endless_button is Button:
		_apply_locked_style(endless_button as Button)



### _apply_locked_style: Applies locked style. Follow the statements below for the exact conditions and data changes.
### Inputs: button: Button. Callers supply these values; a value after = is the fallback when omitted.
func _apply_locked_style(button: BaseButton) -> void:
	### Local variable locked_style starts as button.get_theme_stylebox("disabled").duplicate().
	var locked_style := button.get_theme_stylebox("disabled").duplicate()

	### Repeat the indented block for state in BUTTON_STATES. The loop variable changes on each pass.
	for state in BUTTON_STATES:
		### Run button.add_theme_stylebox_override( state, locked_style.duplicate() ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		button.add_theme_stylebox_override(
			state,
			locked_style.duplicate()
		)

	### Repeat the indented block for color_name in [ "font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color" ]. The loop variable changes on each pass.
	for color_name in [
		"font_color",
		"font_hover_color",
		"font_pressed_color",
		"font_focus_color",
		"font_disabled_color"
	]:
		### Run button.add_theme_color_override( color_name, button.get_theme_color("font_disabled_color") ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		button.add_theme_color_override(
			color_name,
			button.get_theme_color("font_disabled_color")
		)


# ==================================================
# EASY SELECTION
# ==================================================

### _on_easy_pressed: Signal/event handler for easy pressed. The connection (usually in _ready) decides when this runs.
func _on_easy_pressed() -> void:
	### Run _select_difficulty("easy"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_select_difficulty("easy")


# ==================================================
# NORMAL SELECTION
# ==================================================

### _on_normal_pressed: Signal/event handler for normal pressed. The connection (usually in _ready) decides when this runs.
func _on_normal_pressed() -> void:
	### Run _select_difficulty("normal"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_select_difficulty("normal")


# ==================================================
# HARD SELECTION
# ==================================================

### _on_hard_pressed: Signal/event handler for hard pressed. The connection (usually in _ready) decides when this runs.
func _on_hard_pressed() -> void:
	### Only run the indented branch when not ProgressManager.is_hard_unlocked(). Comparisons/and/or below decide eligibility.
	if not ProgressManager.is_hard_unlocked():
		### Write this diagnostic message to Godot Output/Debugger: print("[Difficulty] HARD is locked."). This message alone does not change gameplay.
		print("[Difficulty] HARD is locked.")
		### Stop this function now; no later statements in this call run.
		return

	### Run _select_difficulty("hard"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_select_difficulty("hard")


# ==================================================
# SELECT DIFFICULTY
# ==================================================

### _select_difficulty: Selects difficulty. Follow the statements below for the exact conditions and data changes.
### Inputs: difficulty: String. Callers supply these values; a value after = is the fallback when omitted.
func _select_difficulty(difficulty: String) -> void:
	### Local variable success starts as ( ProgressManager.set_current_difficulty(difficulty) ).
	var success: bool = (
		ProgressManager.set_current_difficulty(difficulty)
	)

	### Only run the indented branch when not success. Comparisons/and/or below decide eligibility.
	if not success:
		### Stop this function now; no later statements in this call run.
		return

	### Write this diagnostic message to Godot Output/Debugger: print( "[Difficulty] Selected: ", difficulty.to_upper() ). This message alone does not change gameplay.
	print(
		"[Difficulty] Selected: ",
		difficulty.to_upper()
	)

	### Set viewed_difficulty to ProgressManager.current_difficulty.
	viewed_difficulty = ProgressManager.current_difficulty
	### Run _refresh_hard_unlock(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hard_unlock()
	### Run _update_difficulty_indicator(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_difficulty_indicator()
	### Run _refresh_map_stars(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_map_stars()


# ==================================================
# HARD UNLOCK STATUS
# ==================================================

### _uses_touch_input: Uses touch input. Follow the statements below for the exact conditions and data changes.
func _uses_touch_input() -> bool:
	### Return OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() to the caller and stop this function.
	return OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()


### _refresh_hard_unlock: Refreshes hard unlock. Follow the statements below for the exact conditions and data changes.
func _refresh_hard_unlock() -> void:
	### Local variable unlocked starts as ( ProgressManager.is_hard_unlocked() ).
	var unlocked: bool = (
		ProgressManager.is_hard_unlocked()
	)

	### Set hard_button.disabled to not unlocked.
	hard_button.disabled = not unlocked
	# Touch input can leave an emulated mouse hover active after the tap.
	### Set hard_button.tooltip_text to "" if unlocked or _uses_touch_input() else HARD_UNLOCK_HINT; choose the first value when the condition is true, otherwise the second.
	hard_button.tooltip_text = "" if unlocked or _uses_touch_input() else HARD_UNLOCK_HINT
	if hard_button is TextureButton:
		### The locked image already shows the lock, so display it at full color.
		$MenuPanel/DifficultyPanel/HardButton/HardImage.texture = (
			preload("res://Shared/assets/New Update/Difficulty/Hard.png") if unlocked
			else preload("res://Shared/assets/New Update/Difficulty/hard locked.png")
		)
		return
	var text_button := hard_button as Button


	### Only run the indented branch when unlocked. Comparisons/and/or below decide eligibility.
	if unlocked:
		if text_button.icon == null:
			text_button.text = "Hard"

		### Run _restore_original_styles( hard_button, hard_original_styles ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_restore_original_styles(
			hard_button,
			hard_original_styles
		)

		### Repeat the indented block for color_name in [ "font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color" ]. The loop variable changes on each pass.
		for color_name in [
			"font_color",
			"font_hover_color",
			"font_pressed_color",
			"font_focus_color",
			"font_disabled_color"
		]:
			### Run hard_button.remove_theme_color_override( color_name ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			hard_button.remove_theme_color_override(
				color_name
			)

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		if text_button.icon == null:
			text_button.text = "Hard (Locked)"

		### Run _apply_locked_style(hard_button). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_apply_locked_style(hard_button)

	### Write this diagnostic message to Godot Output/Debugger: print( "[Difficulty] HARD unlocked: ", unlocked ). This message alone does not change gameplay.
	print(
		"[Difficulty] HARD unlocked: ",
		unlocked
	)


# ==================================================
# UPDATE DIFFICULTY INDICATOR
# ==================================================

### _update_difficulty_indicator: Updates difficulty indicator. Follow the statements below for the exact conditions and data changes.
func _update_difficulty_indicator() -> void:
	var selected: BaseButton = {
		"easy": easy_button,
		"normal": normal_button,
		"hard": hard_button,
		"endless": endless_button,
	}.get(viewed_difficulty, easy_button)
	### Follow the artwork's own offsets, which can differ from the clickable button rectangle.
	var arrow: Label = $MenuPanel/DifficultyPanel/SelectionArrow
	var image := selected.get_node_or_null(str(selected.name).trim_suffix("Button") + "Image") as TextureRect
	var bounds := selected.get_rect()
	if image != null:
		bounds = Rect2(selected.position + image.position, image.size)
	arrow.position = Vector2(bounds.position.x - arrow.size.x - 5.0, bounds.get_center().y - arrow.size.y * 0.5)
	if easy_button is TextureButton:
		description_label.text = DESCRIPTIONS.get(viewed_difficulty, "")
		return
	### Run _restore_original_styles( easy_button, easy_original_styles ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_restore_original_styles(
		easy_button,
		easy_original_styles
	)

	### Run _restore_original_styles( normal_button, normal_original_styles ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_restore_original_styles(
		normal_button,
		normal_original_styles
	)

	# Restore unlocked Hard appearance.
	### Only run the indented branch when ProgressManager.is_hard_unlocked(). Comparisons/and/or below decide eligibility.
	if ProgressManager.is_hard_unlocked():
		### Run _restore_original_styles( hard_button, hard_original_styles ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_restore_original_styles(
			hard_button,
			hard_original_styles
		)

	### Set description_label.text to DESCRIPTIONS[viewed_difficulty].
	description_label.text = DESCRIPTIONS[viewed_difficulty]
	_apply_white_outline(selected)

	### Choose a branch by comparing viewed_difficulty with the patterns below; _ is the default pattern.
	match viewed_difficulty:

		### Match this case/pattern "easy", then run its indented block.
		"easy":
			### Run _apply_white_outline(easy_button). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_apply_white_outline(easy_button)

		### Match this case/pattern "normal", then run its indented block.
		"normal":
			### Run _apply_white_outline(normal_button). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_apply_white_outline(normal_button)

		### Match this case/pattern "hard", then run its indented block.
		"hard":
			### Only run the indented branch when ProgressManager.is_hard_unlocked(). Comparisons/and/or below decide eligibility.
			if ProgressManager.is_hard_unlocked():
				### Run _apply_white_outline(hard_button). Arguments supply this call inputs; see the named function definition for its detailed behavior.
				_apply_white_outline(hard_button)


# ==================================================
# RESTORE ORIGINAL STYLES
# ==================================================

### _restore_original_styles: Restores original styles. Follow the statements below for the exact conditions and data changes.
### Inputs: button: Button, original_styles: Dictionary. Callers supply these values; a value after = is the fallback when omitted.
func _restore_original_styles(
	button: BaseButton,
	original_styles: Dictionary
) -> void:
	### Repeat the indented block for state in BUTTON_STATES. The loop variable changes on each pass.
	for state in BUTTON_STATES:
		### Only run the indented branch when original_styles.has(state). Comparisons/and/or below decide eligibility.
		if original_styles.has(state):
			### Run button.add_theme_stylebox_override( state, original_styles[state] ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			button.add_theme_stylebox_override(
				state,
				original_styles[state]
			)


# ==================================================
# WHITE SELECTION OUTLINE
# ==================================================

### _apply_white_outline: Applies white outline. Follow the statements below for the exact conditions and data changes.
### Inputs: button: Button. Callers supply these values; a value after = is the fallback when omitted.
func _apply_white_outline(button: BaseButton) -> void:
	### Repeat the indented block for state in BUTTON_STATES. The loop variable changes on each pass.
	for state in BUTTON_STATES:
		### Only run the indented branch when state == "focus" or state == "disabled". Comparisons/and/or below decide eligibility.
		if state == "focus" or state == "disabled":
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable original_style starts as ( button.get_theme_stylebox(state) ).
		var original_style: StyleBox = (
			button.get_theme_stylebox(state)
		)

		### Only run the indented branch when original_style is StyleBoxFlat. Comparisons/and/or below decide eligibility.
		if original_style is StyleBoxFlat:
			### Local variable outlined_style starts as ( original_style.duplicate() as StyleBoxFlat ).
			var outlined_style: StyleBoxFlat = (
				original_style.duplicate() as StyleBoxFlat
			)

			### Run outlined_style.set_border_width_all(OUTLINE_WIDTH + 1). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			outlined_style.set_border_width_all(OUTLINE_WIDTH + 1)

			### Set outlined_style.border_color to ( OUTLINE_COLOR ).
			outlined_style.border_color = (
				OUTLINE_COLOR
			)

			### Run button.add_theme_stylebox_override( state, outlined_style ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			button.add_theme_stylebox_override(
				state,
				outlined_style
			)


# ==================================================
# REFRESH MAP STARS
# ==================================================

### _refresh_map_stars: Refreshes map stars. Follow the statements below for the exact conditions and data changes.
func _refresh_map_stars() -> void:
	### Local variable scene_root starts as get_tree().current_scene.
	var scene_root: Node = get_tree().current_scene

	### Only run the indented branch when scene_root == null. Comparisons/and/or below decide eligibility.
	if scene_root == null:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable level_map starts as scene_root.get_node_or_null("MapClip/Map").
	var level_map := scene_root.get_node_or_null("MapClip/Map")
	### Only run the indented branch when level_map != null and level_map.has_method("refresh_level_locks"). Comparisons/and/or below decide eligibility.
	if level_map != null and level_map.has_method("refresh_level_locks"):
		### Invoke the method named by the string at runtime; spelling must match the target script. level_map.call("refresh_level_locks")
		level_map.call("refresh_level_locks")

	### Local variable cafeteria_found starts as false (disabled/no).
	var cafeteria_found: bool = false
	### Local variable canteen_found starts as false (disabled/no).
	var canteen_found: bool = false

	### Local variable nodes_to_check starts as [scene_root].
	var nodes_to_check: Array[Node] = [scene_root]

	### Repeat while not nodes_to_check.is_empty() remains true; the body must make progress or wait to avoid an endless loop.
	while not nodes_to_check.is_empty():
		### Local variable current_node starts as nodes_to_check.pop_back().
		var current_node: Node = nodes_to_check.pop_back()

		### Repeat the indented block for child in current_node.get_children(). The loop variable changes on each pass.
		for child in current_node.get_children():
			### Add an item to the end of this ordered list. nodes_to_check.append(child)
			nodes_to_check.append(child)

		### Only run the indented branch when not current_node.has_method("refresh_stars"). Comparisons/and/or below decide eligibility.
		if not current_node.has_method("refresh_stars"):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when not _has_property(current_node, "level_id"). Comparisons/and/or below decide eligibility.
		if not _has_property(current_node, "level_id"):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when not _has_property( current_node, "show_current_run" ). Comparisons/and/or below decide eligibility.
		if not _has_property(
			current_node,
			"show_current_run"
		):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when bool(current_node.get("show_current_run")). Comparisons/and/or below decide eligibility.
		if bool(current_node.get("show_current_run")):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Local variable found_level_id starts as str( current_node.get("level_id") ).
		var found_level_id: String = str(
			current_node.get("level_id")
		)

		### Only run the indented branch when found_level_id == CAFETERIA_LEVEL_ID. Comparisons/and/or below decide eligibility.
		if found_level_id == CAFETERIA_LEVEL_ID:
			### Invoke the method named by the string at runtime; spelling must match the target script. current_node.call("refresh_stars")
			current_node.call("refresh_stars")
			### Set cafeteria_found to true (enabled/yes).
			cafeteria_found = true

		### Otherwise, try this condition: found_level_id == CANTEEN_LEVEL_ID. Comparisons/and/or below decide eligibility.
		elif found_level_id == CANTEEN_LEVEL_ID:
			### Invoke the method named by the string at runtime; spelling must match the target script. current_node.call("refresh_stars")
			current_node.call("refresh_stars")
			### Set canteen_found to true (enabled/yes).
			canteen_found = true

		### Otherwise, try this condition: found_level_id == "Tanjangco Hall". Comparisons/and/or below decide eligibility.
		elif found_level_id == "Tanjangco Hall":
			### Invoke the method named by the string at runtime; spelling must match the target script. current_node.call("refresh_stars")
			current_node.call("refresh_stars")

	### Only run the indented branch when not cafeteria_found. Comparisons/and/or below decide eligibility.
	if not cafeteria_found:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Difficulty] Cafeteria star display " + "not found in current scene." ). This message alone does not change gameplay.
		print(
			"[Difficulty] Cafeteria star display "
			+ "not found in current scene."
		)

	### Only run the indented branch when not canteen_found. Comparisons/and/or below decide eligibility.
	if not canteen_found:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Difficulty] Canteen star display " + "not found in current scene." ). This message alone does not change gameplay.
		print(
			"[Difficulty] Canteen star display "
			+ "not found in current scene."
		)

	### Run _print_saved_ratings(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_print_saved_ratings()


# ==================================================
# CHECK PROPERTY
# ==================================================

### _has_property: Checks has property and returns true/false; callers use the result to allow or reject the next action.
### Inputs: object: Object, property_name: String. Callers supply these values; a value after = is the fallback when omitted.
func _has_property(
	object: Object,
	property_name: String
) -> bool:
	### Repeat the indented block for property_info in object.get_property_list(). The loop variable changes on each pass.
	for property_info in object.get_property_list():
		### Only run the indented branch when str(property_info.get("name", "")) == property_name. Comparisons/and/or below decide eligibility.
		if str(property_info.get("name", "")) == property_name:
			### Return true (enabled/yes) to the caller and stop this function.
			return true

	### Return false (disabled/no) to the caller and stop this function.
	return false


# ==================================================
# DISPLAY SAVED RATINGS
# ==================================================

### _print_saved_ratings: Print saved ratings. Follow the statements below for the exact conditions and data changes.
func _print_saved_ratings() -> void:
	### Write this diagnostic message to Godot Output/Debugger: print(""). This message alone does not change gameplay.
	print("")
	### Write this diagnostic message to Godot Output/Debugger: print("========== LEVEL STAR RATINGS =========="). This message alone does not change gameplay.
	print("========== LEVEL STAR RATINGS ==========")

	### Repeat the indented block for difficulty in ["easy", "normal", "hard"]. The loop variable changes on each pass.
	for difficulty in ["easy", "normal", "hard"]:
		### Local variable cafeteria_stars starts as ( ProgressManager.get_level_stars( difficulty, CAFETERIA_LEVEL_ID ) ).
		var cafeteria_stars: int = (
			ProgressManager.get_level_stars(
				difficulty,
				CAFETERIA_LEVEL_ID
			)
		)

		### Local variable canteen_stars starts as ( ProgressManager.get_level_stars( difficulty, CANTEEN_LEVEL_ID ) ).
		var canteen_stars: int = (
			ProgressManager.get_level_stars(
				difficulty,
				CANTEEN_LEVEL_ID
			)
		)

		### Write this diagnostic message to Godot Output/Debugger: print( "[Progress] ", difficulty, " | Cafeteria: ", cafeteria_stars, " | Canteen: ", canteen_stars ). This message alone does not change gameplay.
		print(
			"[Progress] ",
			difficulty,
			" | Cafeteria: ",
			cafeteria_stars,
			" | Canteen: ",
			canteen_stars
		)

	### Write this diagnostic message to Godot Output/Debugger: print("========================================"). This message alone does not change gameplay.
	print("========================================")
	### Write this diagnostic message to Godot Output/Debugger: print(""). This message alone does not change gameplay.
	print("")


# ==================================================
# MAIN MENU
# ==================================================

### _on_main_menu_pressed: Signal/event handler for main menu pressed. The connection (usually in _ready) decides when this runs.
func _on_main_menu_pressed() -> void:
	### Only run the indented branch when not ResourceLoader.exists( MAIN_MENU_SCENE_PATH ). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(
		MAIN_MENU_SCENE_PATH
	):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Difficulty] Main Menu scene does not exist." ). This message alone does not change gameplay.
		push_error(
			"[Difficulty] Main Menu scene does not exist."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Write this diagnostic message to Godot Output/Debugger: print("Returning to Main Menu..."). This message alone does not change gameplay.
	print("Returning to Main Menu...")

	### Local variable error starts as get_tree().change_scene_to_file( MAIN_MENU_SCENE_PATH ).
	var error: Error = get_tree().change_scene_to_file(
		MAIN_MENU_SCENE_PATH
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Difficulty] Could not return to Main Menu. " + "Error: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"[Difficulty] Could not return to Main Menu. "
			+ "Error: "
			+ str(error)
		)
