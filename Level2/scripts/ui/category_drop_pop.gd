### SCRIPT PURPOSE: Pops the small category image and highlights the big category basket while food is dragged over it.
### HOW TO EDIT: Edit its scale, duration and highlight appearance settings on the category node; keep image/target paths pointing to the correct saved nodes.
### USED BY: res://Level2/scenes/battle/battle_scene_level2_canteen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit TextureRect: this base supplies the node/resource behavior used by the script.
extends TextureRect

### pop_scale: Category image size multiplier while food is dragged over its basket.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 1.25, 0.01) var pop_scale: float = 1.1
### pop_duration: Pop duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.05, 0.5, 0.01) var pop_duration: float = 0.14

### highlight_brightness: Brightness multiplier for the large basket highlight during drag hover.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 2.0, 0.05) var highlight_brightness: float = 1.3
### glow_color: Glow/highlight drawing color in the bar renderer.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var glow_color: Color = Color(1, 0.78, 0.25, 0.6)

### basket_path: Node/scene/save path for basket. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var basket_path: NodePath = NodePath("..")

### Runtime state popped starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var popped: bool = false
### Runtime state pop_tween is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var pop_tween: Tween
### Runtime state frame_color is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var frame_color: Color
### Runtime state highlight_style starts as a new StyleBoxFlat object. A normal var is not an Inspector setting; functions below update it during play.
var highlight_style := StyleBoxFlat.new()

### Wait until this node is ready, then store basket = get_node(basket_path). Keep the node path/name valid if you rename scene children.
@onready var basket: Control = get_node(basket_path)
### Wait until this node is ready, then store frame = basket.get_child(0). Keep the node path/name valid if you rename scene children.
@onready var frame: TextureRect = basket.get_child(0)


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set frame_color to frame.self_modulate.
	frame_color = frame.self_modulate
	### Set highlight_style.draw_center to false (disabled/no).
	highlight_style.draw_center = false
	### Run highlight_style.set_corner_radius_all(12). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	highlight_style.set_corner_radius_all(12)
	### Set highlight_style.shadow_size to 10.
	highlight_style.shadow_size = 10
	### Set highlight_style.shadow_color to Color(glow_color, 0.0) (red, green, blue, alpha; alpha controls opacity).
	highlight_style.shadow_color = Color(glow_color, 0.0)
	### Run basket.add_theme_stylebox_override("panel", highlight_style). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	basket.add_theme_stylebox_override("panel", highlight_style)
	### Connect this signal to its callback: resized.connect(_update_pivot). The callback runs when the event is emitted, not at connection time.
	resized.connect(_update_pivot)
	### Run _update_pivot(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_pivot()


### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
	### Local variable hovering_food starts as false (disabled/no).
	var hovering_food := false
	### Only run the indented branch when get_viewport().gui_is_dragging(). Comparisons/and/or below decide eligibility.
	if get_viewport().gui_is_dragging():
		### Local variable data starts as get_viewport().gui_get_drag_data().
		var data: Variant = get_viewport().gui_get_drag_data()
		### Set hovering_food to ( owner.call("_can_drop_food", Vector2.ZERO, data, 0) and get_viewport().gui_get_hovered_control() == basket ).
		hovering_food = (
			owner.call("_can_drop_food", Vector2.ZERO, data, 0)
			and get_viewport().gui_get_hovered_control() == basket
		)
	### Run _set_popped(hovering_food). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_popped(hovering_food)


### _notification: Receives engine lifecycle notifications; the branch below chooses which notification requires a refresh.
### Inputs: what: int. Callers supply these values; a value after = is the fallback when omitted.
func _notification(what: int) -> void:
	### Only run the indented branch when what == NOTIFICATION_DRAG_END. Comparisons/and/or below decide eligibility.
	if what == NOTIFICATION_DRAG_END:
		### Run _set_popped(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_popped(false)


### _update_pivot: Updates pivot. Follow the statements below for the exact conditions and data changes.
func _update_pivot() -> void:
	### Set pivot_offset to Vector2(size.x * 0.5, size.y) (x and y coordinates).
	pivot_offset = Vector2(size.x * 0.5, size.y)


### _set_popped: Updates popped. Follow the statements below for the exact conditions and data changes.
### Inputs: value: bool. Callers supply these values; a value after = is the fallback when omitted.
func _set_popped(value: bool) -> void:
	### Only run the indented branch when popped == value. Comparisons/and/or below decide eligibility.
	if popped == value:
		### Stop this function now; no later statements in this call run.
		return
	### Set popped to value.
	popped = value
	### Only run the indented branch when pop_tween. Comparisons/and/or below decide eligibility.
	if pop_tween:
		### Cancel the running tween so it no longer changes the animated properties. pop_tween.kill()
		pop_tween.kill()
	### Set z_index to 1 if popped else 0; choose the first value when the condition is true, otherwise the second.
	z_index = 1 if popped else 0
	### Set pop_tween to create_tween().
	pop_tween = create_tween()
	### Run pop_tween.set_trans(Tween.TRANS_BACK if popped else Tween.TRANS_QUAD). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	pop_tween.set_trans(Tween.TRANS_BACK if popped else Tween.TRANS_QUAD)
	### Run pop_tween.set_ease(Tween.EASE_OUT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	pop_tween.set_ease(Tween.EASE_OUT)
	### Animate this property toward a target over the specified duration. pop_tween.tween_property(self, "scale", Vector2.ONE * (pop_scale if popped else 1.0), pop_duration)
	pop_tween.tween_property(self, "scale", Vector2.ONE * (pop_scale if popped else 1.0), pop_duration)
	### Local variable brightness starts as highlight_brightness if popped else 1.0; choose the first value when the condition is true, otherwise the second.
	var brightness := highlight_brightness if popped else 1.0
	### Local variable target_color starts as Color(frame_color.r * brightness, frame_color.g * brightness, frame_color.b * brightness, frame_color.a) (red, green, blue, alpha; alpha controls opacity).
	var target_color := Color(frame_color.r * brightness, frame_color.g * brightness, frame_color.b * brightness, frame_color.a)
	### Animate this property toward a target over the specified duration. pop_tween.parallel().tween_property(frame, "self_modulate", target_color, pop_duration).set_trans(Tween.TRANS_QUAD)
	pop_tween.parallel().tween_property(frame, "self_modulate", target_color, pop_duration).set_trans(Tween.TRANS_QUAD)
	### Animate this property toward a target over the specified duration. pop_tween.parallel().tween_property(highlight_style, "shadow_color", glow_color if popped else Color(glow_color, 0.0), pop_duration).set_...
	pop_tween.parallel().tween_property(highlight_style, "shadow_color", glow_color if popped else Color(glow_color, 0.0), pop_duration).set_trans(Tween.TRANS_QUAD)
