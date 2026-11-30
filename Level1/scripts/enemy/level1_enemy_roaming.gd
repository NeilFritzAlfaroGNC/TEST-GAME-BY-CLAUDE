### SCRIPT PURPOSE: Controls a Level 1 actor changing from student to monster, roaming/wall turns, poof defeat and food eligibility.
### HOW TO EDIT: Edit the enemy scene for base movement and animation names; the difficulty profile adds its speed bonus once. Every +100 bonus adds one normal walk-animation speed. Student size can be overridden by its floor spawner.
### USED BY: res://Level1/scenes/enemies/donut_enemy.tscn, res://Level1/scenes/enemies/fries_enemy.tscn, res://Level1/scenes/enemies/pizza_enemy.tscn, res://Level1/scenes/enemies/soda_enemy.tscn. Also used by 1 more scenes; search this script path to find them.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CharacterBody2D: this base supplies the node/resource behavior used by the script.
extends CharacterBody2D
### Register the type Level1EnemyRoaming so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1EnemyRoaming

# Emitted once after the rescue effect finishes, before this actor is freed.
### Declare rescue_finished(monster: Level1EnemyRoaming), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal rescue_finished(monster: Level1EnemyRoaming)
### Declare monster_appeared(monster: Level1EnemyRoaming), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal monster_appeared(monster: Level1EnemyRoaming)

### Named choices: enum CharacterState { STUDENT, STOPPED_AT_WALL, WAITING_TO_TRANSFORM, TRANSFORMING, MONSTER, DEFEAT_POOF, RETURNED_STUDENT, VANISHING }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum CharacterState {
	STUDENT, STOPPED_AT_WALL, WAITING_TO_TRANSFORM, TRANSFORMING,
	MONSTER, DEFEAT_POOF, RETURNED_STUDENT, VANISHING
}

# ==================================================
# LEVEL 1 - ENEMY ROAMING CONTROLLER
# GODOT 4.7.1
# ==================================================
#
# FEATURES:
# - Random left/right starting direction
# - Horizontal roaming and optional gravity
# - Reverses when touching a wall
# - Independently adjustable movement speed
# - Independently adjustable monster scale
# - Walk animation
# - Automatic sprite flipping
#
# NO PLAYER CHASING
# NO PLAYER ATTACKING
#
# Intended for the new Level 1 floor system.
# ==================================================


# ==================================================
# MOVEMENT SETTINGS
# ==================================================

### Inspector heading @export_group("Roaming Movement"). This organizes fields; it does not change their values or gameplay.
@export_group("Roaming Movement")

### movement_speed: Movement speed in pixels per second; check the script purpose above for whether this is a base speed or a profile bonus.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 500.0, 1.0)
var movement_speed: float = 60.0

### random_starting_direction: Choose a random initial direction instead of the configured Starting Direction.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var random_starting_direction: bool = false

### starting_direction: Initial horizontal direction: Left is -1 and Right is +1.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Left:-1", "Right:1")
var starting_direction: int = -1


### Inspector heading @export_group("Gravity"). This organizes fields; it does not change their values or gameplay.
@export_group("Gravity")

# The standalone Level 1 enemy scenes opt in. The original Soda stays horizontal.
### gravity_enabled: Enable vertical gravity for this Level 1 actor; floor/spawn setup can configure it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var gravity_enabled: bool = false

### gravity_multiplier: Multiplier on the project gravity acceleration for this actor.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 5.0, 0.1)
var gravity_multiplier: float = 1.0

### maximum_fall_speed: Caps downward velocity so gravity does not accelerate the actor beyond this falling speed.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(50.0, 2000.0, 10.0)
var maximum_fall_speed: float = 900.0

### floor_snap_distance: Physics floor snap length in pixels, helping actors remain attached to walkable surfaces.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 20.0, 0.5)
var floor_snap_distance: float = 4.0

# ==================================================
# MONSTER APPEARANCE
# ==================================================

### Inspector heading @export_group("Monster Appearance"). This organizes fields; it does not change their values or gameplay.
@export_group("Monster Appearance")

### monster_scale: Actor visual scale multiplier; changing sprite size does not automatically redesign collision shapes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 5.0, 0.05)
var monster_scale: float = 1.0

### sprite_faces_right_by_default: Set to match the source art orientation so flip_h correctly follows movement direction.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sprite_faces_right_by_default: bool = true

### flip_sprite_when_turning: Mirror the sprite horizontally when direction changes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var flip_sprite_when_turning: bool = true

### walk_animation: Exact SpriteFrames animation key played while this actor walks.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var walk_animation: StringName = &"walk"

### sprite_path: Node/scene/save path for sprite. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sprite_path: NodePath = ^"AnimatedSprite2D"


# ==================================================
# COLLISION SETTINGS
# ==================================================

### Inspector heading @export_group("Student Transformation"). This organizes fields; it does not change their values or gameplay.
@export_group("Student Transformation")

### start_as_student: Use the student form first instead of immediately showing the monster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var start_as_student: bool = false
### transform_on_wall_hit: Begin the student-to-monster sequence after hitting the wall.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var transform_on_wall_hit: bool = true
### student_sprite_path: Node/scene/save path for student sprite. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var student_sprite_path: NodePath = ^"StudentSprite"
### student_walk_animation: Exact SpriteFrames animation key for the student walking form.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var student_walk_animation: StringName = &"walk"
### wall_stop_duration: Wall stop duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 10.0, 0.1) var wall_stop_duration: float = 0.5
### thought_duration: Thought duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 10.0, 0.1) var thought_duration: float = 2.0
### thought_text: Displayed thought text. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var thought_text: String = "...."
### thought_bubble_offset: Thought bubble offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var thought_bubble_offset: Vector2 = Vector2(0, -75)

### Inspector heading @export_group("Student Appearance"). This organizes fields; it does not change their values or gameplay.
@export_group("Student Appearance")
### male_frames: SpriteFrames used for a male student introduction; assign the matching walk animation.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var male_frames: SpriteFrames = preload("res://data/Level1/difficulty/male_student_frames.tres")
### female_frames: SpriteFrames used for a female student introduction; assign the matching walk animation.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var female_frames: SpriteFrames = preload("res://data/Level1/difficulty/female_student_frames.tres")
### target_height: Target height layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(12.0, 80.0, 1.0, "suffix:px") var target_height := 52.0

### Inspector heading @export_group("Defeat And Return"). This organizes fields; it does not change their values or gameplay.
@export_group("Defeat And Return")

### vanish_on_next_wall_hit: Compatibility option for actor wall/return behavior; see state checks below for when it applies.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var vanish_on_next_wall_hit: bool = true
### play_student_walk_after_return: Compatibility option for returning-student playback; the active defeat flow below determines whether a returned student is shown.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var play_student_walk_after_return: bool = true

### Inspector heading @export_group("Codex Token"). This organizes fields; it does not change their values or gameplay.
@export_group("Codex Token")
### codex_token_id: Stable Codex entry ID offered on defeat; must match the entry resource ID.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var codex_token_id: StringName
### token_drop_chance: Token drop probability from 0 to 1; 0.25 means a 25 percent chance per eligible offer.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 1.0, 0.01) var token_drop_chance := 0.25

### Inspector heading @export_group("Poof Animation"). This organizes fields; it does not change their values or gameplay.
@export_group("Poof Animation")

### poof_sprite_path: Node/scene/save path for poof sprite. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var poof_sprite_path: NodePath = ^"PoofSprite"
### poof_animation: Exact SpriteFrames animation key for the transformation/defeat poof.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var poof_animation: StringName = &"poof"

### Inspector heading @export_group("Collision"). This organizes fields; it does not change their values or gameplay.
@export_group("Collision")

# Level 1 floors use physics layer 4,
# which has the bit value 8.
### roaming_collision_mask: Physics layers this actor tests for roaming collisions; choose the environment layers it should hit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_flags_2d_physics
# Zero preserves the body mask and wall handling on legacy scenes.
var roaming_collision_mask: int = 0


# ==================================================
# DEBUG SETTINGS
# ==================================================

### Inspector heading @export_group("Debug"). This organizes fields; it does not change their values or gameplay.
@export_group("Debug")

### show_debug_messages: Toggle show debug messages. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_debug_messages: bool = false


# ==================================================
# NODE REFERENCES
# ==================================================

### Wait until this node is ready, then store sprite = ( get_node_or_null(sprite_path) as AnimatedSprite2D ). Keep the node path/name valid if you rename scene children.
@onready var sprite: AnimatedSprite2D = (
	get_node_or_null(sprite_path) as AnimatedSprite2D
)


# ==================================================
# INTERNAL STATE
# ==================================================

### Wait until this node is ready, then store student_sprite = the node at student_sprite_path (or null if absent). Keep the node path/name valid if you rename scene children.
@onready var student_sprite := get_node_or_null(student_sprite_path) as AnimatedSprite2D
### Wait until this node is ready, then store poof_sprite = the node at poof_sprite_path (or null if absent). Keep the node path/name valid if you rename scene children.
@onready var poof_sprite := get_node_or_null(poof_sprite_path) as AnimatedSprite2D

### Runtime state _rescue_completed starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _rescue_completed: bool = false
### Runtime state character_state starts as CharacterState.MONSTER. A normal var is not an Inspector setting; functions below update it during play.
var character_state: CharacterState = CharacterState.MONSTER
### Runtime state original_collision_layer is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var original_collision_layer: int
### Runtime state thought_bubble is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var thought_bubble: Panel
### Runtime state movement_direction starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var movement_direction: int = -1
### Runtime state original_scale starts as Vector2.ONE (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var original_scale: Vector2 = Vector2.ONE
### Runtime state gravity_strength starts as float(ProjectSettings.get_setting("physics/2d/default_gravity")). A normal var is not an Inspector setting; functions below update it during play.
var gravity_strength: float = float(ProjectSettings.get_setting("physics/2d/default_gravity"))


# ==================================================
# INITIALIZATION
# ==================================================

### Constant DEFAULT_STUDENT_WALK = the resource loaded from "res://data/Level1/difficulty/student_walk.tres". Used as a shared fixed value; change its definition rather than assigning it later.
const DEFAULT_STUDENT_WALK := preload("res://data/Level1/difficulty/student_walk.tres")
### Constant DEFAULT_STUDENT_POOF = the resource loaded from "res://data/Level1/difficulty/student_poof.tres". Used as a shared fixed value; change its definition rather than assigning it later.
const DEFAULT_STUDENT_POOF := preload("res://data/Level1/difficulty/student_poof.tres")

### Runtime state _configured_monster_speed starts as -1.0. A normal var is not an Inspector setting; functions below update it during play.
var _configured_monster_speed := -1.0
### Runtime state _monster_walk_speed_scale starts as 1.0. A normal var is not an Inspector setting; functions below update it during play.
var _monster_walk_speed_scale := 1.0
### Runtime state _configured_student_intro starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _configured_student_intro := false
### Runtime state student_gender starts as "". A normal var is not an Inspector setting; functions below update it during play.
var student_gender := ""


### configure_student_spawn: Applies the difficulty speed bonus once, sets food requirements and prepares student/poof sprites before spawning.
### Inputs: speed_bonus: float, food_count: int. Callers supply these values; a value after = is the fallback when omitted.
func configure_student_spawn(speed_bonus: float, food_count: int) -> void:
	### Set start_as_student to true (enabled/yes).
	start_as_student = true
	### Set transform_on_wall_hit to true (enabled/yes).
	transform_on_wall_hit = true
	### Set foods_required to the larger value from maxi(food_count, 1).
	foods_required = maxi(food_count, 1)
	### Set _configured_student_intro to true (enabled/yes).
	_configured_student_intro = true
	# Use the student-sized body on the narrow Level 1 platforms.
	### Local variable body_shape starts as the node at "CollisionShape2D" (or null if absent).
	var body_shape := get_node_or_null("CollisionShape2D") as CollisionShape2D
	### Only run the indented branch when body_shape != null. Comparisons/and/or below decide eligibility.
	if body_shape != null:
		### Local variable student_shape starts as a new RectangleShape2D object.
		var student_shape := RectangleShape2D.new()
		### Set student_shape.size to Vector2(41, 68) (x and y coordinates).
		student_shape.size = Vector2(41, 68)
		### Set body_shape.shape to student_shape.
		body_shape.shape = student_shape
		### Set body_shape.position to Vector2(3.5, 23) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		body_shape.position = Vector2(3.5, 23)
	### Set _configured_monster_speed to movement_speed + maxf(speed_bonus, 0.0).
	_configured_monster_speed = movement_speed + maxf(speed_bonus, 0.0)
	### Set _monster_walk_speed_scale to 1.0 + maxf(speed_bonus, 0.0) / 100.0.
	_monster_walk_speed_scale = 1.0 + maxf(speed_bonus, 0.0) / 100.0
	### Only run the indented branch when movement_speed <= 0.0. Comparisons/and/or below decide eligibility.
	if movement_speed <= 0.0:
		### Set movement_speed to 60.0.
		movement_speed = 60.0

	### Set student_sprite_path to _ensure_intro_sprite( student_sprite_path, "StudentIntro", student_walk_animation, &"walk", DEFAULT_STUDENT_WALK, Vector2(0, -3) ).
	student_sprite_path = _ensure_intro_sprite(
		student_sprite_path, "StudentIntro", student_walk_animation, &"walk",
		DEFAULT_STUDENT_WALK, Vector2(0, -3)
	)
	### Only run the indented branch when get_node(student_sprite_path).sprite_frames == DEFAULT_STUDENT_WALK. Comparisons/and/or below decide eligibility.
	if get_node(student_sprite_path).sprite_frames == DEFAULT_STUDENT_WALK:
		### Set student_walk_animation to &"walk".
		student_walk_animation = &"walk"

	### Set poof_sprite_path to _ensure_intro_sprite( poof_sprite_path, "StudentIntroPoof", poof_animation, &"poof", DEFAULT_STUDENT_POOF, Vector2(0, 8) ).
	poof_sprite_path = _ensure_intro_sprite(
		poof_sprite_path, "StudentIntroPoof", poof_animation, &"poof",
		DEFAULT_STUDENT_POOF, Vector2(0, 8)
	)
	### Only run the indented branch when get_node(poof_sprite_path).sprite_frames == DEFAULT_STUDENT_POOF. Comparisons/and/or below decide eligibility.
	if get_node(poof_sprite_path).sprite_frames == DEFAULT_STUDENT_POOF:
		### Set poof_animation to &"poof".
		poof_animation = &"poof"


### _ensure_intro_sprite: Ensure intro sprite. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: path: NodePath, fallback_name: String, animation: StringName, fallback_animation: StringName, frames: SpriteFrames, offset: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _ensure_intro_sprite(
	path: NodePath, fallback_name: String, animation: StringName,
	fallback_animation: StringName, frames: SpriteFrames, offset: Vector2
) -> NodePath:
	### Local variable existing starts as the node at path (or null if absent).
	var existing := get_node_or_null(path) as AnimatedSprite2D
	### Only run the indented branch when _has_animation(existing, animation). Comparisons/and/or below decide eligibility.
	if _has_animation(existing, animation):
		### Return path to the caller and stop this function.
		return path

	### Local variable intro starts as the resource loaded from "res://Shared/scenes/ui/sprite_layer.tscn").instantiate() as AnimatedSprite2D.
	var intro := preload("res://Shared/scenes/ui/sprite_layer.tscn").instantiate() as AnimatedSprite2D
	### Set intro.name to fallback_name.
	intro.name = fallback_name
	### Set intro.sprite_frames to frames.
	intro.sprite_frames = frames
	### Set intro.animation to fallback_animation.
	intro.animation = fallback_animation
	### Set intro.position to offset. position is parent-local; global_position uses the canvas/world coordinate space.
	intro.position = offset
	### Hide this CanvasItem; it remains in the scene tree. intro.hide()
	intro.hide()
	### Run add_child(intro, true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_child(intro, true)
	### Return get_path_to(intro) to the caller and stop this function.
	return get_path_to(intro)


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Only run the indented branch when has_node("ThoughtBubble"):$ThoughtBubble.hide(). Comparisons/and/or below decide eligibility.
	if has_node("ThoughtBubble"):$ThoughtBubble.hide()

	### Set original_scale to scale.
	original_scale = scale

	### Set scale to original_scale * monster_scale.
	scale = original_scale * monster_scale

	### Only run the indented branch when roaming_collision_mask != 0. Comparisons/and/or below decide eligibility.
	if roaming_collision_mask != 0:
		### Set collision_mask to roaming_collision_mask.
		collision_mask = roaming_collision_mask

	### Only run the indented branch when gravity_enabled. Comparisons/and/or below decide eligibility.
	if gravity_enabled:
		### Set floor_snap_length to floor_snap_distance.
		floor_snap_length = floor_snap_distance

	# Randomize initial roaming direction.
	### Only run the indented branch when random_starting_direction. Comparisons/and/or below decide eligibility.
	if random_starting_direction:
		### Set movement_direction to ( -1 if randi_range(0, 1) == 0 else 1 ); choose the first value when the condition is true, otherwise the second.
		movement_direction = (
			-1 if randi_range(0, 1) == 0 else 1
		)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set movement_direction to ( -1 if starting_direction < 0 else 1 ); choose the first value when the condition is true, otherwise the second.
		movement_direction = (
			-1 if starting_direction < 0 else 1
		)

	### Set velocity to Vector2.ZERO (x and y coordinates).
	velocity = Vector2.ZERO

	### Set original_collision_layer to collision_layer.
	original_collision_layer = collision_layer
	### Only run the indented branch when start_as_student and _has_animation(student_sprite, student_walk_animation). Comparisons/and/or below decide eligibility.
	if start_as_student and _has_animation(student_sprite, student_walk_animation):
		### Run _setup_student_appearance(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_setup_student_appearance()
		### Run _begin_as_student(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_begin_as_student()
	### Otherwise, try this condition: sprite == null. Comparisons/and/or below decide eligibility.
	elif sprite == null:
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1EnemyRoaming] " + "AnimatedSprite2D not found." ). This message alone does not change gameplay.
		push_warning(
			"[Level1EnemyRoaming] "
			+ "AnimatedSprite2D not found."
		)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Only run the indented branch when start_as_student. Comparisons/and/or below decide eligibility.
		if start_as_student:
			### Write this diagnostic message to Godot Output/Debugger: push_warning("Student walk animation missing. Starting as a monster."). This message alone does not change gameplay.
			push_warning("Student walk animation missing. Starting as a monster.")
		### Run _begin_as_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_begin_as_monster()

	### Only run the indented branch when show_debug_messages. Comparisons/and/or below decide eligibility.
	if show_debug_messages:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Level1EnemyRoaming] Spawned: ", name, " | Direction: ", movement_direction, " | Speed: ", movement_speed ). This message alone does not change gameplay.
		print(
			"[Level1EnemyRoaming] Spawned: ",
			name,
			" | Direction: ",
			movement_direction,
			" | Speed: ",
			movement_speed
		)


# ==================================================
# PHYSICS MOVEMENT
# ==================================================

### _physics_process: Godot calls this on physics ticks. Put collision-aware motion here; delta converts per-second speeds/rates into this tick amounts.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _physics_process(delta: float) -> void:

	### Only run the indented branch when movement_speed <= 0.0 and not gravity_enabled. Comparisons/and/or below decide eligibility.
	if movement_speed <= 0.0 and not gravity_enabled:
		### Set velocity to Vector2.ZERO (x and y coordinates).
		velocity = Vector2.ZERO
		### Stop this function now; no later statements in this call run.
		return

	### Local variable transforming starts as character_state in [ CharacterState.STOPPED_AT_WALL, CharacterState.WAITING_TO_TRANSFORM, CharacterState.TRANSFORMING, CharacterState.DEF....
	var transforming := character_state in [
		CharacterState.STOPPED_AT_WALL,
		CharacterState.WAITING_TO_TRANSFORM,
		CharacterState.TRANSFORMING,
		CharacterState.DEFEAT_POOF,
		CharacterState.VANISHING
	]
	### Set velocity.x to 0.0 if transforming else float(movement_direction) * movement_speed; choose the first value when the condition is true, otherwise the second.
	velocity.x = 0.0 if transforming else float(movement_direction) * movement_speed

	### Only run the indented branch when gravity_enabled. Comparisons/and/or below decide eligibility.
	if gravity_enabled:
		### Set velocity.y to the smaller value from minf(velocity.y + gravity_strength * gravity_multiplier * delta, maximum_fall_speed).
		velocity.y = minf(velocity.y + gravity_strength * gravity_multiplier * delta, maximum_fall_speed)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set velocity.y to 0.0.
		velocity.y = 0.0

	### Apply CharacterBody2D velocity and resolve sliding collisions; movement velocity is in pixels per second.
	move_and_slide()
	### Only run the indented branch when transforming. Comparisons/and/or below decide eligibility.
	if transforming:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when roaming_collision_mask == 0. Comparisons/and/or below decide eligibility.
	if roaming_collision_mask == 0:
		### Only run the indented branch when is_on_wall(). Comparisons/and/or below decide eligibility.
		if is_on_wall():
			### Run _handle_wall_collision(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_handle_wall_collision()
		### Stop this function now; no later statements in this call run.
		return

	# Reverse only on horizontal wall collisions.
	### Repeat the indented block for index in range(get_slide_collision_count()). The loop variable changes on each pass.
	for index in range(get_slide_collision_count()):

		### Local variable collision starts as ( get_slide_collision(index) ).
		var collision: KinematicCollision2D = (
			get_slide_collision(index)
		)

		### Local variable normal starts as collision.get_normal().
		var normal: Vector2 = collision.get_normal()

		# Horizontal collision surface.
		### Only run the indented branch when absf(normal.x) > 0.5. Comparisons/and/or below decide eligibility.
		if absf(normal.x) > 0.5:
			### Run _handle_wall_collision(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_handle_wall_collision()
			### Leave this loop immediately, then continue after the loop.
			break


# ==================================================
# REVERSE DIRECTION
# ==================================================

### _reverse_direction: Reverse direction. Follow the statements below for the exact conditions and data changes.
func _reverse_direction() -> void:

	### Multiply movement_direction using -1.
	movement_direction *= -1

	### Run _update_sprite_direction(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_sprite_direction()

	### Only run the indented branch when show_debug_messages. Comparisons/and/or below decide eligibility.
	if show_debug_messages:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Level1EnemyRoaming] ", name, " reversed direction. New direction: ", movement_direction ). This message alone does not change gameplay.
		print(
			"[Level1EnemyRoaming] ",
			name,
			" reversed direction. New direction: ",
			movement_direction
		)


# ==================================================
# UPDATE SPRITE DIRECTION
# ==================================================

### _update_sprite_direction: Updates sprite direction. Follow the statements below for the exact conditions and data changes.
func _update_sprite_direction() -> void:

	### Only run the indented branch when not flip_sprite_when_turning. Comparisons/and/or below decide eligibility.
	if not flip_sprite_when_turning:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable should_flip starts as (movement_direction < 0) == sprite_faces_right_by_default.
	var should_flip := (movement_direction < 0) == sprite_faces_right_by_default
	### Only run the indented branch when is_instance_valid(sprite). Comparisons/and/or below decide eligibility.
	if is_instance_valid(sprite):
		### Set sprite.flip_h to should_flip.
		sprite.flip_h = should_flip
	### Only run the indented branch when is_instance_valid(student_sprite). Comparisons/and/or below decide eligibility.
	if is_instance_valid(student_sprite):
		### Set student_sprite.flip_h to should_flip.
		student_sprite.flip_h = should_flip


# ==================================================
# WALK ANIMATION
# ==================================================

### _play_walk_animation: Plays walk animation. Follow the statements below for the exact conditions and data changes.
func _play_walk_animation() -> void:

	### Only run the indented branch when not is_instance_valid(sprite). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(sprite):
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when sprite.sprite_frames == null. Comparisons/and/or below decide eligibility.
	if sprite.sprite_frames == null:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not sprite.sprite_frames.has_animation( walk_animation ). Comparisons/and/or below decide eligibility.
	if not sprite.sprite_frames.has_animation(
		walk_animation
	):
		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1EnemyRoaming] " + "Walk animation not found: " + String(walk_animation) ). This message alone does not change gameplay.
		push_warning(
			"[Level1EnemyRoaming] "
			+ "Walk animation not found: "
			+ String(walk_animation)
		)
		### Stop this function now; no later statements in this call run.
		return

	### Set sprite.speed_scale to _monster_walk_speed_scale. This changes animation playback speed, not the actor movement velocity.
	sprite.speed_scale = _monster_walk_speed_scale
	### Start the named animation or audio player; this does not move a character by itself. sprite.play(walk_animation)
	sprite.play(walk_animation)


### _has_animation: Checks has animation and returns true/false; callers use the result to allow or reject the next action.
### Inputs: animated_sprite: AnimatedSprite2D, animation: StringName. Callers supply these values; a value after = is the fallback when omitted.
func _has_animation(animated_sprite: AnimatedSprite2D, animation: StringName) -> bool:
	### Return ( is_instance_valid(animated_sprite) and animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation(animation)... to the caller and stop this function.
	return (
		is_instance_valid(animated_sprite)
		and animated_sprite.sprite_frames != null
		and animated_sprite.sprite_frames.has_animation(animation)
		and animated_sprite.sprite_frames.get_frame_count(animation) > 0
	)


### _setup_student_appearance: Setup student appearance. Follow the statements below for the exact conditions and data changes.
func _setup_student_appearance() -> void:
	### Set student_gender to "male" if randf() < 0.5 else "female"; choose the first value when the condition is true, otherwise the second.
	student_gender = "male" if randf() < 0.5 else "female"
	### Local variable selected starts as male_frames if student_gender == "male" else female_frames; choose the first value when the condition is true, otherwise the second.
	var selected := male_frames if student_gender == "male" else female_frames
	### Only run the indented branch when selected == null or not selected.has_animation(&"run") or selected.get_frame_count(&"run") == 0. Comparisons/and/or below decide eligibility.
	if selected == null or not selected.has_animation(&"run") or selected.get_frame_count(&"run") == 0:
		### Stop this function now; no later statements in this call run.
		return
	### Set student_sprite.sprite_frames to selected.
	student_sprite.sprite_frames = selected
	### Set student_walk_animation to &"run".
	student_walk_animation = &"run"
	### Set student_sprite.centered to false (disabled/no).
	student_sprite.centered = false
	### Set student_sprite.position to Vector2(0, 57) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
	student_sprite.position = Vector2(0, 57)
	### Connect this signal to its callback: student_sprite.frame_changed.connect(_fit_student_frame). The callback runs when the event is emitted, not at connection time.
	student_sprite.frame_changed.connect(_fit_student_frame)


### _fit_student_frame: Fits student frame. Follow the statements below for the exact conditions and data changes.
func _fit_student_frame() -> void:
	### Only run the indented branch when student_walk_animation != &"run". Comparisons/and/or below decide eligibility.
	if student_walk_animation != &"run":
		### Stop this function now; no later statements in this call run.
		return
	### Local variable frames starts as student_sprite.sprite_frames.
	var frames := student_sprite.sprite_frames
	### Local variable texture starts as frames.get_frame_texture(student_sprite.animation, student_sprite.frame).
	var texture := frames.get_frame_texture(student_sprite.animation, student_sprite.frame)
	### Only run the indented branch when texture == null or texture.get_height() == 0. Comparisons/and/or below decide eligibility.
	if texture == null or texture.get_height() == 0:
		### Stop this function now; no later statements in this call run.
		return
	# The female static pose faces left in the source art.
	### Only run the indented branch when flip_sprite_when_turning. Comparisons/and/or below decide eligibility.
	if flip_sprite_when_turning:
		### Local variable faces_right starts as student_gender != "female" or student_sprite.animation != &"idle".
		var faces_right := student_gender != "female" or student_sprite.animation != &"idle"
		### Set student_sprite.flip_h to (movement_direction < 0) == faces_right.
		student_sprite.flip_h = (movement_direction < 0) == faces_right
	### Local variable world_scale starts as the larger value from maxf(absf(global_scale.y), 0.001).
	var world_scale := maxf(absf(global_scale.y), 0.001)
	### Set student_sprite.scale to Vector2.ONE * (target_height / (texture.get_height() * world_scale)) (x and y coordinates).
	student_sprite.scale = Vector2.ONE * (target_height / (texture.get_height() * world_scale))
	### Set student_sprite.offset to Vector2(-texture.get_width() * 0.5, -texture.get_height()) (x and y coordinates).
	student_sprite.offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())


### _begin_as_student: Begins as student. Follow the statements below for the exact conditions and data changes.
### Inputs: returning: bool = false. Callers supply these values; a value after = is the fallback when omitted.
func _begin_as_student(returning: bool = false) -> void:
	### Set character_state to CharacterState.RETURNED_STUDENT if returning else CharacterState.STUDENT; choose the first value when the condition is true, otherwise the second.
	character_state = CharacterState.RETURNED_STUDENT if returning else CharacterState.STUDENT
	# The mask still detects floors, but food queries cannot see the student.
	### Set collision_layer to 0.
	collision_layer = 0
	### Hide this CanvasItem; it remains in the scene tree. sprite.hide()
	sprite.hide()
	### Stop this player/timer; this does not free its node. sprite.stop()
	sprite.stop()
	### Only run the indented branch when is_instance_valid(poof_sprite). Comparisons/and/or below decide eligibility.
	if is_instance_valid(poof_sprite):
		### Hide this CanvasItem; it remains in the scene tree. poof_sprite.hide()
		poof_sprite.hide()
		### Stop this player/timer; this does not free its node. poof_sprite.stop()
		poof_sprite.stop()
	### Show this CanvasItem again. student_sprite.show()
	student_sprite.show()
	### Only run the indented branch when not returning or play_student_walk_after_return. Comparisons/and/or below decide eligibility.
	if not returning or play_student_walk_after_return:
		### Start the named animation or audio player; this does not move a character by itself. student_sprite.play(student_walk_animation)
		student_sprite.play(student_walk_animation)
		### Run _fit_student_frame(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_fit_student_frame()
	### Run _update_sprite_direction(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_sprite_direction()


### _handle_wall_collision: Handle wall collision. Follow the statements below for the exact conditions and data changes.
func _handle_wall_collision() -> void:
	### Only run the indented branch when character_state == CharacterState.STUDENT and transform_on_wall_hit. Comparisons/and/or below decide eligibility.
	if character_state == CharacterState.STUDENT and transform_on_wall_hit:
		### Run _start_transformation(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_start_transformation()
	### Otherwise, try this condition: character_state == CharacterState.RETURNED_STUDENT and vanish_on_next_wall_hit. Comparisons/and/or below decide eligibility.
	elif character_state == CharacterState.RETURNED_STUDENT and vanish_on_next_wall_hit:
		### Run _vanish(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_vanish()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _reverse_direction(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_reverse_direction()


### _start_transformation: Starts transformation. Follow the statements below for the exact conditions and data changes.
func _start_transformation() -> void:
	### Set character_state to CharacterState.STOPPED_AT_WALL.
	character_state = CharacterState.STOPPED_AT_WALL
	### Set velocity.x to 0.0.
	velocity.x = 0.0
	### Only run the indented branch when _has_animation(student_sprite, &"idle"). Comparisons/and/or below decide eligibility.
	if _has_animation(student_sprite, &"idle"):
		### Start the named animation or audio player; this does not move a character by itself. student_sprite.play(&"idle")
		student_sprite.play(&"idle")
		### Run _fit_student_frame(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_fit_student_frame()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Pause playback while keeping the current position. student_sprite.pause()
		student_sprite.pause()
	### Only run the indented branch when wall_stop_duration > 0.0. Comparisons/and/or below decide eligibility.
	if wall_stop_duration > 0.0:
		### Run _start_transformation_timer(wall_stop_duration, _show_transformation_bubble). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_start_transformation_timer(wall_stop_duration, _show_transformation_bubble)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _show_transformation_bubble(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_transformation_bubble()


### _show_transformation_bubble: Displays transformation bubble. Follow the statements below for the exact conditions and data changes.
func _show_transformation_bubble() -> void:
	### Set character_state to CharacterState.WAITING_TO_TRANSFORM.
	character_state = CharacterState.WAITING_TO_TRANSFORM
	### Run _show_thought_bubble(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_thought_bubble()
	### Run _start_transformation_timer(thought_duration, _play_poof). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_start_transformation_timer(thought_duration, _play_poof)


### _start_transformation_timer: Starts transformation timer. Follow the statements below for the exact conditions and data changes.
### Inputs: duration: float, callback: Callable. Callers supply these values; a value after = is the fallback when omitted.
func _start_transformation_timer(duration: float, callback: Callable) -> void:
	# A child timer inherits the battle's processing state at victory.
	### Local variable timer starts as a new Timer object.
	var timer := Timer.new()
	### Set timer.one_shot to true (enabled/yes).
	timer.one_shot = true
	### Run add_child(timer). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_child(timer)
	### Connect this signal to its callback: timer.timeout.connect(callback). The callback runs when the event is emitted, not at connection time.
	timer.timeout.connect(callback)
	### Connect this signal to its callback: timer.timeout.connect(timer.queue_free). The callback runs when the event is emitted, not at connection time.
	timer.timeout.connect(timer.queue_free)
	### Start/restart this timer or process using the supplied arguments. timer.start(duration)
	timer.start(duration)


### _play_poof: Plays poof. Follow the statements below for the exact conditions and data changes.
func _play_poof() -> void:
	### Hide this CanvasItem; it remains in the scene tree. thought_bubble.hide()
	thought_bubble.hide()
	### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. thought_bubble.queue_free()
	thought_bubble.queue_free()
	### Set character_state to CharacterState.TRANSFORMING.
	character_state = CharacterState.TRANSFORMING
	### Hide this CanvasItem; it remains in the scene tree. student_sprite.hide()
	student_sprite.hide()
	### Run _play_poof_animation(_finish_transformation). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_play_poof_animation(_finish_transformation)


### _play_poof_animation: Plays poof animation. Follow the statements below for the exact conditions and data changes.
### Inputs: on_finished: Callable. Callers supply these values; a value after = is the fallback when omitted.
func _play_poof_animation(on_finished: Callable) -> void:
	### Only run the indented branch when not _has_animation(poof_sprite, poof_animation). Comparisons/and/or below decide eligibility.
	if not _has_animation(poof_sprite, poof_animation):
		### Write this diagnostic message to Godot Output/Debugger: push_warning("Poof animation missing. Transforming immediately."). This message alone does not change gameplay.
		push_warning("Poof animation missing. Transforming immediately.")
		### Invoke the method named by the string at runtime; spelling must match the target script. on_finished.call()
		on_finished.call()
		### Stop this function now; no later statements in this call run.
		return

	### Local variable frames starts as poof_sprite.sprite_frames.duplicate() as SpriteFrames.
	var frames := poof_sprite.sprite_frames.duplicate() as SpriteFrames
	### Run frames.set_animation_loop(poof_animation, false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	frames.set_animation_loop(poof_animation, false)
	### Set poof_sprite.sprite_frames to frames.
	poof_sprite.sprite_frames = frames
	### Show this CanvasItem again. poof_sprite.show()
	poof_sprite.show()
	### Connect this signal to its callback: poof_sprite.animation_finished.connect(on_finished, CONNECT_ONE_SHOT). The callback runs when the event is emitted, not at connection time.
	poof_sprite.animation_finished.connect(on_finished, CONNECT_ONE_SHOT)
	### Start the named animation or audio player; this does not move a character by itself. poof_sprite.play(poof_animation)
	poof_sprite.play(poof_animation)


### _finish_transformation: Finishes transformation. Follow the statements below for the exact conditions and data changes.
func _finish_transformation() -> void:
	### Multiply movement_direction using -1.
	movement_direction *= -1
	### Run _begin_as_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_begin_as_monster()


### _begin_as_monster: Switches to the visible monster form and announces monster_appeared so the Level 1 battle clock can start.
func _begin_as_monster() -> void:
	### Only run the indented branch when _configured_student_intro. Comparisons/and/or below decide eligibility.
	if _configured_student_intro:
		### Set movement_speed to _configured_monster_speed.
		movement_speed = _configured_monster_speed
	### Set character_state to CharacterState.MONSTER.
	character_state = CharacterState.MONSTER
	### Set collision_layer to original_collision_layer.
	collision_layer = original_collision_layer
	### Only run the indented branch when is_instance_valid(student_sprite). Comparisons/and/or below decide eligibility.
	if is_instance_valid(student_sprite):
		### Hide this CanvasItem; it remains in the scene tree. student_sprite.hide()
		student_sprite.hide()
		### Stop this player/timer; this does not free its node. student_sprite.stop()
		student_sprite.stop()
	### Only run the indented branch when is_instance_valid(poof_sprite). Comparisons/and/or below decide eligibility.
	if is_instance_valid(poof_sprite):
		### Hide this CanvasItem; it remains in the scene tree. poof_sprite.hide()
		poof_sprite.hide()
		### Stop this player/timer; this does not free its node. poof_sprite.stop()
		poof_sprite.stop()
	### Show this CanvasItem again. sprite.show()
	sprite.show()
	### Run _update_sprite_direction(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_sprite_direction()
	### Run _play_walk_animation(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_play_walk_animation()
	### Broadcast this event to connected listeners: monster_appeared.emit(self). Listeners may update UI, count progress or finish the run.
	monster_appeared.emit(self)


### _show_thought_bubble: Displays thought bubble. Follow the statements below for the exact conditions and data changes.
func _show_thought_bubble() -> void:
	### Set thought_bubble to the resource loaded from "res://Shared/scripts/ui/editable_scene_content.gd").obtain(self,^"ThoughtBubble",preload("res://Level1/scenes/ui/student_thought_bubble.....
	thought_bubble = preload("res://Shared/scripts/ui/editable_scene_content.gd").obtain(self,^"ThoughtBubble",preload("res://Level1/scenes/ui/student_thought_bubble.tscn")) as Panel
	### Local variable label starts as thought_bubble.get_node("Label").
	var label: Label = thought_bubble.get_node("Label")
	### Set label.text to thought_text.
	label.text = thought_text
	### Local variable style starts as thought_bubble.get_theme_stylebox("panel").
	var style := thought_bubble.get_theme_stylebox("panel")
	### Set label.size to label.get_minimum_size().
	label.size = label.get_minimum_size()
	### Set thought_bubble.size to label.size + Vector2(style.content_margin_left+style.content_margin_right,style.content_margin_top+style.content_margin_bottom).
	thought_bubble.size = label.size + Vector2(style.content_margin_left+style.content_margin_right,style.content_margin_top+style.content_margin_bottom)
	### Set thought_bubble.position to thought_bubble_offset - Vector2(thought_bubble.size.x * 0.5,0). position is parent-local; global_position uses the canvas/world coordinate space.
	thought_bubble.position = thought_bubble_offset - Vector2(thought_bubble.size.x * 0.5,0)
	### Show this CanvasItem again. thought_bubble.show()
	thought_bubble.show()

### Runtime state foods_required starts as 1. A normal var is not an Inspector setting; functions below update it during play.
var foods_required := 1
### Runtime state _foods_eaten starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _foods_eaten := 0

### defeat_by_food: Defeat by food. Follow the statements below for the exact conditions and data changes.
func defeat_by_food() -> bool:
	### Only run the indented branch when not can_receive_food() or is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
	if not can_receive_food() or is_queued_for_deletion():
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Increase _foods_eaten by 1.
	_foods_eaten += 1
	### Only run the indented branch when _foods_eaten < foods_required. Comparisons/and/or below decide eligibility.
	if _foods_eaten < foods_required:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	# Standalone monsters without a student form keep the original removal behavior.
	### Only run the indented branch when not start_as_student or not is_instance_valid(student_sprite). Comparisons/and/or below decide eligibility.
	if not start_as_student or not is_instance_valid(student_sprite):
		### Set _rescue_completed to true (enabled/yes).
		_rescue_completed = true
		### Run _vanish(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_vanish()
		### Broadcast this event to connected listeners: rescue_finished.emit(self). Listeners may update UI, count progress or finish the run.
		rescue_finished.emit(self)
		### Return true (enabled/yes) to the caller and stop this function.
		return true

	### Set character_state to CharacterState.DEFEAT_POOF.
	character_state = CharacterState.DEFEAT_POOF
	### Set velocity.x to 0.0.
	velocity.x = 0.0
	### Set collision_layer to 0.
	collision_layer = 0
	### Hide this CanvasItem; it remains in the scene tree. sprite.hide()
	sprite.hide()
	### Stop this player/timer; this does not free its node. sprite.stop()
	sprite.stop()
	### Run _play_poof_animation(_finish_defeat). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_play_poof_animation(_finish_defeat)
	### Return true (enabled/yes) to the caller and stop this function.
	return true


### _finish_defeat: Finishes defeat. Follow the statements below for the exact conditions and data changes.
func _finish_defeat() -> void:
	### Only run the indented branch when _rescue_completed or character_state != CharacterState.DEFEAT_POOF. Comparisons/and/or below decide eligibility.
	if _rescue_completed or character_state != CharacterState.DEFEAT_POOF:
		### Stop this function now; no later statements in this call run.
		return
	### Set _rescue_completed to true (enabled/yes).
	_rescue_completed = true
	### Run _vanish(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_vanish()
	### Broadcast this event to connected listeners: rescue_finished.emit(self). Listeners may update UI, count progress or finish the run.
	rescue_finished.emit(self)


### _vanish: Vanish. Follow the statements below for the exact conditions and data changes.
func _vanish() -> void:
	### Set character_state to CharacterState.VANISHING.
	character_state = CharacterState.VANISHING
	### Set collision_layer to 0.
	collision_layer = 0
	### Run hide(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	hide()
	### Run queue_free(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	queue_free()


### can_receive_food: Checks can receive food and returns true/false; callers use the result to allow or reject the next action.
func can_receive_food() -> bool:
	### Return character_state == CharacterState.MONSTER to the caller and stop this function.
	return character_state == CharacterState.MONSTER


### is_transformed_monster: Checks is transformed monster and returns true/false; callers use the result to allow or reject the next action.
func is_transformed_monster() -> bool:
	### Return can_receive_food() to the caller and stop this function.
	return can_receive_food()
