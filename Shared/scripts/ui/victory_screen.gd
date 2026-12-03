### SCRIPT PURPOSE: Shows current-run stars, coin/token rewards and next/retry/map buttons with bounded reward scrolling.
### HOW TO EDIT: Edit victory_screen.tscn for appearance; Reward Layout sets columns, spacing and height cap. Level 3 uses Retry instead of a next level.
### USED BY: res://Shared/scenes/victory/victory_screen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.


### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### Constant EDITABLE_LAYOUT = the resource loaded from "res://Shared/scripts/ui/editable_dynamic_layout.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const EDITABLE_LAYOUT := preload("res://Shared/scripts/ui/editable_dynamic_layout.gd")

# ==================================================
# SHARED VICTORY SCREEN
# ==================================================

### Constant COIN = the resource loaded from "res://Shared/scenes/ui/coin.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const COIN := preload("res://Shared/scenes/ui/coin.tscn")
### Constant TOKEN_SLOT = the resource loaded from "res://Shared/scenes/character_codex/CodexTokenSlot.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_SLOT := preload("res://Shared/scenes/character_codex/CodexTokenSlot.tscn")
### Constant TOKEN_UNLOCKS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_UNLOCKS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Constant LEVEL_MAP_SCENE_PATH = "res://Shared/scenes/level_map/level_map.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_MAP_SCENE_PATH := "res://Shared/scenes/level_map/level_map.tscn"
### Constant CANTEEN_STORY_SCENE_PATH = "res://Level2/scenes/story/canteen_story_scene.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const CANTEEN_STORY_SCENE_PATH := "res://Level2/scenes/story/canteen_story_scene.tscn"
### Constant TANJANGCO_STORY_SCENE_PATH = "res://Level3/scenes/story/story_scene_level3.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const TANJANGCO_STORY_SCENE_PATH := "res://Level3/scenes/story/story_scene_level3.tscn"
### Constant TANJANGCO_BATTLE_SCENE_PATH = "res://Level3/scenes/battle/battle_scene_level3.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const TANJANGCO_BATTLE_SCENE_PATH := "res://Level3/scenes/battle/battle_scene_level3.tscn"

### Constant CAFETERIA_LEVEL_ID = "cafeteria_level_1". Used as a shared fixed value; change its definition rather than assigning it later.
const CAFETERIA_LEVEL_ID := "cafeteria_level_1"
### Constant CANTEEN_LEVEL_ID = "canteen_level_2". Used as a shared fixed value; change its definition rather than assigning it later.
const CANTEEN_LEVEL_ID := "canteen_level_2"
### Constant TANJANGCO_LEVEL_ID = "scene3_level_3". Used as a shared fixed value; change its definition rather than assigning it later.
const TANJANGCO_LEVEL_ID := "scene3_level_3"

### Wait until this node is ready, then store victory_label = ( $ColorRect/CenterContainer/VBoxContainer/VictoryLabel ). Keep the node path/name valid if you rename scene children.
@onready var victory_label: TextureRect = (
	$ColorRect/CenterContainer/VBoxContainer/VictoryLabel
)

### Wait until this node is ready, then store stars = ( $ColorRect/CenterContainer/VBoxContainer/LevelStars ). Keep the node path/name valid if you rename scene children.
@onready var stars: Control = (
	$ColorRect/CenterContainer/VBoxContainer/LevelStars
)

### Wait until this node is ready, then store next_level_button = ( $ColorRect/CenterContainer/VBoxContainer/NextLevelButton ). Keep the node path/name valid if you rename scene children.
@onready var next_level_button: Button = (
	$ColorRect/CenterContainer/VBoxContainer/NextLevelButton
)

### Wait until this node is ready, then store map_button = ( $ColorRect/CenterContainer/VBoxContainer/MapButton ). Keep the node path/name valid if you rename scene children.
@onready var map_button: Button = (
	$ColorRect/CenterContainer/VBoxContainer/MapButton
)

### Inspector heading @export_group("Reward Layout"). This organizes fields; it does not change their values or gameplay.
@export_group("Reward Layout")
### reward_columns: Number of reward cells per victory-screen row.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,12,1) var reward_columns: int = 6
### reward_spacing: Reward spacing layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var reward_spacing := Vector2(4,4)
### reward_maximum_height: Reward maximum height layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(24.0,300.0,1.0) var reward_maximum_height: float = 88.0
### content_spacing: Content spacing layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,40.0,1.0) var content_spacing: float = 14.0
### auto_layout_content: Toggle auto layout content. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_layout_content: bool = true
@export var retry_artwork: Texture2D
### reward_cell_scene: Scene template(s) for reward cell scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var reward_cell_scene: PackedScene = preload("res://Shared/scenes/victory/reward_cell.tscn")
### Runtime state transition_started starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var transition_started: bool = false


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
### Capture the final gameplay frame before the battle scene closes.
static func capture_battle_backdrop(viewport: Viewport) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var frame := viewport.get_texture().get_image()
	if frame == null or frame.is_empty():
		return
	### Downsample once, then let the backdrop's linear filtering softly upscale it.
	frame.resize(maxi(1, roundi(frame.get_width() / 3.0)), maxi(1, roundi(frame.get_height() / 3.0)), Image.INTERPOLATE_BILINEAR)
	ProgressManager.set_meta(&"victory_battle_backdrop", ImageTexture.create_from_image(frame))

func _ready() -> void:
	if ProgressManager.has_meta(&"victory_battle_backdrop"):
		$ColorRect/BattleBackdrop.texture = ProgressManager.get_meta(&"victory_battle_backdrop")
		ProgressManager.remove_meta(&"victory_battle_backdrop")
	### Only run the indented branch when not map_button.pressed.is_connected( _on_map_pressed ). Comparisons/and/or below decide eligibility.
	if not map_button.pressed.is_connected(
		_on_map_pressed
	):
		### Connect this signal to its callback: map_button.pressed.connect( _on_map_pressed ). The callback runs when the event is emitted, not at connection time.
		map_button.pressed.connect(
			_on_map_pressed
		)

	### Only run the indented branch when not next_level_button.pressed.is_connected( _on_next_level_pressed ). Comparisons/and/or below decide eligibility.
	if not next_level_button.pressed.is_connected(
		_on_next_level_pressed
	):
		### Connect this signal to its callback: next_level_button.pressed.connect( _on_next_level_pressed ). The callback runs when the event is emitted, not at connection time.
		next_level_button.pressed.connect(
			_on_next_level_pressed
		)

	### Run _refresh_stars(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_stars()
	### Run _configure_next_level_button(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_configure_next_level_button()
	### Run _show_token_rewards(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_token_rewards()
	### Schedule call_deferred("_layout_victory_content") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_layout_victory_content")

	### Write this diagnostic message to Godot Output/Debugger: print("[Victory] Screen initialized."). This message alone does not change gameplay.
	print("[Victory] Screen initialized.")
	### Write this diagnostic message to Godot Output/Debugger: print( "[Victory] Completed level: ", ProgressManager.last_completed_level_id ). This message alone does not change gameplay.
	print(
		"[Victory] Completed level: ",
		ProgressManager.last_completed_level_id
	)


# ==================================================
# REFRESH VICTORY STARS
# ==================================================

### _show_token_rewards: Displays token rewards. Follow the statements below for the exact conditions and data changes.
func _show_token_rewards() -> void:
	### Local variable rewards starts as PackedStringArray().
	var rewards := PackedStringArray()
	### Only run the indented branch when ProgressManager.has_meta(TOKEN_UNLOCKS.REWARD_META). Comparisons/and/or below decide eligibility.
	if ProgressManager.has_meta(TOKEN_UNLOCKS.REWARD_META):
		### Set rewards to ProgressManager.get_meta(TOKEN_UNLOCKS.REWARD_META).
		rewards = ProgressManager.get_meta(TOKEN_UNLOCKS.REWARD_META)
		### Clear this runtime metadata key. ProgressManager.remove_meta(TOKEN_UNLOCKS.REWARD_META)
		ProgressManager.remove_meta(TOKEN_UNLOCKS.REWARD_META)
	### Local variable coins starts as int(ProgressManager.get_meta("shop_victory_coins", 0)).
	var coins := int(ProgressManager.get_meta("shop_victory_coins", 0))
	### Only run the indented branch when ProgressManager.has_meta("shop_victory_coins"). Comparisons/and/or below decide eligibility.
	if ProgressManager.has_meta("shop_victory_coins"):
		### Clear this runtime metadata key. ProgressManager.remove_meta("shop_victory_coins")
		ProgressManager.remove_meta("shop_victory_coins")
	### Local variable reward_list starts as the scene node $ColorRect/CenterContainer/VBoxContainer/TokenRewards (% uses a scene-unique name; $ uses a node path).
	var reward_list: Control = $ColorRect/CenterContainer/VBoxContainer/TokenRewards
	### Local variable grid starts as reward_list.get_node("Grid").
	var scroll: Control = reward_list.get_node("RewardScroll")
	var grid: Control = scroll.get_node("Grid")
	### Repeat the indented block for child in grid.get_children():grid.remove_child(child);child.queue_free(). The loop variable changes on each pass.
	for child in grid.get_children():grid.remove_child(child);child.queue_free()
	### Set reward_list.visible to not rewards.is_empty() or coins > 0. This controls display visibility; hidden nodes are not automatically removed.
	reward_list.visible = not rewards.is_empty() or coins > 0
	### Only run the indented branch when not reward_list.visible:return. Comparisons/and/or below decide eligibility.
	if not reward_list.visible:return
	### Local variable quantities starts as an empty key/value dictionary.
	var quantities := {}
	### Repeat the indented block for reward in rewards:quantities[reward] = int(quantities.get(reward,0)) + 1. The loop variable changes on each pass.
	for reward in rewards:quantities[reward] = int(quantities.get(reward,0)) + 1
	### Only run the indented branch when coins > 0. Comparisons/and/or below decide eligibility.
	if coins > 0:
		### Local variable cell starts as _reward_cell(grid,coins).
		var cell := _reward_cell(grid,coins)
		### Show this CanvasItem again. cell.get_node("Coin").show()
		cell.get_node("Coin").show()
		### Hide this CanvasItem; it remains in the scene tree. cell.get_node("Token").hide()
		cell.get_node("Token").hide()
	### Repeat the indented block for reward: String in quantities. The loop variable changes on each pass.
	for reward: String in quantities:
		### Local variable cell starts as _reward_cell(grid,int(quantities[reward])).
		var cell := _reward_cell(grid,int(quantities[reward]))
		### Hide this CanvasItem; it remains in the scene tree. cell.get_node("Coin").hide()
		cell.get_node("Coin").hide()
		### Local variable slot starts as cell.get_node("Token") as CodexEntrySlot.
		var slot := cell.get_node("Token") as CodexEntrySlot
		### Show this CanvasItem again. slot.show()
		slot.show()
		### Local variable entry starts as a new CodexEntryData object.
		var entry := CodexEntryData.new()
		### Set entry.unlocked to true (enabled/yes).
		entry.unlocked = true
		### Set entry.icon to _reward_visual(reward).
		entry.icon = _reward_visual(reward)
		### Run slot.set_entry(entry). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		slot.set_entry(entry)
		### Set slot.tooltip_text to reward.
		slot.tooltip_text = reward
	### Fit whole cells inside the editable rewards box. Additional rows scroll vertically.
	var cell_width := 0.0
	for cell: Control in grid.get_children():
		cell_width = maxf(cell_width, maxf(cell.size.x, cell.get_combined_minimum_size().x))
	var columns_that_fit := floori((scroll.size.x - 8.0 + reward_spacing.x) / (cell_width + reward_spacing.x))
	var columns := clampi(columns_that_fit, 1, mini(reward_columns, grid.get_child_count()))
	EDITABLE_LAYOUT.grid(grid, columns, reward_spacing)
	grid.size = grid.custom_minimum_size
	grid.position.x = maxf(0.0, (scroll.size.x - grid.size.x) * 0.5)
	grid.position.y = maxf(0.0, (scroll.size.y - grid.size.y) * 0.5)
	### Center an incomplete final row within the same rewards box.
	var final_row_count := grid.get_child_count() % columns
	if final_row_count > 0:
		var row_inset := (columns - final_row_count) * (cell_width + reward_spacing.x) * 0.5
		for index in range(grid.get_child_count() - final_row_count, grid.get_child_count()):
			var cell := grid.get_child(index) as Control
			cell.position.x += row_inset

### _reward_cell: Reward cell. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: grid: Control,count: int. Callers supply these values; a value after = is the fallback when omitted.
func _reward_cell(grid: Control,count: int) -> Control:
	### Local variable cell starts as a new node instance of reward_cell_scene.
	var cell := reward_cell_scene.instantiate() as Control
	### Attach the node to this parent so it enters the scene tree and receives callbacks. grid.add_child(cell)
	grid.add_child(cell)
	### Set cell.get_node("Quantity").text to str(count).
	cell.get_node("Quantity").text = str(count)
	### Return cell to the caller and stop this function.
	return cell


### _reward_visual: Reward visual. Follow the statements below for the exact conditions and data changes.
### Inputs: reward: String. Callers supply these values; a value after = is the fallback when omitted.
func _reward_visual(reward: String) -> Texture2D:
	### Local variable entries starts as TOKEN_UNLOCKS.ENTRIES.values().
	var entries: Array = TOKEN_UNLOCKS.ENTRIES.values()
	### Repeat the indented block for entry in TOKEN_UNLOCKS.CODEX_DATABASE.entries. The loop variable changes on each pass.
	for entry in TOKEN_UNLOCKS.CODEX_DATABASE.entries:
		### Only run the indented branch when entry is CodexTokenEntry. Comparisons/and/or below decide eligibility.
		if entry is CodexTokenEntry:
			### Add an item to the end of this ordered list. entries.append(entry)
			entries.append(entry)
	### Repeat the indented block for entry: CodexTokenEntry in entries. The loop variable changes on each pass.
	for entry: CodexTokenEntry in entries:
		### Only run the indented branch when reward == entry.display_name + " Info". Comparisons/and/or below decide eligibility.
		if reward == entry.display_name + " Info":
			### Return entry.icon to the caller and stop this function.
			return entry.icon
		### Repeat the indented block for animation: CodexAnimationData in entry.animations. The loop variable changes on each pass.
		for animation: CodexAnimationData in entry.animations:
			### Only run the indented branch when animation != null and reward == entry.display_name + " " + animation.display_name. Comparisons/and/or below decide eligibility.
			if animation != null and reward == entry.display_name + " " + animation.display_name:
				### Return animation.token_icon if animation.token_icon != null else entry.icon; choose the first value when the condition is true, otherwise the second to the caller and stop this function.
				return animation.token_icon if animation.token_icon != null else entry.icon
	### Return null (no object/value assigned) to the caller and stop this function.
	return null


### _refresh_stars: Refreshes stars. Follow the statements below for the exact conditions and data changes.
func _refresh_stars() -> void:
	### Only run the indented branch when not is_instance_valid(stars). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(stars):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Victory] LevelStars instance is missing." ). This message alone does not change gameplay.
		push_error(
			"[Victory] LevelStars instance is missing."
		)
		### Stop this function now; no later statements in this call run.
		return

	# Victory displays stars earned during this run.
	### Only run the indented branch when _has_property(stars, "show_current_run"). Comparisons/and/or below decide eligibility.
	if _has_property(stars, "show_current_run"):
		### Run stars.set("show_current_run", true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		stars.set("show_current_run", true)

	### Only run the indented branch when stars.has_method("refresh_stars"). Comparisons/and/or below decide eligibility.
	if stars.has_method("refresh_stars"):
		### Invoke the method named by the string at runtime; spelling must match the target script. stars.call("refresh_stars")
		stars.call("refresh_stars")
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Victory] LevelStars is missing refresh_stars()." ). This message alone does not change gameplay.
		push_error(
			"[Victory] LevelStars is missing refresh_stars()."
		)


# ==================================================
# CHECK OBJECT PROPERTY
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
# CONFIGURE NEXT LEVEL BUTTON
# ==================================================

### _configure_next_level_button: Configures next level button. Follow the statements below for the exact conditions and data changes.
func _configure_next_level_button() -> void:
	### Local variable completed_level starts as ProgressManager.last_completed_level_id.
	var completed_level: String = ProgressManager.last_completed_level_id
	### Set next_level_button.text to "RETRY" if completed_level == TANJANGCO_LEVEL_ID else "NEXT LEVEL"; choose the first value when the condition is true, otherwise the second.
	var retry := completed_level == TANJANGCO_LEVEL_ID
	var image := next_level_button.get_node_or_null("ButtonImage") as TextureRect
	next_level_button.accessibility_name = "Retry" if retry else "Next Level"
	if retry and image and retry_artwork:
		image.texture = retry_artwork
	elif image == null:
		next_level_button.text = "RETRY" if completed_level == TANJANGCO_LEVEL_ID else "NEXT LEVEL"
	### Set next_level_button.disabled to _next_action_path().is_empty().
	next_level_button.disabled = _next_action_path().is_empty()


### _next_action_path: Next action path. Follow the statements below for the exact conditions and data changes.
func _next_action_path() -> String:
	### Choose a branch by comparing ProgressManager.last_completed_level_id with the patterns below; _ is the default pattern.
	match ProgressManager.last_completed_level_id:
		### Match this case/pattern CAFETERIA_LEVEL_ID, then run its indented block.
		CAFETERIA_LEVEL_ID:
			### Return CANTEEN_STORY_SCENE_PATH if ProgressManager.is_canteen_unlocked() else ""; choose the first value when the condition is true, otherwise the second to the caller and stop this function.
			return CANTEEN_STORY_SCENE_PATH if ProgressManager.is_canteen_unlocked() else ""
		### Match this case/pattern CANTEEN_LEVEL_ID, then run its indented block.
		CANTEEN_LEVEL_ID:
			### Return TANJANGCO_STORY_SCENE_PATH to the caller and stop this function.
			return TANJANGCO_STORY_SCENE_PATH
		### Match this case/pattern TANJANGCO_LEVEL_ID, then run its indented block.
		TANJANGCO_LEVEL_ID:
			### Return TANJANGCO_BATTLE_SCENE_PATH to the caller and stop this function.
			return TANJANGCO_BATTLE_SCENE_PATH
	### Return "" to the caller and stop this function.
	return ""


# ==================================================
# RETURN TO LEVEL MAP
# ==================================================

### _on_map_pressed: Signal/event handler for map pressed. The connection (usually in _ready) decides when this runs.
func _on_map_pressed() -> void:
	### Only run the indented branch when transition_started. Comparisons/and/or below decide eligibility.
	if transition_started:
		### Stop this function now; no later statements in this call run.
		return

	### Write this diagnostic message to Godot Output/Debugger: print("[Victory] Returning to Level Map."). This message alone does not change gameplay.
	print("[Victory] Returning to Level Map.")

	### Run _change_scene(LEVEL_MAP_SCENE_PATH). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_change_scene(LEVEL_MAP_SCENE_PATH)


# ==================================================
# NEXT LEVEL BUTTON
# ==================================================

### _on_next_level_pressed: Signal/event handler for next level pressed. The connection (usually in _ready) decides when this runs.
func _on_next_level_pressed() -> void:
	### Local variable path starts as _next_action_path().
	var path := _next_action_path()
	### Only run the indented branch when not path.is_empty(). Comparisons/and/or below decide eligibility.
	if not path.is_empty():
		### Run _change_scene(path). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_change_scene(path)


# ==================================================
# CHANGE SCENE
# ==================================================

### _change_scene: Changes scene. Follow the statements below for the exact conditions and data changes.
### Inputs: scene_path: String. Callers supply these values; a value after = is the fallback when omitted.
func _change_scene(scene_path: String) -> void:
	### Only run the indented branch when transition_started. Comparisons/and/or below decide eligibility.
	if transition_started:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not ResourceLoader.exists(scene_path). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(scene_path):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Victory] Scene not found: " + scene_path ). This message alone does not change gameplay.
		push_error(
			"[Victory] Scene not found: " + scene_path
		)
		### Stop this function now; no later statements in this call run.
		return

	### Set transition_started to true (enabled/yes).
	transition_started = true

	### Local variable error starts as get_tree().change_scene_to_file( scene_path ).
	var error: Error = get_tree().change_scene_to_file(
		scene_path
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set transition_started to false (disabled/no).
		transition_started = false

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Victory] Could not load scene. Error: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"[Victory] Could not load scene. Error: "
			+ str(error)
		)


### _layout_victory_content: Layout victory content. Follow the statements below for the exact conditions and data changes.
func _layout_victory_content() -> void:
	### Only run the indented branch when not auto_layout_content:return. Comparisons/and/or below decide eligibility.
	if not auto_layout_content:return
	### Local variable column starts as victory_label.get_parent().
	var column: Control = victory_label.get_parent()
	### Set stars.size.y to the larger value from maxf(stars.size.y, 42.0).
	stars.size.y = maxf(stars.size.y, 42.0)
	### Local variable rewards starts as column.get_node_or_null("TokenRewards") as Control.
	var rewards := column.get_node_or_null("TokenRewards") as Control
	### Only run the indented branch when rewards != null. Comparisons/and/or below decide eligibility.
	if rewards != null:
		### Set rewards.size to rewards.custom_minimum_size.
		rewards.size = rewards.custom_minimum_size
	### Run EDITABLE_LAYOUT.vertical(column, content_spacing, true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	EDITABLE_LAYOUT.vertical(column, content_spacing, true)
