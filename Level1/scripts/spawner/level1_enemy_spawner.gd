### SCRIPT PURPOSE: Spawns Level 1 student/monster actors in available floor slots using battle quotas and difficulty scheduling.
### HOW TO EDIT: Edit floor spawn markers/paths and student height override here; floor caps/timing can be set by Level1BattleController. Per-monster settings come from LevelDifficulty and are applied before the actor enters the tree.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node2D: this base supplies the node/resource behavior used by the script.
extends Node2D
### Register the type Level1EnemySpawner so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1EnemySpawner

# ==================================================
# LEVEL 1 - FLOOR ENEMY SPAWNER
# GODOT 4.7.1
#
# - Three spawn points
# - Random enemy scenes
# - Independent active enemy limit per floor
# - Independent spawn interval per floor
# - Battle Controller controls shared quota
# - Counts each successful spawn once
# - Defeated / vanished enemies do not refund quota
# - Supports Student -> Soda -> Student lifecycle
# ==================================================


# ==================================================
# ENEMY SCENES
# ==================================================

### Inspector heading @export_group("Enemy Scenes"). This organizes fields; it does not change their values or gameplay.
@export_group("Enemy Scenes")

### enemy_scenes: Scene template(s) for enemy scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enemy_scenes: Array[PackedScene] = []


# ==================================================
# SPAWN POINTS
# ==================================================

### Inspector heading @export_group("Spawn Points"). This organizes fields; it does not change their values or gameplay.
@export_group("Spawn Points")

### spawn_point_1: Path to the first spawn Marker2D under this spawner.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var spawn_point_1: NodePath = ^"SpawnPoint1"
### spawn_point_2: Path to the second spawn Marker2D under this spawner.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var spawn_point_2: NodePath = ^"SpawnPoint2"
### spawn_point_3: Path to the third spawn Marker2D under this spawner.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var spawn_point_3: NodePath = ^"SpawnPoint3"
## Add more Marker2D nodes and assign them here for more than three active actors on this floor.
### additional_spawn_points: Extra Marker2D paths beyond the first three slots; occupied slots are checked before spawning.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var additional_spawn_points: Array[NodePath] = []


# ==================================================
# DEFAULT SPAWNING SETTINGS
# ==================================================

### Inspector heading @export_group("Spawning"). This organizes fields; it does not change their values or gameplay.
@export_group("Spawning")

### spawning_enabled: Whether this spawner can produce actors/food; start_spawning/stop_spawning can change it during play.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var spawning_enabled: bool = true
### spawn_immediately: Attempt an initial spawn without waiting the usual interval, while still obeying eligibility/cap rules.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var spawn_immediately: bool = true

### maximum_active_enemies: Maximum active actors permitted on this floor; battle/tutorial restrictions may reduce actual spawns.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 50, 1, "or_greater")
var maximum_active_enemies: int = 3

### minimum_spawn_interval: Minimum spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var minimum_spawn_interval: float = 2.0

### maximum_spawn_interval: Maximum spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var maximum_spawn_interval: float = 4.0


# ==================================================
# MONSTER APPEARANCE
# ==================================================

### Inspector heading @export_group("Floor Monster Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Floor Monster Settings")

## Use zero to keep the enemy scene's student height.
### student_height_override: Visible student height in pixels on this floor; zero retains the actor own target height.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 80.0, 1.0, "suffix:px") var student_height_override := 0.0

### monster_scale_multiplier: Floor-specific multiplier for the monster sprite scale; 1 keeps the configured size.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 5.0, 0.05)
var monster_scale_multiplier: float = 1.0

### spawn_height_offset: Spawn height offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(-300.0, 300.0, 1.0)
var spawn_height_offset: float = 0.0


# ==================================================
# SCENE REFERENCES
# ==================================================

### Inspector heading @export_group("Scene References"). This organizes fields; it does not change their values or gameplay.
@export_group("Scene References")

### enemy_container_path: Node/scene/save path for enemy container. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enemy_container_path: NodePath = NodePath("")


# ==================================================
# DEBUG
# ==================================================

### Inspector heading @export_group("Debug"). This organizes fields; it does not change their values or gameplay.
@export_group("Debug")

### show_debug_messages: Toggle show debug messages. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_debug_messages: bool = false


# ==================================================
# INTERNAL STATE
# ==================================================

### Runtime state spawn_timer starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var spawn_timer: float = 0.0

### Runtime state spawn_markers starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var spawn_markers: Array[Marker2D] = []

### Runtime state occupied_enemies starts as [ null, null, null ]. A normal var is not an Inspector setting; functions below update it during play.
var occupied_enemies: Array[Node2D] = [
	null,
	null,
	null
]

### Runtime state enemy_container starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var enemy_container: Node2D = null

### Runtime state battle_controller starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var battle_controller: Level1BattleController = null

### Runtime state initialized starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var initialized: bool = false
### Runtime state battle_spawning_started starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var battle_spawning_started: bool = false

### Runtime state total_spawned_by_this_floor starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var total_spawned_by_this_floor: int = 0


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:

	### Set initialized to false (disabled/no).
	initialized = false
	### Set battle_spawning_started to false (disabled/no).
	battle_spawning_started = false

	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)

	### Run _find_enemy_container(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_find_enemy_container()
	### Run _find_spawn_points(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_find_spawn_points()

	### Only run the indented branch when not is_instance_valid(enemy_container). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(enemy_container):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1EnemySpawner] " + "Enemy container not found: " + name ). This message alone does not change gameplay.
		push_error(
			"[Level1EnemySpawner] "
			+ "Enemy container not found: "
			+ name
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when spawn_markers.is_empty(). Comparisons/and/or below decide eligibility.
	if spawn_markers.is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1EnemySpawner] " + "At least one spawn point is required: " + name ). This message alone does not change gameplay.
		push_error(
			"[Level1EnemySpawner] "
			+ "At least one spawn point is required: "
			+ name
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _get_valid_enemy_scenes().is_empty(). Comparisons/and/or below decide eligibility.
	if _get_valid_enemy_scenes().is_empty():
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1EnemySpawner] " + "No valid enemy scenes: " + name ). This message alone does not change gameplay.
		push_warning(
			"[Level1EnemySpawner] "
			+ "No valid enemy scenes: "
			+ name
		)
		### Stop this function now; no later statements in this call run.
		return

	### Set initialized to true (enabled/yes).
	initialized = true

	### Run _reset_spawn_timer(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_reset_spawn_timer()

	### Run _debug( "Spawner initialized. " + "Waiting for Battle Controller." ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Spawner initialized. "
		+ "Waiting for Battle Controller."
	)


# ==================================================
# FIND ENEMY CONTAINER
# ==================================================

### _find_enemy_container: Finds enemy container. Follow the statements below for the exact conditions and data changes.
func _find_enemy_container() -> void:

	### Set enemy_container to null (no object/value assigned).
	enemy_container = null

	### Only run the indented branch when not enemy_container_path.is_empty(). Comparisons/and/or below decide eligibility.
	if not enemy_container_path.is_empty():

		### Set enemy_container to ( get_node_or_null(enemy_container_path) as Node2D ).
		enemy_container = (
			get_node_or_null(enemy_container_path)
			as Node2D
		)

		### Only run the indented branch when is_instance_valid(enemy_container). Comparisons/and/or below decide eligibility.
		if is_instance_valid(enemy_container):
			### Stop this function now; no later statements in this call run.
			return

	### Local variable scene_root starts as get_tree().current_scene.
	var scene_root: Node = get_tree().current_scene

	### Only run the indented branch when not is_instance_valid(scene_root). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(scene_root):
		### Stop this function now; no later statements in this call run.
		return

	### Set enemy_container to ( scene_root.get_node_or_null("Level1Enemies") as Node2D ).
	enemy_container = (
		scene_root.get_node_or_null("Level1Enemies")
		as Node2D
	)


# ==================================================
# FIND SPAWN POINTS
# ==================================================

### _find_spawn_points: Finds spawn points. Follow the statements below for the exact conditions and data changes.
func _find_spawn_points() -> void:

	### Empty this list/dictionary before rebuilding it. spawn_markers.clear()
	spawn_markers.clear()

	### Local variable paths starts as [ spawn_point_1, spawn_point_2, spawn_point_3 ].
	var paths: Array[NodePath] = [
		spawn_point_1,
		spawn_point_2,
		spawn_point_3
	]

	### Append all items from the supplied list. paths.append_array(additional_spawn_points)
	paths.append_array(additional_spawn_points)
	### Run occupied_enemies.resize(paths.size()). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	occupied_enemies.resize(paths.size())
	### Repeat the indented block for path in paths. The loop variable changes on each pass.
	for path in paths:

		### Local variable marker starts as ( get_node_or_null(path) as Marker2D ).
		var marker: Marker2D = (
			get_node_or_null(path) as Marker2D
		)

		### Only run the indented branch when not is_instance_valid(marker). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(marker):

			### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1EnemySpawner] " + "Missing spawn point: " + String(path) ). This message alone does not change gameplay.
			push_error(
				"[Level1EnemySpawner] "
				+ "Missing spawn point: "
				+ String(path)
			)
			### Stop this function now; no later statements in this call run.
			return

		### Add an item to the end of this ordered list. spawn_markers.append(marker)
		spawn_markers.append(marker)


# ==================================================
# BATTLE CONTROLLER CONNECTION
# ==================================================

### set_battle_controller: Updates battle controller. Follow the statements below for the exact conditions and data changes.
### Inputs: controller: Level1BattleController. Callers supply these values; a value after = is the fallback when omitted.
func set_battle_controller(
	controller: Level1BattleController
) -> void:

	### Set battle_controller to controller.
	battle_controller = controller

	### Only run the indented branch when is_instance_valid(battle_controller). Comparisons/and/or below decide eligibility.
	if is_instance_valid(battle_controller):
		### Run _debug("Battle Controller connected."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_debug("Battle Controller connected.")


# ==================================================
# CONFIGURE FLOOR SETTINGS
# ==================================================

### configure_spawn_limits: Configures spawn limits. Follow the statements below for the exact conditions and data changes.
### Inputs: max_active: int, min_interval: float, max_interval: float. Callers supply these values; a value after = is the fallback when omitted.
func configure_spawn_limits(
	max_active: int,
	min_interval: float,
	max_interval: float
) -> void:

	### Set maximum_active_enemies to the larger value from maxi(max_active, 1).
	maximum_active_enemies = maxi(max_active, 1)

	### Set minimum_spawn_interval to the larger value from maxf( min_interval, 0.1 ).
	minimum_spawn_interval = maxf(
		min_interval,
		0.1
	)

	### Set maximum_spawn_interval to the larger value from maxf( max_interval, minimum_spawn_interval ).
	maximum_spawn_interval = maxf(
		max_interval,
		minimum_spawn_interval
	)

	### Run _reset_spawn_timer(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_reset_spawn_timer()

	### Run _debug( "Configured | Maximum active: " + str(maximum_active_enemies) + " | Interval: " + str(minimum_spawn_interval) + "-" + str(maximum.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Configured | Maximum active: "
		+ str(maximum_active_enemies)
		+ " | Interval: "
		+ str(minimum_spawn_interval)
		+ "-"
		+ str(maximum_spawn_interval)
	)


# ==================================================
# START FLOOR SPAWNING
# ==================================================

### start_spawning: Starts spawning. Follow the statements below for the exact conditions and data changes.
func start_spawning() -> void:

	### Only run the indented branch when not initialized. Comparisons/and/or below decide eligibility.
	if not initialized:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not spawning_enabled. Comparisons/and/or below decide eligibility.
	if not spawning_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(battle_controller). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(battle_controller):

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1EnemySpawner] " + "Cannot spawn without Battle Controller." ). This message alone does not change gameplay.
		push_error(
			"[Level1EnemySpawner] "
			+ "Cannot spawn without Battle Controller."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not battle_controller.battle_running. Comparisons/and/or below decide eligibility.
	if not battle_controller.battle_running:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_controller.battle_finished. Comparisons/and/or below decide eligibility.
	if battle_controller.battle_finished:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not battle_controller.can_spawn_more_enemies(). Comparisons/and/or below decide eligibility.
	if not battle_controller.can_spawn_more_enemies():
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_spawning_started. Comparisons/and/or below decide eligibility.
	if battle_spawning_started:
		### Stop this function now; no later statements in this call run.
		return

	### Set battle_spawning_started to true (enabled/yes).
	battle_spawning_started = true

	### Run _reset_spawn_timer(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_reset_spawn_timer()

	### Only run the indented branch when spawn_immediately or battle_controller.configured_spawning. Comparisons/and/or below decide eligibility.
	if spawn_immediately or battle_controller.configured_spawning:
		### Run _spawn_random_enemy(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_spawn_random_enemy()

	### Only run the indented branch when spawning_enabled. Comparisons/and/or below decide eligibility.
	if spawning_enabled:
		### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
		set_process(true)

	### Run _debug("Floor spawning started."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Floor spawning started.")


# ==================================================
# STOP FLOOR SPAWNING
# ==================================================

### stop_spawning: Stops spawning. Follow the statements below for the exact conditions and data changes.
func stop_spawning() -> void:

	### Set spawning_enabled to false (disabled/no).
	spawning_enabled = false
	### Set battle_spawning_started to false (disabled/no).
	battle_spawning_started = false

	### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
	set_process(false)

	### Run _debug("Floor spawning stopped."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Floor spawning stopped.")


# ==================================================
# SPAWN PROCESS
# ==================================================

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:

	### Only run the indented branch when not initialized. Comparisons/and/or below decide eligibility.
	if not initialized:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not battle_spawning_started. Comparisons/and/or below decide eligibility.
	if not battle_spawning_started:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not spawning_enabled. Comparisons/and/or below decide eligibility.
	if not spawning_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(battle_controller). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(battle_controller):
		### Run stop_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		stop_spawning()
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not battle_controller.battle_running. Comparisons/and/or below decide eligibility.
	if not battle_controller.battle_running:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_controller.battle_finished. Comparisons/and/or below decide eligibility.
	if battle_controller.battle_finished:
		### Run stop_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		stop_spawning()
		### Stop this function now; no later statements in this call run.
		return

	# Strict shared quota check.
	### Only run the indented branch when not battle_controller.can_spawn_more_enemies(). Comparisons/and/or below decide eligibility.
	if not battle_controller.can_spawn_more_enemies():
		### Run stop_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		stop_spawning()
		### Stop this function now; no later statements in this call run.
		return

	### Run _refresh_occupied_slots(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_occupied_slots()

	### Only run the indented branch when _count_active_enemies() >= maximum_active_enemies. Comparisons/and/or below decide eligibility.
	if _count_active_enemies() >= maximum_active_enemies:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_controller.configured_spawning. Comparisons/and/or below decide eligibility.
	if battle_controller.configured_spawning:
		### Run _spawn_random_enemy(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_spawn_random_enemy()
		### Stop this function now; no later statements in this call run.
		return

	### Decrease spawn_timer by delta.
	spawn_timer -= delta

	### Only run the indented branch when spawn_timer > 0.0. Comparisons/and/or below decide eligibility.
	if spawn_timer > 0.0:
		### Stop this function now; no later statements in this call run.
		return

	### Run _spawn_random_enemy(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_spawn_random_enemy()

	### Run _reset_spawn_timer(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_reset_spawn_timer()


# ==================================================
# RANDOM SPAWN INTERVAL
# ==================================================

### _reset_spawn_timer: Resets spawn timer. Follow the statements below for the exact conditions and data changes.
func _reset_spawn_timer() -> void:

	### Local variable low starts as the larger value from maxf( minf( minimum_spawn_interval, maximum_spawn_interval ), 0.1 ).
	var low: float = maxf(
		minf(
			minimum_spawn_interval,
			maximum_spawn_interval
		),
		0.1
	)

	### Local variable high starts as the larger value from maxf( maxf( minimum_spawn_interval, maximum_spawn_interval ), low ).
	var high: float = maxf(
		maxf(
			minimum_spawn_interval,
			maximum_spawn_interval
		),
		low
	)

	### Set spawn_timer to randf_range( low, high ).
	spawn_timer = randf_range(
		low,
		high
	)


# ==================================================
# REFRESH OCCUPIED SLOTS
# ==================================================

### _refresh_occupied_slots: Refreshes occupied slots. Follow the statements below for the exact conditions and data changes.
func _refresh_occupied_slots() -> void:

	### Repeat the indented block for index in range(occupied_enemies.size()). The loop variable changes on each pass.
	for index in range(occupied_enemies.size()):

		### Local variable enemy starts as occupied_enemies[index].
		var enemy: Node2D = occupied_enemies[index]

		### Only run the indented branch when not is_instance_valid(enemy). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(enemy):
			### Set occupied_enemies[index] to null (no object/value assigned).
			occupied_enemies[index] = null
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when enemy.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
		if enemy.is_queued_for_deletion():
			### Set occupied_enemies[index] to null (no object/value assigned).
			occupied_enemies[index] = null
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when enemy.get_parent() != enemy_container. Comparisons/and/or below decide eligibility.
		if enemy.get_parent() != enemy_container:
			### Set occupied_enemies[index] to null (no object/value assigned).
			occupied_enemies[index] = null


# ==================================================
# COUNT ACTIVE ENEMIES
# ==================================================

### _count_active_enemies: Counts active enemies. Follow the statements below for the exact conditions and data changes.
func _count_active_enemies() -> int:

	### Run _refresh_occupied_slots(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_occupied_slots()

	### Local variable count starts as 0.
	var count: int = 0

	### Repeat the indented block for enemy in occupied_enemies. The loop variable changes on each pass.
	for enemy in occupied_enemies:

		### Only run the indented branch when not is_instance_valid(enemy). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(enemy):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when enemy.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
		if enemy.is_queued_for_deletion():
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Increase count by 1.
		count += 1

	### Return count to the caller and stop this function.
	return count


### get_active_enemy_count: Returns active enemy count. Follow the statements below for the exact conditions and data changes.
func get_active_enemy_count() -> int:

	### Return _count_active_enemies() to the caller and stop this function.
	return _count_active_enemies()


### get_total_spawned_count: Returns total spawned count. Follow the statements below for the exact conditions and data changes.
func get_total_spawned_count() -> int:

	### Return total_spawned_by_this_floor to the caller and stop this function.
	return total_spawned_by_this_floor


# ==================================================
# AVAILABLE SPAWN SLOTS
# ==================================================

### _get_available_slots: Returns available slots. Follow the statements below for the exact conditions and data changes.
func _get_available_slots() -> Array[int]:

	### Local variable available starts as an empty ordered list.
	var available: Array[int] = []

	### Repeat the indented block for index in range(spawn_markers.size()). The loop variable changes on each pass.
	for index in range(spawn_markers.size()):

		### Only run the indented branch when not is_instance_valid( occupied_enemies[index] ). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(
			occupied_enemies[index]
		):
			### Add an item to the end of this ordered list. available.append(index)
			available.append(index)

	### Return available to the caller and stop this function.
	return available


# ==================================================
# GET VALID ENEMY SCENES
# ==================================================

### _get_valid_enemy_scenes: Returns valid enemy scenes. Follow the statements below for the exact conditions and data changes.
func _get_valid_enemy_scenes() -> Array[PackedScene]:

	### Local variable valid_scenes starts as an empty ordered list.
	var valid_scenes: Array[PackedScene] = []

	### Repeat the indented block for scene in enemy_scenes. The loop variable changes on each pass.
	for scene in enemy_scenes:
		### Only run the indented branch when scene != null. Comparisons/and/or below decide eligibility.
		if scene != null:
			### Add an item to the end of this ordered list. valid_scenes.append(scene)
			valid_scenes.append(scene)

	### Return valid_scenes to the caller and stop this function.
	return valid_scenes


# ==================================================
# SPAWN RANDOM ENEMY
# ==================================================

### _spawn_random_enemy: Spawns random enemy. Follow the statements below for the exact conditions and data changes.
func _spawn_random_enemy() -> void:
	### Only run the indented branch when is_instance_valid(battle_controller) and battle_controller.tutorial_spawn_limit_reached(). Comparisons/and/or below decide eligibility.
	if is_instance_valid(battle_controller) and battle_controller.tutorial_spawn_limit_reached():
		### Stop this function now; no later statements in this call run.
		return


	### Only run the indented branch when not initialized. Comparisons/and/or below decide eligibility.
	if not initialized:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not spawning_enabled. Comparisons/and/or below decide eligibility.
	if not spawning_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not battle_spawning_started. Comparisons/and/or below decide eligibility.
	if not battle_spawning_started:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(enemy_container). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(enemy_container):
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(battle_controller). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(battle_controller):
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not battle_controller.can_spawn_more_enemies(). Comparisons/and/or below decide eligibility.
	if not battle_controller.can_spawn_more_enemies():
		### Stop this function now; no later statements in this call run.
		return

	### Run _refresh_occupied_slots(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_occupied_slots()

	### Only run the indented branch when _count_active_enemies() >= maximum_active_enemies. Comparisons/and/or below decide eligibility.
	if _count_active_enemies() >= maximum_active_enemies:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable available_slots starts as ( _get_available_slots() ).
	var available_slots: Array[int] = (
		_get_available_slots()
	)

	### Only run the indented branch when available_slots.is_empty(). Comparisons/and/or below decide eligibility.
	if available_slots.is_empty():
		### Stop this function now; no later statements in this call run.
		return

	### Local variable config is declared here; its type constrains values assigned later.
	var config: Level1MonsterSpawnConfig
	### Local variable config_index starts as -1.
	var config_index := -1
	### Local variable selected_scene is declared here; its type constrains values assigned later.
	var selected_scene: PackedScene
	### Local variable schedule starts as battle_controller.level_difficulty.
	var schedule := battle_controller.level_difficulty
	### Local variable elapsed starts as battle_controller.spawn_elapsed_seconds.
	var elapsed := battle_controller.spawn_elapsed_seconds

	### Only run the indented branch when battle_controller.configured_spawning. Comparisons/and/or below decide eligibility.
	if battle_controller.configured_spawning:
		### Set config_index to schedule.next_spawn(elapsed).
		config_index = schedule.next_spawn(elapsed)
		### Only run the indented branch when config_index == -1. Comparisons/and/or below decide eligibility.
		if config_index == -1:
			### Stop this function now; no later statements in this call run.
			return
		### Set config to schedule.get_monster(config_index).
		config = schedule.get_monster(config_index)
		### Set selected_scene to config.monster_scene.
		selected_scene = config.monster_scene
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Local variable valid_scenes starts as _get_valid_enemy_scenes().
		var valid_scenes := _get_valid_enemy_scenes()
		### Only run the indented branch when valid_scenes.is_empty(). Comparisons/and/or below decide eligibility.
		if valid_scenes.is_empty():
			### Stop this function now; no later statements in this call run.
			return
		### Set selected_scene to valid_scenes.pick_random().
		selected_scene = valid_scenes.pick_random()

	### Local variable slot_index starts as available_slots.pick_random().
	var slot_index: int = available_slots.pick_random()
	### Local variable marker starts as spawn_markers[slot_index].
	var marker: Marker2D = spawn_markers[slot_index]
	### Local variable instance starts as a new node instance of ( selected_scene.
	var instance: Node = (
		selected_scene.instantiate()
	)

	### Only run the indented branch when not instance is CharacterBody2D. Comparisons/and/or below decide eligibility.
	if not instance is CharacterBody2D:

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1EnemySpawner] " + "Enemy root must be CharacterBody2D." ). This message alone does not change gameplay.
		push_error(
			"[Level1EnemySpawner] "
			+ "Enemy root must be CharacterBody2D."
		)

		### Only run the indented branch when is_instance_valid(instance). Comparisons/and/or below decide eligibility.
		if is_instance_valid(instance):
			### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
			instance.free()

		### Stop this function now; no later statements in this call run.
		return

	### Local variable enemy starts as ( instance as CharacterBody2D ).
	var enemy: CharacterBody2D = (
		instance as CharacterBody2D
	)

	# ----------------------------------------------
	# REQUEST ONE SLOT IN GLOBAL QUOTA
	#
	# The Battle Controller increments its total
	# immediately when approval is granted.
	# This prevents other floors from using
	# the same remaining quota.
	# ----------------------------------------------

	### Local variable roaming starts as enemy as Level1EnemyRoaming.
	var roaming := enemy as Level1EnemyRoaming
	### Only run the indented branch when roaming != null. Comparisons/and/or below decide eligibility.
	if roaming != null:
		### Connect this signal to its callback: roaming.monster_appeared.connect(battle_controller._on_monster_appeared). The callback runs when the event is emitted, not at connection time.
		roaming.monster_appeared.connect(battle_controller._on_monster_appeared)
	### Only run the indented branch when roaming != null and student_height_override > 0.0. Comparisons/and/or below decide eligibility.
	if roaming != null and student_height_override > 0.0:
		### Set roaming.target_height to student_height_override.
		roaming.target_height = student_height_override

	### Only run the indented branch when config != null. Comparisons/and/or below decide eligibility.
	if config != null:
		### Only run the indented branch when roaming == null. Comparisons/and/or below decide eligibility.
		if roaming == null:
			### Write this diagnostic message to Godot Output/Debugger: push_error("[Level 1] Configured enemy needs Level1EnemyRoaming: " + selected_scene.resource_path). This message alone does not change gameplay.
			push_error("[Level 1] Configured enemy needs Level1EnemyRoaming: " + selected_scene.resource_path)
			### Destroy this temporary object immediately; do not use its reference afterwards. enemy.free()
			enemy.free()
			### Run stop_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			stop_spawning()
			### Stop this function now; no later statements in this call run.
			return
		### Run roaming.configure_student_spawn(config.movement_speed, config.foods_required). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		roaming.configure_student_spawn(config.movement_speed, config.foods_required)

	### Only run the indented branch when not battle_controller.try_register_spawn(self). Comparisons/and/or below decide eligibility.
	if not battle_controller.try_register_spawn(self):

		### Destroy this temporary object immediately; do not use its reference afterwards. enemy.free()
		enemy.free()
		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# APPLY FLOOR SCALE
	# ----------------------------------------------

	### Multiply enemy.scale using monster_scale_multiplier.
	enemy.scale *= monster_scale_multiplier

	# ----------------------------------------------
	# POSITION BEFORE ENTERING TREE
	# ----------------------------------------------

	### Set enemy.position to enemy_container.to_local( marker.global_position + Vector2( 0.0, spawn_height_offset ) ). position is parent-local; global_position uses the canvas/world coordinate space.
	enemy.position = enemy_container.to_local(
		marker.global_position
		+ Vector2(
			0.0,
			spawn_height_offset
		)
	)

	### Only run the indented branch when config != null. Comparisons/and/or below decide eligibility.
	if config != null:
		### Run schedule.register_spawn(config_index, elapsed). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		schedule.register_spawn(config_index, elapsed)

	### Attach the node to this parent so it enters the scene tree and receives callbacks. enemy_container.add_child(enemy)
	enemy_container.add_child(enemy)

	# ----------------------------------------------
	# REGISTER ACTIVE SLOT
	# ----------------------------------------------

	### Set occupied_enemies[slot_index] to enemy.
	occupied_enemies[slot_index] = enemy

	### Increase total_spawned_by_this_floor by 1.
	total_spawned_by_this_floor += 1

	### Run _debug( "Spawned: " + enemy.name + " | Floor total: " + str(total_spawned_by_this_floor) + " | Global: " + str(battle_controller.total_en.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Spawned: "
		+ enemy.name
		+ " | Floor total: "
		+ str(total_spawned_by_this_floor)
		+ " | Global: "
		+ str(battle_controller.total_enemies_spawned)
		+ "/"
		+ str(battle_controller.target_monsters)
	)


# ==================================================
# DEBUG
# ==================================================

### _debug: Logs . Follow the statements below for the exact conditions and data changes.
### Inputs: message: String. Callers supply these values; a value after = is the fallback when omitted.
func _debug(message: String) -> void:

	### Only run the indented branch when show_debug_messages. Comparisons/and/or below decide eligibility.
	if show_debug_messages:

		### Write this diagnostic message to Godot Output/Debugger: print( "[Level1EnemySpawner: ", name, "] ", message ). This message alone does not change gameplay.
		print(
			"[Level1EnemySpawner: ",
			name,
			"] ",
			message
		)
