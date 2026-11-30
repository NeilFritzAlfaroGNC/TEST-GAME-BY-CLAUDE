### SCRIPT PURPOSE: Reserves mystery token rewards during a battle and commits their information/animation unlocks only after victory.
### HOW TO EDIT: reserve_reward chooses rewards; commit_victory saves them; reset_all clears this save. Do not change persistent IDs or save keys casually.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted

### Constant SAVE = "user://codex_tokens.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE := "user://codex_tokens.cfg"
### Constant REWARD_META = &"codex_token_rewards". Used as a shared fixed value; change its definition rather than assigning it later.
const REWARD_META := &"codex_token_rewards"
### Constant INFO = &"info". Used as a shared fixed value; change its definition rather than assigning it later.
const INFO := &"info"
### Constant CODEX_DATABASE = the resource loaded from "res://data/codex/character_codex_database.tres". Used as a shared fixed value; change its definition rather than assigning it later.
const CODEX_DATABASE := preload("res://data/codex/character_codex_database.tres")
### Constant ENTRIES = { &"soda_enemy": preload("res://data/tokens/soda_enemy_token.tres"), &"donut_enemy": preload("res://data/tokens/donut_enemy_token.tres"),.... Used as a shared fixed value; change its definition rather than assigning it later.
const ENTRIES := {
	&"soda_enemy": preload("res://data/tokens/soda_enemy_token.tres"),
	&"donut_enemy": preload("res://data/tokens/donut_enemy_token.tres"),
	&"fries_enemy": preload("res://data/tokens/fries_enemy_token.tres"),
	&"pizza_enemy": preload("res://data/tokens/pizza_enemy_token.tres"),
}


### Constant CHILD_SCENE_IDS = { "res://Level3/scenes/sick child/sick_male_child.tscn": &"sick_male", "res://Level3/scenes/sick child/sick_female_chid.tscn": &"sick_fem.... Used as a shared fixed value; change its definition rather than assigning it later.
const CHILD_SCENE_IDS := {
	"res://Level3/scenes/sick child/sick_male_child.tscn": &"sick_male",
	"res://Level3/scenes/sick child/sick_female_chid.tscn": &"sick_female",
	"res://Level3/scenes/healthy child/male/healthy_male_weightlifting.tscn": &"healthy_male",
	"res://Level3/scenes/healthy child/male/healthy_male_weightlifting_left.tscn": &"healthy_male_left",
	"res://Level3/scenes/healthy child/male/healthy_male_weightlifting_right.tscn": &"healthy_male_right",
	"res://Level3/scenes/healthy child/female/healthy_female_rope.tscn": &"healthy_female",
	"res://Level3/scenes/healthy child/female/healthy_female_rope_sideways.tscn": &"healthy_female_sideways",
}

 
### child_id_for_scene: Child id for scene. Follow the statements below for the exact conditions and data changes.
### Inputs: path: String. Callers supply these values; a value after = is the fallback when omitted.
static func child_id_for_scene(path: String) -> StringName:
	### Return CHILD_SCENE_IDS.get(path, &"") to the caller and stop this function.
	return CHILD_SCENE_IDS.get(path, &"")


### load_unlocks: Loads unlocks. Follow the statements below for the exact conditions and data changes.
static func load_unlocks() -> ConfigFile:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Local variable result starts as config.load(SAVE).
	var result := config.load(SAVE)
	### Only run the indented branch when result != OK and result != ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
	if result != OK and result != ERR_FILE_NOT_FOUND:
		### Write this diagnostic message to Godot Output/Debugger: push_warning("Could not read Codex token save: " + error_string(result)). This message alone does not change gameplay.
		push_warning("Could not read Codex token save: " + error_string(result))
	### Return config to the caller and stop this function.
	return config


### is_unlocked: Checks is unlocked and returns true/false; callers use the result to allow or reject the next action.
### Inputs: config: ConfigFile, id: StringName, kind: StringName. Callers supply these values; a value after = is the fallback when omitted.
static func is_unlocked(config: ConfigFile, id: StringName, kind: StringName) -> bool:
	### Local variable section starts as "rewards_" + String(id).
	var section := "rewards_" + String(id)
	### Only run the indented branch when config.has_section_key(section, kind). Comparisons/and/or below decide eligibility.
	if config.has_section_key(section, kind):
		### Return config.get_value(section, kind, false) to the caller and stop this function.
		return config.get_value(section, kind, false)
	### Local variable old_count starts as int(config.get_value("enemy_token_counts", id, 0)).
	var old_count := int(config.get_value("enemy_token_counts", id, 0))
	### Choose a branch by comparing kind with the patterns below; _ is the default pattern.
	match kind:
		### Match this case/pattern INFO, then run its indented block.
		INFO:
			### Return old_count > 0 or config.get_value("junk_enemies", id, false) to the caller and stop this function.
			return old_count > 0 or config.get_value("junk_enemies", id, false)
		### Match this case/pattern &"attack", then run its indented block.
		&"attack":
			### Return old_count >= 2 to the caller and stop this function.
			return old_count >= 2
		### Match this case/pattern &"defeated", then run its indented block.
		&"defeated":
			### Return old_count >= 3 to the caller and stop this function.
			return old_count >= 3
	### Return false (disabled/no) to the caller and stop this function.
	return false


### reward_key: Reward key. Follow the statements below for the exact conditions and data changes.
### Inputs: id: StringName, kind: StringName. Callers supply these values; a value after = is the fallback when omitted.
static func reward_key(id: StringName, kind: StringName) -> StringName:
	### Return StringName("%s:%s" % [id, kind]) to the caller and stop this function.
	return StringName("%s:%s" % [id, kind])


### _entry_for: Entry for. Follow the statements below for the exact conditions and data changes.
### Inputs: id: StringName. Callers supply these values; a value after = is the fallback when omitted.
static func _entry_for(id: StringName) -> CodexTokenEntry:
	### Local variable enemy starts as ENTRIES.get(id) as CodexTokenEntry.
	var enemy := ENTRIES.get(id) as CodexTokenEntry
	### Only run the indented branch when enemy != null. Comparisons/and/or below decide eligibility.
	if enemy != null:
		### Return enemy to the caller and stop this function.
		return enemy
	### Repeat the indented block for entry: CodexEntryData in CODEX_DATABASE.entries. The loop variable changes on each pass.
	for entry: CodexEntryData in CODEX_DATABASE.entries:
		### Only run the indented branch when entry != null and entry.id == id. Comparisons/and/or below decide eligibility.
		if entry != null and entry.id == id:
			### Return entry as CodexTokenEntry to the caller and stop this function.
			return entry as CodexTokenEntry
	### Return null (no object/value assigned) to the caller and stop this function.
	return null


### reserve_reward: Chooses an eligible mystery reward while excluding both saved unlocks and rewards already reserved in this battle.
### Inputs: id: StringName, reserved: Array[StringName]. Callers supply these values; a value after = is the fallback when omitted.
static func reserve_reward(id: StringName, reserved: Array[StringName]) -> StringName:
	### Local variable entry starts as _entry_for(id).
	var entry := _entry_for(id)
	### Only run the indented branch when entry == null. Comparisons/and/or below decide eligibility.
	if entry == null:
		### Return &"" to the caller and stop this function.
		return &""
	### Local variable config starts as load_unlocks().
	var config := load_unlocks()
	### Local variable info starts as reward_key(id, INFO).
	var info := reward_key(id, INFO)
	### Only run the indented branch when not is_unlocked(config, id, INFO) and info not in reserved. Comparisons/and/or below decide eligibility.
	if not is_unlocked(config, id, INFO) and info not in reserved:
		### Return info to the caller and stop this function.
		return info
	### Local variable available starts as an empty ordered list.
	var available: Array[StringName] = []
	### Repeat the indented block for animation: CodexAnimationData in entry.animations. The loop variable changes on each pass.
	for animation: CodexAnimationData in entry.animations:
		### Only run the indented branch when animation == null. Comparisons/and/or below decide eligibility.
		if animation == null:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable kind starts as animation.animation_name.
		var kind := animation.animation_name
		### Local variable key starts as reward_key(id, kind).
		var key := reward_key(id, kind)
		### Only run the indented branch when key not in reserved and not is_unlocked(config, id, kind). Comparisons/and/or below decide eligibility.
		if key not in reserved and not is_unlocked(config, id, kind):
			### Add an item to the end of this ordered list. available.append(key)
			available.append(key)
	### Return &"" if available.is_empty() else available.pick_random(); choose the first value when the condition is true, otherwise the second to the caller and stop this function.
	return &"" if available.is_empty() else available.pick_random()


### commit_victory: Commits collected Codex rewards to persistent progress and returns the labels shown on the victory screen.
### Inputs: collected: Array[StringName]. Callers supply these values; a value after = is the fallback when omitted.
static func commit_victory(collected: Array[StringName]) -> PackedStringArray:
	### Local variable rewards starts as PackedStringArray().
	var rewards := PackedStringArray()
	### Only run the indented branch when collected.is_empty(). Comparisons/and/or below decide eligibility.
	if collected.is_empty():
		### Return rewards to the caller and stop this function.
		return rewards
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Local variable result starts as config.load(SAVE).
	var result := config.load(SAVE)
	### Only run the indented branch when result != OK and result != ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
	if result != OK and result != ERR_FILE_NOT_FOUND:
		### Write this diagnostic message to Godot Output/Debugger: push_error("Could not read Codex token save: " + error_string(result)). This message alone does not change gameplay.
		push_error("Could not read Codex token save: " + error_string(result))
		### Return rewards to the caller and stop this function.
		return rewards
	### Repeat the indented block for key in collected. The loop variable changes on each pass.
	for key in collected:
		### Local variable parts starts as String(key).split(":").
		var parts := String(key).split(":")
		### Only run the indented branch when parts.size() != 2. Comparisons/and/or below decide eligibility.
		if parts.size() != 2:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable id starts as StringName(parts[0]).
		var id := StringName(parts[0])
		### Local variable kind starts as StringName(parts[1]).
		var kind := StringName(parts[1])
		### Local variable entry starts as _entry_for(id).
		var entry := _entry_for(id)
		### Only run the indented branch when entry == null. Comparisons/and/or below decide eligibility.
		if entry == null:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable label starts as "Info".
		var label := "Info"
		### Only run the indented branch when kind != INFO. Comparisons/and/or below decide eligibility.
		if kind != INFO:
			### Set label to _animation_label(entry, kind).
			label = _animation_label(entry, kind)
			### Only run the indented branch when label.is_empty(). Comparisons/and/or below decide eligibility.
			if label.is_empty():
				### Skip the rest of this loop iteration and try the next item.
				continue
		### Only run the indented branch when is_unlocked(config, id, kind). Comparisons/and/or below decide eligibility.
		if is_unlocked(config, id, kind):
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("rewards_" + String(id), kind, true)
		config.set_value("rewards_" + String(id), kind, true)
		### Add an item to the end of this ordered list. rewards.append("%s %s" % [entry.display_name, label])
		rewards.append("%s %s" % [entry.display_name, label])
	### Only run the indented branch when not rewards.is_empty(). Comparisons/and/or below decide eligibility.
	if not rewards.is_empty():
		### Set result to config.save(SAVE).
		result = config.save(SAVE)
		### Only run the indented branch when result != OK. Comparisons/and/or below decide eligibility.
		if result != OK:
			### Write this diagnostic message to Godot Output/Debugger: push_error("Could not save Codex tokens: " + error_string(result)). This message alone does not change gameplay.
			push_error("Could not save Codex tokens: " + error_string(result))
			### Empty this list/dictionary before rebuilding it. rewards.clear()
			rewards.clear()
	### Return rewards to the caller and stop this function.
	return rewards


### _animation_label: Animation label. Follow the statements below for the exact conditions and data changes.
### Inputs: entry: CodexTokenEntry, kind: StringName. Callers supply these values; a value after = is the fallback when omitted.
static func _animation_label(entry: CodexTokenEntry, kind: StringName) -> String:
	### Repeat the indented block for animation: CodexAnimationData in entry.animations. The loop variable changes on each pass.
	for animation: CodexAnimationData in entry.animations:
		### Only run the indented branch when animation != null and animation.animation_name == kind. Comparisons/and/or below decide eligibility.
		if animation != null and animation.animation_name == kind:
			### Return animation.display_name to the caller and stop this function.
			return animation.display_name
	### Return "" to the caller and stop this function.
	return ""


### reset_all: Clears the saved data owned by this helper. Read the paths below before adding or removing reset targets.
static func reset_all() -> Error:
	### Only run the indented branch when not FileAccess.file_exists(SAVE). Comparisons/and/or below decide eligibility.
	if not FileAccess.file_exists(SAVE):
		### Return OK to the caller and stop this function.
		return OK
	### Return DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE)) to the caller and stop this function.
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
