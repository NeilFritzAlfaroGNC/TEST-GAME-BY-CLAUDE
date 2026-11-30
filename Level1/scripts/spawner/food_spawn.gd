### SCRIPT PURPOSE: Chooses food scenes and spawns them at intervals while respecting the active-food cap.
### HOW TO EDIT: Edit Available Foods and spawn settings on FoodSpawn. Level 3 additionally balances missing GO/GLOW/GROW categories and applies its per-difficulty interval overrides at runtime.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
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
@export var available_foods: Array[PackedScene] = []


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
	if _get_valid_food_scenes().is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[FoodSpawn] No valid foods selected! " + "Add food scenes to Available Foods." ). This message alone does not change gameplay.
		push_error(
			"[FoodSpawn] No valid foods selected! "
			+ "Add food scenes to Available Foods."
		)
		### Set spawning_enabled to false (disabled/no).
		spawning_enabled = false
		### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
		set_process(false)
		### Stop this function now; no later statements in this call run.
		return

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

	### Repeat the indented block for node in get_tree().get_nodes_in_group("level1_food"). The loop variable changes on each pass.
	for node in get_tree().get_nodes_in_group("level1_food"):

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

	### Local variable scene_to_spawn starts as ( _get_random_food_scene() ).
	var scene_to_spawn: PackedScene = (
		_get_random_food_scene()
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

	### Only run the indented branch when not food.is_in_group("level1_food"). Comparisons/and/or below decide eligibility.
	if not food.is_in_group("level1_food"):
		### Register this node in a named group so other scripts can find/filter it. food.add_to_group("level1_food")
		food.add_to_group("level1_food")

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

### _get_random_food_scene: Returns random food scene. Follow the statements below for the exact conditions and data changes.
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
