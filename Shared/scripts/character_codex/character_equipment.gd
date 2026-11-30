### SCRIPT PURPOSE: Reads collected Codex characters and saves the selected token character; fits its sprite into preview bounds.
### HOW TO EDIT: Change token entries in data resources rather than changing their IDs here. apply_preview controls fitting, animation and the unknown-character fallback.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted

### Constant SAVE_PATH = "user://character_codex.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH := "user://character_codex.cfg"
### Constant SHOP_STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP_STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### Constant TOKENS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKENS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")


### unlocked_characters: Unlocked characters. Follow the statements below for the exact conditions and data changes.
static func unlocked_characters() -> Array[CodexTokenEntry]:
	### Local variable config starts as TOKENS.load_unlocks().
	var config := TOKENS.load_unlocks()
	### Local variable entries starts as an empty ordered list.
	var entries: Array[CodexTokenEntry] = []
	### Repeat the indented block for entry: CodexTokenEntry in TOKENS.ENTRIES.values(). The loop variable changes on each pass.
	for entry: CodexTokenEntry in TOKENS.ENTRIES.values():
		### Only run the indented branch when TOKENS.is_unlocked(config, entry.id, TOKENS.INFO). Comparisons/and/or below decide eligibility.
		if TOKENS.is_unlocked(config, entry.id, TOKENS.INFO):
			### Add an item to the end of this ordered list. entries.append(entry)
			entries.append(entry)
	### Repeat the indented block for entry: CodexEntryData in TOKENS.CODEX_DATABASE.entries. The loop variable changes on each pass.
	for entry: CodexEntryData in TOKENS.CODEX_DATABASE.entries:
		### Only run the indented branch when entry is CodexTokenEntry. Comparisons/and/or below decide eligibility.
		if entry is CodexTokenEntry:
			### Only run the indented branch when TOKENS.is_unlocked(config, entry.id, TOKENS.INFO). Comparisons/and/or below decide eligibility.
			if TOKENS.is_unlocked(config, entry.id, TOKENS.INFO):
				### Add an item to the end of this ordered list. entries.append(entry as CodexTokenEntry)
				entries.append(entry as CodexTokenEntry)
	### Return entries to the caller and stop this function.
	return entries


### load_id: Loads id. Follow the statements below for the exact conditions and data changes.
static func load_id() -> StringName:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Only run the indented branch when config.load(SAVE_PATH) != OK. Comparisons/and/or below decide eligibility.
	if config.load(SAVE_PATH) != OK:
		### Return &"" to the caller and stop this function.
		return &""
	### Only run the indented branch when config.get_value("character", "mode", "token") == "shop". Comparisons/and/or below decide eligibility.
	if config.get_value("character", "mode", "token") == "shop":
		### Return &"" to the caller and stop this function.
		return &""
	### Return StringName(config.get_value("character", "token_id", "")) to the caller and stop this function.
	return StringName(config.get_value("character", "token_id", ""))


### save_id: Saves id. Follow the statements below for the exact conditions and data changes. Saving writes player state; changing a default does not automatically erase an existing save.
### Inputs: id: StringName. Callers supply these values; a value after = is the fallback when omitted.
static func save_id(id: StringName) -> Error:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Local variable error starts as config.load(SAVE_PATH).
	var error := config.load(SAVE_PATH)
	### Only run the indented branch when error != OK and error != ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
	if error != OK and error != ERR_FILE_NOT_FOUND:
		### Return error to the caller and stop this function.
		return error
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("character", "token_id", id)
	config.set_value("character", "token_id", id)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("character", "mode", "token")
	config.set_value("character", "mode", "token")
	### Only run the indented branch when config.has_section("shop"). Comparisons/and/or below decide eligibility.
	if config.has_section("shop"):
		### Run config.erase_section("shop"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		config.erase_section("shop")
	### Return SHOP_STATE.save_config(config, SAVE_PATH) to the caller and stop this function.
	return SHOP_STATE.save_config(config, SAVE_PATH)


### apply_preview: Applies preview. Follow the statements below for the exact conditions and data changes.
### Inputs: sprite: AnimatedSprite2D, entry: CodexTokenEntry, bounds: Vector2. Callers supply these values; a value after = is the fallback when omitted.
static func apply_preview(sprite: AnimatedSprite2D, entry: CodexTokenEntry, bounds: Vector2) -> bool:
	### Repeat the indented block for preferred: StringName in [&"idle", &"walk", &""]. The loop variable changes on each pass.
	for preferred: StringName in [&"idle", &"walk", &""]:
		### Repeat the indented block for animation in entry.animations. The loop variable changes on each pass.
		for animation in entry.animations:
			### Only run the indented branch when animation == null or animation.sprite_frames == null. Comparisons/and/or below decide eligibility.
			if animation == null or animation.sprite_frames == null:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable animation_name starts as animation.animation_name.
			var animation_name: StringName = animation.animation_name
			### Only run the indented branch when preferred != &"" and animation_name != preferred. Comparisons/and/or below decide eligibility.
			if preferred != &"" and animation_name != preferred:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable frames starts as animation.sprite_frames.
			var frames: SpriteFrames = animation.sprite_frames
			### Only run the indented branch when not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) == 0. Comparisons/and/or below decide eligibility.
			if not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) == 0:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable texture starts as frames.get_frame_texture(animation_name, 0).
			var texture := frames.get_frame_texture(animation_name, 0)
			### Only run the indented branch when texture == null. Comparisons/and/or below decide eligibility.
			if texture == null:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Set sprite.sprite_frames to frames.
			sprite.sprite_frames = frames
			### Set sprite.scale to Vector2.ONE * minf(bounds.x / texture.get_width(), bounds.y / texture.get_height()) (x and y coordinates).
			sprite.scale = Vector2.ONE * minf(bounds.x / texture.get_width(), bounds.y / texture.get_height())
			### Start the named animation or audio player; this does not move a character by itself. sprite.play(animation_name)
			sprite.play(animation_name)
			### Return true (enabled/yes) to the caller and stop this function.
			return true
	### Return false (disabled/no) to the caller and stop this function.
	return false
