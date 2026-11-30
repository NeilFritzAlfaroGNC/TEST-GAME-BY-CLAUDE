### SCRIPT PURPOSE: Controls a Level 3 sick child: patrol, nutrition decay/feed/locks, cure signal and emotion bubble. The class still uses the historical word Monster.
### HOW TO EDIT: Edit the child scene for starting nutrition, physics and emoji thresholds. The battle controller overrides difficulty-driven speed/decay/gain. Leaving is allowed only when at least one nutrition bar reaches zero.
### USED BY: res://Level3/scenes/sick child/sick_female_chid.tscn, res://Level3/scenes/sick child/sick_male_child.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CharacterBody2D: this base supplies the node/resource behavior used by the script.
extends CharacterBody2D
### Register the type Level3NutritionMonster so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level3NutritionMonster

# ==================================================
# FOOD HEROES - LEVEL 3 NUTRITION MONSTER
# GODOT 4.7.1
#
# GRAVITY-BASED MONSTER
#
# - Uses CharacterBody2D and CollisionShape2D
# - Falls onto platforms
# - Walks left using move_and_slide()
# - Can be selected by clicking or tapping
# - Contains independent GO/GLOW/GROW nutrition
# - Full bars permanently lock at 100%
# - All three full = cured
# - No attacks or projectiles
# ==================================================

### Declare selected(monster: Level3NutritionMonster), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal selected(monster: Level3NutritionMonster)
### Declare nutrition_changed(monster: Level3NutritionMonster), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal nutrition_changed(monster: Level3NutritionMonster)
### Declare cured(monster: Level3NutritionMonster), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal cured(monster: Level3NutritionMonster)
### Declare nutrition_exhausted(monster: Level3NutritionMonster), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal nutrition_exhausted(monster: Level3NutritionMonster)


# ==================================================
# LEVEL 3 - GRAVITY AND MOVEMENT
# EDIT THESE SETTINGS IN INSPECTOR
# ==================================================

### Inspector heading @export_group("Level 3 - Gravity Movement"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Gravity Movement")

### enable_gravity: Toggle enable gravity. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_gravity: bool = true

### gravity_strength: Downward physics acceleration; larger values accelerate falling faster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 3000.0, 10.0)
var gravity_strength: float = 980.0

### movement_speed: Movement speed in pixels per second; check the script purpose above for whether this is a base speed or a profile bonus.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 300.0, 1.0)
var movement_speed: float = 30.0

### move_left: Initial child patrol direction preference; patrol endpoints may change its direction later.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var move_left: bool = true

### move_only_when_on_floor: Prevent horizontal movement until the actor is grounded.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var move_only_when_on_floor: bool = false

### floor_snap_distance: Physics floor snap length in pixels, helping actors remain attached to walkable surfaces.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 32.0, 1.0)
var floor_snap_distance: float = 6.0


# ==================================================
# LEVEL 3 - COLLISION SETTINGS
# ==================================================

### Inspector heading @export_group("Level 3 - Collision"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Collision")

# Monster occupies physics Layer 2.
### monster_collision_layer: Physics layers this child belongs to; masks on other objects decide whether they detect it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_flags_2d_physics
var monster_collision_layer: int = 2

# Floors and walls occupy physics Layer 4.
### environment_collision_mask: Physics layers this child collides with while moving; use the environment layers, not other children if they should pass.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_flags_2d_physics
var environment_collision_mask: int = 8


# ==================================================
# LEVEL 3 - STARTING NUTRITION
# ==================================================

### Inspector heading @export_group("Level 3 - Starting Nutrition"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Starting Nutrition")

### starting_go: Initial GO nutrition, from 0 to 100.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0)
var starting_go: float = 40.0

### starting_glow: Initial GLOW nutrition, from 0 to 100.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0)
var starting_glow: float = 40.0

### starting_grow: Initial GROW nutrition, from 0 to 100.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0)
var starting_grow: float = 40.0


# ==================================================
# LEVEL 3 - NUTRITION DEPLETION
# ==================================================

### Inspector heading @export_group("Level 3 - Nutrition Decay"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Nutrition Decay")

### nutrition_decay_per_second: Nutrition points lost per second from an unlocked bar; a higher rate makes feeding more urgent.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 20.0, 0.1)
var nutrition_decay_per_second: float = 1.0


# ==================================================
# LEVEL 3 - FOOD RESTORATION
# ==================================================

### Inspector heading @export_group("Level 3 - Food Restoration"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Food Restoration")

### nutrition_gain_per_food: Nutrition points restored by an accepted food; the battle difficulty can override this value.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 100.0, 1.0)
var nutrition_gain_per_food: float = 25.0


### Inspector heading @export_group("Sad Thought Bubble"). This organizes fields; it does not change their values or gameplay.
@export_group("Sad Thought Bubble")
### show_sad_thought_on_turn: Toggle show sad thought on turn. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_sad_thought_on_turn: bool = true
### sad_thought_text: Displayed sad thought text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sad_thought_text: String = "😞"
### sad_thought_duration: Sad thought duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,10.0,0.1,"suffix:s") var sad_thought_duration: float = 2.0
## Offset from the center above the visible child's head.
### sad_thought_offset: Sad thought offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sad_thought_offset := Vector2(0,-6)
### sad_thought_scene: Scene template(s) for sad thought scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sad_thought_scene: PackedScene = preload("res://Level3/scenes/ui/sick_child_thought_bubble.tscn")
### Inspector heading @export_subgroup("Nutrition Emotions"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Nutrition Emotions")
### use_nutrition_emojis: Toggle use nutrition emojis. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var use_nutrition_emojis: bool = true
### pensive_emoji: Emotion shown for the configured high-nutrition condition with at least one full bar.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var pensive_emoji: String = "😔"
### frowning_emoji: Emotion shown for the configured high-nutrition condition without a full bar.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var frowning_emoji: String = "☹️"
### crying_emoji: Emotion for the below-crying-threshold condition.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var crying_emoji: String = "😢"
### loudly_crying_emoji: Emotion for the very low nutrition condition.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var loudly_crying_emoji: String = "😭"
### broken_heart_emoji: Emotion for the lowest nutrition condition; this has priority over milder emotions.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var broken_heart_emoji: String = "💔"
### high_nutrition_threshold: High-nutrition cutoff (default 75) used for pensive/frowning emotion selection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,100.0,1.0,"suffix:%") var high_nutrition_threshold: float = 75.0
### crying_threshold: Any bar below this cutoff uses the crying emotion, unless a more severe condition applies.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,100.0,1.0,"suffix:%") var crying_threshold: float = 50.0
### loudly_crying_threshold: Any bar at/below this cutoff uses loudly crying, unless the broken-heart condition applies.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,100.0,1.0,"suffix:%") var loudly_crying_threshold: float = 25.0
### broken_heart_threshold: Any bar at/below this cutoff selects the most severe broken-heart emotion.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,100.0,1.0,"suffix:%") var broken_heart_threshold: float = 10.0

### Runtime state _sad_thought_remaining starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var _sad_thought_remaining: float = 0.0
### Runtime state _sad_sprite_bounds starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _sad_sprite_bounds: Dictionary = {}

# ==================================================
# RUNTIME NUTRITION
# ==================================================

### Runtime state go starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var go: float = 0.0
### Runtime state glow starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var glow: float = 0.0
### Runtime state grow starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var grow: float = 0.0

### Runtime state go_locked starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var go_locked: bool = false
### Runtime state glow_locked starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var glow_locked: bool = false
### Runtime state grow_locked starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var grow_locked: bool = false

### Runtime state is_cured starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var is_cured: bool = false
### Runtime state is_active starts as true (enabled/yes). A normal var is not an Inspector setting; functions below update it during play.
var is_active: bool = true


# ==================================================
# INITIALIZATION
# ==================================================

### Runtime state patrol_spawn is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var patrol_spawn: Marker2D
### Runtime state healthy_scene is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var healthy_scene: PackedScene
### Runtime state _patrol_start starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _patrol_start := Vector2.ZERO
### Runtime state _patrol_end starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _patrol_end := Vector2.ZERO
### Runtime state _patrol_target starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _patrol_target := Vector2.ZERO


### configure_patrol: Configures patrol. Follow the statements below for the exact conditions and data changes.
### Inputs: marker: Marker2D, endpoint: Marker2D, healed_form: PackedScene. Callers supply these values; a value after = is the fallback when omitted.
func configure_patrol(marker: Marker2D, endpoint: Marker2D, healed_form: PackedScene) -> void:
	### Set patrol_spawn to marker.
	patrol_spawn = marker
	### Set healthy_scene to healed_form.
	healthy_scene = healed_form
	### Set _patrol_start to marker.global_position.
	_patrol_start = marker.global_position
	### Set _patrol_end to endpoint.global_position.
	_patrol_end = endpoint.global_position
	### Set _patrol_target to _patrol_end.
	_patrol_target = _patrol_end


### restart_patrol: Restart patrol. Follow the statements below for the exact conditions and data changes.
func restart_patrol() -> void:
	### Run _hide_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_hide_sad_thought()
	### Set _patrol_target to _patrol_end.
	_patrol_target = _patrol_end
	### Run set_deferred("global_position", _patrol_start). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_deferred("global_position", _patrol_start)


### _advance_patrol: Advance patrol. Follow the statements below for the exact conditions and data changes.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _advance_patrol(delta: float) -> void:
	### Local variable motion starts as _patrol_target - global_position.
	var motion := _patrol_target - global_position
	### Local variable step starts as movement_speed * delta; delta converts a per-second rate to this frame/tick.
	var step := movement_speed * delta
	### Only run the indented branch when motion.length_squared() <= step * step. Comparisons/and/or below decide eligibility.
	if motion.length_squared() <= step * step:
		### Set velocity to Vector2.ZERO (x and y coordinates).
		velocity = Vector2.ZERO
		### Set global_position to _patrol_target.
		global_position = _patrol_target
		### Set _patrol_target to _patrol_start if _patrol_target == _patrol_end else _patrol_end; choose the first value when the condition is true, otherwise the second.
		_patrol_target = _patrol_start if _patrol_target == _patrol_end else _patrol_end
		### Run _show_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_sad_thought()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set velocity to motion.normalized() * movement_speed.
		velocity = motion.normalized() * movement_speed
		### Local variable sprite starts as the node at "AnimatedSprite2D" (or null if absent).
		var sprite := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		### Only run the indented branch when sprite != null and not is_zero_approx(velocity.x). Comparisons/and/or below decide eligibility.
		if sprite != null and not is_zero_approx(velocity.x):
			### Set sprite.flip_h to velocity.x < 0.0.
			sprite.flip_h = velocity.x < 0.0
		### Apply CharacterBody2D velocity and resolve sliding collisions; movement velocity is in pixels per second.
		move_and_slide()


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Run _hide_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_hide_sad_thought()
	### Connect this signal to its callback: nutrition_changed.connect(_on_thought_nutrition_changed). The callback runs when the event is emitted, not at connection time.
	nutrition_changed.connect(_on_thought_nutrition_changed)

	### Set motion_mode to CharacterBody2D.MOTION_MODE_GROUNDED.
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED

	### Set collision_layer to monster_collision_layer.
	collision_layer = monster_collision_layer
	### Set collision_mask to environment_collision_mask.
	collision_mask = environment_collision_mask
	### Only run the indented branch when patrol_spawn != null. Comparisons/and/or below decide eligibility.
	if patrol_spawn != null:
		### Set motion_mode to CharacterBody2D.MOTION_MODE_FLOATING.
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
		### Set collision_mask to 0.
		collision_mask = 0

	### Set floor_snap_length to floor_snap_distance.
	floor_snap_length = floor_snap_distance
	### Set input_pickable to true (enabled/yes).
	input_pickable = true

	### Set go to a value constrained to the lower/upper bounds in clampf(starting_go, 0.0, 100.0).
	go = clampf(starting_go, 0.0, 100.0)
	### Set glow to a value constrained to the lower/upper bounds in clampf(starting_glow, 0.0, 100.0).
	glow = clampf(starting_glow, 0.0, 100.0)
	### Set grow to a value constrained to the lower/upper bounds in clampf(starting_grow, 0.0, 100.0).
	grow = clampf(starting_grow, 0.0, 100.0)

	### Set go_locked to go >= 100.0.
	go_locked = go >= 100.0
	### Set glow_locked to glow >= 100.0.
	glow_locked = glow >= 100.0
	### Set grow_locked to grow >= 100.0.
	grow_locked = grow >= 100.0

	### Only run the indented branch when not input_event.is_connected(_on_input_event). Comparisons/and/or below decide eligibility.
	if not input_event.is_connected(_on_input_event):
		### Connect this signal to its callback: input_event.connect(_on_input_event). The callback runs when the event is emitted, not at connection time.
		input_event.connect(_on_input_event)

	### Broadcast this event to connected listeners: nutrition_changed.emit(self). Listeners may update UI, count progress or finish the run.
	nutrition_changed.emit(self)
	### Run _check_cure(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_check_cure()


# ==================================================
# GRAVITY-BASED PHYSICS
# ==================================================

### _physics_process: Godot calls this on physics ticks. Put collision-aware motion here; delta converts per-second speeds/rates into this tick amounts.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _physics_process(delta: float) -> void:

	### Only run the indented branch when not is_active. Comparisons/and/or below decide eligibility.
	if not is_active:
		### Set velocity to Vector2.ZERO (x and y coordinates).
		velocity = Vector2.ZERO
		### Stop this function now; no later statements in this call run.
		return

	### Run _tick_sad_thought(delta). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_tick_sad_thought(delta)
	### Only run the indented branch when patrol_spawn != null. Comparisons/and/or below decide eligibility.
	if patrol_spawn != null:
		### Run _advance_patrol(delta). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_advance_patrol(delta)
		### Only run the indented branch when is_active. Comparisons/and/or below decide eligibility.
		if is_active:
			### Run _update_nutrition(delta). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_update_nutrition(delta)
		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# GRAVITY
	#
	# Unlike Area2D, CharacterBody2D has
	# collision-aware movement.
	# ----------------------------------------------

	### Only run the indented branch when enable_gravity. Comparisons/and/or below decide eligibility.
	if enable_gravity:

		### Only run the indented branch when not is_on_floor(). Comparisons/and/or below decide eligibility.
		if not is_on_floor():
			### Increase velocity.y by gravity_strength * delta; delta converts a per-second rate to this frame/tick.
			velocity.y += gravity_strength * delta
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Only run the indented branch when velocity.y > 0.0. Comparisons/and/or below decide eligibility.
			if velocity.y > 0.0:
				### Set velocity.y to 0.0.
				velocity.y = 0.0

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set velocity.y to 0.0.
		velocity.y = 0.0

	# ----------------------------------------------
	# HORIZONTAL WALKING
	# ----------------------------------------------

	### Local variable can_walk starts as true (enabled/yes).
	var can_walk: bool = true

	### Only run the indented branch when move_only_when_on_floor. Comparisons/and/or below decide eligibility.
	if move_only_when_on_floor:
		### Set can_walk to is_on_floor().
		can_walk = is_on_floor()

	### Only run the indented branch when can_walk. Comparisons/and/or below decide eligibility.
	if can_walk:

		### Only run the indented branch when move_left. Comparisons/and/or below decide eligibility.
		if move_left:
			### Set velocity.x to -movement_speed.
			velocity.x = -movement_speed
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Set velocity.x to movement_speed.
			velocity.x = movement_speed

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set velocity.x to 0.0.
		velocity.x = 0.0

	# ----------------------------------------------
	# PHYSICAL MOVEMENT
	#
	# This handles collisions with platforms,
	# floors and walls.
	# ----------------------------------------------

	### Apply CharacterBody2D velocity and resolve sliding collisions; movement velocity is in pixels per second.
	move_and_slide()

	# ----------------------------------------------
	# NUTRITION DEPLETION
	# ----------------------------------------------

	### Run _update_nutrition(delta). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_nutrition(delta)


# ==================================================
# NUTRITION DEPLETION
# ==================================================

### _update_nutrition: Drains only eligible nutrition values, preserves locked full bars and signals changes/exhaustion.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _update_nutrition(delta: float) -> void:
	### Only run the indented branch when not is_active or is_cured. Comparisons/and/or below decide eligibility.
	if not is_active or is_cured:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable decay starts as ( nutrition_decay_per_second * delta ); delta converts a per-second rate to this frame/tick.
	var decay: float = (
		nutrition_decay_per_second * delta
	)

	# Once full, a bar never decreases again.

	### Only run the indented branch when not go_locked. Comparisons/and/or below decide eligibility.
	if not go_locked:
		### Set go to the larger value from maxf(0.0, go - decay).
		go = maxf(0.0, go - decay)

	### Only run the indented branch when not glow_locked. Comparisons/and/or below decide eligibility.
	if not glow_locked:
		### Set glow to the larger value from maxf(0.0, glow - decay).
		glow = maxf(0.0, glow - decay)

	### Only run the indented branch when not grow_locked. Comparisons/and/or below decide eligibility.
	if not grow_locked:
		### Set grow to the larger value from maxf(0.0, grow - decay).
		grow = maxf(0.0, grow - decay)

	### Broadcast this event to connected listeners: nutrition_changed.emit(self). Listeners may update UI, count progress or finish the run.
	nutrition_changed.emit(self)
	### Only run the indented branch when is_active and not is_cured and has_empty_nutrition_bar(). Comparisons/and/or below decide eligibility.
	if is_active and not is_cured and has_empty_nutrition_bar():
		### Broadcast this event to connected listeners: nutrition_exhausted.emit(self). Listeners may update UI, count progress or finish the run.
		nutrition_exhausted.emit(self)


# ==================================================
# CLICK OR TAP MONSTER
# ==================================================

### _on_input_event: Signal/event handler for input event. The connection (usually in _ready) decides when this runs.
### Inputs: _viewport: Node, event: InputEvent, _shape_index: int. Callers supply these values; a value after = is the fallback when omitted.
func _on_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_index: int
) -> void:

	### Only run the indented branch when not is_active. Comparisons/and/or below decide eligibility.
	if not is_active:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when event is InputEventMouseButton. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton:

		### Only run the indented branch when ( event.button_index == MOUSE_BUTTON_LEFT and event.pressed ). Comparisons/and/or below decide eligibility.
		if (
			event.button_index == MOUSE_BUTTON_LEFT
			and event.pressed
		):
			### Broadcast this event to connected listeners: selected.emit(self). Listeners may update UI, count progress or finish the run.
			selected.emit(self)

	### Otherwise, try this condition: event is InputEventScreenTouch. Comparisons/and/or below decide eligibility.
	elif event is InputEventScreenTouch:

		### Only run the indented branch when event.pressed. Comparisons/and/or below decide eligibility.
		if event.pressed:
			### Broadcast this event to connected listeners: selected.emit(self). Listeners may update UI, count progress or finish the run.
			selected.emit(self)


# ==================================================
# FEED THE MONSTER
#
# 0 = GO
# 1 = GLOW
# 2 = GROW
# ==================================================

### feed_category: Restores the selected nutrition category and checks whether all categories are now full.
### Inputs: category: int, amount: float = -1.0. Callers supply these values; a value after = is the fallback when omitted.
func feed_category(
	category: int,
	amount: float = -1.0
) -> void:

	### Only run the indented branch when not is_active. Comparisons/and/or below decide eligibility.
	if not is_active:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable gain starts as nutrition_gain_per_food.
	var gain: float = nutrition_gain_per_food

	### Only run the indented branch when amount >= 0.0. Comparisons/and/or below decide eligibility.
	if amount >= 0.0:
		### Set gain to amount.
		gain = amount

	### Only run the indented branch when gain <= 0.0. Comparisons/and/or below decide eligibility.
	if gain <= 0.0:
		### Stop this function now; no later statements in this call run.
		return

	### Choose a branch by comparing category with the patterns below; _ is the default pattern.
	match category:

		### Match this case/pattern 0, then run its indented block.
		0:
			### Only run the indented branch when not go_locked. Comparisons/and/or below decide eligibility.
			if not go_locked:
				### Set go to the smaller value from minf(100.0, go + gain).
				go = minf(100.0, go + gain)

				### Only run the indented branch when go >= 100.0. Comparisons/and/or below decide eligibility.
				if go >= 100.0:
					### Set go to 100.0.
					go = 100.0
					### Set go_locked to true (enabled/yes).
					go_locked = true

		### Match this case/pattern 1, then run its indented block.
		1:
			### Only run the indented branch when not glow_locked. Comparisons/and/or below decide eligibility.
			if not glow_locked:
				### Set glow to the smaller value from minf(100.0, glow + gain).
				glow = minf(100.0, glow + gain)

				### Only run the indented branch when glow >= 100.0. Comparisons/and/or below decide eligibility.
				if glow >= 100.0:
					### Set glow to 100.0.
					glow = 100.0
					### Set glow_locked to true (enabled/yes).
					glow_locked = true

		### Match this case/pattern 2, then run its indented block.
		2:
			### Only run the indented branch when not grow_locked. Comparisons/and/or below decide eligibility.
			if not grow_locked:
				### Set grow to the smaller value from minf(100.0, grow + gain).
				grow = minf(100.0, grow + gain)

				### Only run the indented branch when grow >= 100.0. Comparisons/and/or below decide eligibility.
				if grow >= 100.0:
					### Set grow to 100.0.
					grow = 100.0
					### Set grow_locked to true (enabled/yes).
					grow_locked = true

		### Match this case/pattern _, then run its indented block.
		_:
			### Stop this function now; no later statements in this call run.
			return

	### Broadcast this event to connected listeners: nutrition_changed.emit(self). Listeners may update UI, count progress or finish the run.
	nutrition_changed.emit(self)
	### Run _check_cure(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_check_cure()


# ==================================================
# CHECK WHETHER MONSTER IS CURED
# ==================================================

### _check_cure: Checks the cure requirement and emits cured once when all nutrition goals are satisfied.
func _check_cure() -> void:

	### Only run the indented branch when is_cured. Comparisons/and/or below decide eligibility.
	if is_cured:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not go_locked. Comparisons/and/or below decide eligibility.
	if not go_locked:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not glow_locked. Comparisons/and/or below decide eligibility.
	if not glow_locked:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not grow_locked. Comparisons/and/or below decide eligibility.
	if not grow_locked:
		### Stop this function now; no later statements in this call run.
		return

	### Set is_cured to true (enabled/yes).
	is_cured = true
	### Set is_active to false (disabled/no).
	is_active = false

	### Run _stop_movement(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_movement()

	### Broadcast this event to connected listeners: cured.emit(self). Listeners may update UI, count progress or finish the run.
	cured.emit(self)


# ==================================================
# MONSTER ESCAPED UNCURED
# ==================================================

### mark_escaped: Marks this actor as leaving only if its nutrition permits departure; prevents repeated handling.
func mark_escaped() -> void:

	### Only run the indented branch when not is_active or is_cured or not has_empty_nutrition_bar(). Comparisons/and/or below decide eligibility.
	if not is_active or is_cured or not has_empty_nutrition_bar():
		### Stop this function now; no later statements in this call run.
		return

	### Set is_active to false (disabled/no).
	is_active = false
	### Run _stop_movement(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_movement()


# ==================================================
# STOP PHYSICAL MOVEMENT
# ==================================================

### _stop_movement: Stops movement. Follow the statements below for the exact conditions and data changes.
func _stop_movement() -> void:
	### Run _hide_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_hide_sad_thought()

	### Set velocity to Vector2.ZERO (x and y coordinates).
	velocity = Vector2.ZERO
	### Enable/disable the corresponding per-frame, physics or input callback: set_physics_process(false)
	set_physics_process(false)
	### Run set_deferred("collision_layer", 0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_deferred("collision_layer", 0)
	### Run set_deferred("collision_mask", 0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	set_deferred("collision_mask", 0)


# ==================================================
# GET NUTRITION VALUES
# ==================================================

### get_nutrition_values: Returns nutrition values. Follow the statements below for the exact conditions and data changes.
func get_nutrition_values() -> Dictionary:

	### Return { "GO": go, "GLOW": glow, "GROW": grow } to the caller and stop this function.
	return {
		"GO": go,
		"GLOW": glow,
		"GROW": grow
	}


# ==================================================
# GET PERMANENTLY FULL BARS
# ==================================================

### get_locked_values: Returns locked values. Follow the statements below for the exact conditions and data changes.
func get_locked_values() -> Dictionary:

	### Return { "GO": go_locked, "GLOW": glow_locked, "GROW": grow_locked } to the caller and stop this function.
	return {
		"GO": go_locked,
		"GLOW": glow_locked,
		"GROW": grow_locked
	}


### _show_sad_thought: Displays sad thought. Follow the statements below for the exact conditions and data changes.
func _show_sad_thought() -> void:
	### Only run the indented branch when not show_sad_thought_on_turn or not is_active or is_cured. Comparisons/and/or below decide eligibility.
	if not show_sad_thought_on_turn or not is_active or is_cured:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable bubble starts as the resource loaded from "res://Shared/scripts/ui/editable_scene_content.gd").obtain(self,^"SadThoughtBubble",sad_thought_scene) as Panel.
	var bubble := preload("res://Shared/scripts/ui/editable_scene_content.gd").obtain(self,^"SadThoughtBubble",sad_thought_scene) as Panel
	### Set _sad_thought_remaining to sad_thought_duration.
	_sad_thought_remaining = sad_thought_duration
	### Show this CanvasItem again. bubble.show()
	bubble.show()
	### Run _refresh_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_sad_thought()
	### Run _position_sad_thought(bubble). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_position_sad_thought(bubble)


### _tick_sad_thought: Tick sad thought. Follow the statements below for the exact conditions and data changes.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _tick_sad_thought(delta: float) -> void:
	### Only run the indented branch when _sad_thought_remaining <= 0.0. Comparisons/and/or below decide eligibility.
	if _sad_thought_remaining <= 0.0:
		### Stop this function now; no later statements in this call run.
		return
	### Set _sad_thought_remaining to the larger value from maxf(0.0,_sad_thought_remaining-delta).
	_sad_thought_remaining = maxf(0.0,_sad_thought_remaining-delta)
	### Only run the indented branch when _sad_thought_remaining <= 0.0 or not show_sad_thought_on_turn. Comparisons/and/or below decide eligibility.
	if _sad_thought_remaining <= 0.0 or not show_sad_thought_on_turn:
		### Run _hide_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_hide_sad_thought()
		### Stop this function now; no later statements in this call run.
		return
	### Local variable bubble starts as the node at "SadThoughtBubble" (or null if absent).
	var bubble := get_node_or_null("SadThoughtBubble") as Panel
	### Only run the indented branch when bubble != null. Comparisons/and/or below decide eligibility.
	if bubble != null:
		### Run _refresh_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_refresh_sad_thought()
		### Run _position_sad_thought(bubble). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_position_sad_thought(bubble)


### _position_sad_thought: Position sad thought. Follow the statements below for the exact conditions and data changes.
### Inputs: bubble: Panel. Callers supply these values; a value after = is the fallback when omitted.
func _position_sad_thought(bubble: Panel) -> void:
	### Local variable bounds starts as Rect2(Vector2(-16,-32),Vector2(32,64)).
	var bounds := Rect2(Vector2(-16,-32),Vector2(32,64))
	### Local variable sprite starts as the node at "AnimatedSprite2D" (or null if absent).
	var sprite := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation). Comparisons/and/or below decide eligibility.
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation):
		### Local variable count starts as sprite.sprite_frames.get_frame_count(sprite.animation).
		var count := sprite.sprite_frames.get_frame_count(sprite.animation)
		### Only run the indented branch when count > 0. Comparisons/and/or below decide eligibility.
		if count > 0:
			### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation,clampi(sprite.frame,0,count-1)).
			var texture := sprite.sprite_frames.get_frame_texture(sprite.animation,clampi(sprite.frame,0,count-1))
			### Only run the indented branch when texture != null. Comparisons/and/or below decide eligibility.
			if texture != null:
				### Only run the indented branch when not _sad_sprite_bounds.has(texture.get_instance_id()). Comparisons/and/or below decide eligibility.
				if not _sad_sprite_bounds.has(texture.get_instance_id()):
					### Local variable image starts as texture.get_image().
					var image := texture.get_image()
					### Set _sad_sprite_bounds[texture.get_instance_id()] to Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,texture.get_size()); choose the first value when the condition is true, otherwise the second.
					_sad_sprite_bounds[texture.get_instance_id()] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO,texture.get_size())
				### Local variable used starts as _sad_sprite_bounds[texture.get_instance_id()].
				var used: Rect2 = _sad_sprite_bounds[texture.get_instance_id()]
				### Increase used.position by sprite.offset - (texture.get_size()*0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second. position is parent-local; global_position uses the canvas/world coordinate space.
				used.position += sprite.offset - (texture.get_size()*0.5 if sprite.centered else Vector2.ZERO)
				### Only run the indented branch when sprite.flip_h:used.position.x = -used.end.x. Comparisons/and/or below decide eligibility.
				if sprite.flip_h:used.position.x = -used.end.x
				### Only run the indented branch when sprite.flip_v:used.position.y = -used.end.y. Comparisons/and/or below decide eligibility.
				if sprite.flip_v:used.position.y = -used.end.y
				### Set bounds to sprite.transform * used.
				bounds = sprite.transform * used
	### Set bubble.position to Vector2(bounds.get_center().x-bubble.size.x*0.5,bounds.position.y-bubble.size.y)+sad_thought_offset (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
	bubble.position = Vector2(bounds.get_center().x-bubble.size.x*0.5,bounds.position.y-bubble.size.y)+sad_thought_offset


### _hide_sad_thought: Hides sad thought. Follow the statements below for the exact conditions and data changes.
func _hide_sad_thought() -> void:
	### Set _sad_thought_remaining to 0.0.
	_sad_thought_remaining = 0.0
	### Local variable bubble starts as the node at "SadThoughtBubble" (or null if absent).
	var bubble := get_node_or_null("SadThoughtBubble") as Control
	### Only run the indented branch when bubble != null:bubble.hide(). Comparisons/and/or below decide eligibility.
	if bubble != null:bubble.hide()


### _nutrition_thought_emoji: Chooses the emotion by nutrition thresholds, checking the most severe low-bar condition before milder emotions.
func _nutrition_thought_emoji() -> String:
	### Only run the indented branch when not use_nutrition_emojis. Comparisons/and/or below decide eligibility.
	if not use_nutrition_emojis:
		### Return sad_thought_text to the caller and stop this function.
		return sad_thought_text
	### Local variable lowest starts as the smaller value from minf(go,minf(glow,grow)).
	var lowest := minf(go,minf(glow,grow))
	### Only run the indented branch when lowest <= broken_heart_threshold. Comparisons/and/or below decide eligibility.
	if lowest <= broken_heart_threshold:
		### Return broken_heart_emoji to the caller and stop this function.
		return broken_heart_emoji
	### Only run the indented branch when lowest <= loudly_crying_threshold. Comparisons/and/or below decide eligibility.
	if lowest <= loudly_crying_threshold:
		### Return loudly_crying_emoji to the caller and stop this function.
		return loudly_crying_emoji
	### Only run the indented branch when lowest < crying_threshold. Comparisons/and/or below decide eligibility.
	if lowest < crying_threshold:
		### Return crying_emoji to the caller and stop this function.
		return crying_emoji
	### Only run the indented branch when lowest >= high_nutrition_threshold and maxf(go,maxf(glow,grow)) >= 100.0. Comparisons/and/or below decide eligibility.
	if lowest >= high_nutrition_threshold and maxf(go,maxf(glow,grow)) >= 100.0:
		### Return pensive_emoji to the caller and stop this function.
		return pensive_emoji
	### Only run the indented branch when lowest > high_nutrition_threshold. Comparisons/and/or below decide eligibility.
	if lowest > high_nutrition_threshold:
		### Return frowning_emoji to the caller and stop this function.
		return frowning_emoji
	### Return sad_thought_text to the caller and stop this function.
	return sad_thought_text


### _on_thought_nutrition_changed: Signal/event handler for thought nutrition changed. The connection (usually in _ready) decides when this runs.
### Inputs: _monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _on_thought_nutrition_changed(_monster: Level3NutritionMonster) -> void:
	### Run _refresh_sad_thought(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_sad_thought()


### _refresh_sad_thought: Refreshes sad thought. Follow the statements below for the exact conditions and data changes.
func _refresh_sad_thought() -> void:
	### Local variable bubble starts as the node at "SadThoughtBubble" (or null if absent).
	var bubble := get_node_or_null("SadThoughtBubble") as Panel
	### Only run the indented branch when bubble == null or not bubble.visible. Comparisons/and/or below decide eligibility.
	if bubble == null or not bubble.visible:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable label starts as bubble.get_node("Emotion") as Label.
	var label := bubble.get_node("Emotion") as Label
	### Local variable emotion starts as _nutrition_thought_emoji().
	var emotion := _nutrition_thought_emoji()
	### Only run the indented branch when label.text == emotion. Comparisons/and/or below decide eligibility.
	if label.text == emotion:
		### Stop this function now; no later statements in this call run.
		return
	### Set label.text to emotion.
	label.text = emotion
	### Set label.size to label.get_minimum_size().
	label.size = label.get_minimum_size()
	### Local variable style starts as bubble.get_theme_stylebox("panel").
	var style := bubble.get_theme_stylebox("panel")
	### Set bubble.size to label.size + Vector2(style.content_margin_left+style.content_margin_right,style.content_margin_top+style.content_margin_bottom).
	bubble.size = label.size + Vector2(style.content_margin_left+style.content_margin_right,style.content_margin_top+style.content_margin_bottom)
	### Run _position_sad_thought(bubble). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_position_sad_thought(bubble)


### has_empty_nutrition_bar: Returns whether at least one nutrition value is zero; this is the gate for a sick child leaving.
func has_empty_nutrition_bar() -> bool:
	### Return go <= 0.0 or glow <= 0.0 or grow <= 0.0 to the caller and stop this function.
	return go <= 0.0 or glow <= 0.0 or grow <= 0.0
