### SCRIPT PURPOSE: Shows the selected child GO/GLOW/GROW gauges overhead, fits them on screen and remembers random food shapes per child.
### HOW TO EDIT: Edit Follow Selected Student, Overhead Offset, minimum column width and Food Silhouette Catalog. Random shape selection uses its own RNG so gameplay randomness is unaffected.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn, res://Level3/scenes/ui/student_nutrition_ui.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CanvasLayer: this base supplies the node/resource behavior used by the script.
extends CanvasLayer
# Independent adaptation of the original Cafeteria liquid nutrition UI.
### display_position: Fallback nutrition UI position when not following a selected student.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var display_position := Vector2(800, 20)
### follow_selected_student: Position nutrition UI above the selected child instead of using a fixed display position.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var follow_selected_student: bool = true
### overhead_offset: Overhead offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var overhead_offset := Vector2(0, -8)
### screen_margin: Screen margin layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 40.0, 1.0) var screen_margin: float = 8.0
### pixel_scale: Size multiplier for pixel-art bar rendering.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 5, 1) var pixel_scale: int = 1
### bar_spacing: Bar spacing layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 60, 1) var bar_spacing: int = 8
### invert_bars: Pass the inverted display option to the bar renderer; silhouette drawing still uses its own shader mask.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var invert_bars: bool = true
### animate_liquid: Animate changes to nutrition fill instead of jumping straight to the new value.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animate_liquid: bool = true
### liquid_animation_duration: Liquid animation duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.05, 2.0, 0.05) var liquid_animation_duration: float = 0.35
### Constant CATEGORY_NAMES = ["GO", "GLOW", "GROW"]. Used as a shared fixed value; change its definition rather than assigning it later.
const CATEGORY_NAMES = ["GO", "GLOW", "GROW"]
### category_colors: Fill colors in GO, GLOW, GROW order; retain that order when editing the array.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var category_colors: Array[Color] = [Color("#F5C842"), Color("#86F456"), Color("#F47C69")]

### Constant PixelNutritionBar = the resource loaded from "res://Level3/scripts/ui/food_silhouette_bar.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const PixelNutritionBar = preload("res://Level3/scripts/ui/food_silhouette_bar.gd")
### Constant FOOD_CATALOG = the resource loaded from "res://Level3/scripts/ui/nutrition_silhouette_catalog.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const FOOD_CATALOG = preload("res://Level3/scripts/ui/nutrition_silhouette_catalog.gd")
### Constant FOOD_SHAPES_META = &"food_heroes_l3_food_silhouettes". Used as a shared fixed value; change its definition rather than assigning it later.
const FOOD_SHAPES_META := &"food_heroes_l3_food_silhouettes"
### Inspector heading @export_group("Food Silhouette Shapes"). This organizes fields; it does not change their values or gameplay.
@export_group("Food Silhouette Shapes")
### food_silhouette_catalog: Resource with separate GO/GLOW/GROW texture pools for nutrition silhouettes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_silhouette_catalog: FOOD_CATALOG = preload("res://data/Level3/nutrition_silhouettes/catalog.tres")
### randomize_food_silhouettes: Choose category textures using the dedicated UI RNG and remember those choices on the child.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var randomize_food_silhouettes: bool = true
### auto_layout_food_bars: Toggle auto layout food bars. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_layout_food_bars: bool = true
### minimum_food_column_width: Minimum food column width layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(16.0,128.0,1.0,"suffix:px") var minimum_food_column_width: float = 44.0
### Runtime state _shape_random starts as a new RandomNumberGenerator object. A normal var is not an Inspector setting; functions below update it during play.
var _shape_random := RandomNumberGenerator.new()


### Runtime state root_control is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var root_control: Control
### Runtime state bars starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var bars: Array[PixelNutritionBar] = []
### Runtime state status_labels starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var status_labels: Array[Label] = []
### Runtime state _healthy_student is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _healthy_student: Node2D
### Runtime state selected_monster is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var selected_monster: Level3NutritionMonster

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set layer to 10.
	layer = 10
	### Run _shape_random.randomize(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_shape_random.randomize()
	### Set root_control to the scene node $SelectedMonsterNutrition (% uses a scene-unique name; $ uses a node path).
	root_control = $SelectedMonsterNutrition
	### Set root_control.position to display_position. position is parent-local; global_position uses the canvas/world coordinate space.
	root_control.position = display_position
	### Repeat the indented block for i in range(3). The loop variable changes on each pass.
	for i in range(3):
		### Local variable column starts as root_control.get_node("LiquidBars").get_child(i).
		var column: Control = root_control.get_node("LiquidBars").get_child(i)
		### Local variable bar starts as column.get_node(String(CATEGORY_NAMES[i])+"Bar") as PixelNutritionBar.
		var bar := column.get_node(String(CATEGORY_NAMES[i])+"Bar") as PixelNutritionBar
		### Run bar.setup(category_colors[i] if i < category_colors.size() else Color.WHITE,pixel_scale,invert_bars,animate_liquid,liquid_animation_durat.... Arguments supply this call inputs; see the named function definition for its detailed behavior.
		bar.setup(category_colors[i] if i < category_colors.size() else Color.WHITE,pixel_scale,invert_bars,animate_liquid,liquid_animation_duration)
		### Add an item to the end of this ordered list. bars.append(bar)
		bars.append(bar)
		### Add an item to the end of this ordered list. status_labels.append(column.get_node("Label2") as Label)
		status_labels.append(column.get_node("Label2") as Label)
	### Only run the indented branch when auto_layout_food_bars:_layout_food_bars(). Comparisons/and/or below decide eligibility.
	if auto_layout_food_bars:_layout_food_bars()
	### Hide this CanvasItem; it remains in the scene tree. root_control.hide()
	root_control.hide()

### show_monster: Displays monster. Follow the statements below for the exact conditions and data changes.
### Inputs: monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func show_monster(monster: Level3NutritionMonster) -> void:
	### Only run the indented branch when monster == selected_monster and is_instance_valid(monster) and monster.is_active. Comparisons/and/or below decide eligibility.
	if monster == selected_monster and is_instance_valid(monster) and monster.is_active:
		### Stop this function now; no later statements in this call run.
		return
	### Run _disconnect_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_disconnect_monster()
	### Set selected_monster to monster.
	selected_monster = monster
	### Set _healthy_student to null (no object/value assigned).
	_healthy_student = null
	### Only run the indented branch when not is_instance_valid(monster) or not monster.is_active. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(monster) or not monster.is_active:
		### Hide this CanvasItem; it remains in the scene tree. root_control.hide()
		root_control.hide()
		### Stop this function now; no later statements in this call run.
		return
	### Connect this signal to its callback: monster.nutrition_changed.connect(_on_nutrition_changed). The callback runs when the event is emitted, not at connection time.
	monster.nutrition_changed.connect(_on_nutrition_changed)
	### Connect this signal to its callback: monster.tree_exiting.connect(_clear_selection). The callback runs when the event is emitted, not at connection time.
	monster.tree_exiting.connect(_clear_selection)
	### Run _choose_food_silhouettes(monster). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_choose_food_silhouettes(monster)
	### Show this CanvasItem again. root_control.show()
	root_control.show()
	### Run _refresh(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh(true)
	### Run _update_overhead_position(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_overhead_position()

### show_healthy_student: Displays healthy student. Follow the statements below for the exact conditions and data changes.
### Inputs: student: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func show_healthy_student(student: Node2D) -> void:
	### Only run the indented branch when student == _healthy_student and is_instance_valid(student). Comparisons/and/or below decide eligibility.
	if student == _healthy_student and is_instance_valid(student):
		### Stop this function now; no later statements in this call run.
		return
	### Run _disconnect_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_disconnect_monster()
	### Set selected_monster to null (no object/value assigned).
	selected_monster = null
	### Set _healthy_student to student.
	_healthy_student = student
	### Only run the indented branch when not is_instance_valid(student). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(student):
		### Hide this CanvasItem; it remains in the scene tree. root_control.hide()
		root_control.hide()
		### Stop this function now; no later statements in this call run.
		return
	### Connect this signal to its callback: student.tree_exiting.connect(_clear_selection). The callback runs when the event is emitted, not at connection time.
	student.tree_exiting.connect(_clear_selection)
	### Run _choose_food_silhouettes(student). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_choose_food_silhouettes(student)
	### Show this CanvasItem again. root_control.show()
	root_control.show()
	### Run _refresh(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh(true)
	### Run _update_overhead_position(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_overhead_position()


### _disconnect_monster: Disconnect monster. Follow the statements below for the exact conditions and data changes.
func _disconnect_monster() -> void:
	### Only run the indented branch when is_instance_valid(_healthy_student) and _healthy_student.tree_exiting.is_connected(_clear_selection). Comparisons/and/or below decide eligibility.
	if is_instance_valid(_healthy_student) and _healthy_student.tree_exiting.is_connected(_clear_selection):
		### Run _healthy_student.tree_exiting.disconnect(_clear_selection). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_healthy_student.tree_exiting.disconnect(_clear_selection)
	### Only run the indented branch when is_instance_valid(selected_monster). Comparisons/and/or below decide eligibility.
	if is_instance_valid(selected_monster):
		### Only run the indented branch when selected_monster.nutrition_changed.is_connected(_on_nutrition_changed). Comparisons/and/or below decide eligibility.
		if selected_monster.nutrition_changed.is_connected(_on_nutrition_changed):
			### Run selected_monster.nutrition_changed.disconnect(_on_nutrition_changed). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			selected_monster.nutrition_changed.disconnect(_on_nutrition_changed)
		### Only run the indented branch when selected_monster.tree_exiting.is_connected(_clear_selection). Comparisons/and/or below decide eligibility.
		if selected_monster.tree_exiting.is_connected(_clear_selection):
			### Run selected_monster.tree_exiting.disconnect(_clear_selection). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			selected_monster.tree_exiting.disconnect(_clear_selection)

### _clear_selection: Clears selection. Follow the statements below for the exact conditions and data changes.
func _clear_selection() -> void:
	### Run show_monster(null). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	show_monster(null)

### _on_nutrition_changed: Signal/event handler for nutrition changed. The connection (usually in _ready) decides when this runs.
### Inputs: _monster: Level3NutritionMonster. Callers supply these values; a value after = is the fallback when omitted.
func _on_nutrition_changed(_monster: Level3NutritionMonster) -> void:
	### Run _refresh(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh(false)

### _refresh: Refreshes . Follow the statements below for the exact conditions and data changes.
### Inputs: immediate: bool. Callers supply these values; a value after = is the fallback when omitted.
func _refresh(immediate: bool) -> void:
	### Only run the indented branch when is_instance_valid(_healthy_student). Comparisons/and/or below decide eligibility.
	if is_instance_valid(_healthy_student):
		### Repeat the indented block for index in range(3). The loop variable changes on each pass.
		for index in range(3):
			### Run bars[index].update_state(100.0, 100.0, false, false, false, true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			bars[index].update_state(100.0, 100.0, false, false, false, true)
			### Set status_labels[index].text to "100%".
			status_labels[index].text = "100%"
			### Set status_labels[index].modulate to Color.WHITE.
			status_labels[index].modulate = Color.WHITE
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not is_instance_valid(selected_monster). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(selected_monster):
		### Run _clear_selection(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_clear_selection()
		### Stop this function now; no later statements in this call run.
		return
	### Local variable values starts as selected_monster.get_nutrition_values().
	var values := selected_monster.get_nutrition_values()
	### Local variable locks starts as selected_monster.get_locked_values().
	var locks := selected_monster.get_locked_values()
	### Repeat the indented block for i in range(3). The loop variable changes on each pass.
	for i in range(3):
		### Local variable value starts as values[CATEGORY_NAMES[i]].
		var value: float = values[CATEGORY_NAMES[i]]
		### Local variable locked starts as locks[CATEGORY_NAMES[i]].
		var locked: bool = locks[CATEGORY_NAMES[i]]
		### Run bars[i].update_state(value, 100.0, value <= 25.0, locked, false, immediate). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		bars[i].update_state(value, 100.0, value <= 25.0, locked, false, immediate)
		### Set status_labels[i].text to "LOCKED" if locked else "%d%%" % int(value); choose the first value when the condition is true, otherwise the second.
		status_labels[i].text = "LOCKED" if locked else "%d%%" % int(value)
		### Set status_labels[i].modulate to Color("#FFF1A8") if locked else Color.WHITE (red, green, blue, alpha; alpha controls opacity).
		status_labels[i].modulate = Color("#FFF1A8") if locked else Color.WHITE

### _exit_tree: Runs when this node leaves the tree; release pause ownership and stop work that should not outlive this scene.
func _exit_tree() -> void:
	### Run _disconnect_monster(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_disconnect_monster()


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Only run the indented branch when is_instance_valid(_healthy_student). Comparisons/and/or below decide eligibility.
	if is_instance_valid(_healthy_student):
		### Run _update_overhead_position(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_update_overhead_position()
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not is_instance_valid(selected_monster). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(selected_monster):
		### Hide this CanvasItem; it remains in the scene tree. root_control.hide()
		root_control.hide()
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not selected_monster.is_active. Comparisons/and/or below decide eligibility.
	if not selected_monster.is_active:
		### Run _clear_selection(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_clear_selection()
		### Stop this function now; no later statements in this call run.
		return
	### Run _update_overhead_position(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_overhead_position()


### _student_screen_rect: Student screen rect. Follow the statements below for the exact conditions and data changes.
func _student_screen_rect() -> Rect2:
	### Local variable student starts as _healthy_student if is_instance_valid(_healthy_student) else selected_monster; choose the first value when the condition is true, otherwise the second.
	var student: Node2D = _healthy_student if is_instance_valid(_healthy_student) else selected_monster
	### Local variable sprite starts as student.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D.
	var sprite := student.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	### Only run the indented branch when sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation). Comparisons/and/or below decide eligibility.
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation):
		### Local variable count starts as sprite.sprite_frames.get_frame_count(sprite.animation).
		var count := sprite.sprite_frames.get_frame_count(sprite.animation)
		### Only run the indented branch when count > 0. Comparisons/and/or below decide eligibility.
		if count > 0:
			### Local variable texture starts as sprite.sprite_frames.get_frame_texture(sprite.animation, clampi(sprite.frame, 0, count - 1)).
			var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, clampi(sprite.frame, 0, count - 1))
			### Only run the indented branch when texture != null. Comparisons/and/or below decide eligibility.
			if texture != null:
				### Local variable dimensions starts as texture.get_size().
				var dimensions := texture.get_size()
				### Local variable origin starts as sprite.offset - (dimensions * 0.5 if sprite.centered else Vector2.ZERO); choose the first value when the condition is true, otherwise the second.
				var origin := sprite.offset - (dimensions * 0.5 if sprite.centered else Vector2.ZERO)
				### Local variable bounds starts as sprite.get_global_transform_with_canvas() * Rect2(origin, dimensions).
				var bounds := sprite.get_global_transform_with_canvas() * Rect2(origin, dimensions)
				### Local variable thought starts as student.get_node_or_null("SadThoughtBubble") as Control.
				var thought := student.get_node_or_null("SadThoughtBubble") as Control
				### Only run the indented branch when thought != null and thought.is_visible_in_tree(). Comparisons/and/or below decide eligibility.
				if thought != null and thought.is_visible_in_tree():
					### Set bounds to bounds.merge(thought.get_global_transform_with_canvas() * Rect2(Vector2.ZERO,thought.size)).
					bounds = bounds.merge(thought.get_global_transform_with_canvas() * Rect2(Vector2.ZERO,thought.size))
				### Return bounds to the caller and stop this function.
				return bounds
	### Local variable center starts as student.get_global_transform_with_canvas().origin.
	var center := student.get_global_transform_with_canvas().origin
	### Return Rect2(center - Vector2(24, 64), Vector2(48, 64)) to the caller and stop this function.
	return Rect2(center - Vector2(24, 64), Vector2(48, 64))


### _update_overhead_position: Updates overhead position. Follow the statements below for the exact conditions and data changes.
func _update_overhead_position() -> void:
	### Only run the indented branch when not follow_selected_student. Comparisons/and/or below decide eligibility.
	if not follow_selected_student:
		### Set root_control.position to display_position. position is parent-local; global_position uses the canvas/world coordinate space.
		root_control.position = display_position
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when (not is_instance_valid(selected_monster) and not is_instance_valid(_healthy_student)) or not root_control.visible. Comparisons/and/or below decide eligibility.
	if (not is_instance_valid(selected_monster) and not is_instance_valid(_healthy_student)) or not root_control.visible:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable row starts as root_control.get_node("LiquidBars") as Control.
	var row := root_control.get_node("LiquidBars") as Control
	### Local variable dimensions starts as row.size.max(row.get_combined_minimum_size()).
	var dimensions := row.size.max(row.get_combined_minimum_size())
	### Local variable student starts as _student_screen_rect().
	var student := _student_screen_rect()
	### Local variable desired starts as Vector2(student.get_center().x - dimensions.x * 0.5, student.position.y - dimensions.y) + overhead_offset (x and y coordinates).
	var desired := Vector2(student.get_center().x - dimensions.x * 0.5, student.position.y - dimensions.y) + overhead_offset
	### Local variable viewport starts as get_viewport().get_visible_rect().
	var viewport := get_viewport().get_visible_rect()
	### Local variable minimum starts as viewport.position + Vector2.ONE * screen_margin.
	var minimum := viewport.position + Vector2.ONE * screen_margin
	### Local variable maximum starts as (viewport.end - dimensions - Vector2.ONE * screen_margin).max(minimum).
	var maximum := (viewport.end - dimensions - Vector2.ONE * screen_margin).max(minimum)
	### Set root_control.position to desired.clamp(minimum, maximum). position is parent-local; global_position uses the canvas/world coordinate space.
	root_control.position = desired.clamp(minimum, maximum)


### _choose_food_silhouettes: Choose food silhouettes. Follow the statements below for the exact conditions and data changes.
### Inputs: student: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _choose_food_silhouettes(student: Node2D) -> void:
	### Local variable choices starts as student.get_meta(FOOD_SHAPES_META,[]).
	var choices: Array = student.get_meta(FOOD_SHAPES_META,[])
	### Only run the indented branch when choices.size()!=3. Comparisons/and/or below decide eligibility.
	if choices.size()!=3:
		### Set choices to an empty ordered list.
		choices=[]
		### Repeat the indented block for index in range(3). The loop variable changes on each pass.
		for index in range(3):
			### Local variable pool starts as an empty ordered list.
			var pool: Array[Texture2D] = []
			### Only run the indented branch when food_silhouette_catalog!=null. Comparisons/and/or below decide eligibility.
			if food_silhouette_catalog!=null:
				### Repeat the indented block for texture in food_silhouette_catalog.category_foods(index). The loop variable changes on each pass.
				for texture in food_silhouette_catalog.category_foods(index):
					### Only run the indented branch when texture!=null:pool.append(texture). Comparisons/and/or below decide eligibility.
					if texture!=null:pool.append(texture)
			### Add an item to the end of this ordered list. choices.append(pool[_shape_random.randi_range(0,pool.size()-1)] if randomize_food_silhouettes and not pool.is_empty() else pool[0] if not...
			choices.append(pool[_shape_random.randi_range(0,pool.size()-1)] if randomize_food_silhouettes and not pool.is_empty() else pool[0] if not pool.is_empty() else bars[index].food_texture)
		### Store runtime metadata on this object for another callback/system to read. student.set_meta(FOOD_SHAPES_META,choices)
		student.set_meta(FOOD_SHAPES_META,choices)
	### Repeat the indented block for index in range(3):bars[index].food_texture=choices[index]. The loop variable changes on each pass.
	for index in range(3):bars[index].food_texture=choices[index]


### _layout_food_bars: Layout food bars. Follow the statements below for the exact conditions and data changes.
func _layout_food_bars() -> void:
	### Local variable row starts as root_control.get_node("LiquidBars").
	var row: Control = root_control.get_node("LiquidBars")
	### Local variable x starts as 0.0.
	var x:=0.0
	### Local variable height starts as 0.0.
	var height:=0.0
	### Repeat the indented block for index in range(3). The loop variable changes on each pass.
	for index in range(3):
		### Local variable column starts as row.get_child(index).
		var column: Control = row.get_child(index)
		### Local variable heading starts as column.get_node("Label").
		var heading: Label = column.get_node("Label")
		### Local variable bar starts as bars[index].
		var bar: Control = bars[index]
		### Local variable status starts as status_labels[index].
		var status: Label = status_labels[index]
		### Local variable column_width starts as the larger value from maxf(minimum_food_column_width,maxf(bar.size.x,maxf(heading.get_minimum_size().x,status.get_minimum_size().x))).
		var column_width:=maxf(minimum_food_column_width,maxf(bar.size.x,maxf(heading.get_minimum_size().x,status.get_minimum_size().x)))
		### Set column.position to Vector2(x,0) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		column.position=Vector2(x,0)
		### Set heading.position to Vector2.ZERO (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		heading.position=Vector2.ZERO
		### Set heading.size.x to column_width.
		heading.size.x=column_width
		### Set bar.position to Vector2((column_width-bar.size.x)*0.5,heading.size.y+4) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		bar.position=Vector2((column_width-bar.size.x)*0.5,heading.size.y+4)
		### Set status.position to Vector2(0,bar.position.y+bar.size.y+4) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
		status.position=Vector2(0,bar.position.y+bar.size.y+4)
		### Set status.size.x to column_width.
		status.size.x=column_width
		### Set column.size to Vector2(column_width,status.position.y+status.size.y) (x and y coordinates).
		column.size=Vector2(column_width,status.position.y+status.size.y)
		### Set height to the larger value from maxf(height,column.size.y).
		height=maxf(height,column.size.y)
		### Increase x by column_width+bar_spacing.
		x+=column_width+bar_spacing
	### Set row.size to Vector2(maxf(0,x-bar_spacing),height) (x and y coordinates).
	row.size=Vector2(maxf(0,x-bar_spacing),height)
	### Set root_control.size to row.size.
	root_control.size=row.size
