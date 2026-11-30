### SCRIPT PURPOSE: Chooses food scenes and spawns them at intervals while respecting the active-food cap.
### HOW TO EDIT: Edit Available Foods and spawn settings on FoodSpawn. Level 3 additionally balances missing GO/GLOW/GROW categories and applies its per-difficulty interval overrides at runtime.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.


### Inherit Marker2D: this base supplies the node/resource behavior used by the script.
extends Marker2D

# ==================================================
# REUSABLE FOOD SPAWNER
# GODOT 4.7.1
# ==================================================
#
# Preserves:
# - Inspector-configured food scenes
# - Random food selection
# - Minimum and maximum spawn intervals
# - Maximum active food count
# - Original food spawning position
# - Conveyor queue metadata
# - Immediate first food spawn
#
# Adds:
# - start_spawning()
# - stop_spawning()
# - Spawn protection after battle shutdown
#
# Compatible with Cafeteria and Canteen.
# ==================================================


# ==================================================
# LEVEL FOOD SETTINGS
# ==================================================

### Inspector heading @export_group("Level Food Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Level Food Settings")

### available_foods: Food .tscn templates eligible for this level spawner. Add/remove scenes here to change its food pool.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
### Runtime-only active list selected from the difficulty lists below; edit those lists in the Inspector.
var available_foods: Array[PackedScene] = []
### Tracks the selected pool; a new run reads the map's saved difficulty before the very first spawn.
var selected_food_difficulty: String = "easy"

@export_group("Easy Food Options", "easy_")
### GO foods allowed on Easy. Edit this array independently; the food scene still defines its nutrition category.
@export var easy_go_foods: Array[PackedScene] = []
### GLOW foods allowed on Easy. Edit this array independently; the food scene still defines its nutrition category.
@export var easy_glow_foods: Array[PackedScene] = []
### GROW foods allowed on Easy. Edit this array independently; the food scene still defines its nutrition category.
@export var easy_grow_foods: Array[PackedScene] = []

@export_group("Normal Food Options", "normal_")
### GO foods allowed on Normal. Edit this array independently; the food scene still defines its nutrition category.
@export var normal_go_foods: Array[PackedScene] = []
### GLOW foods allowed on Normal. Edit this array independently; the food scene still defines its nutrition category.
@export var normal_glow_foods: Array[PackedScene] = []
### GROW foods allowed on Normal. Edit this array independently; the food scene still defines its nutrition category.
@export var normal_grow_foods: Array[PackedScene] = []

@export_group("Hard Food Options", "hard_")
### GO foods allowed on Hard. Edit this array independently; the food scene still defines its nutrition category.
@export var hard_go_foods: Array[PackedScene] = []
### GLOW foods allowed on Hard. Edit this array independently; the food scene still defines its nutrition category.
@export var hard_glow_foods: Array[PackedScene] = []
### GROW foods allowed on Hard. Edit this array independently; the food scene still defines its nutrition category.
@export var hard_grow_foods: Array[PackedScene] = []

@export_group("Nutrition Balance")
## Fill missing GO, GLOW, and GROW categories before choosing extra foods.
### balance_nutrition_categories: When enabled, prefer foods from missing GO/GLOW/GROW categories so the food supply can cover all three.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var balance_nutrition_categories := false


# ==================================================
# SPAWN SETTINGS
# ==================================================

### Inspector heading @export_group("Spawn Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Spawn Settings")

### min_spawn_time: Minimum wait in seconds between food spawns. Smaller waits generally mean faster spawning.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var min_spawn_time: float = 1.0
### max_spawn_time: Maximum wait in seconds between food spawns; the random wait uses the configured minimum and maximum.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var max_spawn_time: float = 5.0

### max_food_count: Maximum active food count; increasing it permits more food to remain on the belt.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 50, 1)
var max_food_count: int = 5


# ==================================================
# SCENE REFERENCES
# ==================================================

### Inspector heading @export_group("Scene References"). This organizes fields; it does not change their values or gameplay.
@export_group("Scene References")

### food_items_path: Node/scene/save path for food items. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_items_path: NodePath = ^"../FoodItems"


# ==================================================
# SPAWN STATE
# ==================================================

### Runtime state spawn_timer starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var spawn_timer: float = 0.0
### Runtime state next_spawn_time starts as 1.0. A normal var is not an Inspector setting; functions below update it during play.
var next_spawn_time: float = 1.0

### Runtime state spawning_enabled starts as true (enabled/yes). A normal var is not an Inspector setting; functions below update it during play.
var spawning_enabled: bool = true

### Runtime state food_items starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var food_items: Node2D = null
### Runtime state _foods_by_category starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _foods_by_category: Array[Array] = []


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:

	### Run randomize(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	randomize()

	### Set food_items to ( get_node_or_null(food_items_path) as Node2D ).
	food_items = (
		get_node_or_null(food_items_path) as Node2D
	)

	### Only run the indented branch when food_items == null. Comparisons/and/or below decide eligibility.
	if food_items == null:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[FoodSpawn] FoodItems node was not found. " + "Check Food Items Path in the Inspector." ). This message alone does not change gameplay.
		push_error(
			"[FoodSpawn] FoodItems node was not found. "
			+ "Check Food Items Path in the Inspector."
		)
		### Set spawning_enabled to false (disabled/no).
		spawning_enabled = false
		### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
		set_process(false)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _get_valid_food_scenes().is_empty(). Comparisons/and/or below decide eligibility.
	### Select the right pool before validating, categorizing or spawning the first food.
	var progress := get_node_or_null("/root/ProgressManager")
	var difficulty_name := String(progress.get("current_difficulty")) if progress != null else "easy"
	configure_foods_for_difficulty(difficulty_name)

	if _get_valid_food_scenes().is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[FoodSpawn] No valid foods selected! " + "Add food scenes to the selected Easy/Normal/Hard Foods list." ). This message alone does not change gameplay.
		push_error(
			"[FoodSpawn] No valid foods selected! "
			+ "Add food scenes to the selected Easy/Normal/Hard Foods list."
		)
		### Set spawning_enabled to false (disabled/no).
		spawning_enabled = false
		### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
		set_process(false)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when balance_nutrition_categories. Comparisons/and/or below decide eligibility.
	### Category cache is already rebuilt by configure_foods_for_difficulty above.

	### Set next_spawn_time to _get_next_spawn_interval().
	next_spawn_time = _get_next_spawn_interval()

	### Set spawning_enabled to true (enabled/yes).
	spawning_enabled = true
	### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
	set_process(true)

	# Preserve the immediate first food.
	### Run spawn_food(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	spawn_food()


# ==================================================
# PROCESS SPAWN TIMER
# ==================================================

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:

	### Only run the indented branch when not spawning_enabled. Comparisons/and/or below decide eligibility.
	if not spawning_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(food_items). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food_items):
		### Run stop_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		stop_spawning()
		### Stop this function now; no later statements in this call run.
		return

	### Increase spawn_timer by delta.
	spawn_timer += delta

	### Only run the indented branch when spawn_timer < next_spawn_time. Comparisons/and/or below decide eligibility.
	if spawn_timer < next_spawn_time:
		### Stop this function now; no later statements in this call run.
		return

	### Set spawn_timer to 0.0.
	spawn_timer = 0.0
	### Set next_spawn_time to _get_next_spawn_interval().
	next_spawn_time = _get_next_spawn_interval()

	### Only run the indented branch when _get_active_food_count() >= max_food_count. Comparisons/and/or below decide eligibility.
	if _get_active_food_count() >= max_food_count:
		### Stop this function now; no later statements in this call run.
		return

	### Run spawn_food(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	spawn_food()


# ==================================================
# START SPAWNING
# ==================================================

### start_spawning: Starts spawning. Follow the statements below for the exact conditions and data changes.
func start_spawning() -> void:

	### Only run the indented branch when not is_instance_valid(food_items). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food_items):
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[FoodSpawn] Cannot start. FoodItems missing." ). This message alone does not change gameplay.
		push_warning(
			"[FoodSpawn] Cannot start. FoodItems missing."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _get_valid_food_scenes().is_empty(). Comparisons/and/or below decide eligibility.
	if _get_valid_food_scenes().is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[FoodSpawn] Cannot start. No valid foods." ). This message alone does not change gameplay.
		push_warning(
			"[FoodSpawn] Cannot start. No valid foods."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when spawning_enabled. Comparisons/and/or below decide eligibility.
	if spawning_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Set spawning_enabled to true (enabled/yes).
	spawning_enabled = true

	### Set spawn_timer to 0.0.
	spawn_timer = 0.0
	### Set next_spawn_time to _get_next_spawn_interval().
	next_spawn_time = _get_next_spawn_interval()

	### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
	set_process(true)


# ==================================================
# STOP SPAWNING
# ==================================================

### stop_spawning: Stops spawning. Follow the statements below for the exact conditions and data changes.
func stop_spawning() -> void:

	### Set spawning_enabled to false (disabled/no).
	spawning_enabled = false
	### Set spawn_timer to 0.0.
	spawn_timer = 0.0

	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)


# ==================================================
# RANDOM SPAWN INTERVAL
# ==================================================

### _get_next_spawn_interval: Returns next spawn interval. Follow the statements below for the exact conditions and data changes.
func _get_next_spawn_interval() -> float:

	### Local variable minimum starts as the larger value from maxf( min_spawn_time, 0.1 ).
	var minimum: float = maxf(
		min_spawn_time,
		0.1
	)

	### Local variable maximum starts as the larger value from maxf( max_spawn_time, minimum ).
	var maximum: float = maxf(
		max_spawn_time,
		minimum
	)

	### Return randf_range( minimum, maximum ) to the caller and stop this function.
	return randf_range(
		minimum,
		maximum
	)


# ==================================================
# COUNT ACTIVE FOODS
# ==================================================

### _get_active_food_count: Returns active food count. Follow the statements below for the exact conditions and data changes.
func _get_active_food_count() -> int:

	### Local variable count starts as 0.
	var count: int = 0

	### Repeat the indented block for node in get_tree().get_nodes_in_group("food"). The loop variable changes on each pass.
	for node in get_tree().get_nodes_in_group("food"):

		### Only run the indented branch when not is_instance_valid(node). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(node):
			### Skip the rest of this loop iteration and try the next item.
			continue

		# Count food roots, not child Area2D nodes.
		### Only run the indented branch when node is Area2D. Comparisons/and/or below decide eligibility.
		if node is Area2D:
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when node is Node2D. Comparisons/and/or below decide eligibility.
		if node is Node2D:
			### Increase count by 1.
			count += 1

	### Return count to the caller and stop this function.
	return count


# ==================================================
# SPAWN FOOD
# ==================================================

### spawn_food: Spawns food. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func spawn_food() -> void:

	### Only run the indented branch when not spawning_enabled. Comparisons/and/or below decide eligibility.
	if not spawning_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(food_items). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food_items):
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _get_active_food_count() >= max_food_count. Comparisons/and/or below decide eligibility.
	if _get_active_food_count() >= max_food_count:
		### Write this diagnostic message to Godot Output/Debugger: print("[FoodSpawn] Food limit reached."). This message alone does not change gameplay.
		print("[FoodSpawn] Food limit reached.")
		### Stop this function now; no later statements in this call run.
		return

	### Local variable scene_to_spawn starts as ( _get_balanced_food_scene() if balance_nutrition_categories else _get_random_food_scene() ); choose the first value when the condition is true, otherwise the second.
	var scene_to_spawn: PackedScene = (
		_get_balanced_food_scene() if balance_nutrition_categories else _get_random_food_scene()
	)

	### Only run the indented branch when scene_to_spawn == null. Comparisons/and/or below decide eligibility.
	if scene_to_spawn == null:
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[FoodSpawn] The selected food scene " + "is empty or invalid." ). This message alone does not change gameplay.
		push_error(
			"[FoodSpawn] The selected food scene "
			+ "is empty or invalid."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Local variable instance starts as a new node instance of ( scene_to_spawn.
	var instance: Node = (
		scene_to_spawn.instantiate()
	)

	### Local variable food starts as ( instance as Node2D ).
	var food: Node2D = (
		instance as Node2D
	)

	### Only run the indented branch when food == null. Comparisons/and/or below decide eligibility.
	if food == null:
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[FoodSpawn] Food scene root " + "must inherit Node2D." ). This message alone does not change gameplay.
		push_error(
			"[FoodSpawn] Food scene root "
			+ "must inherit Node2D."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Attach the node to this parent so it enters the scene tree and receives callbacks. food_items.add_child(food)
	food_items.add_child(food)
	### Set food.global_position to global_position. position is parent-local; global_position uses the canvas/world coordinate space.
	food.global_position = global_position

	# ----------------------------------------------
	# PRESERVE CONVEYOR METADATA
	# ----------------------------------------------

	### Store runtime metadata on this object for another callback/system to read. food.set_meta( "is_queued", false )
	food.set_meta(
		"is_queued",
		false
	)

	### Store runtime metadata on this object for another callback/system to read. food.set_meta( "is_dropping", false )
	food.set_meta(
		"is_dropping",
		false
	)

	### Store runtime metadata on this object for another callback/system to read. food.set_meta( "drop_velocity_y", 0.0 )
	food.set_meta(
		"drop_velocity_y",
		0.0
	)

	### Only run the indented branch when not food.is_in_group("food"). Comparisons/and/or below decide eligibility.
	if not food.is_in_group("food"):
		### Register this node in a named group so other scripts can find/filter it. food.add_to_group("food")
		food.add_to_group("food")

	### Set food.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	food.visible = true

	### Write this diagnostic message to Godot Output/Debugger: print( "[FoodSpawn] Spawned: ", food.name ). This message alone does not change gameplay.
	print(
		"[FoodSpawn] Spawned: ",
		food.name
	)


# ==================================================
# VALID FOOD SCENES
# ==================================================

### _get_valid_food_scenes: Returns valid food scenes. Follow the statements below for the exact conditions and data changes.
func _get_valid_food_scenes() -> Array[PackedScene]:

	### Local variable valid_foods starts as an empty ordered list.
	var valid_foods: Array[PackedScene] = []

	### Repeat the indented block for scene in available_foods. The loop variable changes on each pass.
	for scene in available_foods:

		### Only run the indented branch when scene != null. Comparisons/and/or below decide eligibility.
		if scene != null:
			### Add an item to the end of this ordered list. valid_foods.append(scene)
			valid_foods.append(scene)

	### Return valid_foods to the caller and stop this function.
	return valid_foods


# ==================================================
# RANDOM FOOD SELECTION
# ==================================================

### _get_random_food_scene: Returns random food scene. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _get_random_food_scene() -> PackedScene:

	### Local variable valid_foods starts as ( _get_valid_food_scenes() ).
	var valid_foods: Array[PackedScene] = (
		_get_valid_food_scenes()
	)

	### Only run the indented branch when valid_foods.is_empty(). Comparisons/and/or below decide eligibility.
	if valid_foods.is_empty():
		### Return null (no object/value assigned) to the caller and stop this function.
		return null

	### Local variable index starts as randi_range( 0, valid_foods.size() - 1 ).
	var index: int = randi_range(
		0,
		valid_foods.size() - 1
	)

	### Return valid_foods[index] to the caller and stop this function.
	return valid_foods[index]


### _cache_nutrition_categories: Caches nutrition categories. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _cache_nutrition_categories() -> void:
	### Set _foods_by_category to [[], [], []].
	_foods_by_category = [[], [], []]
	### Repeat the indented block for scene in _get_valid_food_scenes(). The loop variable changes on each pass.
	for scene in _get_valid_food_scenes():
		### Local variable instance starts as a new node instance of scene.
		var instance := scene.instantiate()
		### Local variable food starts as instance as FoodData.
		var food := instance as FoodData
		### Only run the indented branch when food != null. Comparisons/and/or below decide eligibility.
		if food != null:
			### Repeat the indented block for category in range(_foods_by_category.size()). The loop variable changes on each pass.
			for category in range(_foods_by_category.size()):
				### Only run the indented branch when food.has_category(category). Comparisons/and/or below decide eligibility.
				if food.has_category(category):
					### Add an item to the end of this ordered list. _foods_by_category[category].append(scene)
					_foods_by_category[category].append(scene)
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()


### _get_balanced_food_scene: Prioritizes a missing nutrition category in the current food supply before choosing other available food scenes.
func _get_balanced_food_scene() -> PackedScene:
	### Local variable present starts as [false, false, false].
	var present := [false, false, false]
	### Repeat the indented block for child in food_items.get_children(). The loop variable changes on each pass.
	for child in food_items.get_children():
		### Local variable food starts as child as FoodData.
		var food := child as FoodData
		### Only run the indented branch when food == null or food.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
		if food == null or food.is_queued_for_deletion():
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Repeat the indented block for category in range(present.size()). The loop variable changes on each pass.
		for category in range(present.size()):
			### Only run the indented branch when food.has_category(category). Comparisons/and/or below decide eligibility.
			if food.has_category(category):
				### Set present[category] to true (enabled/yes).
				present[category] = true

	### Local variable missing starts as an empty ordered list.
	var missing: Array[int] = []
	### Repeat the indented block for category in range(present.size()). The loop variable changes on each pass.
	for category in range(present.size()):
		### Only run the indented branch when not present[category] and not _foods_by_category[category].is_empty(). Comparisons/and/or below decide eligibility.
		if not present[category] and not _foods_by_category[category].is_empty():
			### Add an item to the end of this ordered list. missing.append(category)
			missing.append(category)
	### Only run the indented branch when missing.is_empty(). Comparisons/and/or below decide eligibility.
	if missing.is_empty():
		### Return _get_random_food_scene() to the caller and stop this function.
		return _get_random_food_scene()

	### Local variable selected_category starts as missing.pick_random().
	var selected_category: int = missing.pick_random()
	### Return _foods_by_category[selected_category].pick_random() as PackedScene to the caller and stop this function.
	return _foods_by_category[selected_category].pick_random() as PackedScene


## Called by Level 3's selected difficulty; preserves foods already on the belt.
### configure_spawn_timing: Applies the requested minimum/maximum food intervals, clamps invalid values and resets the next spawn wait.
### Inputs: minimum_seconds: float,maximum_seconds: float. Callers supply these values; a value after = is the fallback when omitted.
func configure_spawn_timing(minimum_seconds: float,maximum_seconds: float) -> void:
	### Set min_spawn_time to the larger value from maxf(0.1,minimum_seconds).
	min_spawn_time = maxf(0.1,minimum_seconds)
	### Set max_spawn_time to the larger value from maxf(min_spawn_time,maximum_seconds).
	max_spawn_time = maxf(min_spawn_time,maximum_seconds)
	### Set spawn_timer to 0.0.
	spawn_timer = 0.0
	### Set next_spawn_time to _get_next_spawn_interval().
	next_spawn_time = _get_next_spawn_interval()

### Choose only this difficulty's food scenes. Duplicate the array so runtime use cannot edit another Inspector list.
func configure_foods_for_difficulty(difficulty_name: String) -> void:
	var chosen: Array[PackedScene]
	selected_food_difficulty = difficulty_name.to_lower()
	match selected_food_difficulty:
		"normal":
			chosen = _combine_food_lists(normal_go_foods, normal_glow_foods, normal_grow_foods)
		"hard":
			chosen = _combine_food_lists(hard_go_foods, hard_glow_foods, hard_grow_foods)
		_:
			selected_food_difficulty = "easy"
			chosen = _combine_food_lists(easy_go_foods, easy_glow_foods, easy_grow_foods)
	available_foods = chosen.duplicate()
	### Rebuild category choices from this pool, so balancing never introduces excluded foods.
	_foods_by_category.clear()
	if balance_nutrition_categories:
		_cache_nutrition_categories()

### Merge only the selected difficulty's three category arrays without changing the Inspector values.
### Deduplication prevents a scene accidentally listed twice from getting extra random weighting.
func _combine_food_lists(go_foods: Array[PackedScene], glow_foods: Array[PackedScene], grow_foods: Array[PackedScene]) -> Array[PackedScene]:
	var result: Array[PackedScene] = []
	for category_foods in [go_foods, glow_foods, grow_foods]:
		for food_scene in category_foods:
			if food_scene != null and not result.has(food_scene):
				result.append(food_scene)
	return result
