### SCRIPT PURPOSE: Coordinates Level 1 quotas, battle timer, floor spawning, accuracy/stars, pickups, victories and losses.
### HOW TO EDIT: Select Level1BattleController for time/quotas, floor caps, accuracy thresholds and pickup modes. LevelDifficulty separately owns per-monster lists. Wait For First Monster delays the countdown until the first visible monster.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node
### Register the type Level1BattleController so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1BattleController

# ==================================================
# LEVEL 1 - BATTLE AND SCORING CONTROLLER
# GODOT 4.7.1
#
# FEATURES:
# - Difficulty-based feeding quotas
# - Strict shared spawning quota across 2 floors
# - Independent floor spawning settings
# - Difficulty-based game-over time limits
# - Countdown HUD
# - Game Over when time expires
# - Retry button on Game Over
# - Optional custom Game Over scene
# - Accuracy and completion-time star ratings
# - Victory screen and progress saving
#
# LEVEL 1 ONLY
# ==================================================


# ==================================================
# SIGNALS
# ==================================================

### Declare battle_completed( stars: int, monsters_fed: int, elapsed_time: float, accuracy: float ), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal battle_completed(
	stars: int,
	monsters_fed: int,
	elapsed_time: float,
	accuracy: float
)

### Declare battle_game_over( monsters_fed: int, elapsed_time: float, accuracy: float ), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal battle_game_over(
	monsters_fed: int,
	elapsed_time: float,
	accuracy: float
)


# ==================================================
# SCENE PATHS
# ==================================================

### Constant VICTORY_SCREEN_PATH = ( "res://Shared/scenes/victory/victory_screen.tscn" ). Used as a shared fixed value; change its definition rather than assigning it later.
const VICTORY_SCREEN_PATH: String = (
	"res://Shared/scenes/victory/victory_screen.tscn"
)

### Constant LEVEL_ID = "cafeteria_level_1". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_ID: String = "cafeteria_level_1"


# ==================================================
# SCENE REFERENCES
# ==================================================

### Inspector heading @export_group("Shop Rewards"). This organizes fields; it does not change their values or gameplay.
### Show the original counters alongside the timer. Turn off for the compact time-only display.
### This controls presentation only; accuracy, spawning and scoring continue unchanged.
@export_group("Status Display")
@export var show_detailed_hud: bool = true

@export_group("Shop Rewards")
### victory_coin_reward: Coin amount granted for winning this level, separate from collected gold pickups.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 1000000, 1) var victory_coin_reward: int = 100

### Inspector heading @export_group("Scene References"). This organizes fields; it does not change their values or gameplay.
@export_group("Scene References")

### food_drag_controller_path: Node/scene/save path for food drag controller. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_drag_controller_path: NodePath = (
	^"../FoodDragController"
)

### floors_root_path: Node/scene/save path for floors root. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var floors_root_path: NodePath = (
	^"../Level1Floors"
)


# ==================================================
# BATTLE SETTINGS
# ==================================================

### Inspector heading @export_group("Battle Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Battle Settings")

### automatically_start: Start the flow automatically when its setup is ready; see _ready for the exact entry conditions.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var automatically_start: bool = true
## Hold the countdown and star-rating clock until the first transformed monster is visible.
### wait_for_first_monster: When true, the Level 1 clock waits for a visible monster instead of counting during the student introduction.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var wait_for_first_monster: bool = true
### enemies_root_path: Node/scene/save path for enemies root. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_node_path("Node2D") var enemies_root_path: NodePath = ^"../Level1Enemies"
## Use per-monster counts/intervals from LevelDifficulty; disable to use floor defaults and quotas.
### use_monster_profiles: Toggle use monster profiles. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var use_monster_profiles: bool = true
### show_hud: Toggle show hud. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_hud: bool = true

### save_progress_on_victory: Write earned progress for a winning run when enabled.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var save_progress_on_victory: bool = false
### open_victory_screen: Open the shared result scene when this Level 1 battle completes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var open_victory_screen: bool = false


# ==================================================
# GAME OVER SETTINGS
# ==================================================

### Inspector heading @export_group("Game Over Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Game Over Settings")

### enable_time_limit: Toggle enable time limit. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_time_limit: bool = true

# Optional custom scene.
# Leave empty to use the built-in Game Over overlay.
### custom_game_over_scene: Scene template(s) for custom game over scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var custom_game_over_scene: PackedScene

### show_game_over_overlay: Toggle show game over overlay. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_game_over_overlay: bool = true

# Optional main menu path for the Game Over overlay.
### main_menu_scene_path: Node/scene/save path for main menu scene. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn")
var main_menu_scene_path: String = ""


# ==================================================
# EASY DIFFICULTY
# ==================================================

### Inspector heading @export_group("Easy Difficulty"). This organizes fields; it does not change their values or gameplay.
@export_group("Easy Difficulty")

### easy_monster_quota: Easy monsters that must be fed for this Level 1 quota.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 999, 1)
var easy_monster_quota: int = 15

### easy_time_limit: Easy battle time limit in seconds; larger values allow more time.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var easy_time_limit: float = 240.0

### easy_three_star_time: Easy maximum combat duration eligible for three Level 1 stars; accuracy thresholds also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var easy_three_star_time: float = 120.0

### easy_two_star_time: Easy maximum combat duration eligible for two Level 1 stars; accuracy thresholds also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var easy_two_star_time: float = 210.0


# ==================================================
# NORMAL DIFFICULTY
# ==================================================

### Inspector heading @export_group("Normal Difficulty"). This organizes fields; it does not change their values or gameplay.
@export_group("Normal Difficulty")

### normal_monster_quota: Normal monsters that must be fed for this Level 1 quota.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 999, 1)
var normal_monster_quota: int = 20

### normal_time_limit: Normal battle time limit in seconds; larger values allow more time.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var normal_time_limit: float = 360.0

### normal_three_star_time: Normal maximum combat duration eligible for three Level 1 stars; accuracy thresholds also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var normal_three_star_time: float = 180.0

### normal_two_star_time: Normal maximum combat duration eligible for two Level 1 stars; accuracy thresholds also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var normal_two_star_time: float = 270.0


# ==================================================
# HARD DIFFICULTY
# ==================================================

### Inspector heading @export_group("Hard Difficulty"). This organizes fields; it does not change their values or gameplay.
@export_group("Hard Difficulty")

### hard_monster_quota: Hard monsters that must be fed for this Level 1 quota.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 999, 1)
var hard_monster_quota: int = 25

### hard_time_limit: Hard battle time limit in seconds; larger values allow more time.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var hard_time_limit: float = 480.0

### hard_three_star_time: Hard maximum combat duration eligible for three Level 1 stars; accuracy thresholds also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var hard_three_star_time: float = 240.0

### hard_two_star_time: Hard maximum combat duration eligible for two Level 1 stars; accuracy thresholds also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0, 1.0)
var hard_two_star_time: float = 360.0


# ==================================================
# ACCURACY THRESHOLDS
# ==================================================

### Inspector heading @export_group("Accuracy Thresholds"). This organizes fields; it does not change their values or gameplay.
@export_group("Accuracy Thresholds")

### three_star_accuracy_percent: Minimum successful-drop percentage eligible for three Level 1 stars; time requirements also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0)
var three_star_accuracy_percent: float = 90.0

### two_star_accuracy_percent: Minimum successful-drop percentage eligible for two Level 1 stars; time requirements also apply.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0)
var two_star_accuracy_percent: float = 75.0


# ==================================================
# FLOOR 1 SPAWNING
# ==================================================

### Inspector heading @export_group("Floor 1 Spawning"). This organizes fields; it does not change their values or gameplay.
@export_group("Floor 1 Spawning")

### floor_1_maximum_active_enemies: Front-floor concurrent actor cap applied by the Level 1 controller.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 50, 1, "or_greater")
var floor_1_maximum_active_enemies: int = 3

### floor_1_minimum_spawn_interval: Floor 1 minimum spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var floor_1_minimum_spawn_interval: float = 2.0

### floor_1_maximum_spawn_interval: Floor 1 maximum spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var floor_1_maximum_spawn_interval: float = 4.0


# ==================================================
# FLOOR 2 SPAWNING
# ==================================================

### Inspector heading @export_group("Floor 2 Spawning"). This organizes fields; it does not change their values or gameplay.
@export_group("Floor 2 Spawning")

### floor_2_maximum_active_enemies: Back-floor concurrent actor cap applied by the Level 1 controller.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 50, 1, "or_greater")
var floor_2_maximum_active_enemies: int = 3

### floor_2_minimum_spawn_interval: Floor 2 minimum spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var floor_2_minimum_spawn_interval: float = 2.0

### floor_2_maximum_spawn_interval: Floor 2 maximum spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var floor_2_maximum_spawn_interval: float = 4.0


# ==================================================
# DEBUG
# ==================================================

### Named choices: enum TokenPickupMode { MANUAL, AUTOMATIC, ON_VICTORY }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum TokenPickupMode { MANUAL, AUTOMATIC, ON_VICTORY }

### Inspector heading @export_group("Codex Tokens"). This organizes fields; it does not change their values or gameplay.
@export_group("Codex Tokens")
## Collected tokens are revealed and unlocked only after a win in every mode.
### token_pickup_mode: Choose the pickup policy; automatic mode still allows clicking before its delay expires.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var token_pickup_mode: TokenPickupMode = TokenPickupMode.AUTOMATIC
## Time a token remains clickable before Automatic mode collects it.
### automatic_token_pickup_delay: Seconds a token remains available for manual clicking before automatic collection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 30.0, 0.1, "or_greater", "suffix:s")
var automatic_token_pickup_delay := 1.0

### Inspector heading @export_group("Debug"). This organizes fields; it does not change their values or gameplay.
@export_group("Debug")

### show_debug_messages: Toggle show debug messages. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_debug_messages: bool = true


# ==================================================
# REFERENCES
# ==================================================

### Runtime state food_drag_controller starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var food_drag_controller: Level1FoodDragController = null

### Runtime state floors_root starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var floors_root: Node = null

### Wait until this node is ready, then store level_difficulty = the node at "../LevelDifficulty" (or null if absent). Keep the node path/name valid if you rename scene children.
@onready var level_difficulty: Level1Difficulty = get_node_or_null("../LevelDifficulty") as Level1Difficulty
### Runtime state configured_spawning starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var configured_spawning := false
### Runtime state floor_spawners starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var floor_spawners: Array[Level1EnemySpawner] = []

### Runtime state hud_label starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var hud_label: Label = null

### Runtime state game_over_layer starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var game_over_layer: CanvasLayer = null


# ==================================================
# BATTLE STATE
# ==================================================

### Runtime state monsters_fed starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var monsters_fed: int = 0
### Runtime state missed_drops starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var missed_drops: int = 0

### Runtime state elapsed_seconds starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var elapsed_seconds: float = 0.0
## Spawns must progress even while the combat countdown is waiting for a monster.
### Runtime state spawn_elapsed_seconds starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var spawn_elapsed_seconds: float = 0.0
### Runtime state countdown_started starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var countdown_started: bool = false
### Runtime state remaining_seconds starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var remaining_seconds: float = 0.0

### Runtime state difficulty starts as "easy". A normal var is not an Inspector setting; functions below update it during play.
var difficulty: String = "easy"

### Runtime state target_monsters starts as 15. A normal var is not an Inspector setting; functions below update it during play.
var target_monsters: int = 15
### Runtime state total_enemies_spawned starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var total_enemies_spawned: int = 0

### Runtime state current_time_limit starts as 240.0. A normal var is not an Inspector setting; functions below update it during play.
var current_time_limit: float = 240.0

### Runtime state three_star_time_limit starts as 120.0. A normal var is not an Inspector setting; functions below update it during play.
var three_star_time_limit: float = 120.0
### Runtime state two_star_time_limit starts as 210.0. A normal var is not an Inspector setting; functions below update it during play.
var two_star_time_limit: float = 210.0

### Runtime state battle_running starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var battle_running: bool = false
### Runtime state battle_finished starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var battle_finished: bool = false
### Runtime state game_over_triggered starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var game_over_triggered: bool = false

### Runtime state final_stars starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var final_stars: int = 0


# ==================================================
# INITIALIZATION
# ==================================================

### Constant GAME_OVER_OVERLAY = the resource loaded from "res://Shared/scenes/ui/game_over.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const GAME_OVER_OVERLAY := preload("res://Shared/scenes/ui/game_over.tscn")
### Constant SHOP_STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP_STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### Constant PICKUP = the resource loaded from "res://Shared/scripts/ui/reward_pickup.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const PICKUP := preload("res://Shared/scripts/ui/reward_pickup.gd")
### Inspector heading @export_group("Coin Drops"). This organizes fields; it does not change their values or gameplay.
@export_group("Coin Drops")
### coin_drop_chance: Coin drop probability from 0 to 1; 0.5 means a 50 percent chance per eligible offer.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 1.0, 0.01) var coin_drop_chance: float = 0.5
### coins_per_drop: Coins granted for one collected gold pickup after victory confirms the reward.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 1000, 1) var coins_per_drop: int = 5

### Constant TOKEN_UNLOCKS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_UNLOCKS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Runtime state _pending_tokens starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _pending_tokens: Array[StringName] = []
### Runtime state _token_drops starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _token_drops: Dictionary = {}
### Runtime state _waiting_for_tokens starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _waiting_for_tokens := false


### offer_codex_token: Offer codex token. Follow the statements below for the exact conditions and data changes.
### Inputs: id: StringName, chance: float, drop_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func offer_codex_token(id: StringName, chance: float, drop_position: Vector2) -> void:
	### Only run the indented branch when not battle_running or battle_finished or not TOKEN_UNLOCKS.ENTRIES.has(id). Comparisons/and/or below decide eligibility.
	if not battle_running or battle_finished or not TOKEN_UNLOCKS.ENTRIES.has(id):
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when randf() < coin_drop_chance. Comparisons/and/or below decide eligibility.
	if randf() < coin_drop_chance:
		### Run _spawn_reward_pickup(StringName("gold:%d" % coins_per_drop), drop_position + Vector2(22, 0), true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_spawn_reward_pickup(StringName("gold:%d" % coins_per_drop), drop_position + Vector2(22, 0), true)
	### Only run the indented branch when randf() >= chance. Comparisons/and/or below decide eligibility.
	if randf() >= chance:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable reserved starts as _pending_tokens.duplicate().
	var reserved: Array[StringName] = _pending_tokens.duplicate()
	### Repeat the indented block for key: StringName in _token_drops.values(). The loop variable changes on each pass.
	for key: StringName in _token_drops.values():
		### Add an item to the end of this ordered list. reserved.append(key)
		reserved.append(key)
	### Local variable reward starts as TOKEN_UNLOCKS.reserve_reward(id, reserved).
	var reward := TOKEN_UNLOCKS.reserve_reward(id, reserved)
	### Only run the indented branch when reward == &"". Comparisons/and/or below decide eligibility.
	if reward == &"":
		### Stop this function now; no later statements in this call run.
		return

	### Run _spawn_reward_pickup(reward, drop_position - Vector2(22, 0), false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_spawn_reward_pickup(reward, drop_position - Vector2(22, 0), false)


### _spawn_reward_pickup: Spawns reward pickup. Follow the statements below for the exact conditions and data changes.
### Inputs: reward: StringName, drop_position: Vector2, gold: bool. Callers supply these values; a value after = is the fallback when omitted.
func _spawn_reward_pickup(reward: StringName, drop_position: Vector2, gold: bool) -> void:
	### Local variable pickup starts as PICKUP.create().
	var pickup := PICKUP.create()
	### Set pickup.tooltip_text to "Collect coins" if gold else "Collect token"; choose the first value when the condition is true, otherwise the second.
	pickup.tooltip_text = "Collect coins" if gold else "Collect token"
	### Set pickup.z_index to 30.
	pickup.z_index = 30
	### Attach the node to this parent so it enters the scene tree and receives callbacks. get_parent().add_child(pickup)
	get_parent().add_child(pickup)
	### Set pickup.global_position to (drop_position - Vector2(20, 40)).clamp(Vector2.ZERO, get_viewport().get_visible_rect().size - Vector2(40,40)). position is parent-local; global_position uses the canvas/world coordinate space.
	pickup.global_position = (drop_position - Vector2(20, 40)).clamp(Vector2.ZERO, get_viewport().get_visible_rect().size - Vector2(40,40))
	### Set _token_drops[pickup] to reward.
	_token_drops[pickup] = reward
	### Connect this signal to its callback: pickup.pressed.connect(_collect_token.bind(pickup)). The callback runs when the event is emitted, not at connection time.
	pickup.pressed.connect(_collect_token.bind(pickup))
	### Only run the indented branch when token_pickup_mode == TokenPickupMode.AUTOMATIC. Comparisons/and/or below decide eligibility.
	if token_pickup_mode == TokenPickupMode.AUTOMATIC:
		### Local variable pickup_ref starts as weakref(pickup).
		var pickup_ref: WeakRef = weakref(pickup)
		### Connect this signal to its callback: get_tree().create_timer(automatic_token_pickup_delay, false).timeout.connect(func(): var live_pickup := pickup_ref.get_ref() as Button if.... The callback runs when the event is emitted, not at connection time.
		get_tree().create_timer(automatic_token_pickup_delay, false).timeout.connect(func():
			var live_pickup := pickup_ref.get_ref() as Button
			if is_instance_valid(live_pickup):
				_collect_token(live_pickup)
		)


### _collect_token: Collect token. Follow the statements below for the exact conditions and data changes.
### Inputs: pickup: Button. Callers supply these values; a value after = is the fallback when omitted.
func _collect_token(pickup: Button) -> void:
	### Only run the indented branch when not battle_running or not _token_drops.has(pickup). Comparisons/and/or below decide eligibility.
	if not battle_running or not _token_drops.has(pickup):
		### Stop this function now; no later statements in this call run.
		return
	### Local variable reward starts as _token_drops[pickup].
	var reward: StringName = _token_drops[pickup]
	### Add an item to the end of this ordered list. _pending_tokens.append(reward)
	_pending_tokens.append(reward)
	### Remove the matching item/key from this collection. _token_drops.erase(pickup)
	_token_drops.erase(pickup)
	### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. pickup.queue_free()
	pickup.queue_free()
	### Only run the indented branch when _waiting_for_tokens and _token_drops.is_empty(). Comparisons/and/or below decide eligibility.
	if _waiting_for_tokens and _token_drops.is_empty():
		### Run _complete_battle(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_complete_battle()


### _clear_token_drops: Clears token drops. Follow the statements below for the exact conditions and data changes.
func _clear_token_drops() -> void:
	### Repeat the indented block for pickup: Button in _token_drops. The loop variable changes on each pass.
	for pickup: Button in _token_drops:
		### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. pickup.queue_free()
		pickup.queue_free()
	### Empty this list/dictionary before rebuilding it. _token_drops.clear()
	_token_drops.clear()


### _finish_after_token_pickups: Finishes after token pickups. Follow the statements below for the exact conditions and data changes.
func _finish_after_token_pickups() -> void:
	### Only run the indented branch when _waiting_for_tokens. Comparisons/and/or below decide eligibility.
	if _waiting_for_tokens:
		### Stop this function now; no later statements in this call run.
		return
	### Set _waiting_for_tokens to true (enabled/yes).
	_waiting_for_tokens = true
	### Run _stop_floor_spawners(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_floor_spawners()
	### Run food_drag_controller.set_interactions_enabled(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	food_drag_controller.set_interactions_enabled(false)
	### Only run the indented branch when token_pickup_mode == TokenPickupMode.MANUAL. Comparisons/and/or below decide eligibility.
	if token_pickup_mode == TokenPickupMode.MANUAL:
		### Pause this function until get_tree().create_timer(4.0, false).timeout. Other scene processing can continue; this is not a whole-game sleep.
		await get_tree().create_timer(4.0, false).timeout
		### Run _complete_battle(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_complete_battle()


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:

	### Set $Level1ScoreHUD.visible to show_hud. This controls display visibility; hidden nodes are not automatically removed.
	$Level1ScoreHUD.visible = show_hud
	### Only run the indented branch when show_hud. Comparisons/and/or below decide eligibility.
	if show_hud:
		### Run _create_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_create_hud()

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Enable/disable the corresponding per-frame, physics or input callback: set_process(true)
	set_process(true)

	### Schedule call_deferred("_setup_battle") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_setup_battle")


# ==================================================
# SETUP
# ==================================================

### _setup_battle: Setup battle. Follow the statements below for the exact conditions and data changes.
func _setup_battle() -> void:

	### Set food_drag_controller to ( get_node_or_null(food_drag_controller_path) as Level1FoodDragController ).
	food_drag_controller = (
		get_node_or_null(food_drag_controller_path)
		as Level1FoodDragController
	)

	### Only run the indented branch when not is_instance_valid(food_drag_controller). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food_drag_controller):
		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] FoodDragController missing." ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] FoodDragController missing."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Connect this signal to its callback: food_drag_controller.token_drop_requested.connect(offer_codex_token). The callback runs when the event is emitted, not at connection time.
	food_drag_controller.token_drop_requested.connect(offer_codex_token)

	### Only run the indented branch when not food_drag_controller.monster_fed.is_connected( _on_monster_fed ). Comparisons/and/or below decide eligibility.
	if not food_drag_controller.monster_fed.is_connected(
		_on_monster_fed
	):
		### Connect this signal to its callback: food_drag_controller.monster_fed.connect( _on_monster_fed ). The callback runs when the event is emitted, not at connection time.
		food_drag_controller.monster_fed.connect(
			_on_monster_fed
		)

	### Only run the indented branch when not food_drag_controller.food_drop_missed.is_connected( _on_food_drop_missed ). Comparisons/and/or below decide eligibility.
	if not food_drag_controller.food_drop_missed.is_connected(
		_on_food_drop_missed
	):
		### Connect this signal to its callback: food_drag_controller.food_drop_missed.connect( _on_food_drop_missed ). The callback runs when the event is emitted, not at connection time.
		food_drag_controller.food_drop_missed.connect(
			_on_food_drop_missed
		)

	### Run food_drag_controller.set_interactions_enabled(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	food_drag_controller.set_interactions_enabled(false)

	### Run _load_difficulty_settings(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_load_difficulty_settings()
	### Set remaining_seconds to current_time_limit.
	remaining_seconds = current_time_limit

	### Run _configure_floor_spawners(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_configure_floor_spawners()

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Run _debug( "Ready | Difficulty: " + difficulty + " | Quota: " + str(target_monsters) + " | Time limit: " + str(current_time_limit) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Ready | Difficulty: "
		+ difficulty
		+ " | Quota: "
		+ str(target_monsters)
		+ " | Time limit: "
		+ str(current_time_limit)
	)

	### Only run the indented branch when automatically_start. Comparisons/and/or below decide eligibility.
	if automatically_start:
		### Run start_battle(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		start_battle()


# ==================================================
# LOAD DIFFICULTY
# ==================================================

### _load_difficulty_settings: Copies the selected difficulty configuration into runtime variables; edit the source difficulty settings to make lasting changes.
func _load_difficulty_settings() -> void:

	### Set difficulty to ( ProgressManager.current_difficulty.to_lower() ).
	difficulty = (
		ProgressManager.current_difficulty.to_lower()
	)

	### Choose a branch by comparing difficulty with the patterns below; _ is the default pattern.
	match difficulty:

		### Match this case/pattern "hard", then run its indented block.
		"hard":

			### Set target_monsters to hard_monster_quota.
			target_monsters = hard_monster_quota
			### Set current_time_limit to hard_time_limit.
			current_time_limit = hard_time_limit

			### Set three_star_time_limit to hard_three_star_time.
			three_star_time_limit = hard_three_star_time
			### Set two_star_time_limit to hard_two_star_time.
			two_star_time_limit = hard_two_star_time

		### Match this case/pattern "normal", then run its indented block.
		"normal":

			### Set target_monsters to normal_monster_quota.
			target_monsters = normal_monster_quota
			### Set current_time_limit to normal_time_limit.
			current_time_limit = normal_time_limit

			### Set three_star_time_limit to normal_three_star_time.
			three_star_time_limit = normal_three_star_time
			### Set two_star_time_limit to normal_two_star_time.
			two_star_time_limit = normal_two_star_time

		### Match this case/pattern _, then run its indented block.
		_:

			### Set difficulty to "easy".
			difficulty = "easy"

			### Set target_monsters to easy_monster_quota.
			target_monsters = easy_monster_quota
			### Set current_time_limit to easy_time_limit.
			current_time_limit = easy_time_limit

			### Set three_star_time_limit to easy_three_star_time.
			three_star_time_limit = easy_three_star_time
			### Set two_star_time_limit to easy_two_star_time.
			two_star_time_limit = easy_two_star_time

	### Set target_monsters to the larger value from maxi(target_monsters, 1).
	target_monsters = maxi(target_monsters, 1)

	### Set current_time_limit to the larger value from maxf( current_time_limit, 1.0 ).
	current_time_limit = maxf(
		current_time_limit,
		1.0
	)

	### Set three_star_time_limit to the larger value from maxf( three_star_time_limit, 1.0 ).
	three_star_time_limit = maxf(
		three_star_time_limit,
		1.0
	)

	### Set two_star_time_limit to the larger value from maxf( two_star_time_limit, three_star_time_limit ).
	two_star_time_limit = maxf(
		two_star_time_limit,
		three_star_time_limit
	)

	### Only run the indented branch when enable_time_limit. Comparisons/and/or below decide eligibility.
	if enable_time_limit:

		### Only run the indented branch when three_star_time_limit > current_time_limit. Comparisons/and/or below decide eligibility.
		if three_star_time_limit > current_time_limit:
			### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1Battle] Three-star threshold " + "exceeds the Game Over time limit." ). This message alone does not change gameplay.
			push_warning(
				"[Level1Battle] Three-star threshold "
				+ "exceeds the Game Over time limit."
			)

		### Only run the indented branch when two_star_time_limit > current_time_limit. Comparisons/and/or below decide eligibility.
		if two_star_time_limit > current_time_limit:
			### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1Battle] Two-star threshold " + "exceeds the Game Over time limit." ). This message alone does not change gameplay.
			push_warning(
				"[Level1Battle] Two-star threshold "
				+ "exceeds the Game Over time limit."
			)


# ==================================================
# CONFIGURE FLOOR SPAWNERS
# ==================================================

### _configure_floor_spawners: Configures floor spawners. Follow the statements below for the exact conditions and data changes.
func _configure_floor_spawners() -> void:

	### Empty this list/dictionary before rebuilding it. floor_spawners.clear()
	floor_spawners.clear()

	### Set floors_root to the node at floors_root_path (or null if absent).
	floors_root = get_node_or_null(
		floors_root_path
	)

	### Only run the indented branch when not is_instance_valid(floors_root). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(floors_root):

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Level1Floors missing." ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Level1Floors missing."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Run _configure_one_floor( "Floor1", floor_1_maximum_active_enemies, floor_1_minimum_spawn_interval, floor_1_maximum_spawn_interval ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_configure_one_floor(
		"Floor1",
		floor_1_maximum_active_enemies,
		floor_1_minimum_spawn_interval,
		floor_1_maximum_spawn_interval
	)

	### Run _configure_one_floor( "Floor2", floor_2_maximum_active_enemies, floor_2_minimum_spawn_interval, floor_2_maximum_spawn_interval ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_configure_one_floor(
		"Floor2",
		floor_2_maximum_active_enemies,
		floor_2_minimum_spawn_interval,
		floor_2_maximum_spawn_interval
	)


	### Run _debug( "Connected floor spawners: " + str(floor_spawners.size()) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Connected floor spawners: "
		+ str(floor_spawners.size())
	)


### _configure_one_floor: Configures one floor. Follow the statements below for the exact conditions and data changes.
### Inputs: floor_name: String, max_active: int, min_interval: float, max_interval: float. Callers supply these values; a value after = is the fallback when omitted.
func _configure_one_floor(
	floor_name: String,
	max_active: int,
	min_interval: float,
	max_interval: float
) -> void:

	### Only run the indented branch when not is_instance_valid(floors_root). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(floors_root):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable floor_node starts as ( floors_root.get_node_or_null(floor_name) ).
	var floor_node: Node = (
		floors_root.get_node_or_null(floor_name)
	)

	### Only run the indented branch when not is_instance_valid(floor_node). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(floor_node):

		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1Battle] Floor missing: " + floor_name ). This message alone does not change gameplay.
		push_warning(
			"[Level1Battle] Floor missing: "
			+ floor_name
		)
		### Stop this function now; no later statements in this call run.
		return

	### Local variable spawner starts as ( floor_node.get_node_or_null("EnemySpawner") as Level1EnemySpawner ).
	var spawner: Level1EnemySpawner = (
		floor_node.get_node_or_null("EnemySpawner")
		as Level1EnemySpawner
	)

	### Only run the indented branch when not is_instance_valid(spawner). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(spawner):

		### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1Battle] EnemySpawner missing: " + floor_name ). This message alone does not change gameplay.
		push_warning(
			"[Level1Battle] EnemySpawner missing: "
			+ floor_name
		)
		### Stop this function now; no later statements in this call run.
		return

	### Run spawner.set_battle_controller(self). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	spawner.set_battle_controller(self)

	### Run spawner.configure_spawn_limits( max_active, min_interval, max_interval ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	spawner.configure_spawn_limits(
		max_active,
		min_interval,
		max_interval
	)

	### Add an item to the end of this ordered list. floor_spawners.append(spawner)
	floor_spawners.append(spawner)


# ==================================================
# START BATTLE
# ==================================================

### start_battle: Starts battle. Follow the statements below for the exact conditions and data changes.
func start_battle() -> void:

	### Only run the indented branch when battle_running or battle_finished. Comparisons/and/or below decide eligibility.
	if battle_running or battle_finished:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(food_drag_controller). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food_drag_controller):

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Cannot start without " + "FoodDragController." ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Cannot start without "
			+ "FoodDragController."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when floor_spawners.is_empty(). Comparisons/and/or below decide eligibility.
	if floor_spawners.is_empty():

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] No floor spawners configured." ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] No floor spawners configured."
		)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when use_monster_profiles and level_difficulty != null. Comparisons/and/or below decide eligibility.
	if use_monster_profiles and level_difficulty != null:
		### Local variable profile_difficulty starts as level_difficulty.get_profile_difficulty(difficulty).
		var profile_difficulty := level_difficulty.get_profile_difficulty(difficulty)
		### Local variable configured_quota starts as level_difficulty.prepare(profile_difficulty).
		var configured_quota := level_difficulty.prepare(profile_difficulty)
		### Set configured_spawning to configured_quota > 0.
		configured_spawning = configured_quota > 0
		### Only run the indented branch when configured_spawning. Comparisons/and/or below decide eligibility.
		if configured_spawning:
			### Set target_monsters to configured_quota.
			target_monsters = configured_quota
		### Otherwise, try this condition: level_difficulty.log_spawn_details. Comparisons/and/or below decide eligibility.
		elif level_difficulty.log_spawn_details:
			### Write this diagnostic message to Godot Output/Debugger: print("[Level 1] No usable profile entries. Using the floor spawners’ default scenes."). This message alone does not change gameplay.
			print("[Level 1] No usable profile entries. Using the floor spawners’ default scenes.")

	### Set monsters_fed to 0.
	monsters_fed = 0
	### Set missed_drops to 0.
	missed_drops = 0

	### Set elapsed_seconds to 0.0.
	elapsed_seconds = 0.0
	### Set spawn_elapsed_seconds to 0.0.
	spawn_elapsed_seconds = 0.0
	### Set countdown_started to not wait_for_first_monster.
	countdown_started = not wait_for_first_monster
	### Set remaining_seconds to current_time_limit.
	remaining_seconds = current_time_limit

	### Set total_enemies_spawned to 0.
	total_enemies_spawned = 0

	### Set final_stars to 0.
	final_stars = 0
	### Set game_over_triggered to false (disabled/no).
	game_over_triggered = false

	### Set battle_running to true (enabled/yes).
	battle_running = true
	### Set battle_finished to false (disabled/no).
	battle_finished = false

	### Run food_drag_controller.set_interactions_enabled(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	food_drag_controller.set_interactions_enabled(true)

	### Repeat the indented block for spawner in floor_spawners. The loop variable changes on each pass.
	for spawner in floor_spawners:

		### Only run the indented branch when is_instance_valid(spawner). Comparisons/and/or below decide eligibility.
		if is_instance_valid(spawner):
			### Run spawner.start_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			spawner.start_spawning()

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Run _debug( "Battle started | Time remaining: " + str(remaining_seconds) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Battle started | Time remaining: "
		+ str(remaining_seconds)
	)


# ==================================================
# GLOBAL SPAWN QUOTA
# ==================================================

### tutorial_spawn_limit_reached: Tutorial spawn limit reached. Follow the statements below for the exact conditions and data changes.
func tutorial_spawn_limit_reached() -> bool:
	### Only run the indented branch when total_enemies_spawned == 0. Comparisons/and/or below decide eligibility.
	if total_enemies_spawned == 0:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable tutorial starts as the node at "../Level1Tutorial" (or null if absent).
	var tutorial := get_node_or_null("../Level1Tutorial")
	### Return tutorial != null and tutorial.call("is_spawn_limit_active") to the caller and stop this function.
	return tutorial != null and tutorial.call("is_spawn_limit_active")


### can_spawn_more_enemies: Checks can spawn more enemies and returns true/false; callers use the result to allow or reject the next action.
func can_spawn_more_enemies() -> bool:

	### Only run the indented branch when not battle_running. Comparisons/and/or below decide eligibility.
	if not battle_running:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when battle_finished or game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_finished or game_over_triggered:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when enable_time_limit and remaining_seconds <= 0.0. Comparisons/and/or below decide eligibility.
	if enable_time_limit and remaining_seconds <= 0.0:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Return total_enemies_spawned < target_monsters to the caller and stop this function.
	return total_enemies_spawned < target_monsters


### get_remaining_spawn_count: Returns remaining spawn count. Follow the statements below for the exact conditions and data changes.
func get_remaining_spawn_count() -> int:

	### Return the larger value from maxi( target_monsters - total_enemies_spawned, 0 ) to the caller and stop this function.
	return maxi(
		target_monsters - total_enemies_spawned,
		0
	)


### try_register_spawn: Try register spawn. Follow the statements below for the exact conditions and data changes.
### Inputs: spawner: Level1EnemySpawner. Callers supply these values; a value after = is the fallback when omitted.
func try_register_spawn(
	spawner: Level1EnemySpawner
) -> bool:

	### Only run the indented branch when not can_spawn_more_enemies(). Comparisons/and/or below decide eligibility.
	if not can_spawn_more_enemies():
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when not is_instance_valid(spawner). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(spawner):
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when not floor_spawners.has(spawner). Comparisons/and/or below decide eligibility.
	if not floor_spawners.has(spawner):
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when not spawner.spawning_enabled. Comparisons/and/or below decide eligibility.
	if not spawner.spawning_enabled:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Increase total_enemies_spawned by 1.
	total_enemies_spawned += 1

	### Run _debug( "Spawned: " + str(total_enemies_spawned) + "/" + str(target_monsters) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Spawned: "
		+ str(total_enemies_spawned)
		+ "/"
		+ str(target_monsters)
	)

	### Only run the indented branch when total_enemies_spawned >= target_monsters. Comparisons/and/or below decide eligibility.
	if total_enemies_spawned >= target_monsters:

		### Run _debug( "Global spawn quota reached." ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_debug(
			"Global spawn quota reached."
		)

		### Run _stop_floor_spawners(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_stop_floor_spawners()

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Return true (enabled/yes) to the caller and stop this function.
	return true


# ==================================================
# BATTLE TIMER
# ==================================================

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:

	### Only run the indented branch when not battle_running. Comparisons/and/or below decide eligibility.
	if not battle_running:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_finished or game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_finished or game_over_triggered:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _waiting_for_tokens. Comparisons/and/or below decide eligibility.
	if _waiting_for_tokens:
		### Stop this function now; no later statements in this call run.
		return

	### Increase spawn_elapsed_seconds by delta.
	spawn_elapsed_seconds += delta
	### Only run the indented branch when not countdown_started. Comparisons/and/or below decide eligibility.
	if not countdown_started:
		### Set countdown_started to not wait_for_first_monster or _first_monster_is_visible().
		countdown_started = not wait_for_first_monster or _first_monster_is_visible()
		### Only run the indented branch when not countdown_started. Comparisons/and/or below decide eligibility.
		if not countdown_started:
			### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_refresh_hud()
			### Stop this function now; no later statements in this call run.
			return
	### Increase elapsed_seconds by delta.
	elapsed_seconds += delta

	### Only run the indented branch when enable_time_limit. Comparisons/and/or below decide eligibility.
	if enable_time_limit:

		### Set remaining_seconds to the larger value from maxf( current_time_limit - elapsed_seconds, 0.0 ).
		remaining_seconds = maxf(
			current_time_limit - elapsed_seconds,
			0.0
		)

		### Only run the indented branch when remaining_seconds <= 0.0. Comparisons/and/or below decide eligibility.
		if remaining_seconds <= 0.0:

			### Run _trigger_game_over(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_trigger_game_over()
			### Stop this function now; no later statements in this call run.
			return

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()


# ==================================================
# SUCCESSFUL FEED
# ==================================================

### _on_monster_fed: Signal/event handler for monster fed. The connection (usually in _ready) decides when this runs.
func _on_monster_fed() -> void:

	### Only run the indented branch when not battle_running. Comparisons/and/or below decide eligibility.
	if not battle_running:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_finished or game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_finished or game_over_triggered:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when enable_time_limit and remaining_seconds <= 0.0. Comparisons/and/or below decide eligibility.
	if enable_time_limit and remaining_seconds <= 0.0:
		### Run _trigger_game_over(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_trigger_game_over()
		### Stop this function now; no later statements in this call run.
		return

	### Increase monsters_fed by 1.
	monsters_fed += 1

	### Run _debug( "Monsters fed: " + str(monsters_fed) + "/" + str(target_monsters) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Monsters fed: "
		+ str(monsters_fed)
		+ "/"
		+ str(target_monsters)
	)

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Only run the indented branch when monsters_fed >= target_monsters. Comparisons/and/or below decide eligibility.
	if monsters_fed >= target_monsters:
		### Only run the indented branch when _token_drops.is_empty() or token_pickup_mode == TokenPickupMode.ON_VICTORY. Comparisons/and/or below decide eligibility.
		if _token_drops.is_empty() or token_pickup_mode == TokenPickupMode.ON_VICTORY:
			### Run _complete_battle(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_complete_battle()
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run _finish_after_token_pickups(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_finish_after_token_pickups()


# ==================================================
# MISSED DROP
# ==================================================

### _on_food_drop_missed: Signal/event handler for food drop missed. The connection (usually in _ready) decides when this runs.
func _on_food_drop_missed() -> void:

	### Only run the indented branch when not battle_running. Comparisons/and/or below decide eligibility.
	if not battle_running:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when battle_finished or game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_finished or game_over_triggered:
		### Stop this function now; no later statements in this call run.
		return

	### Increase missed_drops by 1.
	missed_drops += 1

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()


# ==================================================
# ACCURACY
# ==================================================

### get_accuracy_percent: Returns accuracy percent. Follow the statements below for the exact conditions and data changes.
func get_accuracy_percent() -> float:

	### Local variable total_attempts starts as ( monsters_fed + missed_drops ).
	var total_attempts: int = (
		monsters_fed + missed_drops
	)

	### Only run the indented branch when total_attempts <= 0. Comparisons/and/or below decide eligibility.
	if total_attempts <= 0:
		### Return 100.0 to the caller and stop this function.
		return 100.0

	### Return ( float(monsters_fed) / float(total_attempts) ) * 100.0 to the caller and stop this function.
	return (
		float(monsters_fed)
		/ float(total_attempts)
	) * 100.0


# ==================================================
# STAR CALCULATION
# ==================================================

### calculate_final_stars: Calculates final stars. Follow the statements below for the exact conditions and data changes.
func calculate_final_stars() -> int:

	### Local variable accuracy starts as get_accuracy_percent().
	var accuracy: float = get_accuracy_percent()

	### Only run the indented branch when ( elapsed_seconds <= three_star_time_limit and accuracy >= three_star_accuracy_percent ). Comparisons/and/or below decide eligibility.
	if (
		elapsed_seconds <= three_star_time_limit
		and accuracy >= three_star_accuracy_percent
	):
		### Return 3 to the caller and stop this function.
		return 3

	### Only run the indented branch when ( elapsed_seconds <= two_star_time_limit and accuracy >= two_star_accuracy_percent ). Comparisons/and/or below decide eligibility.
	if (
		elapsed_seconds <= two_star_time_limit
		and accuracy >= two_star_accuracy_percent
	):
		### Return 2 to the caller and stop this function.
		return 2

	### Return 1 to the caller and stop this function.
	return 1


# ==================================================
# VICTORY
# ==================================================

### _complete_battle: Complete battle. Follow the statements below for the exact conditions and data changes.
func _complete_battle() -> void:

	### Only run the indented branch when battle_finished or game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_finished or game_over_triggered:
		### Stop this function now; no later statements in this call run.
		return

	### Confirmed victory: play Win once before rewards and the result-screen transition.
	### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
	### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
	var game_audio := get_node_or_null("/root/GameAudio")
	### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
	if game_audio:
		### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_win")
		game_audio.call("play_win")

	### Set battle_finished to true (enabled/yes).
	battle_finished = true
	### Set battle_running to false (disabled/no).
	battle_running = false

	### Only run the indented branch when token_pickup_mode == TokenPickupMode.ON_VICTORY. Comparisons/and/or below decide eligibility.
	if token_pickup_mode == TokenPickupMode.ON_VICTORY:
		### Repeat the indented block for reward: StringName in _token_drops.values(). The loop variable changes on each pass.
		for reward: StringName in _token_drops.values():
			### Add an item to the end of this ordered list. _pending_tokens.append(reward)
			_pending_tokens.append(reward)
	### Local variable dropped_coins starts as PICKUP.gold_total(_pending_tokens).
	var dropped_coins := PICKUP.gold_total(_pending_tokens)
	### Local variable token_rewards starts as TOKEN_UNLOCKS.commit_victory(_pending_tokens).
	var token_rewards := TOKEN_UNLOCKS.commit_victory(_pending_tokens)
	### Empty this list/dictionary before rebuilding it. _pending_tokens.clear()
	_pending_tokens.clear()
	### Run _clear_token_drops(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_clear_token_drops()
	### Only run the indented branch when open_victory_screen. Comparisons/and/or below decide eligibility.
	if open_victory_screen:
		### Store runtime metadata on this object for another callback/system to read. ProgressManager.set_meta(TOKEN_UNLOCKS.REWARD_META, token_rewards)
		ProgressManager.set_meta(TOKEN_UNLOCKS.REWARD_META, token_rewards)

	### Set final_stars to calculate_final_stars().
	final_stars = calculate_final_stars()
	### Local variable coin_error starts as SHOP_STATE.award_victory(self, victory_coin_reward + dropped_coins).
	var coin_error := SHOP_STATE.award_victory(self, victory_coin_reward + dropped_coins)
	### Only run the indented branch when coin_error != OK. Comparisons/and/or below decide eligibility.
	if coin_error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Shop] Victory coins could not be saved: " + error_string(coin_error)). This message alone does not change gameplay.
		push_error("[Shop] Victory coins could not be saved: " + error_string(coin_error))


	### Only run the indented branch when is_instance_valid(food_drag_controller). Comparisons/and/or below decide eligibility.
	if is_instance_valid(food_drag_controller):

		### Run food_drag_controller.set_interactions_enabled( false ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		food_drag_controller.set_interactions_enabled(
			false
		)

	### Run _stop_floor_spawners(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_floor_spawners()

	### Set get_parent().process_mode to ( Node.PROCESS_MODE_DISABLED ).
	get_parent().process_mode = (
		Node.PROCESS_MODE_DISABLED
	)

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Local variable accuracy starts as get_accuracy_percent().
	var accuracy: float = get_accuracy_percent()

	### Run _debug("================================="). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("=================================")
	### Run _debug("LEVEL 1 COMPLETED"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("LEVEL 1 COMPLETED")
	### Run _debug( "Monsters spawned: " + str(total_enemies_spawned) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Monsters spawned: "
		+ str(total_enemies_spawned)
	)
	### Run _debug( "Monsters fed: " + str(monsters_fed) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Monsters fed: "
		+ str(monsters_fed)
	)
	### Run _debug( "Time: " + str(snappedf(elapsed_seconds, 0.1)) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Time: "
		+ str(snappedf(elapsed_seconds, 0.1))
	)
	### Run _debug( "Accuracy: " + str(snappedf(accuracy, 0.1)) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Accuracy: "
		+ str(snappedf(accuracy, 0.1))
	)
	### Run _debug("Stars: " + str(final_stars)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Stars: " + str(final_stars))
	### Run _debug("================================="). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("=================================")

	### Only run the indented branch when open_victory_screen or save_progress_on_victory. Comparisons/and/or below decide eligibility.
	if open_victory_screen or save_progress_on_victory:

		### Set ProgressManager.current_run_stars to final_stars.
		ProgressManager.current_run_stars = final_stars
		### Set ProgressManager.last_completed_level_id to LEVEL_ID.
		ProgressManager.last_completed_level_id = LEVEL_ID

	### Only run the indented branch when save_progress_on_victory. Comparisons/and/or below decide eligibility.
	if save_progress_on_victory:

		### Run ProgressManager.save_level_stars( difficulty, LEVEL_ID, final_stars ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		ProgressManager.save_level_stars(
			difficulty,
			LEVEL_ID,
			final_stars
		)

	### Broadcast this event to connected listeners: battle_completed.emit( final_stars, monsters_fed, elapsed_seconds, accuracy ). Listeners may update UI, count progress or finish the run.
	battle_completed.emit(
		final_stars,
		monsters_fed,
		elapsed_seconds,
		accuracy
	)

	### Only run the indented branch when open_victory_screen. Comparisons/and/or below decide eligibility.
	if open_victory_screen:

		### Schedule call_deferred("_open_victory_screen") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
		call_deferred("_open_victory_screen")


# ==================================================
# GAME OVER
# ==================================================

### _trigger_game_over: Trigger game over. Follow the statements below for the exact conditions and data changes.
func _trigger_game_over() -> void:

	### Only run the indented branch when battle_finished or game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_finished or game_over_triggered:
		### Stop this function now; no later statements in this call run.
		return

	### Confirmed loss: play Lose once before opening the game-over screen.
	### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
	### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
	var game_audio := get_node_or_null("/root/GameAudio")
	### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
	if game_audio:
		### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_lose")
		game_audio.call("play_lose")

	### Empty this list/dictionary before rebuilding it. _pending_tokens.clear()
	_pending_tokens.clear()
	### Run _clear_token_drops(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_clear_token_drops()
	### Set game_over_triggered to true (enabled/yes).
	game_over_triggered = true

	### Set battle_running to false (disabled/no).
	battle_running = false
	### Set battle_finished to true (enabled/yes).
	battle_finished = true

	### Set final_stars to 0.
	final_stars = 0

	### Set remaining_seconds to 0.0.
	remaining_seconds = 0.0

	### Only run the indented branch when is_instance_valid(food_drag_controller). Comparisons/and/or below decide eligibility.
	if is_instance_valid(food_drag_controller):

		### Run food_drag_controller.set_interactions_enabled( false ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		food_drag_controller.set_interactions_enabled(
			false
		)

	### Run _stop_floor_spawners(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_floor_spawners()

	### Run _refresh_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_hud()

	### Local variable accuracy starts as get_accuracy_percent().
	var accuracy: float = get_accuracy_percent()

	### Run _debug("================================="). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("=================================")
	### Run _debug("LEVEL 1 GAME OVER"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("LEVEL 1 GAME OVER")
	### Run _debug("Reason: Time limit reached"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Reason: Time limit reached")
	### Run _debug( "Monsters fed: " + str(monsters_fed) + "/" + str(target_monsters) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Monsters fed: "
		+ str(monsters_fed)
		+ "/"
		+ str(target_monsters)
	)
	### Run _debug( "Total spawned: " + str(total_enemies_spawned) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug(
		"Total spawned: "
		+ str(total_enemies_spawned)
	)
	### Run _debug("Stars: 0"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("Stars: 0")
	### Run _debug("================================="). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_debug("=================================")

	# Stop the gameplay scene but let this controller
	# and its Game Over UI continue processing.
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS

	### Set get_parent().process_mode to ( Node.PROCESS_MODE_DISABLED ).
	get_parent().process_mode = (
		Node.PROCESS_MODE_DISABLED
	)

	### Broadcast this event to connected listeners: battle_game_over.emit( monsters_fed, elapsed_seconds, accuracy ). Listeners may update UI, count progress or finish the run.
	battle_game_over.emit(
		monsters_fed,
		elapsed_seconds,
		accuracy
	)

	### Only run the indented branch when custom_game_over_scene != null. Comparisons/and/or below decide eligibility.
	if custom_game_over_scene != null:

		### Schedule call_deferred( "_open_custom_game_over_scene" ) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
		call_deferred(
			"_open_custom_game_over_scene"
		)

	### Otherwise, try this condition: show_game_over_overlay. Comparisons/and/or below decide eligibility.
	elif show_game_over_overlay:

		### Schedule call_deferred( "_show_game_over_overlay" ) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
		call_deferred(
			"_show_game_over_overlay"
		)


# ==================================================
# STOP FLOOR SPAWNERS
# ==================================================

### _stop_floor_spawners: Stops floor spawners. Follow the statements below for the exact conditions and data changes.
func _stop_floor_spawners() -> void:

	### Repeat the indented block for spawner in floor_spawners. The loop variable changes on each pass.
	for spawner in floor_spawners:

		### Only run the indented branch when not is_instance_valid(spawner). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(spawner):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Run spawner.stop_spawning(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		spawner.stop_spawning()


# ==================================================
# OPEN VICTORY SCREEN
# ==================================================

### _open_victory_screen: Opens victory screen. Follow the statements below for the exact conditions and data changes.
func _open_victory_screen() -> void:

	### Only run the indented branch when not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return

	### Local variable error starts as ( get_tree().change_scene_to_file( VICTORY_SCREEN_PATH ) ).
	preload("res://Shared/scripts/ui/victory_screen.gd").capture_battle_backdrop(get_viewport())
	var error: Error = (
		get_tree().change_scene_to_file(
			VICTORY_SCREEN_PATH
		)
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Victory scene failed: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Victory scene failed: "
			+ str(error)
		)


# ==================================================
# OPEN CUSTOM GAME OVER SCENE
# ==================================================

### _open_custom_game_over_scene: Opens custom game over scene. Follow the statements below for the exact conditions and data changes.
func _open_custom_game_over_scene() -> void:

	### Only run the indented branch when not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when custom_game_over_scene == null. Comparisons/and/or below decide eligibility.
	if custom_game_over_scene == null:
		### Run _show_game_over_overlay(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_game_over_overlay()
		### Stop this function now; no later statements in this call run.
		return

	### Local variable error starts as ( get_tree().change_scene_to_packed( custom_game_over_scene ) ).
	var error: Error = (
		get_tree().change_scene_to_packed(
			custom_game_over_scene
		)
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Game Over scene failed: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Game Over scene failed: "
			+ str(error)
		)

		### Run _show_game_over_overlay(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_game_over_overlay()


# ==================================================
# BUILT-IN GAME OVER OVERLAY
# ==================================================

### _show_game_over_overlay: Displays game over overlay. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _show_game_over_overlay() -> void:
	if not is_inside_tree() or is_instance_valid(game_over_layer):
		return
	### Keep the battle as the current scene so the shared RETRY button reloads Level 1, not the game-over screen.
	var layer := CanvasLayer.new()
	layer.name = "Level1GameOver"
	layer.layer = 100
	### The battle is disabled after defeat; this layer must keep its buttons responsive.
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	game_over_layer = layer
	add_child(layer)
	### Edit the title artwork, message and button layout in Shared/scenes/ui/game_over.tscn; its script handles RETRY and MAP.
	var screen := GAME_OVER_OVERLAY.instantiate()
	layer.add_child(screen)

### Restart Level 1 after a retry request.
func _retry_level() -> void:

	### Only run the indented branch when not is_inside_tree(). Comparisons/and/or below decide eligibility.
	if not is_inside_tree():
		### Stop this function now; no later statements in this call run.
		return

	### Local variable error starts as ( get_tree().reload_current_scene() ).
	var error: Error = (
		get_tree().reload_current_scene()
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Retry failed: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Retry failed: "
			+ str(error)
		)


# ==================================================
# RETURN TO MAIN MENU
# ==================================================

### _return_to_main_menu: Returns to main menu. Follow the statements below for the exact conditions and data changes.
func _return_to_main_menu() -> void:

	### Only run the indented branch when main_menu_scene_path.is_empty(). Comparisons/and/or below decide eligibility.
	if main_menu_scene_path.is_empty():
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not ResourceLoader.exists( main_menu_scene_path ). Comparisons/and/or below decide eligibility.
	if not ResourceLoader.exists(
		main_menu_scene_path
	):

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Main Menu scene not found: " + main_menu_scene_path ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Main Menu scene not found: "
			+ main_menu_scene_path
		)
		### Stop this function now; no later statements in this call run.
		return

	### Local variable error starts as ( get_tree().change_scene_to_file( main_menu_scene_path ) ).
	var error: Error = (
		get_tree().change_scene_to_file(
			main_menu_scene_path
		)
	)

	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:

		### Write this diagnostic message to Godot Output/Debugger: push_error( "[Level1Battle] Main Menu failed: " + str(error) ). This message alone does not change gameplay.
		push_error(
			"[Level1Battle] Main Menu failed: "
			+ str(error)
		)


# ==================================================
# HUD
# ==================================================

### _create_hud: Creates or obtains hud. Follow the statements below for the exact conditions and data changes.
func _create_hud() -> void:
	### Set hud_label to the scene node $Level1ScoreHUD/Center/Panel/ScoreLabel (% uses a scene-unique name; $ uses a node path).
	hud_label = $Level1ScoreHUD/Center/Panel/ScoreLabel
	### Show this CanvasItem again. $Level1ScoreHUD.show()
	$Level1ScoreHUD.show()

### _refresh_hud: Refreshes hud. Follow the statements below for the exact conditions and data changes.
func _refresh_hud() -> void:

	### Only run the indented branch when not is_instance_valid(hud_label). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(hud_label):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable minutes starts as 0.
	var minutes: int = 0
	### Local variable seconds starts as 0.
	var seconds: int = 0

	### Only run the indented branch when enable_time_limit. Comparisons/and/or below decide eligibility.
	if enable_time_limit:

		# Ceil prevents displaying 00:00 early.
		### Local variable time_left starts as the larger value from maxi( ceili(remaining_seconds), 0 ).
		var time_left: int = maxi(
			ceili(remaining_seconds),
			0
		)

		### Set minutes to floori(time_left / 60.0).
		minutes = floori(time_left / 60.0)
		### Set seconds to time_left % 60.
		seconds = time_left % 60

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:

		### Local variable elapsed starts as the larger value from maxi( int(elapsed_seconds), 0 ).
		var elapsed: int = maxi(
			int(elapsed_seconds),
			0
		)

		### Set minutes to floori(elapsed / 60.0).
		minutes = floori(elapsed / 60.0)
		### Set seconds to elapsed % 60.
		seconds = elapsed % 60

	### Local variable time_caption starts as ( "Time left" if enable_time_limit else "Time" ); choose the first value when the condition is true, otherwise the second.
	var time_caption: String = (
		"Time left" if enable_time_limit else "Time"
	)
	### Keep the existing countdown/elapsed calculation; only compose more visible information.
	var hud_text: String = "%s  %02d:%02d" % [time_caption, minutes, seconds]
	if show_detailed_hud:
		### Show only progress and time. Accuracy remains active for scoring but is not depicted during gameplay.
		hud_text = ("Monsters fed  %d / %d     •     Spawned  %d / %d\n%s  %02d:%02d"
			% [monsters_fed, target_monsters, total_enemies_spawned, target_monsters,
				time_caption, minutes, seconds])


	### Only run the indented branch when hud_label.text != hud_text. Comparisons/and/or below decide eligibility.
	if hud_label.text != hud_text:
		### Set hud_label.text to hud_text.
		hud_label.text = hud_text


# ==================================================
# DEBUG
# ==================================================

### _debug: Logs . Follow the statements below for the exact conditions and data changes.
### Inputs: message: String. Callers supply these values; a value after = is the fallback when omitted.
func _debug(message: String) -> void:

	### Only run the indented branch when show_debug_messages. Comparisons/and/or below decide eligibility.
	if show_debug_messages:

		### Write this diagnostic message to Godot Output/Debugger: print( "[Level1Battle] ", message ). This message alone does not change gameplay.
		print(
			"[Level1Battle] ",
			message
		)


### _on_monster_appeared: Starts the combat countdown on the first visible monster; later appearances must not reset the timer.
### Inputs: _monster: Level1EnemyRoaming. Callers supply these values; a value after = is the fallback when omitted.
func _on_monster_appeared(_monster: Level1EnemyRoaming) -> void:
	### Only run the indented branch when battle_running and not battle_finished and not game_over_triggered. Comparisons/and/or below decide eligibility.
	if battle_running and not battle_finished and not game_over_triggered:
		### Local variable visible_sprite starts as _monster.get_node_or_null(_monster.sprite_path) as CanvasItem.
		var visible_sprite := _monster.get_node_or_null(_monster.sprite_path) as CanvasItem
		### Only run the indented branch when visible_sprite != null and visible_sprite.is_visible_in_tree(). Comparisons/and/or below decide eligibility.
		if visible_sprite != null and visible_sprite.is_visible_in_tree():
			### Set countdown_started to true (enabled/yes).
			countdown_started = true


### _first_monster_is_visible: Checks existing actors for an actual visible monster; a still-walking student does not start the countdown.
func _first_monster_is_visible() -> bool:
	### Local variable enemies starts as the node at enemies_root_path (or null if absent).
	var enemies := get_node_or_null(enemies_root_path)
	### Only run the indented branch when enemies == null. Comparisons/and/or below decide eligibility.
	if enemies == null:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Repeat the indented block for actor in enemies.get_children(). The loop variable changes on each pass.
	for actor in enemies.get_children():
		### Only run the indented branch when actor is Level1EnemyRoaming and not actor.is_queued_for_deletion() and actor.character_state == Level1EnemyRoaming.CharacterState.MONSTER. Comparisons/and/or below decide eligibility.
		if actor is Level1EnemyRoaming and not actor.is_queued_for_deletion() and actor.character_state == Level1EnemyRoaming.CharacterState.MONSTER:
			### Local variable visible_sprite starts as actor.get_node_or_null(actor.sprite_path) as CanvasItem.
			var visible_sprite := actor.get_node_or_null(actor.sprite_path) as CanvasItem
			### Only run the indented branch when visible_sprite != null and visible_sprite.is_visible_in_tree(). Comparisons/and/or below decide eligibility.
			if visible_sprite != null and visible_sprite.is_visible_in_tree():
				### Return true (enabled/yes) to the caller and stop this function.
				return true
	### Return false (disabled/no) to the caller and stop this function.
	return false
