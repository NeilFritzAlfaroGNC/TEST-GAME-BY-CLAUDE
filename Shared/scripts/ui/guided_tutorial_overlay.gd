### SCRIPT PURPOSE: Displays common tutorial messages, Next/Skip buttons, shade and separate highlighted target rectangles.
### HOW TO EDIT: Edit the saved tutorial scene for art; edit opacity, width and dialogue position on the node. update_highlights receives rectangles from each level tutorial.
### USED BY: res://Shared/scenes/ui/guided_tutorial_overlay.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CanvasLayer: this base supplies the node/resource behavior used by the script.
extends CanvasLayer
### Register the type GuidedTutorialOverlay so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name GuidedTutorialOverlay
## Presentation only. The level controller owns tutorial progression and pausing.
### Declare next_requested, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal next_requested
### Declare skip_requested, an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal skip_requested

### explanation_opacity: Shade opacity for explanation steps: 0 is transparent, 1 opaque.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,1.0,0.01) var explanation_opacity: float = 0.72
### dialogue_position: Tutorial dialogue top-left position in canvas coordinates when manual positioning applies.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var dialogue_position: Vector2 = Vector2(16,64)
### dialogue_width: Dialogue width layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(240.0,640.0,1.0) var dialogue_width: float = 440.0
### auto_fit_dialogue: Toggle auto fit dialogue. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_fit_dialogue: bool = true
### interactive_opacity: Shade opacity during interactive practice: lower values let gameplay show more clearly.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,1.0,0.01) var interactive_opacity: float = 0.12
### Runtime state root_control is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var root_control: Control
### Runtime state shade is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var shade: ColorRect
### Runtime state panel is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var panel: Panel
var _pages := preload("res://Shared/scripts/ui/tutorial_text_pages.gd").new()
var _interactive := false
### Runtime state heading is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var heading: Label
### Runtime state message is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var message: Label
### Runtime state next_button is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var next_button: Button
### Runtime state skip_button is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var skip_button: Button
### Runtime state _material is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _material: ShaderMaterial

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set process_mode to Node.PROCESS_MODE_ALWAYS.
	process_mode = Node.PROCESS_MODE_ALWAYS
	### Set layer to 1000.
	layer = 1000
	### Run _build(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build()
	### Hide this CanvasItem; it remains in the scene tree. root_control.hide()
	root_control.hide()

### show_message: Displays message. Follow the statements below for the exact conditions and data changes.
### Inputs: title: String, body: String, show_next: bool, show_skip: bool, interactive: bool, next_caption: String = "Next". Callers supply these values; a value after = is the fallback when omitted.
func show_message(title: String, body: String, show_next: bool, show_skip: bool, interactive: bool, next_caption: String = "Next") -> void:
	_interactive = interactive
	var width := minf(dialogue_width, maxf(1.0, get_viewport().get_visible_rect().size.x - 32.0))
	_pages.start(panel, width, title, body, show_next, next_caption)
	### Set skip_button.visible to show_skip. This controls display visibility; hidden nodes are not automatically removed.
	skip_button.visible = show_skip
	### Set shade.mouse_filter to Control.MOUSE_FILTER_IGNORE if interactive else Control.MOUSE_FILTER_STOP; choose the first value when the condition is true, otherwise the second.
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE if interactive and not _pages.has_more() else Control.MOUSE_FILTER_STOP
	### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter("dim_amount",interactive_opacity if interactive else explanation_opacity)
	_material.set_shader_parameter("dim_amount",interactive_opacity if interactive else explanation_opacity)
	### Show this CanvasItem again. root_control.show()
	root_control.show()
	### Run _fit_layout(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_fit_layout()
	### Only run the indented branch when show_next. Comparisons/and/or below decide eligibility.
	if next_button.visible:
		### Run next_button.grab_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		next_button.grab_focus()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run get_viewport().gui_release_focus(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		get_viewport().gui_release_focus()

### set_visual_style: Updates visual style. Follow the statements below for the exact conditions and data changes.
### Inputs: opacity: float, border_color: Color. Callers supply these values; a value after = is the fallback when omitted.
func set_visual_style(opacity: float, border_color: Color) -> void:
	### Set explanation_opacity to a value constrained to the lower/upper bounds in clampf(opacity,0.0,1.0).
	explanation_opacity = clampf(opacity,0.0,1.0)
	### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter("highlight_color",border_color)
	_material.set_shader_parameter("highlight_color",border_color)
	### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter("use_custom_highlight",true)
	_material.set_shader_parameter("use_custom_highlight",true)

### hide_overlay: Hides overlay. Follow the statements below for the exact conditions and data changes.
func hide_overlay() -> void:
	### Hide this CanvasItem; it remains in the scene tree. root_control.hide()
	root_control.hide()

### update_highlights: Updates highlights. Follow the statements below for the exact conditions and data changes.
### Inputs: rects: Array[Rect2]. Callers supply these values; a value after = is the fallback when omitted.
func update_highlights(rects: Array[Rect2]) -> void:
	### Local variable view_size starts as get_viewport().get_visible_rect().size.
	var view_size := get_viewport().get_visible_rect().size
	### Only run the indented branch when view_size.x<=0 or view_size.y<=0. Comparisons/and/or below decide eligibility.
	if view_size.x<=0 or view_size.y<=0:
		### Stop this function now; no later statements in this call run.
		return
	### Repeat the indented block for slot in range(4). The loop variable changes on each pass.
	for slot in range(4):
		### Local variable value starts as Vector4(-2,-2,0,0).
		var value := Vector4(-2,-2,0,0)
		### Only run the indented branch when slot < rects.size(). Comparisons/and/or below decide eligibility.
		if slot < rects.size():
			### Local variable bounds starts as rects[slot].intersection(Rect2(Vector2.ZERO,view_size)).
			var bounds := rects[slot].intersection(Rect2(Vector2.ZERO,view_size))
			### Only run the indented branch when bounds.has_area(). Comparisons/and/or below decide eligibility.
			if bounds.has_area():
				### Set value to Vector4(bounds.position.x/view_size.x,bounds.position.y/view_size.y,bounds.size.x/view_size.x,bounds.size.y/view_size.y).
				value = Vector4(bounds.position.x/view_size.x,bounds.position.y/view_size.y,bounds.size.x/view_size.x,bounds.size.y/view_size.y)
		### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter(["spot_one","spot_two","spot_three","spot_four"][slot],value)
		_material.set_shader_parameter(["spot_one","spot_two","spot_three","spot_four"][slot],value)
	### Send a uniform value to the shader material; shader names must match exactly. _material.set_shader_parameter("viewport_pixels",view_size)
	_material.set_shader_parameter("viewport_pixels",view_size)
	### Run _fit_layout(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_fit_layout()

### _fit_layout: Fits layout. Follow the statements below for the exact conditions and data changes.
func _fit_layout() -> void:
	### Local variable view_size starts as get_viewport().get_visible_rect().size.
	var view_size := get_viewport().get_visible_rect().size
	### Set panel.size.x to the smaller value from minf(dialogue_width,maxf(1,view_size.x-32)).
	panel.size.x = minf(dialogue_width,maxf(1,view_size.x-32))
	### Only run the indented branch when auto_fit_dialogue:preload("res://Shared/scripts/ui/tutorial_dialogue_layout.gd").fit(panel). Comparisons/and/or below decide eligibility.
	if auto_fit_dialogue:preload("res://Shared/scripts/ui/tutorial_dialogue_layout.gd").fit(panel)
	### Set panel.position to dialogue_position. position is parent-local; global_position uses the canvas/world coordinate space.
	panel.position = dialogue_position
	### Set panel.position.x to a value constrained to the lower/upper bounds in clampf(panel.position.x,0,maxf(0,view_size.x-panel.size.x)).
	panel.position.x = clampf(panel.position.x,0,maxf(0,view_size.x-panel.size.x))
	### Set panel.position.y to a value constrained to the lower/upper bounds in clampf(panel.position.y,0,maxf(0,view_size.y-panel.get_combined_minimum_size().y)).
	panel.position.y = clampf(panel.position.y,0,maxf(0,view_size.y-panel.get_combined_minimum_size().y))

### _build: Prepares . Follow the statements below for the exact conditions and data changes.
func _build() -> void:
	### Set root_control to the scene node $TutorialOverlay (% uses a scene-unique name; $ uses a node path).
	root_control = $TutorialOverlay
	### Set shade to the scene node $TutorialOverlay/Spotlight (% uses a scene-unique name; $ uses a node path).
	shade = $TutorialOverlay/Spotlight
	### Set panel to the scene node $TutorialOverlay/TutorialDialogue (% uses a scene-unique name; $ uses a node path).
	panel = $TutorialOverlay/TutorialDialogue
	### Set heading to the scene node $TutorialOverlay/TutorialDialogue/VBox/Label (% uses a scene-unique name; $ uses a node path).
	heading = $TutorialOverlay/TutorialDialogue/VBox/Label
	### Set message to the scene node $TutorialOverlay/TutorialDialogue/VBox/Label2 (% uses a scene-unique name; $ uses a node path).
	message = $TutorialOverlay/TutorialDialogue/VBox/Label2
	### Set skip_button to the scene node $TutorialOverlay/TutorialDialogue/VBox/HBox/SkipTutorial (% uses a scene-unique name; $ uses a node path).
	skip_button = $TutorialOverlay/TutorialDialogue/VBox/HBox/SkipTutorial
	### Set next_button to the scene node $TutorialOverlay/TutorialDialogue/VBox/HBox/Next (% uses a scene-unique name; $ uses a node path).
	next_button = $TutorialOverlay/TutorialDialogue/VBox/HBox/Next
	### Set _material to shade.material.duplicate() as ShaderMaterial.
	_material = shade.material.duplicate() as ShaderMaterial
	### Set shade.material to _material.
	shade.material = _material
	### Connect this signal to its callback: skip_button.pressed.connect(func():skip_requested.emit()). The callback runs when the event is emitted, not at connection time.
	skip_button.pressed.connect(func():skip_requested.emit())
	### Connect this signal to its callback: next_button.pressed.connect(func():next_requested.emit()). The callback runs when the event is emitted, not at connection time.
	next_button.pressed.connect(_on_next_page_pressed)

func _on_next_page_pressed() -> void:
	if _pages.advance(panel):
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE if _interactive and not _pages.has_more() else Control.MOUSE_FILTER_STOP
		_fit_layout()
		return
	next_requested.emit()

