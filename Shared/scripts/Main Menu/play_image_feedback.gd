### SCRIPT PURPOSE: Animates menu button artwork on hover and press without replacing the underlying button action.
### HOW TO EDIT: Edit Image Animation multipliers and Animation Duration. Scale 1.0 means original size; values above 1 enlarge the image.
### USED BY: res://Shared/scenes/main_menu/main_menu_screen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit TextureRect: this base supplies the node/resource behavior used by the script.
extends TextureRect
## Animate the editable image, while its BaseButton keeps the original hit area/navigation.
### Inspector heading @export_group("Image Animation"). This organizes fields; it does not change their values or gameplay.
@export_group("Image Animation")
### hover_scale_multiplier: Artwork hover size multiplier; above 1 enlarges it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 1.5, 0.01) var hover_scale_multiplier: float = 1.08
### pressed_scale_multiplier: Artwork pressed size multiplier; below 1 shrinks it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.5, 1.0, 0.01) var pressed_scale_multiplier: float = 0.94
### animation_duration: Animation duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 0.5, 0.01) var animation_duration: float = 0.12

### Runtime state _button is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _button: BaseButton
### Runtime state _rest_scale is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _rest_scale: Vector2
### Runtime state _feedback_tween is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _feedback_tween: Tween

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set _button to get_parent() as BaseButton.
	_button = get_parent() as BaseButton
	### Set _rest_scale to scale.
	_rest_scale = scale
	### Set mouse_filter to Control.MOUSE_FILTER_IGNORE.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	### Only run the indented branch when _button == null. Comparisons/and/or below decide eligibility.
	if _button == null:
		### Write this diagnostic message to Godot Output/Debugger: push_warning("[Button Image] Parent must be a Button or TextureButton."). This message alone does not change gameplay.
		push_warning("[Button Image] Parent must be a Button or TextureButton.")
		### Stop this function now; no later statements in this call run.
		return
	### Connect this signal to its callback: _button.mouse_entered.connect(_on_mouse_entered). The callback runs when the event is emitted, not at connection time.
	_button.mouse_entered.connect(_on_mouse_entered)
	### Connect this signal to its callback: _button.mouse_exited.connect(_on_mouse_exited). The callback runs when the event is emitted, not at connection time.
	_button.mouse_exited.connect(_on_mouse_exited)
	### Connect this signal to its callback: _button.button_down.connect(_on_button_down). The callback runs when the event is emitted, not at connection time.
	_button.button_down.connect(_on_button_down)
	### Connect this signal to its callback: _button.button_up.connect(_on_button_up). The callback runs when the event is emitted, not at connection time.
	_button.button_up.connect(_on_button_up)
	### Connect this signal to its callback: resized.connect(_update_pivot). The callback runs when the event is emitted, not at connection time.
	resized.connect(_update_pivot)
	### Connect this signal to its callback: visibility_changed.connect(_on_visibility_changed). The callback runs when the event is emitted, not at connection time.
	visibility_changed.connect(_on_visibility_changed)
	### Run _update_pivot(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_pivot()
	### Schedule call_deferred("_update_pivot") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_update_pivot")

### _update_pivot: Updates pivot. Follow the statements below for the exact conditions and data changes.
func _update_pivot() -> void:
	### Set pivot_offset to size * 0.5.
	pivot_offset = size * 0.5

### _on_mouse_entered: Signal/event handler for mouse entered. The connection (usually in _ready) decides when this runs.
func _on_mouse_entered() -> void:
	### Run _animate(pressed_scale_multiplier if _button.button_pressed else hover_scale_multiplier). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_animate(pressed_scale_multiplier if _button.button_pressed else hover_scale_multiplier)

### _on_mouse_exited: Signal/event handler for mouse exited. The connection (usually in _ready) decides when this runs.
func _on_mouse_exited() -> void:
	### Run _animate(1.0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_animate(1.0)

### _on_button_down: Signal/event handler for button down. The connection (usually in _ready) decides when this runs.
func _on_button_down() -> void:
	### Run _animate(pressed_scale_multiplier). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_animate(pressed_scale_multiplier)

### _on_button_up: Signal/event handler for button up. The connection (usually in _ready) decides when this runs.
func _on_button_up() -> void:
	### Run _animate(hover_scale_multiplier if _button.is_hovered() else 1.0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_animate(hover_scale_multiplier if _button.is_hovered() else 1.0)

### _animate: Animate. Follow the statements below for the exact conditions and data changes.
### Inputs: multiplier: float. Callers supply these values; a value after = is the fallback when omitted.
func _animate(multiplier: float) -> void:
	### Only run the indented branch when not is_instance_valid(_button) or _button.disabled. Comparisons/and/or below decide eligibility.
	if not is_instance_valid(_button) or _button.disabled:
		### Set multiplier to 1.0.
		multiplier = 1.0
	### Run _stop_tween(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_tween()
	### Local variable target_scale starts as _rest_scale * multiplier.
	var target_scale := _rest_scale * multiplier
	### Only run the indented branch when animation_duration <= 0.0. Comparisons/and/or below decide eligibility.
	if animation_duration <= 0.0:
		### Set scale to target_scale.
		scale = target_scale
		### Stop this function now; no later statements in this call run.
		return
	### Set _feedback_tween to create_tween().
	_feedback_tween = create_tween()
	### Run _feedback_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_feedback_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	### Animate this property toward a target over the specified duration. _feedback_tween.tween_property(self,"scale",target_scale,animation_duration)
	_feedback_tween.tween_property(self,"scale",target_scale,animation_duration)

### _on_visibility_changed: Signal/event handler for visibility changed. The connection (usually in _ready) decides when this runs.
func _on_visibility_changed() -> void:
	### Only run the indented branch when not is_visible_in_tree(). Comparisons/and/or below decide eligibility.
	if not is_visible_in_tree():
		### Run _reset_image(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_reset_image()

### _notification: Receives engine lifecycle notifications; the branch below chooses which notification requires a refresh.
### Inputs: what: int. Callers supply these values; a value after = is the fallback when omitted.
func _notification(what: int) -> void:
	### Only run the indented branch when what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready(). Comparisons/and/or below decide eligibility.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		### Run _reset_image(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_reset_image()

### _reset_image: Resets image. Follow the statements below for the exact conditions and data changes.
func _reset_image() -> void:
	### Run _stop_tween(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_tween()
	### Set scale to _rest_scale.
	scale = _rest_scale

### _stop_tween: Stops tween. Follow the statements below for the exact conditions and data changes.
func _stop_tween() -> void:
	### Only run the indented branch when _feedback_tween != null and _feedback_tween.is_valid(). Comparisons/and/or below decide eligibility.
	if _feedback_tween != null and _feedback_tween.is_valid():
		### Cancel the running tween so it no longer changes the animated properties. _feedback_tween.kill()
		_feedback_tween.kill()

### _exit_tree: Runs when this node leaves the tree; release pause ownership and stop work that should not outlive this scene.
func _exit_tree() -> void:
	### Run _stop_tween(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_stop_tween()
