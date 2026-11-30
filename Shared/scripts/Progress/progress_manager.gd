### SCRIPT PURPOSE: Saves level stars by difficulty and answers whether Level 2 and Hard are unlocked.
### HOW TO EDIT: Open Shared/scenes/progress/progress_manager.tscn for unlock-star thresholds. Easy/Normal progression stays separate; Hard checks Level 3 completion on both. Keep level/difficulty save IDs stable.
### USED BY: res://Shared/scenes/progress/progress_manager.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.


### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node

# ==================================================
# FOOD HEROES — PROGRESS MANAGER
# ==================================================

### Constant SAVE_PATH = "user://food_heroes_progress.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH: String = "user://food_heroes_progress.cfg"

### Constant CAFETERIA_LEVEL_ID = "cafeteria_level_1". Used as a shared fixed value; change its definition rather than assigning it later.
const CAFETERIA_LEVEL_ID: String = "cafeteria_level_1"
### Constant CANTEEN_LEVEL_ID = "canteen_level_2". Used as a shared fixed value; change its definition rather than assigning it later.
const CANTEEN_LEVEL_ID: String = "canteen_level_2"
### Constant TANJANGCO_LEVEL_ID = "scene3_level_3". Used as a shared fixed value; change its definition rather than assigning it later.
const TANJANGCO_LEVEL_ID: String = "scene3_level_3"

### Inspector heading @export_group("Unlock Rules"). This organizes fields; it does not change their values or gameplay.
@export_group("Unlock Rules")
### required_canteen_unlock_stars: Minimum Level 1 stars on the selected difficulty required to unlock Level 2.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,3,1) var required_canteen_unlock_stars: int = 1
## Required stars in Level 3 on each of Easy AND Normal.
### required_hard_unlock_stars: Minimum Level 3 stars needed on BOTH Easy and Normal to unlock Hard.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,3,1) var required_hard_unlock_stars: int = 1

### Runtime state progress starts as { "easy": {}, "normal": {}, "hard": {} }. A normal var is not an Inspector setting; functions below update it during play.
var progress: Dictionary = {
	"easy": {},
	"normal": {},
	"hard": {}
}

### Runtime state current_difficulty starts as "easy". A normal var is not an Inspector setting; functions below update it during play.
var current_difficulty: String = "easy"
### Runtime state current_run_stars starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var current_run_stars: int = 0
### Runtime state last_completed_level_id starts as "". A normal var is not an Inspector setting; functions below update it during play.
var last_completed_level_id: String = ""


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Run load_progress(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	load_progress()


# ==================================================
# VALIDATE DIFFICULTY
# ==================================================

### is_valid_difficulty: Checks is valid difficulty and returns true/false; callers use the result to allow or reject the next action.
### Inputs: difficulty: String. Callers supply these values; a value after = is the fallback when omitted.
func is_valid_difficulty(difficulty: String) -> bool:
	### Return progress.has(difficulty) to the caller and stop this function.
	return progress.has(difficulty)


# ==================================================
# CALCULATE STARS
# ==================================================

### calculate_stars: Calculates stars. Follow the statements below for the exact conditions and data changes.
### Inputs: total_hits: int. Callers supply these values; a value after = is the fallback when omitted.
func calculate_stars(total_hits: int) -> int:
	### Only run the indented branch when total_hits == 0. Comparisons/and/or below decide eligibility.
	if total_hits == 0:
		### Return 3 to the caller and stop this function.
		return 3
	### Otherwise, try this condition: total_hits == 1. Comparisons/and/or below decide eligibility.
	elif total_hits == 1:
		### Return 2 to the caller and stop this function.
		return 2
	### Otherwise, try this condition: total_hits == 2. Comparisons/and/or below decide eligibility.
	elif total_hits == 2:
		### Return 1 to the caller and stop this function.
		return 1
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Return 0 to the caller and stop this function.
		return 0


# ==================================================
# SAVE LEVEL STARS
# ==================================================

### save_level_stars: Saves level stars. Follow the statements below for the exact conditions and data changes. Saving writes player state; changing a default does not automatically erase an existing save.
### Inputs: difficulty: String, level_id: String, stars: int. Callers supply these values; a value after = is the fallback when omitted.
func save_level_stars(
	difficulty: String,
	level_id: String,
	stars: int
) -> void:
	### Only run the indented branch when not is_valid_difficulty(difficulty). Comparisons/and/or below decide eligibility.
	if not is_valid_difficulty(difficulty):
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Progress] Unknown difficulty: " + difficulty ). This message alone does not change gameplay.
		push_warning(
			"[Progress] Unknown difficulty: " + difficulty
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when level_id.is_empty(). Comparisons/and/or below decide eligibility.
	if level_id.is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_warning("[Progress] Level ID is empty."). This message alone does not change gameplay.
		push_warning("[Progress] Level ID is empty.")
		### Stop this function now; no later statements in this call run.
		return

	### Set last_completed_level_id to level_id.
	last_completed_level_id = level_id

	### Local variable valid_stars starts as a value constrained to the lower/upper bounds in clampi(stars, 0, 3).
	var valid_stars: int = clampi(stars, 0, 3)

	### Local variable previous_stars starts as get_level_stars( difficulty, level_id ).
	var previous_stars: int = get_level_stars(
		difficulty,
		level_id
	)

	### Only run the indented branch when valid_stars > previous_stars. Comparisons/and/or below decide eligibility.
	if valid_stars > previous_stars:
		### Set progress[difficulty][level_id] to valid_stars.
		progress[difficulty][level_id] = valid_stars

		### Run save_progress(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		save_progress()

		### Write this diagnostic message to Godot Output/Debugger: print( "[Progress] Saved ", valid_stars, " stars for ", level_id, " (", difficulty, ")" ). This message alone does not change gameplay.
		print(
			"[Progress] Saved ",
			valid_stars,
			" stars for ",
			level_id,
			" (",
			difficulty,
			")"
		)


# ==================================================
# GET LEVEL STARS
# ==================================================

### get_level_stars: Returns level stars. Follow the statements below for the exact conditions and data changes.
### Inputs: difficulty: String, level_id: String. Callers supply these values; a value after = is the fallback when omitted.
func get_level_stars(
	difficulty: String,
	level_id: String
) -> int:
	### Only run the indented branch when not is_valid_difficulty(difficulty). Comparisons/and/or below decide eligibility.
	if not is_valid_difficulty(difficulty):
		### Return 0 to the caller and stop this function.
		return 0

	### Return int( progress[difficulty].get(level_id, 0) ) to the caller and stop this function.
	return int(
		progress[difficulty].get(level_id, 0)
	)


# ==================================================
# CANTEEN UNLOCK
# ==================================================

### is_canteen_unlocked: Checks Level 1 stars on the requested/current difficulty, keeping Easy and Normal progression separate.
### Inputs: for_difficulty: String = "". Callers supply these values; a value after = is the fallback when omitted.
func is_canteen_unlocked(for_difficulty: String = "") -> bool:
	### Local variable selected starts as current_difficulty if for_difficulty.is_empty() else for_difficulty.to_lower(); choose the first value when the condition is true, otherwise the second.
	var selected := current_difficulty if for_difficulty.is_empty() else for_difficulty.to_lower()
	### Return get_level_stars(selected, CAFETERIA_LEVEL_ID) >= required_canteen_unlock_stars to the caller and stop this function.
	return get_level_stars(selected, CAFETERIA_LEVEL_ID) >= required_canteen_unlock_stars


# Hard requires a Level 3 completion in BOTH Easy and Normal.
### is_hard_unlocked: Requires the configured stars in Level 3 on both Easy and Normal; success on only one is insufficient.
func is_hard_unlocked() -> bool:
	### Return ( get_level_stars("easy", TANJANGCO_LEVEL_ID) >= required_hard_unlock_stars and get_level_stars("normal", TANJANGCO_LEVEL_ID) >= required... to the caller and stop this function.
	return (
		get_level_stars("easy", TANJANGCO_LEVEL_ID) >= required_hard_unlock_stars
		and get_level_stars("normal", TANJANGCO_LEVEL_ID) >= required_hard_unlock_stars
	)


# ==================================================
# SET CURRENT DIFFICULTY
# ==================================================

### set_current_difficulty: Updates current difficulty. Follow the statements below for the exact conditions and data changes.
### Inputs: difficulty: String. Callers supply these values; a value after = is the fallback when omitted.
func set_current_difficulty(difficulty: String) -> bool:
	### Only run the indented branch when not is_valid_difficulty(difficulty). Comparisons/and/or below decide eligibility.
	if not is_valid_difficulty(difficulty):
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Progress] Invalid difficulty: " + difficulty ). This message alone does not change gameplay.
		push_warning(
			"[Progress] Invalid difficulty: " + difficulty
		)
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when difficulty == "hard" and not is_hard_unlocked(). Comparisons/and/or below decide eligibility.
	if difficulty == "hard" and not is_hard_unlocked():
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Progress] Hard difficulty is locked." ). This message alone does not change gameplay.
		push_warning(
			"[Progress] Hard difficulty is locked."
		)
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Set current_difficulty to difficulty.
	current_difficulty = difficulty

	### Write this diagnostic message to Godot Output/Debugger: print( "[Progress] Current difficulty: ", current_difficulty ). This message alone does not change gameplay.
	print(
		"[Progress] Current difficulty: ",
		current_difficulty
	)

	### Return true (enabled/yes) to the caller and stop this function.
	return true


# ==================================================
# SAVE PROGRESS
# ==================================================

### save_progress: Saves progress. Follow the statements below for the exact conditions and data changes. Saving writes player state; changing a default does not automatically erase an existing save.
func save_progress() -> void:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()

	### Repeat the indented block for difficulty in progress. The loop variable changes on each pass.
	for difficulty in progress:
		### Repeat the indented block for level_id in progress[difficulty]. The loop variable changes on each pass.
		for level_id in progress[difficulty]:
			### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value( difficulty, level_id, progress[difficulty][level_id] )
			config.set_value(
				difficulty,
				level_id,
				progress[difficulty][level_id]
			)

	### Local variable error starts as config.save(SAVE_PATH).
	var error: Error = config.save(SAVE_PATH)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Progress] Could not save progress. Error: %s" % error ). This message alone does not change gameplay.
		push_error(
			"[Progress] Could not save progress. Error: %s"
			% error
		)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Write this diagnostic message to Godot Output/Debugger: print("[Progress] Progress saved."). This message alone does not change gameplay.
		print("[Progress] Progress saved.")


# ==================================================
# LOAD PROGRESS
# ==================================================

### load_progress: Loads progress. Follow the statements below for the exact conditions and data changes.
func load_progress() -> void:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()

	### Local variable error starts as config.load(SAVE_PATH).
	var error: Error = config.load(SAVE_PATH)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Progress] No saved progress found. " + "Starting fresh." ). This message alone does not change gameplay.
		print(
			"[Progress] No saved progress found. "
			+ "Starting fresh."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Repeat the indented block for difficulty in progress. The loop variable changes on each pass.
	for difficulty in progress:
		### Set progress[difficulty] to an empty key/value dictionary.
		progress[difficulty] = {}

		### Only run the indented branch when not config.has_section(difficulty). Comparisons/and/or below decide eligibility.
		if not config.has_section(difficulty):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Repeat the indented block for level_id in config.get_section_keys(difficulty). The loop variable changes on each pass.
		for level_id in config.get_section_keys(difficulty):
			### Set progress[difficulty][level_id] to a value constrained to the lower/upper bounds in clampi( int( config.get_value( difficulty, level_id, 0 ) ), 0, 3 ).
			progress[difficulty][level_id] = clampi(
				int(
					config.get_value(
						difficulty,
						level_id,
						0
					)
				),
				0,
				3
			)

	### Write this diagnostic message to Godot Output/Debugger: print("[Progress] Progress loaded."). This message alone does not change gameplay.
	print("[Progress] Progress loaded.")

	### Write this diagnostic message to Godot Output/Debugger: print( "[Progress] Canteen unlocked: ", is_canteen_unlocked() ). This message alone does not change gameplay.
	print(
		"[Progress] Canteen unlocked: ",
		is_canteen_unlocked()
	)

	### Write this diagnostic message to Godot Output/Debugger: print( "[Progress] Hard unlocked: ", is_hard_unlocked() ). This message alone does not change gameplay.
	print(
		"[Progress] Hard unlocked: ",
		is_hard_unlocked()
	)
