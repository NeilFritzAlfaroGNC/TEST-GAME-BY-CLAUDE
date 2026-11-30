### SCRIPT PURPOSE: Schedules the monster entries in the chosen Level 1 difficulty profile and tracks remaining counts/readiness times.
### HOW TO EDIT: Select LevelDifficulty for Easy/Normal/Hard resources. Expand each Monsters entry for scene, speed bonus, count, spawn timing and foods required. This does not own the battle time limit.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type Level1Difficulty so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1Difficulty
### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node

### Inspector heading @export_group("Difficulty Profiles"). This organizes fields; it does not change their values or gameplay.
@export_group("Difficulty Profiles")
### easy: Level 1 Easy profile resource; expand its Monsters list to edit types and scheduling.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var easy: Level1DifficultyProfile
### normal: Level 1 Normal profile resource; keep it separate from Hard if values should be independent.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var normal: Level1DifficultyProfile
### hard: Level 1 Hard profile resource; expand its own Monsters entries to edit Hard independently.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var hard: Level1DifficultyProfile

### Inspector heading @export_group("Testing"). This organizes fields; it does not change their values or gameplay.
@export_group("Testing")
### test_difficulty: Local Level 1 test override. Saved difficulty follows the map choice; Easy/Normal/Hard force that profile for testing.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Saved difficulty", "Easy", "Normal", "Hard") var test_difficulty := 0
### log_spawn_details: When enabled, print difficulty scheduling details to Godot Output.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var log_spawn_details := false

### Runtime state _monsters starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _monsters: Array[Level1MonsterSpawnConfig] = []
### Runtime state _remaining starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _remaining: Array[int] = []
### Runtime state _ready_at starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _ready_at: Array[float] = []


### get_profile_difficulty: Returns profile difficulty. Follow the statements below for the exact conditions and data changes.
### Inputs: saved: String. Callers supply these values; a value after = is the fallback when omitted.
func get_profile_difficulty(saved: String) -> String:
	### Only run the indented branch when OS.is_debug_build() and test_difficulty > 0. Comparisons/and/or below decide eligibility.
	if OS.is_debug_build() and test_difficulty > 0:
		### Return ["easy", "normal", "hard"][test_difficulty - 1] to the caller and stop this function.
		return ["easy", "normal", "hard"][test_difficulty - 1]
	### Return saved to the caller and stop this function.
	return saved


### prepare: Prepare. Follow the statements below for the exact conditions and data changes.
### Inputs: difficulty: String. Callers supply these values; a value after = is the fallback when omitted.
func prepare(difficulty: String) -> int:
	### Local variable profile starts as {"easy": easy, "normal": normal, "hard": hard}.get(difficulty).
	var profile: Level1DifficultyProfile = {"easy": easy, "normal": normal, "hard": hard}.get(difficulty)
	### Empty this list/dictionary before rebuilding it. _monsters.clear()
	_monsters.clear()
	### Empty this list/dictionary before rebuilding it. _remaining.clear()
	_remaining.clear()
	### Empty this list/dictionary before rebuilding it. _ready_at.clear()
	_ready_at.clear()
	### Local variable total starts as 0.
	var total := 0
	### Only run the indented branch when profile == null. Comparisons/and/or below decide eligibility.
	if profile == null:
		### Return total to the caller and stop this function.
		return total
	### Repeat the indented block for config in profile.monsters. The loop variable changes on each pass.
	for config in profile.monsters:
		### Only run the indented branch when config == null or not config.enabled or config.monster_count <= 0. Comparisons/and/or below decide eligibility.
		if config == null or not config.enabled or config.monster_count <= 0:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Only run the indented branch when config.monster_scene == null. Comparisons/and/or below decide eligibility.
		if config.monster_scene == null:
			### Write this diagnostic message to Godot Output/Debugger: push_warning("[Level 1] Enabled monster in %s has no scene assigned." % difficulty.capitalize()). This message alone does not change gameplay.
			push_warning("[Level 1] Enabled monster in %s has no scene assigned." % difficulty.capitalize())
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Add an item to the end of this ordered list. _monsters.append(config)
		_monsters.append(config)
		### Add an item to the end of this ordered list. _remaining.append(config.monster_count)
		_remaining.append(config.monster_count)
		### Add an item to the end of this ordered list. _ready_at.append(config.initial_spawn_delay)
		_ready_at.append(config.initial_spawn_delay)
		### Increase total by config.monster_count.
		total += config.monster_count
	### Only run the indented branch when log_spawn_details. Comparisons/and/or below decide eligibility.
	if log_spawn_details:
		### Write this diagnostic message to Godot Output/Debugger: print("[Level 1] %s profile: %d enabled entries, %d monsters." % [difficulty.capitalize(), _monsters.size(), total]). This message alone does not change gameplay.
		print("[Level 1] %s profile: %d enabled entries, %d monsters." % [difficulty.capitalize(), _monsters.size(), total])
		### Repeat the indented block for config in _monsters. The loop variable changes on each pass.
		for config in _monsters:
			### Write this diagnostic message to Godot Output/Debugger: print("[Level 1] Configured %s × %d." % [config.monster_scene.resource_path, config.monster_count]). This message alone does not change gameplay.
			print("[Level 1] Configured %s × %d." % [config.monster_scene.resource_path, config.monster_count])
	### Return total to the caller and stop this function.
	return total


### next_spawn: Next spawn. Follow the statements below for the exact conditions and data changes.
### Inputs: elapsed: float. Callers supply these values; a value after = is the fallback when omitted.
func next_spawn(elapsed: float) -> int:
	### Local variable next starts as -1.
	var next := -1
	### Repeat the indented block for i in range(_monsters.size()). The loop variable changes on each pass.
	for i in range(_monsters.size()):
		### Only run the indented branch when _remaining[i] > 0 and _ready_at[i] <= elapsed. Comparisons/and/or below decide eligibility.
		if _remaining[i] > 0 and _ready_at[i] <= elapsed:
			### Only run the indented branch when next == -1 or _ready_at[i] < _ready_at[next]. Comparisons/and/or below decide eligibility.
			if next == -1 or _ready_at[i] < _ready_at[next]:
				### Set next to i.
				next = i
	### Return next to the caller and stop this function.
	return next


### get_monster: Returns monster. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func get_monster(index: int) -> Level1MonsterSpawnConfig:
	### Return _monsters[index] to the caller and stop this function.
	return _monsters[index]


### register_spawn: Register spawn. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int, elapsed: float. Callers supply these values; a value after = is the fallback when omitted.
func register_spawn(index: int, elapsed: float) -> void:
	### Local variable config starts as _monsters[index].
	var config := _monsters[index]
	### Decrease _remaining[index] by 1.
	_remaining[index] -= 1
	### Set _ready_at[index] to elapsed + maxf(config.spawn_interval, 0.1) + randf() * maxf(config.spawn_interval_variation, 0.0).
	_ready_at[index] = elapsed + maxf(config.spawn_interval, 0.1) + randf() * maxf(config.spawn_interval_variation, 0.0)
	### Only run the indented branch when log_spawn_details. Comparisons/and/or below decide eligibility.
	if log_spawn_details:
		### Write this diagnostic message to Godot Output/Debugger: print("[Level 1] Spawned %s. Remaining for this entry: %d." % [config.monster_scene.resource_path, _remaining[index]]). This message alone does not change gameplay.
		print("[Level 1] Spawned %s. Remaining for this entry: %d." % [config.monster_scene.resource_path, _remaining[index]])
