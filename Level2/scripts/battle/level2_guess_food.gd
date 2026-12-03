### SCRIPT PURPOSE: Runs the Level 2 food-category matching round, basket drops, questions, timers, stars and rewards.
### HOW TO EDIT: Select the Level2Canteen root to edit Easy/Normal/Hard question counts, required correct answers and time limits. Food Scenes provides the deck; food resources define category membership.
### USED BY: res://Level2/scenes/battle/battle_scene_level2_canteen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### The same 15 foods use 85% of their original size on the conveyors.
const SMALLER_FOODS = [
	"avocado", "broccoli", "eggplant", "pineapple", "strawberry",
	"beefstake", "crab", "mungo_bean", "shrimp", "tofu",
	"biscuit", "noodle", "pancake", "sweet_potato", "taro_root",
]

func _food_size_factor() -> float:
	return 0.85 if current_food.food_name in SMALLER_FOODS else 1.0

### Declare round_started, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal round_started
### Declare answer_classified(is_correct: bool), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal answer_classified(is_correct: bool)
### Declare round_finished, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal round_finished

### Constant CATEGORIES = [ FoodData.FoodCategory.GO, FoodData.FoodCategory.GLOW, FoodData.FoodCategory.GROW, ]. Used as a shared fixed value; change its definition rather than assigning it later.
const CATEGORIES: Array[FoodData.FoodCategory] = [
	FoodData.FoodCategory.GO, FoodData.FoodCategory.GLOW, FoodData.FoodCategory.GROW,
]
### Constant CATEGORY_NAMES = ["GO", "GLOW", "GROW"]. Used as a shared fixed value; change its definition rather than assigning it later.
const CATEGORY_NAMES := ["GO", "GLOW", "GROW"]
### Inspector heading @export_group("Answer Feedback"). This organizes fields; it does not change their values or gameplay.
### Restore difficulty, answer progress and passing target beside the time.
### Turn off for a time-only display; neither mode changes answer classification or rewards.
@export_group("Status Display")
@export var show_detailed_status: bool = true

@export_group("Answer Feedback")
### feedback_seconds: Feedback seconds timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.05,10.0,0.05,"suffix:s") var feedback_seconds: float = 1.1
### Constant SHOP_STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP_STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### Constant TOKEN_UNLOCKS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_UNLOCKS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Constant GAME_OVER_SCENE = the resource loaded from "res://Shared/scenes/ui/game_over.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const GAME_OVER_SCENE := preload("res://Shared/scenes/ui/game_over.tscn")
### Constant VICTORY_SCENE = "res://Shared/scenes/victory/victory_screen.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const VICTORY_SCENE := "res://Shared/scenes/victory/victory_screen.tscn"
### Constant LEVEL_ID = "canteen_level_2". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_ID := "canteen_level_2"
### Constant LEVEL_MAP = "res://Shared/scenes/level_map/level_map.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const LEVEL_MAP := "res://Shared/scenes/level_map/level_map.tscn"

### Inspector heading @export_group("Shop Rewards"). This organizes fields; it does not change their values or gameplay.
@export_group("Shop Rewards")
### victory_coin_reward: Coin amount granted for winning this level, separate from collected gold pickups.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 1000000, 1) var victory_coin_reward: int = 100
### Inspector heading @export_group(""). This organizes fields; it does not change their values or gameplay.
@export_group("")

### food_scenes: Scene template(s) for food scenes. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_scenes: Array[PackedScene] = []
### canteen_background: Background texture assigned to the Level 2 scene.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var canteen_background: Texture2D
### food_drag_preview_scene: Scene template(s) for food drag preview scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_drag_preview_scene: PackedScene = preload("res://Level2/scenes/ui/food_drag_preview.tscn")
### save_progress_on_pass: Write Level 2 completion progress when the pass condition is met.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var save_progress_on_pass: bool = false

### Inspector heading @export_group("Food Card Frames"). This organizes fields; it does not change their values or gameplay.
@export_group("Food Card Frames")
### go_card_style: StyleBoxTexture used for the Level 2 food card when its food is GO.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var go_card_style: StyleBoxTexture
### glow_card_style: StyleBoxTexture used for the Level 2 food card when its food is GLOW.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var glow_card_style: StyleBoxTexture
### grow_card_style: StyleBoxTexture used for the Level 2 food card when its food is GROW.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_card_style: StyleBoxTexture

### Inspector heading @export_group("Easy"). This organizes fields; it does not change their values or gameplay.
@export_group("Easy")
### easy_questions: Easy number of questions in a Level 2 round.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var easy_questions: int = 10
### easy_minimum_correct: Easy correct answers required to pass Level 2.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var easy_minimum_correct: int = 6
### easy_two_stars: Easy correct-answer threshold for two Level 2 stars.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var easy_two_stars: int = 8
### easy_three_stars: Easy correct-answer threshold for three Level 2 stars.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var easy_three_stars: int = 9
### easy_time_limit: Easy battle time limit in seconds; larger values allow more time.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0) var easy_time_limit: float = 180.0

### Inspector heading @export_group("Normal"). This organizes fields; it does not change their values or gameplay.
@export_group("Normal")
### normal_questions: Normal number of questions in a Level 2 round.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var normal_questions: int = 15
### normal_minimum_correct: Normal correct answers required to pass Level 2.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var normal_minimum_correct: int = 11
### normal_two_stars: Normal correct-answer threshold for two Level 2 stars.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var normal_two_stars: int = 13
### normal_three_stars: Normal correct-answer threshold for three Level 2 stars.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var normal_three_stars: int = 14
### normal_time_limit: Normal battle time limit in seconds; larger values allow more time.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0) var normal_time_limit: float = 240.0

### Inspector heading @export_group("Hard"). This organizes fields; it does not change their values or gameplay.
@export_group("Hard")
### hard_questions: Hard number of questions in a Level 2 round.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var hard_questions: int = 20
### hard_minimum_correct: Hard correct answers required to pass Level 2.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var hard_minimum_correct: int = 16
### hard_two_stars: Hard correct-answer threshold for two Level 2 stars.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var hard_two_stars: int = 18
### hard_three_stars: Hard correct-answer threshold for three Level 2 stars.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100) var hard_three_stars: int = 19
### hard_time_limit: Hard battle time limit in seconds; larger values allow more time.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 3600.0) var hard_time_limit: float = 300.0

### Wait until this node is ready, then store background = the scene node %Background (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var background: TextureRect = %Background
### Wait until this node is ready, then store status = the scene node %Status (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var status: Label = %Status
### Wait until this node is ready, then store card = the scene node %FoodCard (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var card: Panel = %FoodCard
### Wait until this node is ready, then store food_display = the scene node %FoodDisplay (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var food_display: Node2D = %FoodDisplay
### Wait until this node is ready, then store feedback = the scene node %Feedback (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var feedback: Label = %Feedback
### Wait until this node is ready, then store result = the scene node %Result (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var result: Control = %Result
### Wait until this node is ready, then store result_text = the scene node %ResultText (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var result_text: Label = %ResultText
### Wait until this node is ready, then store baskets = the scene node %Baskets (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var baskets: Control = %Baskets
### Wait until this node is ready, then store feedback_timer = the scene node %FeedbackTimer (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var feedback_timer: Timer = %FeedbackTimer

### Runtime state difficulty starts as "easy". A normal var is not an Inspector setting; functions below update it during play.
var difficulty := "easy"
### Runtime state question_limit is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var question_limit: int
### Runtime state minimum_correct is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var minimum_correct: int
### Runtime state two_star_minimum is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var two_star_minimum: int
### Runtime state three_star_minimum is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var three_star_minimum: int
### Runtime state time_left is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var time_left: float
### Runtime state answered starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var answered := 0
### Runtime state correct starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var correct := 0
### Runtime state stars starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var stars := 0
### Runtime state running starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var running := false
### Runtime state accepting_answer starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var accepting_answer := false

### Runtime state available_foods starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var available_foods: Array[PackedScene] = []
### Runtime state deck starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var deck: Array[PackedScene] = []
### Runtime state previous_scene is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var previous_scene: PackedScene
### Runtime state current_food is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var current_food: FoodData
### Runtime state current_categories starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var current_categories: Array[int] = []
### Wait until this node is ready, then store token_drops = the scene node $CodexTokenDrops (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var token_drops = $CodexTokenDrops


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set background.texture to canteen_background.
	background.texture = canteen_background
	### Run card.set_drag_forwarding(_get_food_drag, Callable(), Callable()). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	card.set_drag_forwarding(_get_food_drag, Callable(), Callable())
	### Connect this signal to its callback: card.gui_input.connect(_food_voice_input). The callback runs when the event is emitted, not at connection time.
	card.gui_input.connect(_food_voice_input)
	### Repeat the indented block for i in range(CATEGORIES.size()). The loop variable changes on each pass.
	for i in range(CATEGORIES.size()):
		### Local variable basket starts as baskets.get_child(i) as Panel.
		var basket := baskets.get_child(i) as Panel
		### Run basket.set_drag_forwarding(Callable(), _can_drop_food.bind(i), _drop_food.bind(i)). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		basket.set_drag_forwarding(Callable(), _can_drop_food.bind(i), _drop_food.bind(i))
	### Connect this signal to its callback: card.resized.connect(_center_food). The callback runs when the event is emitted, not at connection time.
	card.resized.connect(_center_food)
	### Connect this signal to its callback: feedback_timer.timeout.connect(_next_question). The callback runs when the event is emitted, not at connection time.
	feedback_timer.timeout.connect(_next_question)
	### Connect this signal to its callback: %Retry.pressed.connect(_start_round). The callback runs when the event is emitted, not at connection time.
	%Retry.pressed.connect(_start_round)
	### Set %BackToMap.visible to ResourceLoader.exists(LEVEL_MAP). This controls display visibility; hidden nodes are not automatically removed.
	%BackToMap.visible = ResourceLoader.exists(LEVEL_MAP)
	### Connect this signal to its callback: %BackToMap.pressed.connect(_return_to_map). The callback runs when the event is emitted, not at connection time.
	%BackToMap.pressed.connect(_return_to_map)
	### Run _start_round(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_start_round()


### _start_round: Starts round. Follow the statements below for the exact conditions and data changes.
func _start_round() -> void:
	### Only run the indented branch when has_meta(SHOP_STATE.AWARDED_META). Comparisons/and/or below decide eligibility.
	if has_meta(SHOP_STATE.AWARDED_META):
		### Run remove_meta(SHOP_STATE.AWARDED_META). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		remove_meta(SHOP_STATE.AWARDED_META)
	### Local variable progress starts as the node at "/root/ProgressManager" (or null if absent).
	var progress := get_node_or_null("/root/ProgressManager")
	### Set difficulty to str(progress.get("current_difficulty")).to_lower() if progress else "easy"; choose the first value when the condition is true, otherwise the second.
	difficulty = str(progress.get("current_difficulty")).to_lower() if progress else "easy"
	### Choose a branch by comparing difficulty with the patterns below; _ is the default pattern.
	match difficulty:
		### Match this case/pattern "hard", then run its indented block.
		"hard":
			### Run _configure(hard_questions, hard_minimum_correct, hard_two_stars, hard_three_stars, hard_time_limit). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_configure(hard_questions, hard_minimum_correct, hard_two_stars, hard_three_stars, hard_time_limit)
		### Match this case/pattern "normal", then run its indented block.
		"normal":
			### Run _configure(normal_questions, normal_minimum_correct, normal_two_stars, normal_three_stars, normal_time_limit). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_configure(normal_questions, normal_minimum_correct, normal_two_stars, normal_three_stars, normal_time_limit)
		### Match this case/pattern _, then run its indented block.
		_:
			### Set difficulty to "easy".
			difficulty = "easy"
			### Run _configure(easy_questions, easy_minimum_correct, easy_two_stars, easy_three_stars, easy_time_limit). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_configure(easy_questions, easy_minimum_correct, easy_two_stars, easy_three_stars, easy_time_limit)

	### Stop this player/timer; this does not free its node. feedback_timer.stop()
	feedback_timer.stop()
	### Set answered to 0.
	answered = 0
	### Set correct to 0.
	correct = 0
	### Set stars to 0.
	stars = 0
	### Set previous_scene to null (no object/value assigned).
	previous_scene = null
	### Empty this list/dictionary before rebuilding it. deck.clear()
	deck.clear()
	### Run token_drops.discard(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	token_drops.discard()
	### Empty this list/dictionary before rebuilding it. available_foods.clear()
	available_foods.clear()
	### Repeat the indented block for scene in food_scenes. The loop variable changes on each pass.
	for scene in food_scenes:
		### Only run the indented branch when scene == null or available_foods.has(scene). Comparisons/and/or below decide eligibility.
		if scene == null or available_foods.has(scene):
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable instance starts as a new node instance of scene.
		var instance := scene.instantiate()
		### Local variable food starts as instance as FoodData.
		var food := instance as FoodData
		### Only run the indented branch when food and not food.get_level1_categories().is_empty() and _food_texture(food). Comparisons/and/or below decide eligibility.
		if food and not food.get_level1_categories().is_empty() and _food_texture(food):
			### Add an item to the end of this ordered list. available_foods.append(scene)
			available_foods.append(scene)
		### Destroy this temporary object immediately; do not use its reference afterwards. instance.free()
		instance.free()

	### Hide this CanvasItem; it remains in the scene tree. result.hide()
	result.hide()
	### Show this CanvasItem again. baskets.show()
	baskets.show()
	### Set running to not available_foods.is_empty().
	running = not available_foods.is_empty()
	### Only run the indented branch when running. Comparisons/and/or below decide eligibility.
	if running:
		### Run _next_question(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_next_question()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set accepting_answer to false (disabled/no).
		accepting_answer = false
		### Set feedback.text to "Assign GO, GLOW, or GROW food scenes in the Inspector.".
		feedback.text = "Assign GO, GLOW, or GROW food scenes in the Inspector."
	### Run _refresh_status(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_status()
	### Broadcast this event to connected listeners: round_started.emit(). Listeners may update UI, count progress or finish the run.
	round_started.emit()


### _configure: Configures . Follow the statements below for the exact conditions and data changes.
### Inputs: questions: int, passing: int, two_stars: int, three_stars: int, seconds: float. Callers supply these values; a value after = is the fallback when omitted.
func _configure(questions: int, passing: int, two_stars: int, three_stars: int, seconds: float) -> void:
	### Set question_limit to the larger value from maxi(questions, 1).
	question_limit = maxi(questions, 1)
	### Set minimum_correct to a value constrained to the lower/upper bounds in clampi(passing, 1, question_limit).
	minimum_correct = clampi(passing, 1, question_limit)
	### Set two_star_minimum to a value constrained to the lower/upper bounds in clampi(two_stars, minimum_correct, question_limit).
	two_star_minimum = clampi(two_stars, minimum_correct, question_limit)
	### Set three_star_minimum to a value constrained to the lower/upper bounds in clampi(three_stars, two_star_minimum, question_limit).
	three_star_minimum = clampi(three_stars, two_star_minimum, question_limit)
	### Set time_left to the larger value from maxf(seconds, 1.0).
	time_left = maxf(seconds, 1.0)


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(delta: float) -> void:
	### Only run the indented branch when not running. Comparisons/and/or below decide eligibility.
	if not running:
		### Stop this function now; no later statements in this call run.
		return
	### Set time_left to the larger value from maxf(time_left - delta, 0.0).
	time_left = maxf(time_left - delta, 0.0)
	### Only run the indented branch when time_left <= 0.0. Comparisons/and/or below decide eligibility.
	if time_left <= 0.0:
		### Run _finish(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(true)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _refresh_status(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_refresh_status()


### _next_question: Next question. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _next_question() -> void:
	### Only run the indented branch when not running. Comparisons/and/or below decide eligibility.
	if not running:
		### Stop this function now; no later statements in this call run.
		return
	### Run _remove_food(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_remove_food()
	### Only run the indented branch when deck.is_empty(). Comparisons/and/or below decide eligibility.
	if deck.is_empty():
		### Run deck.assign(available_foods). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		deck.assign(available_foods)
		### Run deck.shuffle(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		deck.shuffle()
		### Only run the indented branch when deck.size() > 1 and deck.back() == previous_scene. Comparisons/and/or below decide eligibility.
		if deck.size() > 1 and deck.back() == previous_scene:
			### Local variable repeated starts as deck.pop_back().
			var repeated: PackedScene = deck.pop_back()
			### Run deck.push_front(repeated). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			deck.push_front(repeated)

	### Set previous_scene to deck.pop_back().
	previous_scene = deck.pop_back()
	### Set current_food to a new node instance of previous_scene.
	current_food = previous_scene.instantiate() as FoodData
	### Set current_categories to current_food.get_level1_categories().
	current_categories = current_food.get_level1_categories()
	### Local variable frame_styles starts as [go_card_style, glow_card_style, grow_card_style].
	var frame_styles: Array[StyleBoxTexture] = [go_card_style, glow_card_style, grow_card_style]
	### Local variable frame_style starts as frame_styles[CATEGORIES.find(current_categories[0])].
	var frame_style := frame_styles[CATEGORIES.find(current_categories[0])]
	### Only run the indented branch when frame_style != null. Comparisons/and/or below decide eligibility.
	if frame_style != null:
		### Run card.add_theme_stylebox_override("panel", frame_style). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		card.add_theme_stylebox_override("panel", frame_style)
	### Stop this player/timer; this does not free its node. current_food.stop()
	current_food.stop()
	# Keep the original art. Scale the instance to fit the question card.
	### Local variable texture starts as _food_texture(current_food).
	var texture := _food_texture(current_food)
	### Local variable longest_edge starts as the larger value from maxf(texture.get_width(), texture.get_height()).
	var longest_edge := maxf(texture.get_width(), texture.get_height())
	### Set current_food.scale to Vector2.ONE * (154.0 / longest_edge) (x and y coordinates).
	current_food.scale = Vector2.ONE * (154.0 * _food_size_factor() / longest_edge)
	### Set current_food.offset to Vector2.ZERO (x and y coordinates).
	current_food.offset = Vector2.ZERO
	### Set current_food.centered to true (enabled/yes).
	current_food.centered = true
	### Attach the node to this parent so it enters the scene tree and receives callbacks. food_display.add_child(current_food)
	food_display.add_child(current_food)
	### Run _center_food(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_center_food()
	### Set accepting_answer to true (enabled/yes).
	accepting_answer = true
	### Set feedback.text to "Drag the food into the correct basket.".
	feedback.text = "Drag the food into the correct basket."
	### Run _refresh_status(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_status()


### _food_texture: Food texture. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: food: FoodData. Callers supply these values; a value after = is the fallback when omitted.
func _food_texture(food: FoodData) -> Texture2D:
	### Only run the indented branch when food.sprite_frames == null or not food.sprite_frames.has_animation(food.animation). Comparisons/and/or below decide eligibility.
	if food.sprite_frames == null or not food.sprite_frames.has_animation(food.animation):
		### Return null (no object/value assigned) to the caller and stop this function.
		return null
	### Only run the indented branch when food.sprite_frames.get_frame_count(food.animation) == 0. Comparisons/and/or below decide eligibility.
	if food.sprite_frames.get_frame_count(food.animation) == 0:
		### Return null (no object/value assigned) to the caller and stop this function.
		return null
	### Return food.sprite_frames.get_frame_texture(food.animation, 0) to the caller and stop this function.
	return food.sprite_frames.get_frame_texture(food.animation, 0)


### _center_food: Center food. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _center_food() -> void:
	### Set food_display.position to card.size * 0.5. position is parent-local; global_position uses the canvas/world coordinate space.
	food_display.position = card.size * 0.5


### _get_food_drag: Returns food drag. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: _position: Vector2. Callers supply these values; a value after = is the fallback when omitted.
func _get_food_drag(_position: Vector2) -> Variant:
	### Only run the indented branch when not accepting_answer or not is_instance_valid(current_food). Comparisons/and/or below decide eligibility.
	if not accepting_answer or not is_instance_valid(current_food):
		### Return null (no object/value assigned) to the caller and stop this function.
		return null

	### Local variable preview_root starts as a new node instance of food_drag_preview_scene.
	var preview_root := food_drag_preview_scene.instantiate() as Control
	### Local variable preview starts as preview_root.get_node("FoodImage") as TextureRect.
	var preview := preview_root.get_node("FoodImage") as TextureRect
	### Set preview.texture to _food_texture(current_food).
	preview.texture = _food_texture(current_food)
	var preview_center := preview.position + preview.size * 0.5
	preview.size *= _food_size_factor()
	preview.position = preview_center - preview.size * 0.5
	### Run card.set_drag_preview(preview_root). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	card.set_drag_preview(preview_root)
	### The real food is hidden while dragging, so display its name on the preview instead.
	var preview_name := preview_root.get_node_or_null("FoodNameLabel")
	if preview_name != null:
		preview_name.call_deferred("show_food_name", current_food.food_name)

	### Hide this CanvasItem; it remains in the scene tree. current_food.hide()
	current_food.hide()
	### Only the moving preview should show the name while the real food is hidden.
	var original_name := current_food.get_node_or_null("FoodNameLabel")
	if original_name != null:
		original_name.hide()
	### Return current_food.get_instance_id() to the caller and stop this function.
	return current_food.get_instance_id()


### _notification: Receives engine lifecycle notifications; the branch below chooses which notification requires a refresh.
### Inputs: what: int. Callers supply these values; a value after = is the fallback when omitted.
func _notification(what: int) -> void:
	### Only run the indented branch when what == NOTIFICATION_DRAG_END and accepting_answer and is_instance_valid(current_food). Comparisons/and/or below decide eligibility.
	if what == NOTIFICATION_DRAG_END and accepting_answer and is_instance_valid(current_food):
		### Show this CanvasItem again. current_food.show()
		current_food.show()


### _can_drop_food: Checks whether the current dragged data and basket can accept a drop; correctness is evaluated separately after acceptance.
### Inputs: _position: Vector2, data: Variant, _basket: int. Callers supply these values; a value after = is the fallback when omitted.
func _can_drop_food(_position: Vector2, data: Variant, _basket: int) -> bool:
	### Return ( running and accepting_answer and is_instance_valid(current_food) and data is int and data == current_food.get_instance_id() ) to the caller and stop this function.
	return (
		running and accepting_answer and is_instance_valid(current_food)
		and data is int and data == current_food.get_instance_id()
	)


### _drop_food: Accepts a Level 2 basket drop, checks food category membership and updates score/feedback before the next question.
### Inputs: drop_position: Vector2, data: Variant, basket: int. Callers supply these values; a value after = is the fallback when omitted.
func _drop_food(drop_position: Vector2, data: Variant, basket: int) -> void:
	### Only run the indented branch when not _can_drop_food(drop_position, data, basket). Comparisons/and/or below decide eligibility.
	if not _can_drop_food(drop_position, data, basket):
		### Stop this function now; no later statements in this call run.
		return
	### Basket accepted the drop: play Eaten for any basket; category correctness is checked separately below.
	### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
	### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
	var game_audio := get_node_or_null("/root/GameAudio")
	### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
	if game_audio:
		### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_eaten")
		game_audio.call("play_eaten")
	### Set accepting_answer to false (disabled/no).
	accepting_answer = false
	### Increase answered by 1.
	answered += 1
	### Local variable name_text starts as current_food.food_name.capitalize().
	var food_display_names := {"egg": "Hard Boiled Egg", "beefstake": "Beefsteak", "mungo_bean": "Mung Bean", "noodle": "Noodles"}
	var name_text: String = food_display_names.get(current_food.food_name, current_food.food_name.capitalize())
	### Local variable answer_is_correct starts as current_categories.has(CATEGORIES[basket]).
	var answer_is_correct: bool = current_categories.has(CATEGORIES[basket])
	### Only run the indented branch when answer_is_correct. Comparisons/and/or below decide eligibility.
	if answer_is_correct:
		### Increase correct by 1.
		correct += 1
		### Local variable food_id starts as StringName(current_food.food_name.strip_edges().to_lower()).
		var food_id := StringName(current_food.food_name.strip_edges().to_lower())
		### Only run the indented branch when not TOKEN_UNLOCKS.ENTRIES.has(food_id). Comparisons/and/or below decide eligibility.
		if not TOKEN_UNLOCKS.ENTRIES.has(food_id):
			### Local variable basket_control starts as baskets.get_child(basket) as Control.
			var basket_control := baskets.get_child(basket) as Control
			### Run token_drops.offer(food_id, basket_control.get_global_transform_with_canvas() * drop_position). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			token_drops.offer(food_id, basket_control.get_global_transform_with_canvas() * drop_position)
		### Set feedback.text to "Correct! %s belongs in %s." % [name_text, CATEGORY_NAMES[basket]].
		feedback.text = "Correct! %s belongs in %s." % [name_text, CATEGORY_NAMES[basket]]
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Local variable valid_names starts as an empty ordered list.
		var valid_names: PackedStringArray = []
		### Repeat the indented block for category in current_categories. The loop variable changes on each pass.
		for category in current_categories:
			### Add an item to the end of this ordered list. valid_names.append(CATEGORY_NAMES[CATEGORIES.find(category)])
			valid_names.append(CATEGORY_NAMES[CATEGORIES.find(category)])
		### Set feedback.text to "Incorrect. %s belongs in %s." % [name_text, " or ".join(valid_names)].
		feedback.text = "Incorrect. %s belongs in %s." % [name_text, " or ".join(valid_names)]
	### Run _remove_food(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_remove_food()
	### Run _refresh_status(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_status()
	### Only run the indented branch when answered >= question_limit. Comparisons/and/or below decide eligibility.
	if answered >= question_limit:
		### Run _finish(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_finish(false)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Start/restart this timer or process using the supplied arguments. feedback_timer.start(feedback_seconds)
		feedback_timer.start(feedback_seconds)
	### Broadcast this event to connected listeners: answer_classified.emit(answer_is_correct). Listeners may update UI, count progress or finish the run.
	answer_classified.emit(answer_is_correct)


### _remove_food: Removes food. Follow the statements below for the exact conditions and data changes.
func _remove_food() -> void:
	### Only run the indented branch when is_instance_valid(current_food). Comparisons/and/or below decide eligibility.
	if is_instance_valid(current_food):
		### Hide this CanvasItem; it remains in the scene tree. current_food.hide()
		current_food.hide()
		### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. current_food.queue_free()
		current_food.queue_free()
	### Set current_food to null (no object/value assigned).
	current_food = null


### _finish: Ends this flow and applies the branches below; arguments determine whether it is a skip, timeout or another completion case.
### Inputs: timed_out: bool. Callers supply these values; a value after = is the fallback when omitted.
func _finish(timed_out: bool) -> void:
	### Only run the indented branch when not running. Comparisons/and/or below decide eligibility.
	if not running:
		### Stop this function now; no later statements in this call run.
		return
	### Set running to false (disabled/no).
	running = false
	### Set accepting_answer to false (disabled/no).
	accepting_answer = false
	### Stop this player/timer; this does not free its node. feedback_timer.stop()
	feedback_timer.stop()
	### Run _remove_food(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_remove_food()
	### Only run the indented branch when correct >= minimum_correct. Comparisons/and/or below decide eligibility.
	if correct >= minimum_correct:
		### Set stars to 1.
		stars = 1
		### Only run the indented branch when correct >= three_star_minimum. Comparisons/and/or below decide eligibility.
		if correct >= three_star_minimum:
			### Set stars to 3.
			stars = 3
		### Otherwise, try this condition: correct >= two_star_minimum. Comparisons/and/or below decide eligibility.
		elif correct >= two_star_minimum:
			### Set stars to 2.
			stars = 2

	### Local variable progress starts as the node at "/root/ProgressManager" (or null if absent).
	var progress := get_node_or_null("/root/ProgressManager")
	### Only run the indented branch when stars > 0 and progress. Comparisons/and/or below decide eligibility.
	if stars > 0 and progress:
		### Run progress.set("current_run_stars", stars). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		progress.set("current_run_stars", stars)
		### Run progress.set("last_completed_level_id", LEVEL_ID). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		progress.set("last_completed_level_id", LEVEL_ID)
		### Only run the indented branch when save_progress_on_pass and progress.has_method("save_level_stars"). Comparisons/and/or below decide eligibility.
		if save_progress_on_pass and progress.has_method("save_level_stars"):
			### Invoke the method named by the string at runtime; spelling must match the target script. progress.call("save_level_stars", difficulty, LEVEL_ID, stars)
			progress.call("save_level_stars", difficulty, LEVEL_ID, stars)

	### Only run the indented branch when timed_out. Comparisons/and/or below decide eligibility.
	if timed_out:
		### Set feedback.text to "Time’s up!".
		feedback.text = "Time’s up!"
	### Hide this CanvasItem; it remains in the scene tree. baskets.hide()
	baskets.hide()
	### Run _refresh_status(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_status()
	### Broadcast this event to connected listeners: round_finished.emit(). Listeners may update UI, count progress or finish the run.
	round_finished.emit()
	### Only run the indented branch when stars > 0. Comparisons/and/or below decide eligibility.
	if stars > 0:
		### Confirmed victory: play Win once before rewards and the result-screen transition.
		### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
		### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
		var game_audio := get_node_or_null("/root/GameAudio")
		### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
		if game_audio:
			### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_win")
			game_audio.call("play_win")
		### Local variable coin_error starts as SHOP_STATE.award_victory(self, victory_coin_reward).
		var coin_error := SHOP_STATE.award_victory(self, victory_coin_reward)
		### Only run the indented branch when coin_error != OK. Comparisons/and/or below decide eligibility.
		if coin_error != OK:
			### Write this diagnostic message to Godot Output/Debugger: push_error("[Shop] Victory coins could not be saved: " + error_string(coin_error)). This message alone does not change gameplay.
			push_error("[Shop] Victory coins could not be saved: " + error_string(coin_error))
		### Local variable rewards starts as await token_drops.finish_victory().
		var rewards: PackedStringArray = await token_drops.finish_victory()
		### Only run the indented branch when progress. Comparisons/and/or below decide eligibility.
		if progress:
			### Store runtime metadata on this object for another callback/system to read. progress.set_meta(TOKEN_UNLOCKS.REWARD_META, rewards)
			progress.set_meta(TOKEN_UNLOCKS.REWARD_META, rewards)
		### Schedule get_tree().call_deferred("change_scene_to_file", VICTORY_SCENE) for a safe deferred call after the current work, rather than mutating the scene tree immediately.
		preload("res://Shared/scripts/ui/victory_screen.gd").capture_battle_backdrop(get_viewport())
		get_tree().call_deferred("change_scene_to_file", VICTORY_SCENE)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Confirmed loss: play Lose once before opening the game-over screen.
		### GameAudio is the persistent autoload; its scene contains the editable sounds and volumes.
		### Local variable game_audio starts as the node at "/root/GameAudio" (or null if absent).
		var game_audio := get_node_or_null("/root/GameAudio")
		### Only run the indented branch when game_audio. Comparisons/and/or below decide eligibility.
		if game_audio:
			### Invoke the method named by the string at runtime; spelling must match the target script. game_audio.call("play_lose")
			game_audio.call("play_lose")
		### Run token_drops.discard(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		token_drops.discard()
		### Local variable layer starts as a new CanvasLayer object.
		var layer := CanvasLayer.new()
		### Set layer.layer to 100.
		layer.layer = 100
		### Run add_child(layer). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		add_child(layer)
		### Local variable screen starts as a new node instance of GAME_OVER_SCENE.
		var screen := GAME_OVER_SCENE.instantiate()
		### Run screen.set("failure_message", "You didn’t match enough foods correctly!"). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		screen.set("failure_message", "You didn’t match enough foods correctly!")
		### Attach the node to this parent so it enters the scene tree and receives callbacks. layer.add_child(screen)
		layer.add_child(screen)


### _return_to_map: Returns to map. Follow the statements below for the exact conditions and data changes.
func _return_to_map() -> void:
	### Local variable error starts as get_tree().change_scene_to_file(LEVEL_MAP).
	var error := get_tree().change_scene_to_file(LEVEL_MAP)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set feedback.text to "Could not open the Level Map.".
		feedback.text = "Could not open the Level Map."


### _refresh_status: Refreshes status. Follow the statements below for the exact conditions and data changes.
func _refresh_status() -> void:
	### Local variable seconds starts as ceili(time_left).
	var seconds := ceili(time_left)
	### Local variable text starts as "%02d:%02d" % [floori(seconds / 60.0), seconds % 60].
	var text := "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]
	if show_detailed_status:
		### Read the current round values rather than resetting them; the time still rounds up as before.
		text = ("%s   •   Answered %d / %d   •   Correct %d / %d to pass\nTime left  %02d:%02d"
			% [difficulty.capitalize(), answered, question_limit, correct, minimum_correct,
				floori(seconds / 60.0), seconds % 60])

	### Only run the indented branch when status.text != text. Comparisons/and/or below decide eligibility.
	if status.text != text:
		### Set status.text to text.
		status.text = text


### _food_voice_input: Food voice input. Follow the statements below for the exact conditions and data changes.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _food_voice_input(event: InputEvent) -> void:
	### Local variable mouse_press starts as event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed.
	var mouse_press: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	### Local variable touch_press starts as event is InputEventScreenTouch and event.pressed.
	var touch_press: bool = event is InputEventScreenTouch and event.pressed
	### Only run the indented branch when accepting_answer and (mouse_press or touch_press) and is_instance_valid(current_food). Comparisons/and/or below decide eligibility.
	if accepting_answer and (mouse_press or touch_press) and is_instance_valid(current_food):
		### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_node", current_food)
		get_node("/root/FoodVoice").call("play_node", current_food)
		var name_label := current_food.get_node_or_null("FoodNameLabel")
		if name_label != null:
			name_label.call("show_food_name", current_food.food_name)

