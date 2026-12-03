### SCRIPT PURPOSE: Coordinates Level 3 difficulty, child spawning, feeding/cures, playing groups, overlap avoidance, rewards and results.
### HOW TO EDIT: Select the battle root for separate Easy/Normal/Hard caps, food spawn intervals, nutrition rates and cure goals. Spacing/group options control cured-child placement. Runtime variables without difficulty prefixes are loaded from the selected group.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

# ==================================================
# FOOD HEROES - LEVEL 3 NUTRITION RESCUE
# GODOT 4.7.1
#
# COMPLETE NEW LEVEL 3 GAMEPLAY
#
# - No main character
# - No attacks or projectiles
# - Click monsters to view GO/GLOW/GROW
# - Drag food from conveyor onto monsters
# - Bars lock permanently at 100
# - Cure 5 monsters to win
# - 3 uncured escapes = Game Over
#
# Progress saved under scene3_level_3 only.
# ==================================================

### Constant SHOP_STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP_STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### Constant TOKEN_UNLOCKS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_UNLOCKS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Constant LEVEL_ID = "scene3_level_3". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_ID: String = "scene3_level_3"

### Constant VICTORY_SCENE = ( "res://Shared/scenes/victory/victory_screen.tscn" ). Used as a shared fixed value; change its definition rather than assigning it later.
const VICTORY_SCENE: String = (
	"res://Shared/scenes/victory/victory_screen.tscn"
)

### Constant GAME_OVER_SCENE = the resource loaded from "res://Shared/scenes/ui/game_over.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const GAME_OVER_SCENE := preload("res://Shared/scenes/ui/game_over.tscn")


# ==================================================
# INSPECTOR - MONSTER SPAWNING
# ==================================================

### Inspector heading @export_group("Shop Rewards"). This organizes fields; it does not change their values or gameplay.
@export_group("Shop Rewards")
### victory_coin_reward: Coin amount granted for winning this level, separate from collected gold pickups.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 1000000, 1) var victory_coin_reward: int = 100

### Inspector heading @export_group("Level 3 - Monster Spawning"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Monster Spawning")

### Inspector heading @export_group("Child Scene Variants"). This organizes fields; it does not change their values or gameplay.
@export_group("Child Scene Variants")
### sick_male_scenes: Scene template(s) for sick male scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sick_male_scenes: Array[PackedScene] = []
### sick_female_scenes: Scene template(s) for sick female scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sick_female_scenes: Array[PackedScene] = []
### healthy_male_scenes: Scene template(s) for healthy male scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var healthy_male_scenes: Array[PackedScene] = []
### healthy_female_scenes: Scene template(s) for healthy female scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var healthy_female_scenes: Array[PackedScene] = []
### Inspector heading @export_group("Child Appearance"). This organizes fields; it does not change their values or gameplay.
@export_group("Child Appearance")
### child_sprite_height: Target visible child height in pixels, also used for supported playing groups.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(24.0, 160.0, 1.0, "suffix:px") var child_sprite_height: float = 64.0

### Inspector heading @export_group("Cured Child Spacing"). This organizes fields; it does not change their values or gameplay.
@export_group("Cured Child Spacing")
## Visible space left between a newly cured child and nearby children.
### cured_child_clearance: Extra clear space around cured-child sprite bounds when finding a non-overlapping position.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 40.0, 1.0, "suffix:px") var cured_child_clearance: float = 6.0

### Runtime state _child_sprite_bounds_cache starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _child_sprite_bounds_cache: Dictionary = {}

### Inspector heading @export_group("Playing Child Groups"). This organizes fields; it does not change their values or gameplay.
@export_group("Playing Child Groups")
### enable_playing_groups: Toggle enable playing groups. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_playing_groups: bool = true
### playing_group_radius: Maximum nearby search distance for eligible uncombined children forming a playing group.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 400.0, 1.0, "or_greater", "suffix:px") var playing_group_radius: float = 100.0
### two_boys_playing_scenes: Scene template(s) for two boys playing scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var two_boys_playing_scenes: Array[PackedScene] = [preload("res://Level3/scenes/child playing/2 boys playing/east.tscn"), preload("res://Level3/scenes/child playing/2 boys playing/west.tscn")]
### two_boys_one_girl_playing_scenes: Scene template(s) for two boys one girl playing scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var two_boys_one_girl_playing_scenes: Array[PackedScene] = [preload("res://Level3/scenes/child playing/2 boys 1 girl playing/south.tscn"), preload("res://Level3/scenes/child playing/2 boys 1 girl playing/southeast.tscn"), preload("res://Level3/scenes/child playing/2 boys 1 girl playing/west.tscn")]

### Inspector heading @export_group("Sick Child Spawning"). This organizes fields; it does not change their values or gameplay.
@export_group("Sick Child Spawning")

## Runtime cap loaded from the selected difficulty below.
### Runtime state maximum_active_monsters starts as 5. A normal var is not an Inspector setting; functions below update it during play.
var maximum_active_monsters: int = 5

### Runtime state spawn_interval starts as 5.0. A normal var is not an Inspector setting; functions below update it during play.
var spawn_interval: float = 5.0

### spawn_immediately: Attempt an initial spawn without waiting the usual interval, while still obeying eligibility/cap rules.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var spawn_immediately: bool = true


# ==================================================
# INSPECTOR - WIN AND LOSE RULES
# ==================================================

### Inspector heading @export_group("Level 3 - Victory and Game Over"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Victory and Game Over")

### Runtime state required_cures starts as 5. A normal var is not an Inspector setting; functions below update it during play.
var required_cures: int = 5

### Runtime state maximum_escapes starts as 3. A normal var is not an Inspector setting; functions below update it during play.
var maximum_escapes: int = 3


# ==================================================
# INSPECTOR - FOOD FEEDING
# ==================================================

### Inspector heading @export_group("Level 3 - Food Feeding"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 3 - Food Feeding")

### feeding_distance: Radius used to search for a Level 3 feeding target near the drop position.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(10.0, 120.0, 1.0)
var feeding_distance: float = 55.0

# A food containing multiple categories restores
# the lowest unfinished category it provides.
### allow_multicategory_food: Toggle allow multicategory food. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var allow_multicategory_food: bool = true


# ==================================================
# INSPECTOR - DIFFICULTY
# ==================================================

### Inspector heading @export_group("Easy Settings", "easy_"). This organizes fields; it does not change their values or gameplay.
@export_group("Easy Settings", "easy_")
## Maximum sick children at once, further limited by remaining cures and available patrols.
### easy_maximum_active_sick_children: Easy maximum simultaneous sick children; remaining cures and tutorial limits can reduce actual count.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1,"or_greater") var easy_maximum_active_sick_children: int = 5
### easy_food_energy_given: Easy nutrition restored by feeding an eligible category.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,100.0,0.1) var easy_food_energy_given: float = 25.0
## Seconds between food spawns. Lower values spawn foods faster.
### easy_minimum_food_spawn_interval: Easy minimum food spawn interval in seconds; smaller intervals spawn foods faster, subject to the food cap.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1,"or_greater","suffix:s") var easy_minimum_food_spawn_interval: float = 1.0
### easy_maximum_food_spawn_interval: Easy maximum food spawn interval in seconds; smaller intervals spawn foods faster, subject to the food cap.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1,"or_greater","suffix:s") var easy_maximum_food_spawn_interval: float = 3.0
### easy_monster_spawn_interval: Easy wait between child spawn attempts in seconds, subject to cap/available markers.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1) var easy_monster_spawn_interval: float = 5.0
### easy_monsters_to_cure: Easy successful cures required for victory.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1) var easy_monsters_to_cure: int = 5
### easy_maximum_escapes: Easy number of children leaving that triggers game over.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1) var easy_maximum_escapes: int = 6
### easy_three_star_escape_limit: Easy maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var easy_three_star_escape_limit: int = 0
### easy_two_star_escape_limit: Easy maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var easy_two_star_escape_limit: int = 3
### easy_one_star_escape_limit: Easy maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var easy_one_star_escape_limit: int = 5
### easy_monster_movement_speed: Easy child movement speed in pixels per second.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,300.0,1.0) var easy_monster_movement_speed: float = 24.0
### easy_nutrition_depletion_rate: Easy nutrition points lost per second; higher values drain unlocked bars faster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,20.0,0.1) var easy_nutrition_depletion_rate: float = 0.7

### Inspector heading @export_group("Normal Settings", "normal_"). This organizes fields; it does not change their values or gameplay.
@export_group("Normal Settings", "normal_")
## Maximum sick children at once, further limited by remaining cures and available patrols.
### normal_maximum_active_sick_children: Normal maximum simultaneous sick children; remaining cures and tutorial limits can reduce actual count.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1,"or_greater") var normal_maximum_active_sick_children: int = 5
### normal_food_energy_given: Normal nutrition restored by feeding an eligible category.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,100.0,0.1) var normal_food_energy_given: float = 25.0
## Seconds between food spawns. Lower values spawn foods faster.
### normal_minimum_food_spawn_interval: Normal minimum food spawn interval in seconds; smaller intervals spawn foods faster, subject to the food cap.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1,"or_greater","suffix:s") var normal_minimum_food_spawn_interval: float = 1.0
### normal_maximum_food_spawn_interval: Normal maximum food spawn interval in seconds; smaller intervals spawn foods faster, subject to the food cap.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1,"or_greater","suffix:s") var normal_maximum_food_spawn_interval: float = 3.0
### normal_monster_spawn_interval: Normal wait between child spawn attempts in seconds, subject to cap/available markers.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1) var normal_monster_spawn_interval: float = 5.0
### normal_monsters_to_cure: Normal successful cures required for victory.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1) var normal_monsters_to_cure: int = 5
### normal_maximum_escapes: Normal number of children leaving that triggers game over.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1) var normal_maximum_escapes: int = 3
### normal_three_star_escape_limit: Normal maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var normal_three_star_escape_limit: int = 0
### normal_two_star_escape_limit: Normal maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var normal_two_star_escape_limit: int = 1
### normal_one_star_escape_limit: Normal maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var normal_one_star_escape_limit: int = 2
### normal_monster_movement_speed: Normal child movement speed in pixels per second.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,300.0,1.0) var normal_monster_movement_speed: float = 30.0
### normal_nutrition_depletion_rate: Normal nutrition points lost per second; higher values drain unlocked bars faster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,20.0,0.1) var normal_nutrition_depletion_rate: float = 1.0

### Inspector heading @export_group("Hard Settings", "hard_"). This organizes fields; it does not change their values or gameplay.
@export_group("Hard Settings", "hard_")
## Maximum sick children at once, further limited by remaining cures and available patrols.
### hard_maximum_active_sick_children: Hard maximum simultaneous sick children; remaining cures and tutorial limits can reduce actual count.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1,"or_greater") var hard_maximum_active_sick_children: int = 5
### hard_food_energy_given: Hard nutrition restored by feeding an eligible category.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,100.0,0.1) var hard_food_energy_given: float = 25.0
## Seconds between food spawns. Lower values spawn foods faster.
### hard_minimum_food_spawn_interval: Hard minimum food spawn interval in seconds; smaller intervals spawn foods faster, subject to the food cap.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1,"or_greater","suffix:s") var hard_minimum_food_spawn_interval: float = 1.0
### hard_maximum_food_spawn_interval: Hard maximum food spawn interval in seconds; smaller intervals spawn foods faster, subject to the food cap.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1,"or_greater","suffix:s") var hard_maximum_food_spawn_interval: float = 3.0
### hard_monster_spawn_interval: Hard wait between child spawn attempts in seconds, subject to cap/available markers.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1,60.0,0.1) var hard_monster_spawn_interval: float = 5.0
### hard_monsters_to_cure: Hard successful cures required for victory.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1) var hard_monsters_to_cure: int = 5
### hard_maximum_escapes: Hard number of children leaving that triggers game over.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,50,1) var hard_maximum_escapes: int = 3
### hard_three_star_escape_limit: Hard maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var hard_three_star_escape_limit: int = 0
### hard_two_star_escape_limit: Hard maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var hard_two_star_escape_limit: int = 1
### hard_one_star_escape_limit: Hard maximum Leave count eligible for this star rating; see calculate_stars_for_escapes for priority.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0,49,1) var hard_one_star_escape_limit: int = 2
### hard_monster_movement_speed: Hard child movement speed in pixels per second.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,300.0,1.0) var hard_monster_movement_speed: float = 39.0
### hard_nutrition_depletion_rate: Hard nutrition points lost per second; higher values drain unlocked bars faster.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,20.0,0.1) var hard_nutrition_depletion_rate: float = 1.3

### Inspector heading @export_group(""). This organizes fields; it does not change their values or gameplay.
@export_group("")
### Runtime state applied_difficulty_settings starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var applied_difficulty_settings: Dictionary = {}

### Runtime state food_energy_given starts as 25.0. A normal var is not an Inspector setting; functions below update it during play.
var food_energy_given: float = 25.0
### Runtime state monster_movement_speed starts as 30.0. A normal var is not an Inspector setting; functions below update it during play.
var monster_movement_speed: float = 30.0
### Runtime state nutrition_depletion_rate starts as 1.0. A normal var is not an Inspector setting; functions below update it during play.
var nutrition_depletion_rate: float = 1.0
### Runtime state three_star_escape_limit starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var three_star_escape_limit: int = 0
### Runtime state two_star_escape_limit starts as 1. A normal var is not an Inspector setting; functions below update it during play.
var two_star_escape_limit: int = 1
### Runtime state one_star_escape_limit starts as 2. A normal var is not an Inspector setting; functions below update it during play.
var one_star_escape_limit: int = 2
### Runtime state run_difficulty starts as "easy". A normal var is not an Inspector setting; functions below update it during play.
var run_difficulty: String = "easy"


# ==================================================
# SCENE REFERENCES
# ==================================================

### Wait until this node is ready, then store monster_container = ( $MonsterContainer ). Keep the node path/name valid if you rename scene children.
@onready var monster_container: Node2D = (
	$MonsterContainer
)

### Wait until this node is ready, then store healthy_spawner = the scene node $HealthyChildSpawner (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var healthy_spawner: Node2D = $HealthyChildSpawner
### Wait until this node is ready, then store sick_spawner = the scene node $SickChildSpawner (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var sick_spawner: Node2D = $SickChildSpawner
### Wait until this node is ready, then store token_drops = the scene node $CodexTokenDrops (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var token_drops = $CodexTokenDrops
### Wait until this node is ready, then store healthy_children = the scene node $HealthyChildren (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var healthy_children: Node2D = $HealthyChildren

### Wait until this node is ready, then store escape_zone = ( $EscapeZone ). Keep the node path/name valid if you rename scene children.
@onready var escape_zone: Area2D = (
	$EscapeZone
)

### Wait until this node is ready, then store food_items = ( $FoodItems ). Keep the node path/name valid if you rename scene children.
@onready var food_items: Node2D = (
	$FoodItems
)


# ==================================================
# GAME STATE
# ==================================================

### Runtime state cured_count starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var cured_count: int = 0
### Runtime state escaped_count starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var escaped_count: int = 0

### Runtime state battle_finished starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var battle_finished: bool = false
### Runtime state spawn_clock starts as 0.0. A normal var is not an Inspector setting; functions below update it during play.
var spawn_clock: float = 0.0
### Runtime state _tutorial_monster_spawned starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var _tutorial_monster_spawned := false

### Runtime state active_monsters starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var active_monsters: Array[Level3NutritionMonster] = []
### Runtime state selected_healthy_student is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var selected_healthy_student: Node2D
### Runtime state selected_monster starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var selected_monster: Level3NutritionMonster = null

### Runtime state dragged_food starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var dragged_food: FoodData = null
### Runtime state food_original_position starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var food_original_position: Vector2 = Vector2.ZERO
### Runtime state conveyor starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var conveyor: Node = null


# ==================================================
# UI REFERENCES
# ==================================================

### Runtime state hud_layer is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var hud_layer: CanvasLayer

### Runtime state counter_label is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var counter_label: Label
### Runtime state selected_label is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var selected_label: Label

### Runtime state nutrition_panel is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var nutrition_panel: Control
### Runtime state liquid_ui is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var liquid_ui: CanvasLayer



# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:

	### Run _load_difficulty_settings(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_load_difficulty_settings()

	### Repeat the indented block for variants in [sick_male_scenes, sick_female_scenes, healthy_male_scenes, healthy_female_scenes]. The loop variable changes on each pass.
	for variants in [sick_male_scenes, sick_female_scenes, healthy_male_scenes, healthy_female_scenes]:
		### Only run the indented branch when _available_variants(variants).is_empty(). Comparisons/and/or below decide eligibility.
		if _available_variants(variants).is_empty():
			### Write this diagnostic message to Godot Output/Debugger: push_error("[Level3] Assign at least one scene to each child variant list."). This message alone does not change gameplay.
			push_error("[Level3] Assign at least one scene to each child variant list.")
			### Set battle_finished to true (enabled/yes).
			battle_finished = true
			### Enable/disable the corresponding per-frame, physics or input callback: set_process(false)
			set_process(false)
			### Enable/disable the corresponding per-frame, physics or input callback: set_process_input(false)
			set_process_input(false)
			### Stop this function now; no later statements in this call run.
			return

	### Repeat the indented block for child in healthy_spawner.get_children(). The loop variable changes on each pass.
	for child in healthy_spawner.get_children():
		### Local variable marker starts as child as Marker2D.
		var marker := child as Marker2D
		### Only run the indented branch when marker != null. Comparisons/and/or below decide eligibility.
		if marker != null:
			### Local variable scene starts as _pick_child_scene(healthy_female_scenes if randf() < 0.5 else healthy_male_scenes); choose the first value when the condition is true, otherwise the second.
			var scene := _pick_child_scene(healthy_female_scenes if randf() < 0.5 else healthy_male_scenes)
			### Run _spawn_healthy_child(scene, marker.global_position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_spawn_healthy_child(scene, marker.global_position)

	# Use the existing conveyor group if available.
	### Set conveyor to get_tree().get_first_node_in_group( "conveyor" ).
	conveyor = get_tree().get_first_node_in_group(
		"conveyor"
	)

	### Run _create_hud(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_create_hud()

	### Only run the indented branch when spawn_immediately. Comparisons/and/or below decide eligibility.
	if spawn_immediately:
		### Run _spawn_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_spawn_monster()

	### Write this diagnostic message to Godot Output/Debugger: print("[Level3] Nutrition Rescue ready."). This message alone does not change gameplay.
	print("[Level3] Nutrition Rescue ready.")


# ==================================================
# MONSTER SPAWNING
# ==================================================

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:

	### Only run the indented branch when battle_finished. Comparisons/and/or below decide eligibility.
	if battle_finished:
		### Stop this function now; no later statements in this call run.
		return

	### Run _clean_monster_list(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_clean_monster_list()

	### Increase spawn_clock by delta.
	spawn_clock += delta

	### Only run the indented branch when spawn_clock >= spawn_interval. Comparisons/and/or below decide eligibility.
	if spawn_clock >= spawn_interval:
		### Set spawn_clock to 0.0.
		spawn_clock = 0.0
		### Run _spawn_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_spawn_monster()

	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()


### _clean_monster_list: Cleans monster list. Follow the statements below for the exact conditions and data changes.
func _clean_monster_list() -> void:

	### Local variable valid_monsters starts as an empty ordered list.
	var valid_monsters: Array[Level3NutritionMonster] = []

	### Repeat the indented block for monster in active_monsters. The loop variable changes on each pass.
	for monster in active_monsters:
		### Only run the indented branch when is_instance_valid(monster). Comparisons/and/or below decide eligibility.
		if is_instance_valid(monster):
			### Only run the indented branch when monster.is_active. Comparisons/and/or below decide eligibility.
			if monster.is_active:
				### Add an item to the end of this ordered list. valid_monsters.append(monster)
				valid_monsters.append(monster)

	### Set active_monsters to valid_monsters.
	active_monsters = valid_monsters


### _spawn_monster: Spawns monster. Follow the statements below for the exact conditions and data changes.
func _spawn_monster() -> void:

	### Only run the indented branch when battle_finished. Comparisons/and/or below decide eligibility.
	if battle_finished:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when _tutorial_monster_spawned and _is_tutorial_spawn_limited(). Comparisons/and/or below decide eligibility.
	if _tutorial_monster_spawned and _is_tutorial_spawn_limited():
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when active_monsters.size() >= mini(maximum_active_monsters, required_cures - cured_count). Comparisons/and/or below decide eligibility.
	if active_monsters.size() >= mini(maximum_active_monsters, required_cures - cured_count):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable available starts as an empty ordered list.
	var available: Array[Marker2D] = []
	### Repeat the indented block for child in sick_spawner.get_children(). The loop variable changes on each pass.
	for child in sick_spawner.get_children():
		### Local variable candidate starts as child as Marker2D.
		var candidate := child as Marker2D
		### Only run the indented branch when candidate != null and candidate.get_node_or_null("PatrolEnd") is Marker2D. Comparisons/and/or below decide eligibility.
		if candidate != null and candidate.get_node_or_null("PatrolEnd") is Marker2D:
			### Local variable occupied starts as false (disabled/no).
			var occupied := false
			### Repeat the indented block for child_actor in active_monsters. The loop variable changes on each pass.
			for child_actor in active_monsters:
				### Only run the indented branch when is_instance_valid(child_actor) and child_actor.patrol_spawn == candidate. Comparisons/and/or below decide eligibility.
				if is_instance_valid(child_actor) and child_actor.patrol_spawn == candidate:
					### Set occupied to true (enabled/yes).
					occupied = true
					### Leave this loop immediately, then continue after the loop.
					break
			### Only run the indented branch when not occupied. Comparisons/and/or below decide eligibility.
			if not occupied:
				### Add an item to the end of this ordered list. available.append(candidate)
				available.append(candidate)
	### Only run the indented branch when available.is_empty(). Comparisons/and/or below decide eligibility.
	if available.is_empty():
		### Stop this function now; no later statements in this call run.
		return

	### Local variable marker starts as available.pick_random().
	var marker: Marker2D = available.pick_random()
	### Local variable female starts as randf() < 0.5.
	var female := randf() < 0.5
	### Local variable sick_scene starts as _pick_child_scene(sick_female_scenes if female else sick_male_scenes); choose the first value when the condition is true, otherwise the second.
	var sick_scene := _pick_child_scene(sick_female_scenes if female else sick_male_scenes)
	### Local variable healthy_scene starts as _pick_child_scene(healthy_female_scenes if female else healthy_male_scenes); choose the first value when the condition is true, otherwise the second.
	var healthy_scene := _pick_child_scene(healthy_female_scenes if female else healthy_male_scenes)
	### Local variable instance starts as a new node instance of sick_scene.
	var instance := sick_scene.instantiate()
	### Local variable monster starts as instance as Level3NutritionMonster.
	var monster := instance as Level3NutritionMonster
	### Only run the indented branch when monster == null. Comparisons/and/or below decide eligibility.
	if monster == null:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Level3] Sick child scene must use Level3NutritionMonster."). This message alone does not change gameplay.
		push_error("[Level3] Sick child scene must use Level3NutritionMonster.")
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()
		### Stop this function now; no later statements in this call run.
		return

	### Store runtime metadata on this object for another callback/system to read. monster.set_meta("child_gender", "female" if female else "male")
	monster.set_meta("child_gender", "female" if female else "male")
	### Set monster.position to monster_container.to_local(marker.global_position). position is parent-local; global_position uses the canvas/world coordinate space.
	monster.position = monster_container.to_local(marker.global_position)
	### Run monster.configure_patrol(marker, marker.get_node("PatrolEnd") as Marker2D, healthy_scene). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	monster.configure_patrol(marker, marker.get_node("PatrolEnd") as Marker2D, healthy_scene)
	### Run _apply_difficulty(monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_apply_difficulty(monster)

	### Connect this signal to its callback: monster.selected.connect(_on_monster_selected). The callback runs when the event is emitted, not at connection time.
	monster.selected.connect(_on_monster_selected)
	### Connect this signal to its callback: monster.cured.connect(_on_monster_cured). The callback runs when the event is emitted, not at connection time.
	monster.cured.connect(_on_monster_cured)
	### Connect this signal to its callback: monster.nutrition_exhausted.connect(_on_monster_escaped). The callback runs when the event is emitted, not at connection time.
	monster.nutrition_exhausted.connect(_on_monster_escaped)

	### Only run the indented branch when _is_tutorial_spawn_limited(). Comparisons/and/or below decide eligibility.
	if _is_tutorial_spawn_limited():
		### Set _tutorial_monster_spawned to true (enabled/yes).
		_tutorial_monster_spawned = true
	### Add an item to the end of this ordered list. active_monsters.append(monster)
	active_monsters.append(monster)
	### Attach the node to this parent so it enters the scene tree and receives callbacks. monster_container.add_child(monster)
	monster_container.add_child(monster)
	### Run _apply_child_sprite_size(monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_apply_child_sprite_size(monster)

	### Write this diagnostic message to Godot Output/Debugger: print("[Level3] Monster spawned."). This message alone does not change gameplay.
	print("[Level3] Monster spawned.")


### _available_variants: Available variants. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: scenes: Array[PackedScene]. Callers supply these values; a value after = is the fallback when omitted.
func _available_variants(scenes: Array[PackedScene]) -> Array[PackedScene]:
	### Local variable available starts as an empty ordered list.
	var available: Array[PackedScene] = []
	### Repeat the indented block for scene in scenes. The loop variable changes on each pass.
	for scene in scenes:
		### Only run the indented branch when scene != null. Comparisons/and/or below decide eligibility.
		if scene != null:
			### Add an item to the end of this ordered list. available.append(scene)
			available.append(scene)
	### Return available to the caller and stop this function.
	return available


### _pick_child_scene: Chooses child scene. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: scenes: Array[PackedScene]. Callers supply these values; a value after = is the fallback when omitted.
func _pick_child_scene(scenes: Array[PackedScene]) -> PackedScene:
	### Return _available_variants(scenes).pick_random() to the caller and stop this function.
	return _available_variants(scenes).pick_random()


### _spawn_healthy_child: Spawns healthy child. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: scene: PackedScene, location: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _spawn_healthy_child(scene: PackedScene, location: Vector2) -> Node2D:
	### Local variable instance starts as a new node instance of scene.
	var instance := scene.instantiate()
	### Local variable child starts as instance as CharacterBody2D.
	var child := instance as CharacterBody2D
	### Only run the indented branch when child == null. Comparisons/and/or below decide eligibility.
	if child == null:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Level3] Healthy child scene must use CharacterBody2D."). This message alone does not change gameplay.
		push_error("[Level3] Healthy child scene must use CharacterBody2D.")
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()
		### Return null (no object/value assigned) to the caller and stop this function.
		return null
	### Set child.collision_layer to 0.
	child.collision_layer = 0
	### Set child.collision_mask to 0.
	child.collision_mask = 0
	### Set child.input_pickable to false (disabled/no).
	child.input_pickable = false
	### Store runtime metadata on this object for another callback/system to read. child.set_meta("child_gender", _scene_child_gender(scene))
	child.set_meta("child_gender", _scene_child_gender(scene))
	### Store runtime metadata on this object for another callback/system to read. child.set_meta("combined", false)
	child.set_meta("combined", false)
	### Set child.position to healthy_children.to_local(location). position is parent-local; global_position uses the canvas/world coordinate space.
	child.position = healthy_children.to_local(location)
	### Attach the node to this parent so it enters the scene tree and receives callbacks. healthy_children.add_child(child)
	healthy_children.add_child(child)
	### Run _apply_child_sprite_size(child). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_apply_child_sprite_size(child)
	### Local variable animation starts as child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
	var animation := child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when animation != null and not animation.is_playing(). Comparisons/and/or below decide eligibility.
	if animation != null and not animation.is_playing():
		### Start the named animation or audio player; this does not move a character by itself. animation.play()
		animation.play()
	### Return child to the caller and stop this function.
	return child


# ==================================================
# DIFFICULTY SCALING
# ==================================================

### _load_difficulty_settings: Copies the selected difficulty configuration into runtime variables; edit the source difficulty settings to make lasting changes.
func _load_difficulty_settings() -> void:
	### Set run_difficulty to str(ProgressManager.current_difficulty).to_lower().
	run_difficulty = str(ProgressManager.current_difficulty).to_lower()
	### Only run the indented branch when run_difficulty not in ["easy", "normal", "hard"]. Comparisons/and/or below decide eligibility.
	if run_difficulty not in ["easy", "normal", "hard"]:
		### Set run_difficulty to "easy".
		run_difficulty = "easy"
	### Local variable settings starts as an empty key/value dictionary.
	var settings: Dictionary = {}
	### Repeat the indented block for key in ["maximum_active_sick_children", "food_energy_given", "minimum_food_spawn_interval", "maximum_food_spawn_interval", "monster_spawn.... The loop variable changes on each pass.
	for key in ["maximum_active_sick_children", "food_energy_given", "minimum_food_spawn_interval", "maximum_food_spawn_interval", "monster_spawn_interval", "monsters_to_cure",
		"maximum_escapes", "three_star_escape_limit", "two_star_escape_limit",
		"one_star_escape_limit", "monster_movement_speed", "nutrition_depletion_rate"]:
		### Set settings[key] to get(run_difficulty + "_" + key).
		settings[key] = get(run_difficulty + "_" + key)
	### Set maximum_active_monsters to the larger value from maxi(1,int(settings.maximum_active_sick_children)).
	maximum_active_monsters = maxi(1,int(settings.maximum_active_sick_children))
	### Set food_energy_given to the larger value from maxf(0.1,float(settings.food_energy_given)).
	food_energy_given = maxf(0.1,float(settings.food_energy_given))
	### Set spawn_interval to the larger value from maxf(0.1,float(settings.monster_spawn_interval)).
	spawn_interval = maxf(0.1,float(settings.monster_spawn_interval))
	### Set required_cures to the larger value from maxi(1,int(settings.monsters_to_cure)).
	required_cures = maxi(1,int(settings.monsters_to_cure))
	### Set maximum_escapes to the larger value from maxi(1,int(settings.maximum_escapes)).
	maximum_escapes = maxi(1,int(settings.maximum_escapes))
	### Set three_star_escape_limit to a value constrained to the lower/upper bounds in clampi(int(settings.three_star_escape_limit),0,maximum_escapes-1).
	three_star_escape_limit = clampi(int(settings.three_star_escape_limit),0,maximum_escapes-1)
	### Set two_star_escape_limit to a value constrained to the lower/upper bounds in clampi(int(settings.two_star_escape_limit),three_star_escape_limit,maximum_escapes-1).
	two_star_escape_limit = clampi(int(settings.two_star_escape_limit),three_star_escape_limit,maximum_escapes-1)
	### Set one_star_escape_limit to a value constrained to the lower/upper bounds in clampi(int(settings.one_star_escape_limit),two_star_escape_limit,maximum_escapes-1).
	one_star_escape_limit = clampi(int(settings.one_star_escape_limit),two_star_escape_limit,maximum_escapes-1)
	### Set maximum_escapes to the smaller value from mini(maximum_escapes,one_star_escape_limit+1).
	maximum_escapes = mini(maximum_escapes,one_star_escape_limit+1)
	### Set monster_movement_speed to the larger value from maxf(0,float(settings.monster_movement_speed)).
	monster_movement_speed = maxf(0,float(settings.monster_movement_speed))
	### Set nutrition_depletion_rate to the larger value from maxf(0,float(settings.nutrition_depletion_rate)).
	nutrition_depletion_rate = maxf(0,float(settings.nutrition_depletion_rate))
	### Local variable food_spawner starts as the node at "FoodSpawn" (or null if absent).
	var food_spawner := get_node_or_null("FoodSpawn")
	### Apply the same difficulty to the food pool and its timing settings.
	if food_spawner != null and food_spawner.has_method("configure_foods_for_difficulty"):
		food_spawner.call("configure_foods_for_difficulty", run_difficulty)

	### Only run the indented branch when food_spawner != null and food_spawner.has_method("configure_spawn_timing"). Comparisons/and/or below decide eligibility.
	if food_spawner != null and food_spawner.has_method("configure_spawn_timing"):
		### Invoke the method named by the string at runtime; spelling must match the target script. food_spawner.call("configure_spawn_timing",settings.minimum_food_spawn_interval,settings.maximum_food_spawn_interval)
		food_spawner.call("configure_spawn_timing",settings.minimum_food_spawn_interval,settings.maximum_food_spawn_interval)
	### Set applied_difficulty_settings to settings.
	applied_difficulty_settings = settings

### _apply_difficulty: Applies difficulty. Follow the statements below for the exact conditions and data changes.
### Inputs: monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _apply_difficulty(monster: Level3NutritionMonster) -> void:
	### Set monster.movement_speed to monster_movement_speed.
	monster.movement_speed = monster_movement_speed
	### Set monster.nutrition_decay_per_second to nutrition_depletion_rate.
	monster.nutrition_decay_per_second = nutrition_depletion_rate
	### Set monster.nutrition_gain_per_food to food_energy_given.
	monster.nutrition_gain_per_food = food_energy_given

### calculate_stars_for_escapes: Calculates stars for escapes. Follow the statements below for the exact conditions and data changes.
### Inputs: escapes: int. Callers supply these values; a value after = is the fallback when omitted.
func calculate_stars_for_escapes(escapes: int) -> int:
	### Only run the indented branch when escapes < 0 or escapes >= maximum_escapes. Comparisons/and/or below decide eligibility.
	if escapes < 0 or escapes >= maximum_escapes:
		### Return 0 to the caller and stop this function.
		return 0
	### Only run the indented branch when escapes <= three_star_escape_limit. Comparisons/and/or below decide eligibility.
	if escapes <= three_star_escape_limit:
		### Return 3 to the caller and stop this function.
		return 3
	### Only run the indented branch when escapes <= two_star_escape_limit. Comparisons/and/or below decide eligibility.
	if escapes <= two_star_escape_limit:
		### Return 2 to the caller and stop this function.
		return 2
	### Only run the indented branch when escapes <= one_star_escape_limit. Comparisons/and/or below decide eligibility.
	if escapes <= one_star_escape_limit:
		### Return 1 to the caller and stop this function.
		return 1
	### Return 0 to the caller and stop this function.
	return 0


# ==================================================
# SELECT MONSTER
# ==================================================

### _on_monster_selected: Signal/event handler for monster selected. The connection (usually in _ready) decides when this runs.
### Inputs: monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _on_monster_selected(
	monster: Level3NutritionMonster
) -> void:

	### Only run the indented branch when battle_finished or not is_instance_valid(monster) or not monster.is_active. Comparisons/and/or below decide eligibility.
	if battle_finished or not is_instance_valid(monster) or not monster.is_active:
		### Stop this function now; no later statements in this call run.
		return

	### Set selected_monster to monster.
	selected_monster = monster
	### Set selected_healthy_student to null (no object/value assigned).
	selected_healthy_student = null


	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()

	### Write this diagnostic message to Godot Output/Debugger: print("[Level3] Selected monster: ", monster.name). This message alone does not change gameplay.
	print("[Level3] Selected monster: ", monster.name)


# ==================================================
# NUTRITION DISPLAY
# ==================================================

### _update_selected_monster_ui: Updates selected monster ui. Follow the statements below for the exact conditions and data changes.
func _update_selected_monster_ui() -> void:

	### Set counter_label.text to ( "Cured: %d/%d Leave: %d/%d" % [ cured_count, required_cures, escaped_count, maximum_escapes ] ).
	counter_label.text = (
		"Cured: %d/%d    Leave: %d/%d"
		% [
			cured_count,
			required_cures,
			escaped_count,
			maximum_escapes
		]
	)

	### Only run the indented branch when is_instance_valid(selected_healthy_student). Comparisons/and/or below decide eligibility.
	if is_instance_valid(selected_healthy_student):
		### Run liquid_ui.show_healthy_student(selected_healthy_student). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		liquid_ui.show_healthy_student(selected_healthy_student)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not is_instance_valid(selected_monster). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(selected_monster):
		### Run liquid_ui.show_monster(null). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		liquid_ui.show_monster(null)
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not selected_monster.is_active. Comparisons/and/or below decide eligibility.
	if not selected_monster.is_active:
		### Set selected_monster to null (no object/value assigned).
		selected_monster = null
		### Run liquid_ui.show_monster(null). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		liquid_ui.show_monster(null)
		### Stop this function now; no later statements in this call run.
		return

	### Run liquid_ui.show_monster(selected_monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	liquid_ui.show_monster(selected_monster)


# ==================================================
# FOOD DRAGGING
# ==================================================

### _input: Receives input before GUI handling; check event type and pressed state before changing gameplay.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _input(event: InputEvent) -> void:

	### Only run the indented branch when battle_finished. Comparisons/and/or below decide eligibility.
	if battle_finished:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when event is InputEventMouseButton. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton:

		### Only run the indented branch when event.button_index != MOUSE_BUTTON_LEFT. Comparisons/and/or below decide eligibility.
		if event.button_index != MOUSE_BUTTON_LEFT:
			### Stop this function now; no later statements in this call run.
			return

		### Only run the indented branch when event.pressed. Comparisons/and/or below decide eligibility.
		if event.pressed:
			### Run _begin_food_drag(get_canvas_transform().affine_inverse() * event.position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_begin_food_drag(get_canvas_transform().affine_inverse() * event.position)
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run _finish_food_drag(get_canvas_transform().affine_inverse() * event.position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_finish_food_drag(get_canvas_transform().affine_inverse() * event.position)

	### Otherwise, try this condition: event is InputEventMouseMotion. Comparisons/and/or below decide eligibility.
	elif event is InputEventMouseMotion:

		### Only run the indented branch when is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
		if is_instance_valid(dragged_food):
			### Set dragged_food.global_position to ( get_canvas_transform().affine_inverse() * event.position ). position is parent-local; global_position uses the canvas/world coordinate space.
			dragged_food.global_position = (
				get_canvas_transform().affine_inverse() * event.position
			)


### _begin_food_drag: Begins food drag. Follow the statements below for the exact conditions and data changes.
### Inputs: mouse_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _begin_food_drag(mouse_position: Vector2) -> void:

	### Only run the indented branch when is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if is_instance_valid(dragged_food):
		### Stop this function now; no later statements in this call run.
		return

	### Repeat the indented block for food_node in food_items.get_children(). The loop variable changes on each pass.
	for food_node in food_items.get_children():

		### Only run the indented branch when not food_node is FoodData. Comparisons/and/or below decide eligibility.
		if not food_node is FoodData:
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Local variable food starts as food_node as FoodData.
		var food: FoodData = food_node as FoodData

		### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(food):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when food.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
		if food.is_queued_for_deletion():
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Local variable local_position starts as ( food.to_local(mouse_position) ).
		var local_position: Vector2 = (
			food.to_local(mouse_position)
		)

		### Only run the indented branch when not food.is_visible_in_tree() or food.sprite_frames == null. Comparisons/and/or below decide eligibility.
		if not food.is_visible_in_tree() or food.sprite_frames == null:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Only run the indented branch when not food.sprite_frames.has_animation(food.animation). Comparisons/and/or below decide eligibility.
		if not food.sprite_frames.has_animation(food.animation):
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Only run the indented branch when food.sprite_frames.get_frame_count(food.animation) == 0. Comparisons/and/or below decide eligibility.
		if food.sprite_frames.get_frame_count(food.animation) == 0:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable texture starts as food.sprite_frames.get_frame_texture(food.animation, food.frame).
		var texture := food.sprite_frames.get_frame_texture(food.animation, food.frame)
		### Only run the indented branch when texture == null. Comparisons/and/or below decide eligibility.
		if texture == null:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable texture_size starts as texture.get_size().
		var texture_size := texture.get_size()
		### Local variable top_left starts as food.offset.
		var top_left := food.offset
		### Only run the indented branch when food.centered. Comparisons/and/or below decide eligibility.
		if food.centered:
			### Decrease top_left by texture_size * 0.5.
			top_left -= texture_size * 0.5
		### Local variable is_over_food starts as Rect2(top_left, texture_size).has_point(local_position).
		var is_over_food := Rect2(top_left, texture_size).has_point(local_position)

		### Only run the indented branch when not is_over_food. Comparisons/and/or below decide eligibility.
		if not is_over_food:
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Set dragged_food to food.
		dragged_food = food
		### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_node", food)
		get_node("/root/FoodVoice").call("play_node", food)
		### Show this food's short name on click/pickup. Its saved label follows the food during dragging.
		var food_name_label := food.get_node_or_null("FoodNameLabel")
		if food_name_label != null and food_name_label.has_method("show_food_name"):
			food_name_label.call("show_food_name", food.food_name)


		### Set food_original_position to food.global_position.
		food_original_position = food.global_position

		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_held_for_attack", true)
		food.set_meta("is_held_for_attack", true)
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_queued", false)
		food.set_meta("is_queued", false)
		### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_dropping", false)
		food.set_meta("is_dropping", false)

		### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
		if is_instance_valid(conveyor):
			### Only run the indented branch when conveyor.has_method("set_dragged_food"). Comparisons/and/or below decide eligibility.
			if conveyor.has_method("set_dragged_food"):
				### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call( "set_dragged_food", food )
				conveyor.call(
					"set_dragged_food",
					food
				)

		### Stop this function now; no later statements in this call run.
		return


### _finish_food_drag: Finishes food drag. Follow the statements below for the exact conditions and data changes.
### Inputs: drop_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _finish_food_drag(drop_position: Vector2) -> void:

	### Only run the indented branch when not is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(dragged_food):
		### Stop this function now; no later statements in this call run.
		return

	### Local variable food starts as dragged_food.
	var food: FoodData = dragged_food

	### Set dragged_food to null (no object/value assigned).
	dragged_food = null

	### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor):
		### Only run the indented branch when conveyor.has_method("set_dragged_food"). Comparisons/and/or below decide eligibility.
		if conveyor.has_method("set_dragged_food"):
			### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call("set_dragged_food", null)
			conveyor.call("set_dragged_food", null)

	### Local variable target starts as ( _find_drop_target( drop_position ) ).
	var target: Level3NutritionMonster = (
		_find_drop_target(
			drop_position
		)
	)

	### Only run the indented branch when target != null. Comparisons/and/or below decide eligibility.
	if target != null:
		### Only run the indented branch when _feed_monster_with_food(target, food). Comparisons/and/or below decide eligibility.
		if _feed_monster_with_food(target, food):
			### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. food.queue_free()
			food.queue_free()
			### Stop this function now; no later statements in this call run.
			return

	# Return unused food to the conveyor.
	### Set food.global_position to food_original_position. position is parent-local; global_position uses the canvas/world coordinate space.
	food.global_position = food_original_position
	### Store runtime metadata on this object for another callback/system to read. food.set_meta("is_held_for_attack", false)
	food.set_meta("is_held_for_attack", false)

	### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor):
		### Only run the indented branch when conveyor.has_method("release_food_onto_belt"). Comparisons/and/or below decide eligibility.
		if conveyor.has_method("release_food_onto_belt"):
			### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call( "release_food_onto_belt", food )
			conveyor.call(
				"release_food_onto_belt",
				food
			)


# ==================================================
# FIND MONSTER NEAR DROP
# ==================================================

### _find_drop_target: Finds drop target. Follow the statements below for the exact conditions and data changes.
### Inputs: drop_position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _find_drop_target(
	drop_position: Vector2
) -> Level3NutritionMonster:

	# If dropped directly on a monster, feed it.
	### Repeat the indented block for monster in active_monsters. The loop variable changes on each pass.
	for monster in active_monsters:

		### Only run the indented branch when not is_instance_valid(monster). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(monster):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when not monster.is_active. Comparisons/and/or below decide eligibility.
		if not monster.is_active:
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Only run the indented branch when monster.global_position.distance_to( drop_position ) <= feeding_distance. Comparisons/and/or below decide eligibility.
		if monster.global_position.distance_to(
			drop_position
		) <= feeding_distance:
			### Return monster to the caller and stop this function.
			return monster

	### Return null (no object/value assigned) to the caller and stop this function.
	return null


# ==================================================
# FEED MONSTER USING FOODDATA
# ==================================================

### _feed_monster_with_food: Validates a Level 3 drop and feeds the lowest eligible category supported by that food; returns whether the drop succeeded.
### Inputs: monster: Level3NutritionMonster, food: FoodData. Callers supply these values; a value after = is the fallback when omitted.
func _feed_monster_with_food(
	monster: Level3NutritionMonster,
	food: FoodData
) -> bool:

	### Only run the indented branch when battle_finished or not is_instance_valid(monster) or not monster.is_active or monster.is_cured. Comparisons/and/or below decide eligibility.
	if battle_finished or not is_instance_valid(monster) or not monster.is_active or monster.is_cured:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Local variable categories starts as an empty ordered list.
	var categories: Array[int] = []

	### Repeat the indented block for category in range(3). The loop variable changes on each pass.
	for category in range(3):
		### Only run the indented branch when food.has_category(category). Comparisons/and/or below decide eligibility.
		if food.has_category(category):
			### Add an item to the end of this ordered list. categories.append(category)
			categories.append(category)

	### Only run the indented branch when categories.is_empty(). Comparisons/and/or below decide eligibility.
	if categories.is_empty():
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Only run the indented branch when not allow_multicategory_food. Comparisons/and/or below decide eligibility.
	if not allow_multicategory_food:
		### Only run the indented branch when categories.size() > 1. Comparisons/and/or below decide eligibility.
		if categories.size() > 1:
			### Return false (disabled/no) to the caller and stop this function.
			return false

	### Local variable values starts as ( monster.get_nutrition_values() ).
	var values: Dictionary = (
		monster.get_nutrition_values()
	)

	### Local variable locks starts as ( monster.get_locked_values() ).
	var locks: Dictionary = (
		monster.get_locked_values()
	)

	### Local variable names starts as [ "GO", "GLOW", "GROW" ].
	var names: Array[String] = [
		"GO",
		"GLOW",
		"GROW"
	]

	# Select the lowest unfinished nutrition bar
	# that this food can restore.
	### Local variable chosen_category starts as -1.
	var chosen_category: int = -1
	### Local variable lowest_value starts as 101.0.
	var lowest_value: float = 101.0

	### Repeat the indented block for category in categories. The loop variable changes on each pass.
	for category in categories:

		### Local variable category_name starts as names[category].
		var category_name: String = names[category]

		### Only run the indented branch when bool(locks[category_name]). Comparisons/and/or below decide eligibility.
		if bool(locks[category_name]):
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Local variable value starts as float(values[category_name]).
		var value: float = float(values[category_name])

		### Only run the indented branch when value < lowest_value. Comparisons/and/or below decide eligibility.
		if value < lowest_value:
			### Set lowest_value to value.
			lowest_value = value
			### Set chosen_category to category.
			chosen_category = category

	### Only run the indented branch when chosen_category == -1. Comparisons/and/or below decide eligibility.
	if chosen_category == -1:
		### Return false (disabled/no) to the caller and stop this function.
		return false

	### Accepted food drop: play Eaten once. Invalid drops return before this point.
	### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
	### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
	var game_audio := get_node_or_null("/root/GameAudio")
	### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
	if game_audio:
		### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_eaten")
		game_audio.call("play_eaten")
	### Run _on_monster_selected(monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_on_monster_selected(monster)
	### Run monster.feed_category(chosen_category). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	monster.feed_category(chosen_category)
	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()

	### Write this diagnostic message to Godot Output/Debugger: print( "[Level3] Fed ", food.food_name, " | Category: ", names[chosen_category] ). This message alone does not change gameplay.
	print(
		"[Level3] Fed ",
		food.food_name,
		" | Category: ",
		names[chosen_category]
	)

	### Return true (enabled/yes) to the caller and stop this function.
	return true


# ==================================================
# MONSTER CURED
# ==================================================

### _on_monster_cured: Signal/event handler for monster cured. The connection (usually in _ready) decides when this runs.
### Inputs: monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _on_monster_cured(
	monster: Level3NutritionMonster
) -> void:

	### Only run the indented branch when battle_finished or not active_monsters.has(monster). Comparisons/and/or below decide eligibility.
	if battle_finished or not active_monsters.has(monster):
		### Stop this function now; no later statements in this call run.
		return

	### Increase cured_count by 1.
	cured_count += 1
	### Only run the indented branch when not _try_form_playing_group(monster). Comparisons/and/or below decide eligibility.
	if not _try_form_playing_group(monster):
		### Local variable healthy_child starts as _spawn_healthy_child(monster.healthy_scene, monster.global_position).
		var healthy_child := _spawn_healthy_child(monster.healthy_scene, monster.global_position)
		### Only run the indented branch when healthy_child != null. Comparisons/and/or below decide eligibility.
		if healthy_child != null:
			### Local variable shapes_key starts as &"food_heroes_l3_food_silhouettes".
			var shapes_key := &"food_heroes_l3_food_silhouettes"
			### Only run the indented branch when monster.has_meta(shapes_key):healthy_child.set_meta(shapes_key,monster.get_meta(shapes_key).duplicate()). Comparisons/and/or below decide eligibility.
			if monster.has_meta(shapes_key):healthy_child.set_meta(shapes_key,monster.get_meta(shapes_key).duplicate())
			### Run _move_cured_child_clear(healthy_child, monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_move_cured_child_clear(healthy_child, monster)
	### Run token_drops.offer(TOKEN_UNLOCKS.child_id_for_scene(monster.scene_file_path), monster.global_position + Vector2(-18, 0)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	token_drops.offer(TOKEN_UNLOCKS.child_id_for_scene(monster.scene_file_path), monster.global_position + Vector2(-18, 0))
	### Run token_drops.offer(TOKEN_UNLOCKS.child_id_for_scene(monster.healthy_scene.resource_path), monster.global_position + Vector2(18, 0), false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	token_drops.offer(TOKEN_UNLOCKS.child_id_for_scene(monster.healthy_scene.resource_path), monster.global_position + Vector2(18, 0), false)

	### Write this diagnostic message to Godot Output/Debugger: print( "[Level3] Cured: ", cured_count, "/", required_cures ). This message alone does not change gameplay.
	print(
		"[Level3] Cured: ",
		cured_count,
		"/",
		required_cures
	)

	### Only run the indented branch when selected_monster == monster. Comparisons/and/or below decide eligibility.
	if selected_monster == monster:
		### Set selected_monster to null (no object/value assigned).
		selected_monster = null

	### Remove the matching item/key from this collection. active_monsters.erase(monster)
	active_monsters.erase(monster)
	### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. monster.queue_free()
	monster.queue_free()

	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()

	### Only run the indented branch when cured_count >= required_cures. Comparisons/and/or below decide eligibility.
	if cured_count >= required_cures:
		### Run _finish_victory(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish_victory()


# ==================================================
# ESCAPE DETECTOR
# ==================================================

### _is_tutorial_spawn_limited: Checks is tutorial spawn limited and returns true/false; callers use the result to allow or reject the next action.
func _is_tutorial_spawn_limited() -> bool:
	### Local variable tutorial starts as the node at "Level3Tutorial" (or null if absent).
	var tutorial := get_node_or_null("Level3Tutorial")
	### Return tutorial != null and tutorial.call("is_spawn_limit_active") to the caller and stop this function.
	return tutorial != null and tutorial.call("is_spawn_limit_active")


### _on_monster_escaped: Signal/event handler for monster escaped. The connection (usually in _ready) decides when this runs.
### Inputs: body: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _on_monster_escaped(body: Node2D) -> void:

	### Only run the indented branch when battle_finished. Comparisons/and/or below decide eligibility.
	if battle_finished:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when not body is Level3NutritionMonster. Comparisons/and/or below decide eligibility.
	if not body is Level3NutritionMonster:
		### Stop this function now; no later statements in this call run.
		return

	### Local variable monster starts as body.
	var monster: Level3NutritionMonster = body

	### Only run the indented branch when not monster.is_active. Comparisons/and/or below decide eligibility.
	if not monster.is_active:
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when monster.is_cured. Comparisons/and/or below decide eligibility.
	if monster.is_cured:
		### Stop this function now; no later statements in this call run.
		return

	# Crossing a wall/exit or finishing a patrol never counts as leaving.
	### Only run the indented branch when not monster.has_empty_nutrition_bar(). Comparisons/and/or below decide eligibility.
	if not monster.has_empty_nutrition_bar():
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when _is_tutorial_spawn_limited(). Comparisons/and/or below decide eligibility.
	if _is_tutorial_spawn_limited():
		# Keep the tutorial practice target available. A later nutrition tick checks
		# again if the guide is skipped; no repeated teleporting to the start.
		### Stop this function now; no later statements in this call run.
		return

	### Run monster.mark_escaped(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	monster.mark_escaped()

	### Increase escaped_count by 1.
	escaped_count += 1

	### Only run the indented branch when selected_monster == monster. Comparisons/and/or below decide eligibility.
	if selected_monster == monster:
		### Set selected_monster to null (no object/value assigned).
		selected_monster = null

	### Remove the matching item/key from this collection. active_monsters.erase(monster)
	active_monsters.erase(monster)
	### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. monster.queue_free()
	monster.queue_free()

	### Write this diagnostic message to Godot Output/Debugger: print( "[Level3] Escaped: ", escaped_count, "/", maximum_escapes ). This message alone does not change gameplay.
	print(
		"[Level3] Escaped: ",
		escaped_count,
		"/",
		maximum_escapes
	)

	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()

	### Only run the indented branch when escaped_count >= maximum_escapes. Comparisons/and/or below decide eligibility.
	if escaped_count >= maximum_escapes:
		### Run _finish_game_over(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish_game_over()


# ==================================================
# VICTORY
# ==================================================

### _finish_victory: Finishes victory. Follow the statements below for the exact conditions and data changes.
func _finish_victory() -> void:

	### Only run the indented branch when battle_finished or cured_count < required_cures or escaped_count >= maximum_escapes. Comparisons/and/or below decide eligibility.
	if battle_finished or cured_count < required_cures or escaped_count >= maximum_escapes:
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
	### Run _stop_encounter(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_encounter()

	### Local variable earned_stars starts as calculate_stars_for_escapes(escaped_count).
	var earned_stars: int = calculate_stars_for_escapes(escaped_count)
	### Local variable coin_error starts as SHOP_STATE.award_victory(self, victory_coin_reward).
	var coin_error := SHOP_STATE.award_victory(self, victory_coin_reward)
	### Only run the indented branch when coin_error != OK. Comparisons/and/or below decide eligibility.
	if coin_error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Shop] Victory coins could not be saved: " + error_string(coin_error)). This message alone does not change gameplay.
		push_error("[Shop] Victory coins could not be saved: " + error_string(coin_error))


	### Set ProgressManager.current_run_stars to earned_stars.
	ProgressManager.current_run_stars = earned_stars

	### Run ProgressManager.save_level_stars( run_difficulty, LEVEL_ID, earned_stars ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	ProgressManager.save_level_stars(
		run_difficulty,
		LEVEL_ID,
		earned_stars
	)

	### Write this diagnostic message to Godot Output/Debugger: print( "[Level3] Victory! Stars: ", earned_stars ). This message alone does not change gameplay.
	print(
		"[Level3] Victory! Stars: ",
		earned_stars
	)

	### Local variable rewards starts as await token_drops.finish_victory().
	var rewards: PackedStringArray = await token_drops.finish_victory()
	### Store runtime metadata on this object for another callback/system to read. ProgressManager.set_meta(TOKEN_UNLOCKS.REWARD_META, rewards)
	ProgressManager.set_meta(TOKEN_UNLOCKS.REWARD_META, rewards)
	### Schedule get_tree().call_deferred( "change_scene_to_file", VICTORY_SCENE ) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	preload("res://Shared/scripts/ui/victory_screen.gd").capture_battle_backdrop(get_viewport())
	get_tree().call_deferred(
		"change_scene_to_file",
		VICTORY_SCENE
	)


# ==================================================
# GAME OVER
# ==================================================

### _finish_game_over: Finishes game over. Follow the statements below for the exact conditions and data changes.
func _finish_game_over() -> void:

	### Only run the indented branch when battle_finished. Comparisons/and/or below decide eligibility.
	if battle_finished:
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

	### Set battle_finished to true (enabled/yes).
	battle_finished = true
	### Run _stop_encounter(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_encounter()

	### Set ProgressManager.current_run_stars to 0.
	ProgressManager.current_run_stars = 0

	### Run token_drops.discard(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	token_drops.discard()
	# Do not save progress on Game Over.
	### Run _create_game_over_screen(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_create_game_over_screen()

	### Write this diagnostic message to Godot Output/Debugger: print("[Level3] GAME OVER - %d uncured escapes." % escaped_count). This message alone does not change gameplay.
	print("[Level3] GAME OVER - %d uncured escapes." % escaped_count)


# ==================================================
# HUD CREATION
# ==================================================

### _create_hud: Creates or obtains hud. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _create_hud() -> void:
	### Set hud_layer to the scene node $Level3HUD (% uses a scene-unique name; $ uses a node path).
	hud_layer = $Level3HUD
	### Set counter_label to the scene node $Level3HUD/Content/Counter (% uses a scene-unique name; $ uses a node path).
	counter_label = $Level3HUD/Content/Counter
	### Set liquid_ui to the scene node $MonsterNutritionUI (% uses a scene-unique name; $ uses a node path).
	liquid_ui = $MonsterNutritionUI
	### Set nutrition_panel to liquid_ui.root_control.
	nutrition_panel = liquid_ui.root_control
	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()

### _create_game_over_screen: Creates or obtains game over screen. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _create_game_over_screen() -> void:
	### Local variable layer starts as a new CanvasLayer object.
	var layer := CanvasLayer.new()
	### Set layer.name to "GameOverLayer".
	layer.name = "GameOverLayer"
	### Set layer.layer to 100.
	layer.layer = 100
	### Run add_child(layer). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_child(layer)
	### Local variable screen starts as a new node instance of GAME_OVER_SCENE.
	var screen := GAME_OVER_SCENE.instantiate()
	### Run screen.set("failure_message", "Too many sick children left without being helped."). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	screen.set("failure_message", "Too many sick children left without being helped.")
	### Attach the node to this parent so it enters the scene tree and receives callbacks. layer.add_child(screen)
	layer.add_child(screen)


### _stop_encounter: Stops encounter. Follow the statements below for the exact conditions and data changes.
func _stop_encounter() -> void:
	### Only run the indented branch when is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if is_instance_valid(dragged_food):
		### Store runtime metadata on this object for another callback/system to read. dragged_food.set_meta("is_held_for_attack", false)
		dragged_food.set_meta("is_held_for_attack", false)
		### Set dragged_food.global_position to food_original_position. position is parent-local; global_position uses the canvas/world coordinate space.
		dragged_food.global_position = food_original_position
	### Set dragged_food to null (no object/value assigned).
	dragged_food = null
	### Only run the indented branch when is_instance_valid(conveyor). Comparisons/and/or below decide eligibility.
	if is_instance_valid(conveyor):
		### Invoke the method named by the string at runtime; spelling must match the target script. conveyor.call("set_dragged_food", null)
		conveyor.call("set_dragged_food", null)
		### Run conveyor.set_process(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		conveyor.set_process(false)
		### Only run the indented branch when conveyor is AnimatedSprite2D. Comparisons/and/or below decide eligibility.
		if conveyor is AnimatedSprite2D:
			### Pause playback while keeping the current position. conveyor.pause()
			conveyor.pause()
	### Local variable food_spawn starts as the node at "FoodSpawn" (or null if absent).
	var food_spawn := get_node_or_null("FoodSpawn")
	### Only run the indented branch when food_spawn != null and food_spawn.has_method("stop_spawning"). Comparisons/and/or below decide eligibility.
	if food_spawn != null and food_spawn.has_method("stop_spawning"):
		### Invoke the method named by the string at runtime; spelling must match the target script. food_spawn.call("stop_spawning")
		food_spawn.call("stop_spawning")
	### Repeat the indented block for monster in active_monsters. The loop variable changes on each pass.
	for monster in active_monsters:
		### Only run the indented branch when is_instance_valid(monster). Comparisons/and/or below decide eligibility.
		if is_instance_valid(monster):
			### Set monster.is_active to false (disabled/no).
			monster.is_active = false
			### Run monster._stop_movement(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			monster._stop_movement()
			### Local variable animation starts as monster.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
			var animation := monster.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
			### Only run the indented branch when animation. Comparisons/and/or below decide eligibility.
			if animation:
				### Pause playback while keeping the current position. animation.pause()
				animation.pause()
	### Set selected_monster to null (no object/value assigned).
	selected_monster = null
	### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_selected_monster_ui()


### _unhandled_input: Receives input not already handled by controls or earlier listeners.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _unhandled_input(event: InputEvent) -> void:
	### Only run the indented branch when battle_finished or is_instance_valid(dragged_food). Comparisons/and/or below decide eligibility.
	if battle_finished or is_instance_valid(dragged_food):
		### Stop this function now; no later statements in this call run.
		return
	### Local variable point is declared here; its type constrains values assigned later.
	var point: Vector2
	### Only run the indented branch when event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		### Set point to event.position.
		point = event.position
	### Otherwise, try this condition: event is InputEventScreenTouch and event.pressed. Comparisons/and/or below decide eligibility.
	elif event is InputEventScreenTouch and event.pressed:
		### Set point to event.position.
		point = event.position
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Stop this function now; no later statements in this call run.
		return
	# Let existing sick-student picking handle overlapping sick sprites first.
	### Repeat the indented block for monster in active_monsters. The loop variable changes on each pass.
	for monster in active_monsters:
		### Only run the indented branch when is_instance_valid(monster) and monster.is_active and _point_on_student(monster, point). Comparisons/and/or below decide eligibility.
		if is_instance_valid(monster) and monster.is_active and _point_on_student(monster, point):
			### Stop this function now; no later statements in this call run.
			return
	### Local variable children starts as healthy_children.get_children().
	var children := healthy_children.get_children()
	### Run children.reverse(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	children.reverse()
	### Repeat the indented block for child in children. The loop variable changes on each pass.
	for child in children:
		### Only run the indented branch when child is Node2D and _point_on_student(child, point). Comparisons/and/or below decide eligibility.
		if child is Node2D and _point_on_student(child, point):
			### Set selected_monster to null (no object/value assigned).
			selected_monster = null
			### Set selected_healthy_student to child.
			selected_healthy_student = child
			### Run _update_selected_monster_ui(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_update_selected_monster_ui()
			### Run get_viewport().set_input_as_handled(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			get_viewport().set_input_as_handled()
			### Stop this function now; no later statements in this call run.
			return


### _point_on_student: Point on student. Follow the statements below for the exact conditions and data changes.
### Inputs: student: Node2D, point: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _point_on_student(student: Node2D, point: Vector2) -> bool:
	### Only run the indented branch when not student.is_visible_in_tree() or student.is_queued_for_deletion(). Comparisons/and/or below decide eligibility.
	if not student.is_visible_in_tree() or student.is_queued_for_deletion():
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable sprite starts as student.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
	var sprite := student.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation). Comparisons/and/or below decide eligibility.
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable count starts as sprite.sprite_frames.get_frame_count(sprite.animation).
	var count := sprite.sprite_frames.get_frame_count(sprite.animation)
	### Only run the indented branch when count == 0. Comparisons/and/or below decide eligibility.
	if count == 0:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation, clampi(sprite.frame, 0, count - 1)).
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, clampi(sprite.frame, 0, count - 1))
	### Only run the indented branch when texture == null. Comparisons/and/or below decide eligibility.
	if texture == null:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable dimensions starts as texture.get_size().
	var dimensions := texture.get_size()
	### Local variable origin starts as sprite.offset - (dimensions * 0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second.
	var origin := sprite.offset - (dimensions * 0.5 if sprite.centered else Vector2.ZERO)
	### Local variable local starts as sprite.get_global_transform_with_canvas().affine_inverse() * point.
	var local := sprite.get_global_transform_with_canvas().affine_inverse() * point
	### Only run the indented branch when not Rect2(origin, dimensions).has_point(local). Comparisons/and/or below decide eligibility.
	if not Rect2(origin, dimensions).has_point(local):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable pixel starts as local - origin.
	var pixel := local - origin
	### Only run the indented branch when sprite.flip_h. Comparisons/and/or below decide eligibility.
	if sprite.flip_h:
		### Set pixel.x to dimensions.x - 1 - pixel.x.
		pixel.x = dimensions.x - 1 - pixel.x
	### Only run the indented branch when sprite.flip_v. Comparisons/and/or below decide eligibility.
	if sprite.flip_v:
		### Set pixel.y to dimensions.y - 1 - pixel.y.
		pixel.y = dimensions.y - 1 - pixel.y
	### Local variable image starts as texture.get_image().
	var image := texture.get_image()
	### Return image == null or image.get_pixel(clampi(int(pixel.x), 0, int(dimensions.x) - 1), clampi(int(pixel.y), 0, int(dimensions.y) - 1)).a > 0.05 to the caller and stop this function.
	return image == null or image.get_pixel(clampi(int(pixel.x), 0, int(dimensions.x) - 1), clampi(int(pixel.y), 0, int(dimensions.y) - 1)).a > 0.05


### _scene_child_gender: Scene child gender. Follow the statements below for the exact conditions and data changes.
### Inputs: scene: PackedScene. Callers supply these values; a value after = is the fallback when omitted.
func _scene_child_gender(scene: PackedScene) -> String:
	### Only run the indented branch when scene == null. Comparisons/and/or below decide eligibility.
	if scene == null:
		### Return "" to the caller and stop this function.
		return ""
	### Repeat the indented block for variant in healthy_male_scenes + sick_male_scenes. The loop variable changes on each pass.
	for variant in healthy_male_scenes + sick_male_scenes:
		### Only run the indented branch when variant != null and variant.resource_path == scene.resource_path. Comparisons/and/or below decide eligibility.
		if variant != null and variant.resource_path == scene.resource_path:
			### Return "male" to the caller and stop this function.
			return "male"
	### Repeat the indented block for variant in healthy_female_scenes + sick_female_scenes. The loop variable changes on each pass.
	for variant in healthy_female_scenes + sick_female_scenes:
		### Only run the indented branch when variant != null and variant.resource_path == scene.resource_path. Comparisons/and/or below decide eligibility.
		if variant != null and variant.resource_path == scene.resource_path:
			### Return "female" to the caller and stop this function.
			return "female"
	### Return "" to the caller and stop this function.
	return ""


### _nearer_to_child: Nearer to child. Follow the statements below for the exact conditions and data changes.
### Inputs: first: Node2D, second: Node2D, location: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _nearer_to_child(first: Node2D, second: Node2D, location: Vector2) -> bool:
	### Return first.global_position.distance_squared_to(location) < second.global_position.distance_squared_to(location) to the caller and stop this function.
	return first.global_position.distance_squared_to(location) < second.global_position.distance_squared_to(location)


### _child_feet: Child feet. Follow the statements below for the exact conditions and data changes.
### Inputs: child: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _child_feet(child: Node2D) -> Vector2:
	### Local variable sprite starts as child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
	var sprite := child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation). Comparisons/and/or below decide eligibility.
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		### Return child.global_position to the caller and stop this function.
		return child.global_position
	### Local variable count starts as sprite.sprite_frames.get_frame_count(sprite.animation).
	var count := sprite.sprite_frames.get_frame_count(sprite.animation)
	### Only run the indented branch when count == 0. Comparisons/and/or below decide eligibility.
	if count == 0:
		### Return child.global_position to the caller and stop this function.
		return child.global_position
	### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation, clampi(sprite.frame, 0, count - 1)).
	var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, clampi(sprite.frame, 0, count - 1))
	### Only run the indented branch when texture == null. Comparisons/and/or below decide eligibility.
	if texture == null:
		### Return child.global_position to the caller and stop this function.
		return child.global_position
	### Local variable image starts as texture.get_image().
	var image := texture.get_image()
	### Local variable used starts as Rect2(Vector2.ZERO, texture.get_size()) if image == null else Rect2(image.get_used_rect()); choose the first value when the condition is true, otherwise the second.
	var used := Rect2(Vector2.ZERO, texture.get_size()) if image == null else Rect2(image.get_used_rect())
	### Local variable origin starts as sprite.offset - (texture.get_size() * 0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second.
	var origin := sprite.offset - (texture.get_size() * 0.5 if sprite.centered else Vector2.ZERO)
	### Return sprite.get_global_transform() * (origin + Vector2(used.get_center().x, used.end.y)) to the caller and stop this function.
	return sprite.get_global_transform() * (origin + Vector2(used.get_center().x, used.end.y))


### _try_form_playing_group: Looks for eligible nearby uncombined healthy children; chooses a supported group composition and replaces only those actors.
### Inputs: cured_child: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _try_form_playing_group(cured_child: Level3NutritionMonster) -> bool:
	### Only run the indented branch when not enable_playing_groups or not is_instance_valid(cured_child). Comparisons/and/or below decide eligibility.
	if not enable_playing_groups or not is_instance_valid(cured_child):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable gender starts as str(cured_child.get_meta("child_gender", _scene_child_gender(cured_child.healthy_scene))).
	var gender := str(cured_child.get_meta("child_gender", _scene_child_gender(cured_child.healthy_scene)))
	### Local variable boys starts as an empty ordered list.
	var boys: Array[Node2D] = []
	### Local variable girls starts as an empty ordered list.
	var girls: Array[Node2D] = []
	### Repeat the indented block for node in healthy_children.get_children(). The loop variable changes on each pass.
	for node in healthy_children.get_children():
		### Local variable child starts as node as Node2D.
		var child := node as Node2D
		### Only run the indented branch when child == null or child.is_queued_for_deletion() or bool(child.get_meta("combined", false)) or child.is_in_group("level3_playing_groups"). Comparisons/and/or below decide eligibility.
		if child == null or child.is_queued_for_deletion() or bool(child.get_meta("combined", false)) or child.is_in_group("level3_playing_groups"):
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Only run the indented branch when child.global_position.distance_to(cured_child.global_position) > playing_group_radius. Comparisons/and/or below decide eligibility.
		if child.global_position.distance_to(cured_child.global_position) > playing_group_radius:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable child_gender starts as str(child.get_meta("child_gender", "")).
		var child_gender := str(child.get_meta("child_gender", ""))
		### Only run the indented branch when child_gender == "male". Comparisons/and/or below decide eligibility.
		if child_gender == "male":
			### Add an item to the end of this ordered list. boys.append(child)
			boys.append(child)
		### Otherwise, try this condition: child_gender == "female". Comparisons/and/or below decide eligibility.
		elif child_gender == "female":
			### Add an item to the end of this ordered list. girls.append(child)
			girls.append(child)
	### Run boys.sort_custom(_nearer_to_child.bind(cured_child.global_position)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	boys.sort_custom(_nearer_to_child.bind(cured_child.global_position))
	### Run girls.sort_custom(_nearer_to_child.bind(cured_child.global_position)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	girls.sort_custom(_nearer_to_child.bind(cured_child.global_position))
	### Local variable partners starts as an empty ordered list.
	var partners: Array[Node2D] = []
	### Local variable variants starts as an empty ordered list.
	var variants: Array[PackedScene] = []
	### Local variable trios starts as _available_variants(two_boys_one_girl_playing_scenes).
	var trios := _available_variants(two_boys_one_girl_playing_scenes)
	### Local variable pairs starts as _available_variants(two_boys_playing_scenes).
	var pairs := _available_variants(two_boys_playing_scenes)
	### Only run the indented branch when gender == "male" and not boys.is_empty() and not girls.is_empty() and not trios.is_empty(). Comparisons/and/or below decide eligibility.
	if gender == "male" and not boys.is_empty() and not girls.is_empty() and not trios.is_empty():
		### Run partners.assign([boys[0], girls[0]]). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		partners.assign([boys[0], girls[0]])
		### Set variants to trios.
		variants = trios
	### Otherwise, try this condition: gender == "female" and boys.size() >= 2 and not trios.is_empty(). Comparisons/and/or below decide eligibility.
	elif gender == "female" and boys.size() >= 2 and not trios.is_empty():
		### Run partners.assign([boys[0], boys[1]]). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		partners.assign([boys[0], boys[1]])
		### Set variants to trios.
		variants = trios
	### Otherwise, try this condition: gender == "male" and not boys.is_empty() and not pairs.is_empty(). Comparisons/and/or below decide eligibility.
	elif gender == "male" and not boys.is_empty() and not pairs.is_empty():
		### Add an item to the end of this ordered list. partners.append(boys[0])
		partners.append(boys[0])
		### Set variants to pairs.
		variants = pairs
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable scene starts as _pick_child_scene(variants).
	var scene := _pick_child_scene(variants)
	### Local variable instance starts as a new node instance of scene.
	var instance := scene.instantiate()
	### Local variable group starts as instance as Node2D.
	var group := instance as Node2D
	### Only run the indented branch when group == null. Comparisons/and/or below decide eligibility.
	if group == null:
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()
		### Write this diagnostic message to Godot Output/Debugger: push_warning("Playing child scenes must have a Node2D root."). This message alone does not change gameplay.
		push_warning("Playing child scenes must have a Node2D root.")
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable feet starts as _child_feet(cured_child).
	var feet := _child_feet(cured_child)
	### Repeat the indented block for partner in partners. The loop variable changes on each pass.
	for partner in partners:
		### Increase feet by _child_feet(partner).
		feet += _child_feet(partner)
	### Divide feet using float(partners.size() + 1).
	feet /= float(partners.size() + 1)
	### Set group.position to healthy_children.to_local(feet). position is parent-local; global_position uses the canvas/world coordinate space.
	group.position = healthy_children.to_local(feet)
	### Store runtime metadata on this object for another callback/system to read. group.set_meta("combined", true)
	group.set_meta("combined", true)
	### Store runtime metadata on this object for another callback/system to read. group.set_meta("child_count", partners.size() + 1)
	group.set_meta("child_count", partners.size() + 1)
	### Store runtime metadata on this object for another callback/system to read. group.set_meta("child_gender", "group")
	group.set_meta("child_gender", "group")
	### Register this node in a named group so other scripts can find/filter it. group.add_to_group("level3_playing_groups")
	group.add_to_group("level3_playing_groups")
	### Attach the node to this parent so it enters the scene tree and receives callbacks. healthy_children.add_child(group)
	healthy_children.add_child(group)
	### Run _apply_child_sprite_size(group). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_apply_child_sprite_size(group)
	### Repeat the indented block for partner in partners. The loop variable changes on each pass.
	for partner in partners:
		### Store runtime metadata on this object for another callback/system to read. partner.set_meta("combined", true)
		partner.set_meta("combined", true)
		### Hide this CanvasItem; it remains in the scene tree. partner.hide()
		partner.hide()
		### Only run the indented branch when selected_healthy_student == partner. Comparisons/and/or below decide eligibility.
		if selected_healthy_student == partner:
			### Set selected_healthy_student to group.
			selected_healthy_student = group
		### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. partner.queue_free()
		partner.queue_free()
	### Return true (enabled/yes) to the caller and stop this function.
	return true


### _apply_child_sprite_size: Applies child sprite size. Follow the statements below for the exact conditions and data changes.
### Inputs: child: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _apply_child_sprite_size(child: Node2D) -> void:
	### Local variable sprite starts as child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
	var sprite := child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation). Comparisons/and/or below decide eligibility.
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		### Stop this function now; no later statements in this call run.
		return
	### Local variable reference starts as float(child.get_meta("child_reference_height", 0.0)).
	var reference := float(child.get_meta("child_reference_height", 0.0))
	### Only run the indented branch when reference <= 0.0 and sprite.sprite_frames.get_frame_count(sprite.animation) > 0. Comparisons/and/or below decide eligibility.
	if reference <= 0.0 and sprite.sprite_frames.get_frame_count(sprite.animation) > 0:
		### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation, 0).
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
		### Only run the indented branch when texture != null. Comparisons/and/or below decide eligibility.
		if texture != null:
			### Local variable image starts as texture.get_image().
			var image := texture.get_image()
			### Set reference to float(image.get_used_rect().size.y) if image != null else float(texture.get_height()); choose the first value when the condition is true, otherwise the second.
			reference = float(image.get_used_rect().size.y) if image != null else float(texture.get_height())
	### Only run the indented branch when reference > 0.0. Comparisons/and/or below decide eligibility.
	if reference > 0.0:
		### Local variable direction starts as Vector2(-1.0 if sprite.scale.x < 0.0 else 1.0, -1.0 if sprite.scale.y < 0.0 else 1.0) (x and y coordinates).
		var direction := Vector2(-1.0 if sprite.scale.x < 0.0 else 1.0, -1.0 if sprite.scale.y < 0.0 else 1.0)
		### Set sprite.scale to direction * (child_sprite_height / reference).
		sprite.scale = direction * (child_sprite_height / reference)


### _child_visible_bounds: Child visible bounds. Follow the statements below for the exact conditions and data changes.
### Inputs: child: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _child_visible_bounds(child: Node2D) -> Rect2:
	### Local variable sprite starts as child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
	var sprite := child.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation). Comparisons/and/or below decide eligibility.
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		### Return Rect2(child.global_position - Vector2(16, 32), Vector2(32, 64)) to the caller and stop this function.
		return Rect2(child.global_position - Vector2(16, 32), Vector2(32, 64))
	### Local variable frames starts as sprite.sprite_frames.
	var frames := sprite.sprite_frames
	### Local variable key starts as "%d:%s:%s:%s" % [frames.get_instance_id(), sprite.animation, sprite.centered, sprite.offset].
	var key := "%d:%s:%s:%s" % [frames.get_instance_id(), sprite.animation, sprite.centered, sprite.offset]
	### Local variable local_bounds is declared here; its type constrains values assigned later.
	var local_bounds: Rect2
	### Only run the indented branch when _child_sprite_bounds_cache.has(key). Comparisons/and/or below decide eligibility.
	if _child_sprite_bounds_cache.has(key):
		### Set local_bounds to _child_sprite_bounds_cache[key].
		local_bounds = _child_sprite_bounds_cache[key]
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Local variable found starts as false (disabled/no).
		var found := false
		### Repeat the indented block for index in range(frames.get_frame_count(sprite.animation)). The loop variable changes on each pass.
		for index in range(frames.get_frame_count(sprite.animation)):
			### Local variable texture starts as frames.get_frame_texture(sprite.animation, index).
			var texture := frames.get_frame_texture(sprite.animation, index)
			### Only run the indented branch when texture == null. Comparisons/and/or below decide eligibility.
			if texture == null:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable image starts as texture.get_image().
			var image := texture.get_image()
			### Local variable used starts as Rect2(Vector2.ZERO, texture.get_size()) if image == null else Rect2(image.get_used_rect()); choose the first value when the condition is true, otherwise the second.
			var used := Rect2(Vector2.ZERO, texture.get_size()) if image == null else Rect2(image.get_used_rect())
			### Only run the indented branch when not used.has_area(). Comparisons/and/or below decide eligibility.
			if not used.has_area():
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Increase used.position by sprite.offset - (texture.get_size() * 0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second. position is parent-local; global_position uses the canvas/world coordinate space.
			used.position += sprite.offset - (texture.get_size() * 0.5 if sprite.centered else Vector2.ZERO)
			### Set local_bounds to local_bounds.merge(used) if found else used; choose the first value when the condition is true, otherwise the second.
			local_bounds = local_bounds.merge(used) if found else used
			### Set found to true (enabled/yes).
			found = true
		### Only run the indented branch when not found. Comparisons/and/or below decide eligibility.
		if not found:
			### Set local_bounds to sprite.get_rect().
			local_bounds = sprite.get_rect()
		### Set _child_sprite_bounds_cache[key] to local_bounds.
		_child_sprite_bounds_cache[key] = local_bounds
	### Only run the indented branch when sprite.flip_h. Comparisons/and/or below decide eligibility.
	if sprite.flip_h:
		### Set local_bounds.position.x to -local_bounds.end.x.
		local_bounds.position.x = -local_bounds.end.x
	### Only run the indented branch when sprite.flip_v. Comparisons/and/or below decide eligibility.
	if sprite.flip_v:
		### Set local_bounds.position.y to -local_bounds.end.y.
		local_bounds.position.y = -local_bounds.end.y
	### Local variable transform starts as sprite.get_global_transform().
	var transform := sprite.get_global_transform()
	### Local variable bounds starts as Rect2(transform * local_bounds.position, Vector2.ZERO).
	var bounds := Rect2(transform * local_bounds.position, Vector2.ZERO)
	### Repeat the indented block for corner in [Vector2(local_bounds.end.x, local_bounds.position.y), local_bounds.end, Vector2(local_bounds.position.x, local_bounds.end.y)]. The loop variable changes on each pass.
	for corner in [Vector2(local_bounds.end.x, local_bounds.position.y), local_bounds.end, Vector2(local_bounds.position.x, local_bounds.end.y)]:
		### Set bounds to bounds.expand(transform * corner).
		bounds = bounds.expand(transform * corner)
	### Return bounds to the caller and stop this function.
	return bounds


### _cured_child_candidate_is_clear: Cured child candidate is clear. Follow the statements below for the exact conditions and data changes.
### Inputs: bounds: Rect2, area: Rect2, obstacles: Array[Rect2]. Callers supply these values; a value after = is the fallback when omitted.
func _cured_child_candidate_is_clear(bounds: Rect2, area: Rect2, obstacles: Array[Rect2]) -> bool:
	### Only run the indented branch when not area.encloses(bounds). Comparisons/and/or below decide eligibility.
	if not area.encloses(bounds):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Repeat the indented block for obstacle in obstacles. The loop variable changes on each pass.
	for obstacle in obstacles:
		### Only run the indented branch when bounds.grow(cured_child_clearance).intersects(obstacle). Comparisons/and/or below decide eligibility.
		if bounds.grow(cured_child_clearance).intersects(obstacle):
			### Return false (disabled/no) to the caller and stop this function.
			return false
	### Return true (enabled/yes) to the caller and stop this function.
	return true


### _cured_child_offset_cost: Cured child offset cost. Follow the statements below for the exact conditions and data changes.
### Inputs: offset: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _cured_child_offset_cost(offset: Vector2) -> float:
	# Prefer a small sideways step to changing the child's depth on the playground.
	### Return offset.length_squared() + absf(offset.y) * child_sprite_height to the caller and stop this function.
	return offset.length_squared() + absf(offset.y) * child_sprite_height


### _move_cured_child_clear: Searches nearby valid positions for the newly healthy child so its visible sprite does not cover another child.
### Inputs: child: Node2D, cured_monster: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _move_cured_child_clear(child: Node2D, cured_monster: Node2D) -> void:
	### Local variable bounds starts as _child_visible_bounds(child).
	var bounds := _child_visible_bounds(child)
	### Local variable obstacles starts as an empty ordered list.
	var obstacles: Array[Rect2] = []
	### Repeat the indented block for node in healthy_children.get_children() + monster_container.get_children(). The loop variable changes on each pass.
	for node in healthy_children.get_children() + monster_container.get_children():
		### Local variable other starts as node as Node2D.
		var other := node as Node2D
		### Only run the indented branch when other == null or other == child or other == cured_monster or other.is_queued_for_deletion() or not other.is_visible_in_tree(). Comparisons/and/or below decide eligibility.
		if other == null or other == child or other == cured_monster or other.is_queued_for_deletion() or not other.is_visible_in_tree():
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Add an item to the end of this ordered list. obstacles.append(_child_visible_bounds(other))
		obstacles.append(_child_visible_bounds(other))
	### Local variable overlaps starts as false (disabled/no).
	var overlaps := false
	### Repeat the indented block for obstacle in obstacles. The loop variable changes on each pass.
	for obstacle in obstacles:
		### Only run the indented branch when bounds.grow(cured_child_clearance).intersects(obstacle). Comparisons/and/or below decide eligibility.
		if bounds.grow(cured_child_clearance).intersects(obstacle):
			### Set overlaps to true (enabled/yes).
			overlaps = true
			### Leave this loop immediately, then continue after the loop.
			break
	### Only run the indented branch when not overlaps. Comparisons/and/or below decide eligibility.
	if not overlaps:
		### Stop this function now; no later statements in this call run.
		return
	# Stay in the playground, above the food conveyor, at the existing scene scale.
	### Local variable scene_rect starts as get_global_rect().
	var scene_rect := get_global_rect()
	### Local variable area starts as Rect2(scene_rect.position + scene_rect.size * Vector2(0.04, 0.55), scene_rect.size * Vector2(0.92, 0.34)).
	var area := Rect2(scene_rect.position + scene_rect.size * Vector2(0.04, 0.55), scene_rect.size * Vector2(0.92, 0.34))
	### Local variable xs starts as [0.0, area.position.x - bounds.position.x, area.end.x - bounds.end.x].
	var xs: Array[float] = [0.0, area.position.x - bounds.position.x, area.end.x - bounds.end.x]
	### Local variable ys starts as [0.0, area.position.y - bounds.position.y, area.end.y - bounds.end.y].
	var ys: Array[float] = [0.0, area.position.y - bounds.position.y, area.end.y - bounds.end.y]
	### Repeat the indented block for obstacle in obstacles. The loop variable changes on each pass.
	for obstacle in obstacles:
		### Add an item to the end of this ordered list. xs.append(obstacle.position.x - cured_child_clearance - bounds.end.x)
		xs.append(obstacle.position.x - cured_child_clearance - bounds.end.x)
		### Add an item to the end of this ordered list. xs.append(obstacle.end.x + cured_child_clearance - bounds.position.x)
		xs.append(obstacle.end.x + cured_child_clearance - bounds.position.x)
		### Add an item to the end of this ordered list. ys.append(obstacle.position.y - cured_child_clearance - bounds.end.y)
		ys.append(obstacle.position.y - cured_child_clearance - bounds.end.y)
		### Add an item to the end of this ordered list. ys.append(obstacle.end.y + cured_child_clearance - bounds.position.y)
		ys.append(obstacle.end.y + cured_child_clearance - bounds.position.y)
	### Local variable candidates starts as an empty ordered list.
	var candidates: Array[Vector2] = []
	### Repeat the indented block for x in xs. The loop variable changes on each pass.
	for x in xs:
		### Repeat the indented block for y in ys. The loop variable changes on each pass.
		for y in ys:
			### Add an item to the end of this ordered list. candidates.append(Vector2(x, y))
			candidates.append(Vector2(x, y))
	### Run candidates.sort_custom(func(first: Vector2, second: Vector2) -> bool: return _cured_child_offset_cost(first) < _cured_child_offset_cost(s.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
	candidates.sort_custom(func(first: Vector2, second: Vector2) -> bool: return _cured_child_offset_cost(first) < _cured_child_offset_cost(second))
	### Repeat the indented block for offset in candidates. The loop variable changes on each pass.
	for offset in candidates:
		### Only run the indented branch when _cured_child_candidate_is_clear(Rect2(bounds.position + offset, bounds.size), area, obstacles). Comparisons/and/or below decide eligibility.
		if _cured_child_candidate_is_clear(Rect2(bounds.position + offset, bounds.size), area, obstacles):
			### Increase child.global_position by offset. position is parent-local; global_position uses the canvas/world coordinate space.
			child.global_position += offset
			### Stop this function now; no later statements in this call run.
			return
