### SCRIPT PURPOSE: Handles picking up food, dragging, forgiving monster hit tests, eaten animation and failed-drop return.
### HOW TO EDIT: Select FoodDragController to edit Food Drop Tolerance: more pixels accepts drops farther from the monster. Consumption settings stop/snap the food while the eaten animation plays.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node2D: this base supplies the node/resource behavior used by the script.
extends Node2D
### Register the type Level1FoodDragController so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1FoodDragController

### Declare token_drop_requested(id: StringName, chance: float, drop_position: Vector2), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal token_drop_requested(id: StringName, chance: float, drop_position: Vector2)
### Declare monster_fed, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal monster_fed
### Declare food_drop_missed, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal food_drop_missed

# ==================================================
# LEVEL 1 - FOOD DRAG AND MONSTER CONSUMPTION
# GODOT 4.7.1
# ==================================================
#
# FEATURES:
# - Drag food from the conveyor
# - Drop food directly onto roaming monsters
# - Stop a monster after a successful drop
# - Play the food's "eaten" animation once
# - Remove food and monster afterward
# - Return rejected food to the conveyor
#
# Uses Level1EnemyRoaming enemies.
# Does not require a main character.
#
# All behavior is exclusive to Level 1.
# ==================================================


# ==================================================
# INSPECTOR SETTINGS
# ==================================================

### Inspector heading @export_group("Conveyor"). This organizes fields; it does not change their values or gameplay.
@export_group("Conveyor")

### conveyor_path: Node/scene/save path for conveyor. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var conveyor_path: NodePath

### Inspector heading @export_group("Food Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Food Settings")

### food_group: Named node group used to find draggable food; food scenes must join the same group.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_group: StringName = &"level1_food"

### eaten_animation: Exact food SpriteFrames animation key played for an accepted feed.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var eaten_animation: StringName = &"eaten"

### food_pickup_fallback_radius: Extra radius for selecting food when the exact sprite hit test is unavailable.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(5.0, 100.0, 1.0)
var food_pickup_fallback_radius: float = 35.0

### Inspector heading @export_group("Monster Detection"). This organizes fields; it does not change their values or gameplay.
@export_group("Monster Detection")

### enemy_collision_mask: Physics layers queried when finding a monster under a food drop.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_flags_2d_physics
var enemy_collision_mask: int = 2

## Extra distance beyond a monster's hitbox that accepts a food drop.
### food_drop_tolerance: Extra hit-test padding in pixels; larger values make monster feeding more forgiving.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0, "suffix:px")
var food_drop_tolerance := 22.0

### Inspector heading @export_group("Consumption"). This organizes fields; it does not change their values or gameplay.
@export_group("Consumption")

### stop_monster_during_eating: Pause monster horizontal movement while its accepted food finishes the eaten animation.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var stop_monster_during_eating: bool = true

### snap_food_to_monster: Move accepted food onto the target position for its eaten animation.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var snap_food_to_monster: bool = true

### Inspector heading @export_group("Debug"). This organizes fields; it does not change their values or gameplay.
@export_group("Debug")

### show_debug_messages: Toggle show debug messages. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_debug_messages: bool = false


# ==================================================
# REFERENCES
# ==================================================

### Runtime state conveyor starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var conveyor: Node = null


# ==================================================
# DRAG VARIABLES
# ==================================================

### Runtime state dragged_food starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var dragged_food: AnimatedSprite2D = null

### Runtime state drag_offset starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var drag_offset: Vector2 = Vector2.ZERO

### Runtime state drag_start_position starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var drag_start_position: Vector2 = Vector2.ZERO
### Runtime state interactions_enabled starts as true (enabled/yes). A normal var is not an Inspector setting; functions below update it during play.
var interactions_enabled: bool = true


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Run _find_conveyor(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_find_conveyor()

	### Enable/disable the corresponding per-frame, physics or input callback: set_process_input(true)
	set_process_input(true)

	### Run _debug("Food drag controller ready."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Food drag controller ready.")


# ==================================================
# FIND CONVEYOR
# ==================================================

### _find_conveyor: Finds conveyor. Follow the statements below for the exact conditions and data changes.
func _find_conveyor() -> void:
	### Only run the indented branch when not conveyor_path.is_empty(). Comparisons/and/or below decide eligibility.
	if not conveyor_path.is_empty():
		### Set conveyor to the node at conveyor_path (or null if absent).
		conveyor = get_node_or_null(conveyor_path)

	### Only run the indented branch when not is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(conveyor):
		### Set conveyor to get_tree().get_first_node_in_group( "level1_conveyor" ).
		conveyor = get_tree().get_first_node_in_group(
			"level1_conveyor"
		)

	### Only run the indented branch when not is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(conveyor):
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1FoodDragController] " + "Conveyor not found. " + "Assign Conveyor Path in the Inspector." ). This message alone does not change gameplay.
		push_warning(
			"[Level1FoodDragController] "
			+ "Conveyor not found. "
			+ "Assign Conveyor Path in the Inspector."
		)


# ==================================================
# INPUT
# ==================================================

### set_interactions_enabled: Updates interactions enabled. Follow the statements below for the exact conditions and data changes.
### Inputs: enabled: bool. Callers supply these values; a value after = is the fallback when omitted.
func set_interactions_enabled(enabled: bool) -> void:
	### Set interactions_enabled to enabled.
	interactions_enabled = enabled
	### Only run the indented branch when enabled. Comparisons/and/or below decide eligibility.
	if enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable food starts as dragged_food.
	var food := dragged_food
	### Set dragged_food to null (no object/value assigned).
	dragged_food = null
	### Only run the indented branch when is_instance_valid(conveyor) and conveyor.has_method("set_dragged_food"). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor) and conveyor.has_method("set_dragged_food"):
		### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call("set_dragged_food", null)
		conveyor.call("set_dragged_food", null)
	### Run _return_food_to_conveyor(food). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_return_food_to_conveyor(food)


### _input: Receives input before GUI handling; check event type and pressed state before changing gameplay.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _input(event: InputEvent) -> void:
	### Only run the indented branch when not interactions_enabled. Comparisons/and/or below decide eligibility.
	if not interactions_enabled:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when event is InputEventMouseButton. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton:
		### Local variable mouse_event starts as ( event as InputEventMouseButton ).
		var mouse_event: InputEventMouseButton = (
			event as InputEventMouseButton
		)

		### Only run the indented branch when mouse_event.button_index != MOUSE_BUTTON_LEFT. Comparisons/and/or below decide eligibility.
		if mouse_event.button_index != MOUSE_BUTTON_LEFT:
			### Stop this function now; no later statements in this call run.
			return

		### Only run the indented branch when mouse_event.pressed. Comparisons/and/or below decide eligibility.
		if mouse_event.pressed:
			### Run _start_drag(get_canvas_transform().affine_inverse() * mouse_event.position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_start_drag(get_canvas_transform().affine_inverse() * mouse_event.position)
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run _finish_drag(get_canvas_transform().affine_inverse() * mouse_event.position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_finish_drag(get_canvas_transform().affine_inverse() * mouse_event.position)

	### Otherwise, try this condition: event is InputEventMouseMotion. Comparisons/and/or below decide eligibility.
	elif event is InputEventMouseMotion:
		### Run _update_drag_position(get_canvas_transform().affine_inverse() * event.position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_drag_position(get_canvas_transform().affine_inverse() * event.position)


# ==================================================
# START DRAG
# ==================================================

### _start_drag: Starts drag. Follow the statements below for the exact conditions and data changes.
### Inputs: mouse_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _start_drag(mouse_position: Vector2) -> void:
	### Only run the indented branch when is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if is_instance_valid(dragged_food):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable selected_food starts as ( _find_food_at_position(mouse_position) ).
	var selected_food: AnimatedSprite2D = (
		_find_food_at_position(mouse_position)
	)

	### Only run the indented branch when not is_instance_valid(selected_food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(selected_food):
		### Stop this function now; no later statements in this call run.
		return

	### Set dragged_food to selected_food.
	dragged_food = selected_food
	### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_node", selected_food)
	get_node("/root/FoodVoice").call("play_node", selected_food)
	### Each editable food scene contains the same short-lived name label used in Level 3.
	var name_label := selected_food.get_node_or_null("FoodNameLabel")
	if name_label != null:
		name_label.call("show_food_name")


	### Set drag_start_position to selected_food.global_position.
	drag_start_position = selected_food.global_position

	### Set drag_offset to ( selected_food.global_position - mouse_position ).
	drag_offset = (
		selected_food.global_position
		- mouse_position
	)

	# Stop conveyor handling while dragging.
	### Store runtime metadata on this object for another callback/system to read. selected_food.set_meta( "is_held_for_attack", true )
	selected_food.set_meta(
		"is_held_for_attack",
		true
	)

	### Store runtime metadata on this object for another callback/system to read. selected_food.set_meta( "is_queued", false )
	selected_food.set_meta(
		"is_queued",
		false
	)

	### Store runtime metadata on this object for another callback/system to read. selected_food.set_meta( "is_dropping", false )
	selected_food.set_meta(
		"is_dropping",
		false
	)

	### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor):
		### Only run the indented branch when conveyor.has_method("set_dragged_food"). Comparisons/and/or below decide eligibility.
		if conveyor.has_method("set_dragged_food"):
			### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call( "set_dragged_food", selected_food )
			conveyor.call(
				"set_dragged_food",
				selected_food
			)

	### Run _debug( "Dragging food: " + selected_food.name ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Dragging food: " + selected_food.name
	)


# ==================================================
# UPDATE FOOD POSITION
# ==================================================

### _update_drag_position: Updates drag position. Follow the statements below for the exact conditions and data changes.
### Inputs: mouse_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _update_drag_position(mouse_position: Vector2) -> void:
	### Only run the indented branch when not is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(dragged_food):
		### Stop this function now; no later statements in this call run.
		return

	### Set dragged_food.global_position to ( mouse_position + drag_offset ). position is parent-local; global_position uses the canvas/world coordinate space.
	dragged_food.global_position = (
		mouse_position
		+ drag_offset
	)


# ==================================================
# FINISH DRAG
# ==================================================

### _finish_drag: Finishes drag. Follow the statements below for the exact conditions and data changes.
### Inputs: drop_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _finish_drag(drop_position: Vector2) -> void:
	### Only run the indented branch when not is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(dragged_food):
		### Set dragged_food to null (no object/value assigned).
		dragged_food = null
		### Stop this function now; no later statements in this call run.
		return

	### Run _update_drag_position(drop_position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_drag_position(drop_position)
	### Local variable food starts as dragged_food.
	var food: AnimatedSprite2D = dragged_food

	### Set dragged_food to null (no object/value assigned).
	dragged_food = null

	# Find a monster at the release position.
	### Local variable monster starts as ( _find_monster_at_position(drop_position) ).
	var monster: Level1EnemyRoaming = (
		_find_monster_at_position(drop_position)
	)

	# Clear active conveyor drag reference.
	### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor):
		### Only run the indented branch when conveyor.has_method("set_dragged_food"). Comparisons/and/or below decide eligibility.
		if conveyor.has_method("set_dragged_food"):
			### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call( "set_dragged_food", null )
			conveyor.call(
				"set_dragged_food",
				null
			)

	# Valid monster found.
	### Only run the indented branch when is_instance_valid(monster). Comparisons/and/or below decide eligibility.
	if is_instance_valid(monster):
		### Only run the indented branch when _can_consume_food(food, monster). Comparisons/and/or below decide eligibility.
		if _can_consume_food(food, monster):
			### Run _consume_food(food, monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_consume_food(food, monster)
			### Stop this function now; no later statements in this call run.
			return

	# Invalid drop: return to conveyor.
	### Run _return_food_to_conveyor(food). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_return_food_to_conveyor(food)
	### Broadcast this event to connected listeners: food_drop_missed.emit(). Listeners may update UI, count progress or finish the run.
	food_drop_missed.emit()


# ==================================================
# FIND FOOD UNDER MOUSE
# ==================================================

### _find_food_at_position: Finds food at position. Follow the statements below for the exact conditions and data changes.
### Inputs: mouse_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _find_food_at_position(
	mouse_position: Vector2
) -> AnimatedSprite2D:

	### Local variable foods starts as ( get_tree().get_nodes_in_group(food_group) ).
	var foods: Array[Node] = (
		get_tree().get_nodes_in_group(food_group)
	)

	### Repeat the indented block for index in range(foods.size() - 1, -1, -1). The loop variable changes on each pass.
	for index in range(foods.size() - 1, -1, -1):
		### Local variable food starts as ( foods[index] as AnimatedSprite2D ).
		var food: AnimatedSprite2D = (
			foods[index] as AnimatedSprite2D
		)

		### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
		if food.is_queued_for_deletion():
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when not food.is_visible_in_tree(). Comparisons/and/or below decide eligibility.
		if not food.is_visible_in_tree():
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.get_meta( "is_held_for_attack", false ). Comparisons/and/or below decide eligibility.
		if food.get_meta(
			"is_held_for_attack",
			false
		):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when _is_point_over_food( food, mouse_position ). Comparisons/and/or below decide eligibility.
		if _is_point_over_food(
			food,
			mouse_position
		):
			### Return food to the caller and stop this function.
			return food

	### Return null (no object/value assigned) to the caller and stop this function.
	return null


# ==================================================
# FOOD HIT TEST
# ==================================================

### _is_point_over_food: Checks is point over food and returns true/false; callers use the result to allow or reject the next action.
### Inputs: food: AnimatedSprite2D, mouse_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _is_point_over_food(
	food: AnimatedSprite2D,
	mouse_position: Vector2
) -> bool:

	### Only run the indented branch when food.sprite_frames != null and food.sprite_frames.has_animation(food.animation). Comparisons/and/or below decide eligibility.
	if food.sprite_frames != null and food.sprite_frames.has_animation(food.animation):
		### Local variable frame_texture starts as ( food.sprite_frames.get_frame_texture( food.animation, food.frame ) ).
		var frame_texture: Texture2D = (
			food.sprite_frames.get_frame_texture(
				food.animation,
				food.frame
			)
		)

		### Only run the indented branch when frame_texture != null. Comparisons/and/or below decide eligibility.
		if frame_texture != null:
			### Local variable local_point starts as ( food.to_local(mouse_position) ).
			var local_point: Vector2 = (
				food.to_local(mouse_position)
			)

			### Local variable frame_size starts as frame_texture.get_size().
			var frame_size := frame_texture.get_size()
			### Local variable top_left starts as food.offset.
			var top_left := food.offset
			### Only run the indented branch when food.centered. Comparisons/and/or below decide eligibility.
			if food.centered:
				### Decrease top_left by frame_size * 0.5.
				top_left -= frame_size * 0.5
			### Only run the indented branch when Rect2(top_left, frame_size).has_point(local_point). Comparisons/and/or below decide eligibility.
			if Rect2(top_left, frame_size).has_point(local_point):
				### Return true (enabled/yes) to the caller and stop this function.
				return true

	# Fallback for small or missing sprite frames.
	### Return ( food.global_position.distance_to( mouse_position ) <= food_pickup_fallback_radius ) to the caller and stop this function.
	return (
		food.global_position.distance_to(
			mouse_position
		)
		<= food_pickup_fallback_radius
	)


# ==================================================
# FIND MONSTER UNDER DROP POSITION
# ==================================================

### _find_monster_at_position: Finds monster at position. Follow the statements below for the exact conditions and data changes.
### Inputs: drop_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _find_monster_at_position(
	drop_position: Vector2
) -> Level1EnemyRoaming:

	### Local variable query starts as a new ( PhysicsPointQueryParameters2D object.
	var query: PhysicsPointQueryParameters2D = (
		PhysicsPointQueryParameters2D.new()
	)

	### Set query.position to drop_position. position is parent-local; global_position uses the canvas/world coordinate space.
	query.position = drop_position

	### Set query.collision_mask to enemy_collision_mask.
	query.collision_mask = enemy_collision_mask

	### Set query.collide_with_bodies to true (enabled/yes).
	query.collide_with_bodies = true
	### Set query.collide_with_areas to false (disabled/no).
	query.collide_with_areas = false

	### Local variable results starts as ( get_world_2d().direct_space_state.intersect_point( query, 64 ) ).
	var results: Array[Dictionary] = (
		get_world_2d().direct_space_state.intersect_point(
			query,
			64
		)
	)

	### Local variable direct_hit starts as _closest_eligible_monster(results, drop_position).
	var direct_hit := _closest_eligible_monster(results, drop_position)
	### Only run the indented branch when direct_hit != null or food_drop_tolerance <= 0.0. Comparisons/and/or below decide eligibility.
	if direct_hit != null or food_drop_tolerance <= 0.0:
		### Return direct_hit to the caller and stop this function.
		return direct_hit

	### Local variable circle starts as a new CircleShape2D object.
	var circle := CircleShape2D.new()
	### Set circle.radius to food_drop_tolerance.
	circle.radius = food_drop_tolerance
	### Local variable nearby starts as a new PhysicsShapeQueryParameters2D object.
	var nearby := PhysicsShapeQueryParameters2D.new()
	### Set nearby.shape to circle.
	nearby.shape = circle
	### Set nearby.transform to Transform2D(0.0, drop_position).
	nearby.transform = Transform2D(0.0, drop_position)
	### Set nearby.collision_mask to enemy_collision_mask.
	nearby.collision_mask = enemy_collision_mask
	### Set nearby.collide_with_bodies to true (enabled/yes).
	nearby.collide_with_bodies = true
	### Set nearby.collide_with_areas to false (disabled/no).
	nearby.collide_with_areas = false
	### Return _closest_eligible_monster( get_world_2d().direct_space_state.intersect_shape(nearby, 64), drop_position ) to the caller and stop this function.
	return _closest_eligible_monster(
		get_world_2d().direct_space_state.intersect_shape(nearby, 64),
		drop_position
	)


### _closest_eligible_monster: Closest eligible monster. Follow the statements below for the exact conditions and data changes.
### Inputs: results: Array[Dictionary], drop_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _closest_eligible_monster(results: Array[Dictionary], drop_position: Vector2) -> Level1EnemyRoaming:
	### Local variable closest is declared here; its type constrains values assigned later.
	var closest: Level1EnemyRoaming
	### Local variable closest_distance starts as INF.
	var closest_distance := INF
	### Repeat the indented block for result in results. The loop variable changes on each pass.
	for result in results:
		### Local variable monster starts as result.get("collider") as Level1EnemyRoaming.
		var monster := result.get("collider") as Level1EnemyRoaming
		### Only run the indented branch when monster == null or monster.is_queued_for_deletion() or not monster.can_receive_food(). Comparisons/and/or below decide eligibility.
		if monster == null or monster.is_queued_for_deletion() or not monster.can_receive_food():
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Only run the indented branch when monster.get_meta("level1_being_consumed", false). Comparisons/and/or below decide eligibility.
		if monster.get_meta("level1_being_consumed", false):
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable distance starts as drop_position.distance_squared_to(monster.global_position).
		var distance := drop_position.distance_squared_to(monster.global_position)
		### Only run the indented branch when distance < closest_distance. Comparisons/and/or below decide eligibility.
		if distance < closest_distance:
			### Set closest to monster.
			closest = monster
			### Set closest_distance to distance.
			closest_distance = distance
	### Return closest to the caller and stop this function.
	return closest


# ==================================================
# VALIDATE CONSUMPTION
# ==================================================

### _can_consume_food: Checks can consume food and returns true/false; callers use the result to allow or reject the next action.
### Inputs: food: AnimatedSprite2D, monster: Level1EnemyRoaming. Callers supply these values; a value after = is the fallback when omitted.
func _can_consume_food(
	food: AnimatedSprite2D,
	monster: Level1EnemyRoaming
) -> bool:

	### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food):
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when not is_instance_valid(monster). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(monster):
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when monster.is_queued_for_deletion() or not monster.can_receive_food(). Comparisons/and/or below decide eligibility.
	if monster.is_queued_for_deletion() or not monster.can_receive_food():
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when monster.get_meta( "level1_being_consumed", false ). Comparisons/and/or below decide eligibility.
	if monster.get_meta(
		"level1_being_consumed",
		false
	):
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when food.sprite_frames == null. Comparisons/and/or below decide eligibility.
	if food.sprite_frames == null:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when not food.sprite_frames.has_animation( eaten_animation ). Comparisons/and/or below decide eligibility.
	if not food.sprite_frames.has_animation(
		eaten_animation
	):
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1FoodDragController] " + food.name + " has no eaten animation." ). This message alone does not change gameplay.
		push_warning(
			"[Level1FoodDragController] "
			+ food.name
			+ " has no eaten animation."
		)

		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when food.sprite_frames.get_frame_count( eaten_animation ) <= 0. Comparisons/and/or below decide eligibility.
	if food.sprite_frames.get_frame_count(
		eaten_animation
	) <= 0:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Return true (enabled/yes) to the caller and stop this function.
	return true


# ==================================================
# CONSUME FOOD
# ==================================================

### _codex_token_id_for: Codex token id for. Follow the statements below for the exact conditions and data changes.
### Inputs: monster: Level1EnemyRoaming. Callers supply these values; a value after = is the fallback when omitted.
func _codex_token_id_for(monster: Level1EnemyRoaming) -> StringName:
	### Only run the indented branch when monster.codex_token_id != &"". Comparisons/and/or below decide eligibility.
	if monster.codex_token_id != &"":
		### Return monster.codex_token_id to the caller and stop this function.
		return monster.codex_token_id
	### Choose a branch by comparing monster.scene_file_path with the patterns below; _ is the default pattern.
	match monster.scene_file_path:
		### Match this case/pattern "res://Level1/scenes/enemies/fries_enemy.tscn", then run its indented block.
		"res://Level1/scenes/enemies/fries_enemy.tscn":
			### Return &"fries_enemy" to the caller and stop this function.
			return &"fries_enemy"
		### Match this case/pattern "res://Level1/scenes/enemies/pizza_enemy.tscn", then run its indented block.
		"res://Level1/scenes/enemies/pizza_enemy.tscn":
			### Return &"pizza_enemy" to the caller and stop this function.
			return &"pizza_enemy"
		### Match this case/pattern "res://Level1/scenes/enemies/soda_enemy.tscn", then run its indented block.
		"res://Level1/scenes/enemies/soda_enemy.tscn":
			### Return &"soda_enemy" to the caller and stop this function.
			return &"soda_enemy"
	### Return &"" to the caller and stop this function.
	return &""


### _consume_food: Validates the Level 1 food/monster pair, plays eaten, then applies the feed result and restores state or removes the actor.
### Inputs: food: AnimatedSprite2D, monster: Level1EnemyRoaming. Callers supply these values; a value after = is the fallback when omitted.
func _consume_food(
	food: AnimatedSprite2D,
	monster: Level1EnemyRoaming
) -> void:

	### Only run the indented branch when not _can_consume_food(food, monster). Comparisons/and/or below decide eligibility.
	if not _can_consume_food(food, monster):
		### Run _return_food_to_conveyor(food). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_return_food_to_conveyor(food)
		### Broadcast this event to connected listeners: food_drop_missed.emit(). Listeners may update UI, count progress or finish the run.
		food_drop_missed.emit()
		### Stop this function now; no later statements in this call run.
		return

	### Accepted food drop: play Eaten once. Invalid drops return before this point.
	### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
	### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
	var game_audio := get_node_or_null("/root/GameAudio")
	### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
	if game_audio:
		### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_eaten")
		game_audio.call("play_eaten")

	# Prevent two foods from consuming
	# the same monster simultaneously.
	### Store runtime metadata on this object for another callback/system to read. monster.set_meta( "level1_being_consumed", true )
	monster.set_meta(
		"level1_being_consumed",
		true
	)

	### Store runtime metadata on this object for another callback/system to read. food.set_meta( "is_held_for_attack", true )
	food.set_meta(
		"is_held_for_attack",
		true
	)

	### Run _debug( "Monster consuming: " + monster.name + " | Food: " + food.name ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Monster consuming: "
		+ monster.name
		+ " | Food: "
		+ food.name
	)

	# Pause horizontal movement while leaving gravity active.
	### Local variable previous_movement_speed starts as monster.movement_speed.
	var previous_movement_speed := monster.movement_speed
	### Only run the indented branch when stop_monster_during_eating. Comparisons/and/or below decide eligibility.
	if stop_monster_during_eating:
		### Set monster.movement_speed to 0.0.
		monster.movement_speed = 0.0
		### Set monster.velocity.x to 0.0.
		monster.velocity.x = 0.0

		### Only run the indented branch when is_instance_valid(monster.sprite). Comparisons/and/or below decide eligibility.
		if is_instance_valid(monster.sprite):
			### Pause playback while keeping the current position. monster.sprite.pause()
			monster.sprite.pause()

	# Place food over the monster.
	### Only run the indented branch when snap_food_to_monster. Comparisons/and/or below decide eligibility.
	if snap_food_to_monster:
		### Set food.global_position to ( monster.global_position ). position is parent-local; global_position uses the canvas/world coordinate space.
		food.global_position = (
			monster.global_position
		)

	# Display food in front of the monster.
	### Set food.z_index to 10.
	food.z_index = 10

	# Duplicate frames before changing looping.
	# This prevents other food instances from
	# having their animation settings changed.
	### Local variable unique_frames starts as ( food.sprite_frames.duplicate(true) as SpriteFrames ).
	var unique_frames: SpriteFrames = (
		food.sprite_frames.duplicate(true) as SpriteFrames
	)

	### Set food.sprite_frames to unique_frames.
	food.sprite_frames = unique_frames

	# The eaten animation must finish once.
	### Run unique_frames.set_animation_loop( eaten_animation, false ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	unique_frames.set_animation_loop(
		eaten_animation,
		false
	)

	### Stop this player/timer; this does not free its node. food.stop()
	food.stop()
	### Start the named animation or audio player; this does not move a character by itself. food.play(eaten_animation)
	food.play(eaten_animation)

	### Run _debug("Playing eaten animation."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Playing eaten animation.")

	# Wait until the animation has completed.
	### Pause this function until food.animation_finished. Other scene processing can continue; this is not a whole-game sleep.
	await food.animation_finished

	# Remove the consumed food.
	### Only run the indented branch when is_instance_valid(food). Comparisons/and/or below decide eligibility.
	if is_instance_valid(food):
		### Only run the indented branch when not food.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
		if not food.is_queued_for_deletion():
			### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. food.queue_free()
			food.queue_free()

	### Only run the indented branch when not is_instance_valid(monster) or monster.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(monster) or monster.is_queued_for_deletion():
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when stop_monster_during_eating. Comparisons/and/or below decide eligibility.
	if stop_monster_during_eating:
		### Set monster.movement_speed to previous_movement_speed.
		monster.movement_speed = previous_movement_speed

	### Local variable token_id starts as _codex_token_id_for(monster).
	var token_id := _codex_token_id_for(monster)
	### Local variable token_chance starts as monster.token_drop_chance.
	var token_chance := monster.token_drop_chance
	### Local variable token_position starts as monster.global_position.
	var token_position := monster.global_position
	### Only run the indented branch when monster.defeat_by_food(). Comparisons/and/or below decide eligibility.
	if monster.defeat_by_food():
		# Do not count the rescue (or freeze for Victory) until the poof ends.
		# Missing-effect/legacy scenes finish synchronously and need no wait.
		### Only run the indented branch when monster.character_state == Level1EnemyRoaming.CharacterState.DEFEAT_POOF. Comparisons/and/or below decide eligibility.
		if monster.character_state == Level1EnemyRoaming.CharacterState.DEFEAT_POOF:
			### Pause this function until monster.rescue_finished. Other scene processing can continue; this is not a whole-game sleep.
			await monster.rescue_finished
		### Broadcast this event to connected listeners: token_drop_requested.emit(token_id, token_chance, token_position). Listeners may update UI, count progress or finish the run.
		token_drop_requested.emit(token_id, token_chance, token_position)
		### Broadcast this event to connected listeners: monster_fed.emit(). Listeners may update UI, count progress or finish the run.
		monster_fed.emit()
		### Run _debug("Food consumed. Monster defeated."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_debug("Food consumed. Monster defeated.")
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Store runtime metadata on this object for another callback/system to read. monster.set_meta("level1_being_consumed", false)
		monster.set_meta("level1_being_consumed", false)
		### Only run the indented branch when is_instance_valid(monster.sprite) and monster.can_receive_food(). Comparisons/and/or below decide eligibility.
		if is_instance_valid(monster.sprite) and monster.can_receive_food():
			### Start the named animation or audio player; this does not move a character by itself. monster.sprite.play()
			monster.sprite.play()


# ==================================================
# RETURN REJECTED FOOD
# ==================================================

### _return_food_to_conveyor: Returns food to conveyor. Follow the statements below for the exact conditions and data changes.
### Inputs: food: AnimatedSprite2D. Callers supply these values; a value after = is the fallback when omitted.
func _return_food_to_conveyor(
	food: AnimatedSprite2D
) -> void:

	### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food):
		### Stop this function now; no later statements in this call run.
		return

	### Store runtime metadata on this object for another callback/system to read. food.set_meta( "is_held_for_attack", false )
	food.set_meta(
		"is_held_for_attack",
		false
	)

	### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor):
		### Only run the indented branch when conveyor.has_method( "release_food_onto_belt" ). Comparisons/and/or below decide eligibility.
		if conveyor.has_method(
			"release_food_onto_belt"
		):
			### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call( "release_food_onto_belt", food )
			conveyor.call(
				"release_food_onto_belt",
				food
			)

			### Run _debug("Food returned to conveyor."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_debug("Food returned to conveyor.")
			### Stop this function now; no later statements in this call run.
			return

	# Fallback if the conveyor does not
	# provide a return method.
	### Set food.global_position to drag_start_position. position is parent-local; global_position uses the canvas/world coordinate space.
	food.global_position = drag_start_position

	### Run _debug("Food restored to original position."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Food restored to original position.")


# ==================================================
# DEBUG
# ==================================================

### _debug: Logs . Follow the statements below for the exact conditions and data changes.
### Inputs: message: String. Callers supply these values; a value after = is the fallback when omitted.
func _debug(message: String) -> void:
	### Only run the indented branch when show_debug_messages. Comparisons/and/or below decide eligibility.
	if show_debug_messages:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Level1FoodDrag] ", message ). This message alone does not change gameplay.
		print(
			"[Level1FoodDrag] ",
			message
		)
