### SCRIPT PURPOSE: Shows saved stars for a map location and selected difficulty, with editable icon size and spacing.
### HOW TO EDIT: Edit Level ID, Difficulty, filled/empty textures and Star Layout on the node. Earned Stars can be used for visual preview; saved progress refreshes it in play.
### USED BY: res://Shared/scenes/level_map/level_map.tscn, res://Shared/scenes/ui/map_level_stars.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Run this script in the editor too, so Inspector/preview changes can update before Play. Editor guards below prevent gameplay work while editing.
@tool
### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### Inspector heading @export_group("Level Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Level Settings")
### level_id: Saved level key used for star lookups. Keep it consistent with ProgressManager and result screens.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("cafeteria_level_1", "canteen_level_2", "Tanjangco Hall") var level_id: String = "cafeteria_level_1"
### difficulty: Difficulty used for the star lookup; Current follows the map selection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Current", "Easy", "Normal", "Hard") var difficulty: String = "Current"

### Runtime state show_current_run starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var show_current_run := false

### Inspector heading @export_group("Star Appearance"). This organizes fields; it does not change their values or gameplay.
@export_group("Star Appearance")
### filled_star_texture: Image assigned to an earned star.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var filled_star_texture: Texture2D:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set filled_star_texture to value.
		filled_star_texture = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### empty_star_texture: Image assigned to an unearned star.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var empty_star_texture: Texture2D:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set empty_star_texture to value.
		empty_star_texture = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### star_width: Star width layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(4.0, 64.0, 1.0, "suffix:px") var star_width: float = 18.0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set star_width to value.
		star_width = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### star_height: Star height layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(4.0, 64.0, 1.0, "suffix:px") var star_height: float = 18.0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set star_height to value.
		star_height = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### Inspector heading @export_group("Star Layout"). This organizes fields; it does not change their values or gameplay.
@export_group("Star Layout")
### star_spacing: Star spacing layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 40.0, 1.0, "suffix:px") var star_spacing: float = 8.0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set star_spacing to value.
		star_spacing = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### horizontal_offset: Horizontal offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var horizontal_offset: float = 0.0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set horizontal_offset to value.
		horizontal_offset = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### vertical_offset: Vertical offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var vertical_offset: float = 0.0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set vertical_offset to value.
		vertical_offset = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### Inspector heading @export_group("Star Progress"). This organizes fields; it does not change their values or gameplay.
@export_group("Star Progress")
### earned_stars: Displayed star count; runtime saved-progress refresh can replace an Inspector preview value.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 3, 1) var earned_stars: int = 0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set earned_stars to value.
		earned_stars = value
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()

### Runtime state _earned_stars starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _earned_stars := 0
### Wait until this node is ready, then store _sprites = [$Star1, $Star2, $Star3]. Keep the node path/name valid if you rename scene children.
@onready var _sprites: Array[Sprite2D] = [$Star1, $Star2, $Star3]


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Only run the indented branch when Engine.is_editor_hint(). Comparisons/and/or below decide eligibility.
	if Engine.is_editor_hint():
		### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_sprites()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run refresh_stars(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		refresh_stars()


### refresh_stars: Refreshes stars. Follow the statements below for the exact conditions and data changes.
func refresh_stars() -> void:
	### Only run the indented branch when Engine.is_editor_hint(). Comparisons/and/or below decide eligibility.
	if Engine.is_editor_hint():
		### Stop this function now; no later statements in this call run.
		return
	### Local variable rating_difficulty starts as ProgressManager.current_difficulty if difficulty == "Current" else difficulty.to_lower(); choose the first value when the condition is true, otherwise the second.
	var rating_difficulty: String = ProgressManager.current_difficulty if difficulty == "Current" else difficulty.to_lower()
	### Local variable save_id starts as "scene3_level_3" if level_id == "Tanjangco Hall" else level_id; choose the first value when the condition is true, otherwise the second.
	var save_id := "scene3_level_3" if level_id == "Tanjangco Hall" else level_id
	### Run set_earned_stars(ProgressManager.get_level_stars(rating_difficulty, save_id)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_earned_stars(ProgressManager.get_level_stars(rating_difficulty, save_id))


### set_earned_stars: Updates earned stars. Follow the statements below for the exact conditions and data changes.
### Inputs: amount: int. Callers supply these values; a value after = is the fallback when omitted.
func set_earned_stars(amount: int) -> void:
	### Set _earned_stars to a value constrained to the lower/upper bounds in clampi(amount, 0, 3).
	_earned_stars = clampi(amount, 0, 3)
	### Run _update_sprites(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_sprites()


### _update_sprites: Updates sprites. Follow the statements below for the exact conditions and data changes.
func _update_sprites() -> void:
	### Only run the indented branch when not is_node_ready(). Comparisons/and/or below decide eligibility.
	if not is_node_ready():
		### Stop this function now; no later statements in this call run.
		return

	### Local variable visible_rating starts as earned_stars if Engine.is_editor_hint() else _earned_stars; choose the first value when the condition is true, otherwise the second.
	var visible_rating := earned_stars if Engine.is_editor_hint() else _earned_stars
	### Local variable step starts as star_width + star_spacing.
	var step := star_width + star_spacing
	### Repeat the indented block for i in range(_sprites.size()). The loop variable changes on each pass.
	for i in range(_sprites.size()):
		### Local variable sprite starts as _sprites[i].
		var sprite := _sprites[i]
		### Set sprite.position to Vector2(horizontal_offset + (i - 1) * step, vertical_offset) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		sprite.position = Vector2(horizontal_offset + (i - 1) * step, vertical_offset)
		### Set sprite.texture to filled_star_texture if i < visible_rating else empty_star_texture; choose the first value when the condition is true, otherwise the second.
		sprite.texture = filled_star_texture if i < visible_rating else empty_star_texture
		### Only run the indented branch when sprite.texture != null. Comparisons/and/or below decide eligibility.
		if sprite.texture != null:
			### Set sprite.scale to Vector2(star_width, star_height) / sprite.texture.get_size() (x and y coordinates).
			sprite.scale = Vector2(star_width, star_height) / sprite.texture.get_size()
