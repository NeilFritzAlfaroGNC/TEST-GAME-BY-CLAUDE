### SCRIPT PURPOSE: Defines one purchasable or initially owned outfit/accessory, its compatibility, price, art and equipped preview scene.
### HOW TO EDIT: Edit the item resource. School uniforms are Initially Owned and hidden from the shop through Available In Shop. Equipped Scene supplies the front image and animation.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type StudentShopItem so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name StudentShopItem
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource

### id: Persistent resource identifier. Saved ownership/unlocks refer to this key; renaming a display label is safer than changing an existing ID.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var id: StringName
### display_name: Displayed display name. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var display_name: String = ""
### category: Category choice used by the owning resource; use the matching enum/category IDs in the filtering code.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Outfit", "Accessory") var category: int = 0
### description: Displayed description. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var description: String = ""
### price: Coin purchase cost; changing it does not remove ownership from existing saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 1000000, 1) var price: int = 0
### initially_owned: Grants this item without purchase when ownership is checked, as with school uniforms.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var initially_owned: bool = false
### available_in_shop: Controls whether the item can be offered/bought in the shop; uniforms can stay wardrobe-only.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var available_in_shop: bool = true
### icon: Small texture used on item/token cards.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var icon: Texture2D
### compatible_students: Student IDs allowed to wear this item; keep IDs matched to the student catalog.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var compatible_students: Array[StringName] = []

### Inspector heading @export_group("Character Preview"). This organizes fields; it does not change their values or gameplay.
@export_group("Character Preview")
### use_icon_as_preview: Toggle use icon as preview. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var use_icon_as_preview: bool = true
### equipped_scene: Scene template(s) for equipped scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var equipped_scene: PackedScene
### overlay_scene: Scene template(s) for overlay scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var overlay_scene: PackedScene = preload("res://Shared/scenes/ui/sprite_layer.tscn")
### preview_texture: Still outfit preview texture when its configured preview path uses a texture.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var preview_texture: Texture2D
### preview_frames: Animated outfit preview frames when the configured preview path uses SpriteFrames.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var preview_frames: SpriteFrames
### animation_name: Exact animation key in the assigned SpriteFrames; spelling/case must match the resource.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animation_name: StringName = &"default"
### preview_mode: Choose whether preview art overlays the student or represents the full character.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Overlay", "Full Character") var preview_mode: int = 0
### preview_offset: Preview offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var preview_offset: Vector2 = Vector2.ZERO
### preview_scale: Additional preview-art size multiplier; 1 keeps the fitted scale.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.01, 10.0, 0.01) var preview_scale: float = 1.0


### fits_student: Checks whether the student ID is allowed by the item compatibility list.
### Inputs: student_id: StringName. Callers supply these values; a value after = is the fallback when omitted.
func fits_student(student_id: StringName) -> bool:
	### Return compatible_students.is_empty() or student_id in compatible_students to the caller and stop this function.
	return compatible_students.is_empty() or student_id in compatible_students


### get_icon: Returns the best available item-card icon using the configured art fallbacks below.
func get_icon() -> Texture2D:
	### Only run the indented branch when icon != null. Comparisons/and/or below decide eligibility.
	if icon != null:
		### Return icon to the caller and stop this function.
		return icon
	### Only run the indented branch when preview_texture != null. Comparisons/and/or below decide eligibility.
	if preview_texture != null:
		### Return preview_texture to the caller and stop this function.
		return preview_texture
	### Only run the indented branch when preview_frames != null and preview_frames.has_animation(animation_name). Comparisons/and/or below decide eligibility.
	if preview_frames != null and preview_frames.has_animation(animation_name):
		### Only run the indented branch when preview_frames.get_frame_count(animation_name) > 0. Comparisons/and/or below decide eligibility.
		if preview_frames.get_frame_count(animation_name) > 0:
			### Return preview_frames.get_frame_texture(animation_name, 0) to the caller and stop this function.
			return preview_frames.get_frame_texture(animation_name, 0)
	### Return null (no object/value assigned) to the caller and stop this function.
	return null


### has_preview_art: Checks has preview art and returns true/false; callers use the result to allow or reject the next action.
func has_preview_art() -> bool:
	### Only run the indented branch when equipped_scene != null. Comparisons/and/or below decide eligibility.
	if equipped_scene != null:
		### Return true (enabled/yes) to the caller and stop this function.
		return true
	### Only run the indented branch when preview_texture != null or (use_icon_as_preview and icon != null). Comparisons/and/or below decide eligibility.
	if preview_texture != null or (use_icon_as_preview and icon != null):
		### Return true (enabled/yes) to the caller and stop this function.
		return true
	### Only run the indented branch when preview_frames != null. Comparisons/and/or below decide eligibility.
	if preview_frames != null:
		### Repeat the indented block for animation in preview_frames.get_animation_names(). The loop variable changes on each pass.
		for animation in preview_frames.get_animation_names():
			### Only run the indented branch when preview_frames.get_frame_count(animation) > 0. Comparisons/and/or below decide eligibility.
			if preview_frames.get_frame_count(animation) > 0:
				### Return true (enabled/yes) to the caller and stop this function.
				return true
	### Return false (disabled/no) to the caller and stop this function.
	return false


### get_preview_frames: Returns preview frames. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func get_preview_frames() -> SpriteFrames:
	### Only run the indented branch when equipped_scene != null. Comparisons/and/or below decide eligibility.
	if equipped_scene != null:
		### Local variable instance starts as a new node instance of equipped_scene.
		var instance := equipped_scene.instantiate()
		### Local variable frames is declared here; its type constrains values assigned later.
		var frames: SpriteFrames
		### Only run the indented branch when instance is AnimatedSprite2D. Comparisons/and/or below decide eligibility.
		if instance is AnimatedSprite2D:
			### Set frames to instance.sprite_frames.
			frames = instance.sprite_frames
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()
		### Only run the indented branch when frames != null. Comparisons/and/or below decide eligibility.
		if frames != null:
			### Return frames to the caller and stop this function.
			return frames
	### Return preview_frames to the caller and stop this function.
	return preview_frames
