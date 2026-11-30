### SCRIPT PURPOSE: Moves food along a conveyor, queues it with spacing and lets released food fall back onto the belt.
### HOW TO EDIT: Select the conveyor to edit Food Speed, Queue Spacing, Right Margin and Drop Gravity. This copy belongs to its own level; editing another level copy does not update it.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn, res://Level1/scenes/mechanics/conveyer_belt.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit AnimatedSprite2D: this base supplies the node/resource behavior used by the script.
extends AnimatedSprite2D

### food_speed: Conveyor movement speed in pixels per second; increasing it moves belt food faster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_speed: float = 100.0
### queue_spacing: Horizontal separation between queued food positions, in pixels.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var queue_spacing: float = 80.0
### queue_right_margin: Queue right margin layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var queue_right_margin: float = 80.0
### belt_surface_offset: Belt surface offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var belt_surface_offset: float = 0.0
### drop_gravity: Acceleration for food falling back to the conveyor, in pixels per second squared.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var drop_gravity: float = 900.0

### Runtime state food_spawn starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var food_spawn: Marker2D = null
### Runtime state dragged_food starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var dragged_food: Node2D = null


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Run add_to_group("level1_conveyor"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_to_group("level1_conveyor")

	### Run play(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	play()

	### Set food_spawn to get_parent().get_node_or_null( "FoodSpawn" ) as Marker2D.
	food_spawn = get_parent().get_node_or_null(
		"FoodSpawn"
	) as Marker2D

	### Only run the indented branch when food_spawn == null. Comparisons/and/or below decide eligibility.
	if food_spawn == null:
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[FoodConveyor] FoodSpawn node not found. " + "The belt position will be used instead." ). This message alone does not change gameplay.
		push_warning(
			"[FoodConveyor] FoodSpawn node not found. "
			+ "The belt position will be used instead."
		)


### set_dragged_food: Updates dragged food. Follow the statements below for the exact conditions and data changes.
### Inputs: food: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func set_dragged_food(food: Node2D) -> void:
	### Set dragged_food to food.
	dragged_food = food


### release_food_onto_belt: Releases food onto belt. Follow the statements below for the exact conditions and data changes.
### Inputs: food: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func release_food_onto_belt(food: Node2D) -> void:
	### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food):
		### Stop this function now; no later statements in this call run.
		return

	### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_held_for_attack", false)
	food.set_meta("is_held_for_attack", false)

	### Local variable surface_y starts as _get_belt_surface_y().
	var surface_y: float = _get_belt_surface_y()

	### Only run the indented branch when food.global_position.y < surface_y. Comparisons/and/or below decide eligibility.
	if food.global_position.y < surface_y:
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_dropping", true)
		food.set_meta("is_dropping", true)
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("drop_velocity_y", 0.0)
		food.set_meta("drop_velocity_y", 0.0)
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_queued", false)
		food.set_meta("is_queued", false)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set food.global_position.y to surface_y.
		food.global_position.y = surface_y
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_dropping", false)
		food.set_meta("is_dropping", false)
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("drop_velocity_y", 0.0)
		food.set_meta("drop_velocity_y", 0.0)
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_queued", false)
		food.set_meta("is_queued", false)


### _get_active_foods: Returns active foods. Follow the statements below for the exact conditions and data changes.
func _get_active_foods() -> Array[Node2D]:
	### Local variable foods starts as an empty ordered list.
	var foods: Array[Node2D] = []

	### Repeat the indented block for node in get_tree().get_nodes_in_group("level1_food"). The loop variable changes on each pass.
	for node in get_tree().get_nodes_in_group("level1_food"):
		### Only run the indented branch when not is_instance_valid(node). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(node):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when node is Area2D. Comparisons/and/or below decide eligibility.
		if node is Area2D:
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when node is Node2D. Comparisons/and/or below decide eligibility.
		if node is Node2D:
			### Add an item to the end of this ordered list. foods.append(node as Node2D)
			foods.append(node as Node2D)

	### Return foods to the caller and stop this function.
	return foods


### _is_locked: Checks is locked and returns true/false; callers use the result to allow or reject the next action.
### Inputs: food: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _is_locked(food: Node2D) -> bool:
	### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food):
		### Return true (enabled/yes) to the caller and stop this function.
		return true

	### Return food.get_meta("is_held_for_attack", false) to the caller and stop this function.
	return food.get_meta("is_held_for_attack", false)


### _get_belt_surface_y: Returns belt surface y. Follow the statements below for the exact conditions and data changes.
func _get_belt_surface_y() -> float:
	### Return global_position.y + belt_surface_offset to the caller and stop this function.
	return global_position.y + belt_surface_offset


### _get_queue_right_x: Returns queue right x. Follow the statements below for the exact conditions and data changes.
func _get_queue_right_x() -> float:
	### Return ( get_viewport().get_visible_rect().size.x - queue_right_margin ) to the caller and stop this function.
	return (
		get_viewport().get_visible_rect().size.x
		- queue_right_margin
	)


### _get_queued_foods: Returns queued foods. Follow the statements below for the exact conditions and data changes.
func _get_queued_foods() -> Array[Node2D]:
	### Local variable queued starts as an empty ordered list.
	var queued: Array[Node2D] = []

	### Repeat the indented block for food in _get_active_foods(). The loop variable changes on each pass.
	for food in _get_active_foods():
		### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when _is_locked(food). Comparisons/and/or below decide eligibility.
		if _is_locked(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.get_meta("is_queued", false). Comparisons/and/or below decide eligibility.
		if food.get_meta("is_queued", false):
			### Only run the indented branch when food != dragged_food. Comparisons/and/or below decide eligibility.
			if food != dragged_food:
				### Add an item to the end of this ordered list. queued.append(food)
				queued.append(food)

	### Run queued.sort_custom( func(a: Node2D, b: Node2D) -> bool: return a.global_position.x > b.global_position.x ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	queued.sort_custom(
		func(a: Node2D, b: Node2D) -> bool:
			return a.global_position.x > b.global_position.x
	)

	### Return queued to the caller and stop this function.
	return queued


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:
	### Run _move_food(delta). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_move_food(delta)


### _move_food: Moves food. Follow the statements below for the exact conditions and data changes.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _move_food(delta: float) -> void:
	### Local variable surface_y starts as _get_belt_surface_y().
	var surface_y: float = _get_belt_surface_y()
	### Local variable right_x starts as _get_queue_right_x().
	var right_x: float = _get_queue_right_x()
	### Local variable foods starts as _get_active_foods().
	var foods: Array[Node2D] = _get_active_foods()

	# Update falling food.
	### Repeat the indented block for food in foods. The loop variable changes on each pass.
	for food in foods:
		### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food == dragged_food or _is_locked(food). Comparisons/and/or below decide eligibility.
		if food == dragged_food or _is_locked(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.get_meta("is_dropping", false). Comparisons/and/or below decide eligibility.
		if food.get_meta("is_dropping", false):
			### Local variable fall_velocity starts as float( food.get_meta("drop_velocity_y", 0.0) ).
			var fall_velocity: float = float(
				food.get_meta("drop_velocity_y", 0.0)
			)

			### Increase fall_velocity by drop_gravity * delta; delta converts a per-second rate to this frame/tick.
			fall_velocity += drop_gravity * delta
			### Increase food.global_position.y by fall_velocity * delta; delta converts a per-second rate to this frame/tick.
			food.global_position.y += fall_velocity * delta

			### Store runtime metadata on this object for another callback/system to read. food.set_meta("drop_velocity_y", fall_velocity)
			food.set_meta("drop_velocity_y", fall_velocity)

			### Only run the indented branch when food.global_position.y >= surface_y. Comparisons/and/or below decide eligibility.
			if food.global_position.y >= surface_y:
				### Set food.global_position.y to surface_y.
				food.global_position.y = surface_y
				### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_dropping", false)
				food.set_meta("is_dropping", false)
				### Store runtime metadata on this object for another callback/system to read. food.set_meta("drop_velocity_y", 0.0)
				food.set_meta("drop_velocity_y", 0.0)
				### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_queued", false)
				food.set_meta("is_queued", false)

			### Skip the rest of this loop iteration and try the next item.
			continue

	# Keep queued food aligned and close gaps.
	### Local variable queued starts as _get_queued_foods().
	var queued: Array[Node2D] = _get_queued_foods()

	### Repeat the indented block for i in range(queued.size()). The loop variable changes on each pass.
	for i in range(queued.size()):
		### Local variable food starts as queued[i].
		var food: Node2D = queued[i]

		### Only run the indented branch when not is_instance_valid(food) or _is_locked(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food) or _is_locked(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Local variable target_x starts as right_x - (i * queue_spacing).
		var target_x: float = right_x - (i * queue_spacing)

		### Set food.global_position.y to surface_y.
		food.global_position.y = surface_y
		### Set food.global_position.x to move_toward( food.global_position.x, target_x, food_speed * delta ); delta converts a per-second rate to this frame/tick.
		food.global_position.x = move_toward(
			food.global_position.x,
			target_x,
			food_speed * delta
		)

	# Move incoming food toward the next queue slot.
	### Local variable moving_foods starts as an empty ordered list.
	var moving_foods: Array[Node2D] = []

	### Repeat the indented block for food in _get_active_foods(). The loop variable changes on each pass.
	for food in _get_active_foods():
		### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food == dragged_food or _is_locked(food). Comparisons/and/or below decide eligibility.
		if food == dragged_food or _is_locked(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.get_meta("is_dropping", false). Comparisons/and/or below decide eligibility.
		if food.get_meta("is_dropping", false):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.get_meta("is_queued", false). Comparisons/and/or below decide eligibility.
		if food.get_meta("is_queued", false):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Add an item to the end of this ordered list. moving_foods.append(food)
		moving_foods.append(food)

	### Run moving_foods.sort_custom( func(a: Node2D, b: Node2D) -> bool: return a.global_position.x < b.global_position.x ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	moving_foods.sort_custom(
		func(a: Node2D, b: Node2D) -> bool:
			return a.global_position.x < b.global_position.x
	)

	### Repeat the indented block for food in moving_foods. The loop variable changes on each pass.
	for food in moving_foods:
		### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Set queued to _get_queued_foods().
		queued = _get_queued_foods()

		### Local variable slot_x starts as ( right_x - (queued.size() * queue_spacing) ).
		var slot_x: float = (
			right_x - (queued.size() * queue_spacing)
		)

		### Set food.global_position.y to surface_y.
		food.global_position.y = surface_y
		### Increase food.global_position.x by food_speed * delta; delta converts a per-second rate to this frame/tick.
		food.global_position.x += food_speed * delta

		### Only run the indented branch when food.global_position.x >= slot_x. Comparisons/and/or below decide eligibility.
		if food.global_position.x >= slot_x:
			### Set food.global_position.x to slot_x.
			food.global_position.x = slot_x
			### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_queued", true)
			food.set_meta("is_queued", true)
