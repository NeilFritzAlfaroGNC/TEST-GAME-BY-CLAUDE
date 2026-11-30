### SCRIPT PURPOSE: Loads/saves the chosen student and outfit and applies their still/animated appearance to a preview sprite.
### HOW TO EDIT: Edit outfit resources and equipped-dress scenes for art. Keep IDs consistent with the catalog. Preview bounds and fitting code control visual size, not purchase ownership.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted

### Constant STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const STATE := preload("res://Shared/scripts/shop/shop_state.gd")


### load_look: Loads look. Follow the statements below for the exact conditions and data changes.
static func load_look() -> Dictionary:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Only run the indented branch when config.load(STATE.EQUIPMENT_PATH) != OK or config.get_value("character", "mode", "token") != "shop". Comparisons/and/or below decide eligibility.
	if config.load(STATE.EQUIPMENT_PATH) != OK or config.get_value("character", "mode", "token") != "shop":
		### Return an empty key/value dictionary to the caller and stop this function.
		return {}
	### Return { "student": StringName(config.get_value("shop", "student", "")), "outfit": StringName(config.get_value("shop", "outfit", "")), "accessor... to the caller and stop this function.
	return {
		"student": StringName(config.get_value("shop", "student", "")),
		"outfit": StringName(config.get_value("shop", "outfit", "")),
		"accessory": StringName(config.get_value("shop", "accessory", "")),
		"name": str(config.get_value("shop", "name", "")),
		"catalog": str(config.get_value("shop", "catalog", "res://data/shop/catalog.tres"))
	}


### save_look: Saves look. Follow the statements below for the exact conditions and data changes. Saving writes player state; changing a default does not automatically erase an existing save.
### Inputs: student: StringName, outfit: StringName, accessory: StringName, display_name: String, catalog: StudentShopCatalog = STATE.CATALOG. Callers supply these values; a value after = is the fallback when omitted.
static func save_look(student: StringName, outfit: StringName, accessory: StringName, display_name: String, catalog: StudentShopCatalog = STATE.CATALOG) -> Error:
	### Only run the indented branch when catalog.find_student(student) == null. Comparisons/and/or below decide eligibility.
	if catalog.find_student(student) == null:
		### Return ERR_INVALID_PARAMETER to the caller and stop this function.
		return ERR_INVALID_PARAMETER
	### Repeat the indented block for category in [0, 1]. The loop variable changes on each pass.
	for category in [0, 1]:
		### Local variable id starts as outfit if category == 0 else accessory; choose the first value when the condition is true, otherwise the second.
		var id: StringName = outfit if category == 0 else accessory
		### Only run the indented branch when id == &"". Comparisons/and/or below decide eligibility.
		if id == &"":
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable item starts as catalog.find_item(id).
		var item := catalog.find_item(id)
		### Only run the indented branch when item == null or item.category != category or not item.fits_student(student) or not STATE.is_owned(item, catalog). Comparisons/and/or below decide eligibility.
		if item == null or item.category != category or not item.fits_student(student) or not STATE.is_owned(item, catalog):
			### Return ERR_UNAUTHORIZED to the caller and stop this function.
			return ERR_UNAUTHORIZED
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Local variable error starts as config.load(STATE.EQUIPMENT_PATH).
	var error := config.load(STATE.EQUIPMENT_PATH)
	### Only run the indented branch when error != OK and error != ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
	if error != OK and error != ERR_FILE_NOT_FOUND:
		### Return error to the caller and stop this function.
		return error
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("character", "mode", "shop")
	config.set_value("character", "mode", "shop")
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("shop", "catalog", catalog.resource_path if not catalog.resource_path.is_empty() else "res://data/shop/catalog.tres")
	config.set_value("shop", "catalog", catalog.resource_path if not catalog.resource_path.is_empty() else "res://data/shop/catalog.tres")
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("shop", "student", student)
	config.set_value("shop", "student", student)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("shop", "outfit", outfit)
	config.set_value("shop", "outfit", outfit)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("shop", "accessory", accessory)
	config.set_value("shop", "accessory", accessory)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("shop", "name", display_name.strip_edges().left(32))
	config.set_value("shop", "name", display_name.strip_edges().left(32))
	### Return STATE.save_config(config, STATE.EQUIPMENT_PATH) to the caller and stop this function.
	return STATE.save_config(config, STATE.EQUIPMENT_PATH)


### clear_layers: Clears layers. Follow the statements below for the exact conditions and data changes.
### Inputs: sprite: AnimatedSprite2D. Callers supply these values; a value after = is the fallback when omitted.
static func clear_layers(sprite: AnimatedSprite2D) -> void:
	### Set sprite.self_modulate to Color.WHITE.
	sprite.self_modulate = Color.WHITE
	### Repeat the indented block for name in ["ShopOutfit", "ShopAccessory"]. The loop variable changes on each pass.
	for name in ["ShopOutfit", "ShopAccessory"]:
		### Local variable child starts as sprite.get_node_or_null(name).
		var child := sprite.get_node_or_null(name)
		### Only run the indented branch when child != null. Comparisons/and/or below decide eligibility.
		if child != null:
			### Destroy this temporary object immediately; do not use its reference afterwards. child.free()
			child.free()


### _set_art: Updates art. Follow the statements below for the exact conditions and data changes.
### Inputs: sprite: AnimatedSprite2D, frames: SpriteFrames, texture: Texture2D, requested: StringName. Callers supply these values; a value after = is the fallback when omitted.
static func _set_art(sprite: AnimatedSprite2D, frames: SpriteFrames, texture: Texture2D, requested: StringName) -> Vector2:
	### Stop this player/timer; this does not free its node. sprite.stop()
	sprite.stop()
	### Only run the indented branch when frames == null and texture != null. Comparisons/and/or below decide eligibility.
	if frames == null and texture != null:
		### Set frames to a new SpriteFrames object.
		frames = SpriteFrames.new()
		### Run frames.add_frame(&"default", texture). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		frames.add_frame(&"default", texture)
		### Set requested to &"default".
		requested = &"default"
	### Only run the indented branch when frames == null. Comparisons/and/or below decide eligibility.
	if frames == null:
		### Return Vector2.ZERO (x and y coordinates) to the caller and stop this function.
		return Vector2.ZERO
	### Local variable names starts as [requested].
	var names: Array[StringName] = [requested]
	### Repeat the indented block for animation in frames.get_animation_names(). The loop variable changes on each pass.
	for animation in frames.get_animation_names():
		### Only run the indented branch when animation not in names. Comparisons/and/or below decide eligibility.
		if animation not in names:
			### Add an item to the end of this ordered list. names.append(animation)
			names.append(animation)
	### Repeat the indented block for animation in names. The loop variable changes on each pass.
	for animation in names:
		### Only run the indented branch when frames.has_animation(animation) and frames.get_frame_count(animation) > 0. Comparisons/and/or below decide eligibility.
		if frames.has_animation(animation) and frames.get_frame_count(animation) > 0:
			### Local variable first starts as frames.get_frame_texture(animation, 0).
			var first := frames.get_frame_texture(animation, 0)
			### Only run the indented branch when first != null. Comparisons/and/or below decide eligibility.
			if first != null:
				### Set sprite.sprite_frames to frames.
				sprite.sprite_frames = frames
				### Set sprite.offset to Vector2.ZERO (x and y coordinates).
				sprite.offset = Vector2.ZERO
				### Set sprite.centered to true (enabled/yes).
				sprite.centered = true
				### Start the named animation or audio player; this does not move a character by itself. sprite.play(animation)
				sprite.play(animation)
				### Return first.get_size() to the caller and stop this function.
				return first.get_size()
	### Return Vector2.ZERO (x and y coordinates) to the caller and stop this function.
	return Vector2.ZERO


### apply: Applies . Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: sprite: AnimatedSprite2D, student: StudentShopStudent, outfit: StudentShopItem, accessory: StudentShopItem, bounds: Vector2. Callers supply these values; a value after = is the fallback when omitted.
static func apply(sprite: AnimatedSprite2D, student: StudentShopStudent, outfit: StudentShopItem, accessory: StudentShopItem, bounds: Vector2) -> bool:
	### Run clear_layers(sprite). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	clear_layers(sprite)
	### Only run the indented branch when student == null. Comparisons/and/or below decide eligibility.
	if student == null:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Only run the indented branch when outfit == null or outfit.id == &"classic_uniform". Comparisons/and/or below decide eligibility.
	if outfit == null or outfit.id == &"classic_uniform":
		### Set outfit to STATE.CATALOG.find_item(STATE.CATALOG.default_outfit(student.id)).
		outfit = STATE.CATALOG.find_item(STATE.CATALOG.default_outfit(student.id))
	### Local variable full_character_scale starts as 1.0.
	var full_character_scale: float = 1.0
	### Local variable dimensions starts as _set_art(sprite, student.sprite_frames, student.texture, student.animation_name).
	var dimensions := _set_art(sprite, student.sprite_frames, student.texture, student.animation_name)
	### Only run the indented branch when outfit != null and outfit.preview_mode == 1. Comparisons/and/or below decide eligibility.
	if outfit != null and outfit.preview_mode == 1:
		### Local variable replacement starts as _set_art(sprite, outfit.get_preview_frames(), outfit.preview_texture if outfit.preview_texture != null else (outfit.icon if outfit.use_ic...; choose the first value when the condition is true, otherwise the second.
		var replacement := _set_art(sprite, outfit.get_preview_frames(), outfit.preview_texture if outfit.preview_texture != null else (outfit.icon if outfit.use_icon_as_preview else null), outfit.animation_name)
		### Only run the indented branch when replacement != Vector2.ZERO. Comparisons/and/or below decide eligibility.
		if replacement != Vector2.ZERO:
			### Set dimensions to replacement.
			dimensions = replacement
			### Set full_character_scale to outfit.preview_scale.
			full_character_scale = outfit.preview_scale
			### Set sprite.offset to outfit.preview_offset.
			sprite.offset = outfit.preview_offset
	### Only run the indented branch when dimensions == Vector2.ZERO. Comparisons/and/or below decide eligibility.
	if dimensions == Vector2.ZERO:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Set sprite.scale to Vector2.ONE * minf(bounds.x / dimensions.x, bounds.y / dimensions.y) * full_character_scale (x and y coordinates).
	sprite.scale = Vector2.ONE * minf(bounds.x / dimensions.x, bounds.y / dimensions.y) * full_character_scale
	### Repeat the indented block for item in [outfit, accessory]. The loop variable changes on each pass.
	for item in [outfit, accessory]:
		### Only run the indented branch when item == null or (item == outfit and item.preview_mode == 1). Comparisons/and/or below decide eligibility.
		if item == null or (item == outfit and item.preview_mode == 1):
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable layer starts as a new node instance of item.overlay_scene.
		var layer := item.overlay_scene.instantiate() as AnimatedSprite2D
		### Only run the indented branch when _set_art(layer, item.get_preview_frames(), item.preview_texture if item.preview_texture != null else (item.icon if item.use_icon_as_previ.... Comparisons/and/or below decide eligibility.
		if _set_art(layer, item.get_preview_frames(), item.preview_texture if item.preview_texture != null else (item.icon if item.use_icon_as_preview else null), item.animation_name) == Vector2.ZERO:
			### Destroy this temporary object immediately; do not use its reference afterwards. layer.free()
			layer.free()
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Show this CanvasItem again. layer.show()
		layer.show()
		### Set layer.name to "ShopOutfit" if item == outfit else "ShopAccessory"; choose the first value when the condition is true, otherwise the second.
		layer.name = "ShopOutfit" if item == outfit else "ShopAccessory"
		### Set layer.position to item.preview_offset. position is parent-local; global_position uses the canvas/world coordinate space.
		layer.position = item.preview_offset
		### Set layer.scale to Vector2.ONE * item.preview_scale (x and y coordinates).
		layer.scale = Vector2.ONE * item.preview_scale
		### Attach the node to this parent so it enters the scene tree and receives callbacks. sprite.add_child(layer)
		sprite.add_child(layer)
	### Return true (enabled/yes) to the caller and stop this function.
	return true


### apply_saved: Applies saved. Follow the statements below for the exact conditions and data changes.
### Inputs: sprite: AnimatedSprite2D, bounds: Vector2. Callers supply these values; a value after = is the fallback when omitted.
static func apply_saved(sprite: AnimatedSprite2D, bounds: Vector2) -> bool:
	### Local variable look starts as load_look().
	var look := load_look()
	### Only run the indented branch when look.is_empty(). Comparisons/and/or below decide eligibility.
	if look.is_empty():
		### Local variable config starts as a new ConfigFile object.
		var config := ConfigFile.new()
		### Local variable error starts as config.load(STATE.EQUIPMENT_PATH).
		var error := config.load(STATE.EQUIPMENT_PATH)
		### Only run the indented branch when error != OK and error != ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
		if error != OK and error != ERR_FILE_NOT_FOUND:
			### Return false (disabled/no) to the caller and stop this function.
			return false
		### Only run the indented branch when config.get_value("character", "mode", "token") == "token" and str(config.get_value("character", "token_id", "")) != "". Comparisons/and/or below decide eligibility.
		if config.get_value("character", "mode", "token") == "token" and str(config.get_value("character", "token_id", "")) != "":
			### Return false (disabled/no) to the caller and stop this function.
			return false
		### Local variable default_catalog starts as STATE.CATALOG.
		var default_catalog: StudentShopCatalog = STATE.CATALOG
		### Return apply(sprite, default_catalog.find_student(&"student_female"), default_catalog.find_item(default_catalog.default_outfit(&"student_female"... to the caller and stop this function.
		return apply(sprite, default_catalog.find_student(&"student_female"), default_catalog.find_item(default_catalog.default_outfit(&"student_female")), null, bounds)
	### Local variable catalog starts as STATE.CATALOG.
	var catalog: StudentShopCatalog = STATE.CATALOG
	### Only run the indented branch when ResourceLoader.exists(look.catalog). Comparisons/and/or below decide eligibility.
	if ResourceLoader.exists(look.catalog):
		### Local variable saved_catalog starts as the resource loaded from look.catalog) as StudentShopCatalog.
		var saved_catalog := load(look.catalog) as StudentShopCatalog
		### Only run the indented branch when saved_catalog != null. Comparisons/and/or below decide eligibility.
		if saved_catalog != null:
			### Set catalog to saved_catalog.
			catalog = saved_catalog
	### Return apply(sprite, catalog.find_student(look.student), catalog.find_item(look.outfit), catalog.find_item(look.accessory), bounds) to the caller and stop this function.
	return apply(sprite, catalog.find_student(look.student), catalog.find_item(look.outfit), catalog.find_item(look.accessory), bounds)
