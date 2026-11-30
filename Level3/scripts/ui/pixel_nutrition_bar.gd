### SCRIPT PURPOSE: Provides the nutrition bar value, locking, tweened fill and pixel-art drawing used by the silhouette subclass.
### HOW TO EDIT: Edit the attached bar settings for color, animation duration and pixel scale. set_value updates fill; locked/full states are controlled by the nutrition UI.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Run this script in the editor too, so Inspector/preview changes can update before Play. Editor guards below prevent gameplay work while editing.
@tool
### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### bar_color: Base nutrition fill color passed into bar drawing.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var bar_color: Color = Color.WHITE

### Runtime state current_value starts as 100.0. A normal var is not an Inspector setting; functions below update it during play.
var current_value: float = 100.0
### Runtime state maximum_value starts as 100.0. A normal var is not an Inspector setting; functions below update it during play.
var maximum_value: float = 100.0

### Runtime state displayed_value starts as 100.0. A normal var is not an Inspector setting; functions below update it during play.
var displayed_value: float = 100.0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set displayed_value to value.
		displayed_value = value
		### Request another _draw call so changed drawing values become visible.
		queue_redraw()

### Runtime state deficient starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var deficient: bool = false
### Runtime state special_active starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var special_active: bool = false
### Runtime state critical_active starts as false (disabled/no). A normal var is not an Inspector setting; functions below update it during play.
var critical_active: bool = false

### pixel_size: Pixel size layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var pixel_size: int = 1
### inverted: Bar-rendering orientation option used by the drawing implementation.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var inverted: bool = true

### animation_enabled: Enable the bar fill animation; it does not turn nutrition decay on/off.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animation_enabled: bool = true
### animation_duration: Animation duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animation_duration: float = 0.35

### Runtime state active_tween starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var active_tween: Tween = null

### Constant WIDTH = 42. Used as a shared fixed value; change its definition rather than assigning it later.
const WIDTH: int = 42
### Constant HEIGHT = 112. Used as a shared fixed value; change its definition rather than assigning it later.
const HEIGHT: int = 112

### Constant DARK = Color("#192635") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const DARK: Color = Color("#192635")
### Constant OUTLINE = Color("#111D29") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const OUTLINE: Color = Color("#111D29")
### Constant METAL = Color("#46536A") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const METAL: Color = Color("#46536A")
### Constant METAL_LIGHT = Color("#768099") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const METAL_LIGHT: Color = Color("#768099")
### Constant METAL_SHADOW = Color("#30394D") (red, green, blue, alpha; alpha controls opacity). Used as a shared fixed value; change its definition rather than assigning it later.
const METAL_SHADOW: Color = Color("#30394D")


# ==================================================
# SETUP
# ==================================================

### setup: Setup. Follow the statements below for the exact conditions and data changes.
### Inputs: color_value: Color, scale_value: int, invert_value: bool, animate_value: bool, duration_value: float. Callers supply these values; a value after = is the fallback when omitted.
func setup(
	color_value: Color,
	scale_value: int,
	invert_value: bool,
	animate_value: bool,
	duration_value: float
) -> void:

	### Set bar_color to color_value.
	bar_color = color_value
	### Set pixel_size to scale_value.
	pixel_size = scale_value
	### Set inverted to invert_value.
	inverted = invert_value

	### Set animation_enabled to animate_value.
	animation_enabled = animate_value
	### Set animation_duration to duration_value.
	animation_duration = duration_value

	### Set custom_minimum_size to Vector2( WIDTH * pixel_size, HEIGHT * pixel_size ) (x and y coordinates).
	custom_minimum_size = Vector2(
		WIDTH * pixel_size,
		HEIGHT * pixel_size
	)

	### Set mouse_filter to Control.MOUSE_FILTER_IGNORE.
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	### Request another _draw call so changed drawing values become visible.
	queue_redraw()


# ==================================================
# UPDATE NUTRITION
# ==================================================

### update_state: Updates state. Follow the statements below for the exact conditions and data changes.
### Inputs: value: float, maximum: float, is_deficient: bool, is_special: bool, is_critical: bool, immediate: bool = false. Callers supply these values; a value after = is the fallback when omitted.
func update_state(
	value: float,
	maximum: float,
	is_deficient: bool,
	is_special: bool,
	is_critical: bool,
	immediate: bool = false
) -> void:

	### Set maximum_value to the larger value from maxf(maximum, 1.0).
	maximum_value = maxf(maximum, 1.0)

	### Local variable new_value starts as a value constrained to the lower/upper bounds in clampf( value, 0.0, maximum_value ).
	var new_value: float = clampf(
		value,
		0.0,
		maximum_value
	)

	### Local variable value_changed starts as ( not is_equal_approx(current_value, new_value) ).
	var value_changed: bool = (
		not is_equal_approx(current_value, new_value)
	)

	### Set current_value to new_value.
	current_value = new_value

	### Set deficient to is_deficient.
	deficient = is_deficient
	### Set special_active to is_special.
	special_active = is_special
	### Set critical_active to is_critical.
	critical_active = is_critical

	### Only run the indented branch when immediate or not animation_enabled. Comparisons/and/or below decide eligibility.
	if immediate or not animation_enabled:

		### Only run the indented branch when active_tween != null. Comparisons/and/or below decide eligibility.
		if active_tween != null:
			### Only run the indented branch when active_tween.is_valid(). Comparisons/and/or below decide eligibility.
			if active_tween.is_valid():
				### Cancel the running tween so it no longer changes the animated properties. active_tween.kill()
				active_tween.kill()

		### Set displayed_value to current_value.
		displayed_value = current_value
		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when value_changed. Comparisons/and/or below decide eligibility.
	if value_changed:
		### Run _animate_to_value(current_value). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_animate_to_value(current_value)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Request another _draw call so changed drawing values become visible.
		queue_redraw()


# ==================================================
# SMOOTH ANIMATION
# ==================================================

### _animate_to_value: Animate to value. Follow the statements below for the exact conditions and data changes.
### Inputs: target_value: float. Callers supply these values; a value after = is the fallback when omitted.
func _animate_to_value(target_value: float) -> void:

	### Only run the indented branch when active_tween != null. Comparisons/and/or below decide eligibility.
	if active_tween != null:
		### Only run the indented branch when active_tween.is_valid(). Comparisons/and/or below decide eligibility.
		if active_tween.is_valid():
			### Cancel the running tween so it no longer changes the animated properties. active_tween.kill()
			active_tween.kill()

	### Set active_tween to create_tween().
	active_tween = create_tween()

	### Run active_tween.set_trans(Tween.TRANS_LINEAR). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	active_tween.set_trans(Tween.TRANS_LINEAR)

	### Run active_tween.set_ease(Tween.EASE_IN_OUT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	active_tween.set_ease(Tween.EASE_IN_OUT)

	### Animate this property toward a target over the specified duration. active_tween.tween_property( self, "displayed_value", target_value, maxf(animation_duration, 0.01) )
	active_tween.tween_property(
		self,
		"displayed_value",
		target_value,
		maxf(animation_duration, 0.01)
	)


# ==================================================
# DRAW
# ==================================================

### _draw: Godot calls this to rebuild custom drawing. Change draw inputs, then call queue_redraw to request another draw.
func _draw() -> void:

	# Draw the entire frame upside down.
	### Run _set_frame_transform(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_frame_transform()

	### Run _draw_frame(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_draw_frame()

	# Liquid is drawn independently.
	# It always drains from top to bottom.
	### Run _set_normal_transform(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_normal_transform()

	### Run _draw_liquid(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_draw_liquid()

	# Frame decorations remain inverted.
	### Run _set_frame_transform(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_frame_transform()

	### Run _draw_frame_details(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_draw_frame_details()
	### Run _draw_status_effect(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_draw_status_effect()

	# Reset transformation.
	### Draw this primitive using its position/size/color arguments: draw_set_transform( Vector2.ZERO, 0.0, Vector2.ONE ). Change those arguments for its appearance.
	draw_set_transform(
		Vector2.ZERO,
		0.0,
		Vector2.ONE
	)


# ==================================================
# DRAW TRANSFORMS
# ==================================================

### _set_frame_transform: Updates frame transform. Follow the statements below for the exact conditions and data changes.
func _set_frame_transform() -> void:

	### Only run the indented branch when inverted. Comparisons/and/or below decide eligibility.
	if inverted:

		### Draw this primitive using its position/size/color arguments: draw_set_transform( Vector2(0, HEIGHT * pixel_size), 0.0, Vector2(pixel_size, -pixel_size) ). Change those arguments for its appearance.
		draw_set_transform(
			Vector2(0, HEIGHT * pixel_size),
			0.0,
			Vector2(pixel_size, -pixel_size)
		)

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _set_normal_transform(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_normal_transform()


### _set_normal_transform: Updates normal transform. Follow the statements below for the exact conditions and data changes.
func _set_normal_transform() -> void:

	### Draw this primitive using its position/size/color arguments: draw_set_transform( Vector2.ZERO, 0.0, Vector2(pixel_size, pixel_size) ). Change those arguments for its appearance.
	draw_set_transform(
		Vector2.ZERO,
		0.0,
		Vector2(pixel_size, pixel_size)
	)


# ==================================================
# PIXEL RECTANGLE
# ==================================================

### _pixel_rect: Pixel rect. Follow the statements below for the exact conditions and data changes.
### Inputs: x: float, y: float, width: float, height: float, color_value: Color. Callers supply these values; a value after = is the fallback when omitted.
func _pixel_rect(
	x: float,
	y: float,
	width: float,
	height: float,
	color_value: Color
) -> void:

	### Draw this primitive using its position/size/color arguments: draw_rect( Rect2(x, y, width, height), color_value, true ). Change those arguments for its appearance.
	draw_rect(
		Rect2(x, y, width, height),
		color_value,
		true
	)


# ==================================================
# METALLIC FRAME
# ==================================================

### _draw_frame: Draws frame. Follow the statements below for the exact conditions and data changes.
func _draw_frame() -> void:

	# Outer silhouette
	### Run _pixel_rect(12, 1, 18, 3, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(12, 1, 18, 3, OUTLINE)
	### Run _pixel_rect(9, 4, 24, 4, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(9, 4, 24, 4, OUTLINE)
	### Run _pixel_rect(7, 8, 28, 80, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(7, 8, 28, 80, OUTLINE)

	# Left metallic border
	### Run _pixel_rect(8, 8, 4, 80, METAL). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(8, 8, 4, 80, METAL)
	### Run _pixel_rect(9, 10, 1, 76, METAL_LIGHT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(9, 10, 1, 76, METAL_LIGHT)

	# Right metallic border
	### Run _pixel_rect(30, 8, 4, 80, METAL_SHADOW). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(30, 8, 4, 80, METAL_SHADOW)
	### Run _pixel_rect(31, 10, 1, 76, METAL). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(31, 10, 1, 76, METAL)

	# Upper cap
	### Run _pixel_rect(12, 3, 18, 4, METAL). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(12, 3, 18, 4, METAL)
	### Run _pixel_rect(15, 2, 12, 2, METAL_LIGHT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(15, 2, 12, 2, METAL_LIGHT)

	# Inner chamber
	### Run _pixel_rect(12, 10, 18, 76, DARK). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(12, 10, 18, 76, DARK)
	### Run _pixel_rect(14, 11, 14, 72, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(14, 11, 14, 72, OUTLINE)

	# Bottom housing
	### Run _pixel_rect(5, 86, 32, 5, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(5, 86, 32, 5, OUTLINE)
	### Run _pixel_rect(3, 91, 36, 12, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(3, 91, 36, 12, OUTLINE)

	### Run _pixel_rect(6, 90, 30, 12, METAL). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(6, 90, 30, 12, METAL)
	### Run _pixel_rect(8, 92, 26, 9, METAL_SHADOW). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(8, 92, 26, 9, METAL_SHADOW)

	# Rounded silhouette
	### Run _pixel_rect(9, 103, 24, 4, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(9, 103, 24, 4, OUTLINE)
	### Run _pixel_rect(13, 107, 16, 3, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(13, 107, 16, 3, OUTLINE)


# ==================================================
# LIQUID FILL
# ==================================================

### _draw_liquid: Draws liquid. Follow the statements below for the exact conditions and data changes.
func _draw_liquid() -> void:

	### Local variable fraction starts as a value constrained to the lower/upper bounds in clampf( displayed_value / maximum_value, 0.0, 1.0 ).
	var fraction: float = clampf(
		displayed_value / maximum_value,
		0.0,
		1.0
	)

	# Chamber is 70 pixels tall.
	### Local variable liquid_height starts as ( 70.0 * fraction ).
	var liquid_height: float = (
		70.0 * fraction
	)

	### Only run the indented branch when liquid_height <= 0.0. Comparisons/and/or below decide eligibility.
	if liquid_height <= 0.0:
		### Stop this function now; no later statements in this call run.
		return

	# IMPORTANT:
	#
	# When the frame is inverted, its chamber
	# moves to Y = 30 through Y = 100.
	#
	# When upright, the liquid chamber is
	# Y = 12 through Y = 82.
	#
	# Liquid remains anchored at the BOTTOM.
	# Therefore, decreasing nutrition lowers
	# the liquid surface from TOP to BOTTOM.

	### Local variable chamber_bottom starts as 82.0.
	var chamber_bottom: float = 82.0

	### Only run the indented branch when inverted. Comparisons/and/or below decide eligibility.
	if inverted:
		### Set chamber_bottom to 100.0.
		chamber_bottom = 100.0

	### Local variable liquid_top starts as ( chamber_bottom - liquid_height ).
	var liquid_top: float = (
		chamber_bottom - liquid_height
	)

	### Local variable liquid_color starts as bar_color.
	var liquid_color: Color = bar_color

	### Only run the indented branch when deficient. Comparisons/and/or below decide eligibility.
	if deficient:
		### Set liquid_color to bar_color.darkened(0.30).
		liquid_color = bar_color.darkened(0.30)

	# ------------------------------------------
	# MAIN LIQUID
	# ------------------------------------------

	### Run _pixel_rect( 15, liquid_top, 12, liquid_height, liquid_color ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(
		15,
		liquid_top,
		12,
		liquid_height,
		liquid_color
	)

	# ------------------------------------------
	# LEFT SHADING
	# ------------------------------------------

	### Run _pixel_rect( 15, liquid_top, 2, liquid_height, liquid_color.darkened(0.18) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(
		15,
		liquid_top,
		2,
		liquid_height,
		liquid_color.darkened(0.18)
	)

	# ------------------------------------------
	# RIGHT HIGHLIGHT
	# ------------------------------------------

	### Run _pixel_rect( 25, liquid_top, 2, liquid_height, liquid_color.lightened(0.18) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(
		25,
		liquid_top,
		2,
		liquid_height,
		liquid_color.lightened(0.18)
	)

	# ------------------------------------------
	# LIQUID TOP SURFACE
	# ------------------------------------------

	### Run _pixel_rect( 16, liquid_top, 10, minf(2.0, liquid_height), liquid_color.lightened(0.25) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(
		16,
		liquid_top,
		10,
		minf(2.0, liquid_height),
		liquid_color.lightened(0.25)
	)

	# ------------------------------------------
	# PIXEL REFLECTIONS
	# ------------------------------------------

	### Only run the indented branch when liquid_height >= 12.0. Comparisons/and/or below decide eligibility.
	if liquid_height >= 12.0:

		### Run _pixel_rect( 18, liquid_top + 4, 3, 5, liquid_color.lightened(0.45) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			18,
			liquid_top + 4,
			3,
			5,
			liquid_color.lightened(0.45)
		)

	### Only run the indented branch when liquid_height >= 26.0. Comparisons/and/or below decide eligibility.
	if liquid_height >= 26.0:

		### Run _pixel_rect( 21, liquid_top + 16, 3, 4, liquid_color.lightened(0.32) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			21,
			liquid_top + 16,
			3,
			4,
			liquid_color.lightened(0.32)
		)

	### Only run the indented branch when liquid_height >= 42.0. Comparisons/and/or below decide eligibility.
	if liquid_height >= 42.0:

		### Run _pixel_rect( 17, liquid_top + 31, 2, 6, liquid_color.lightened(0.38) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			17,
			liquid_top + 31,
			2,
			6,
			liquid_color.lightened(0.38)
		)


# ==================================================
# FRAME DETAILS
# ==================================================

### _draw_frame_details: Draws frame details. Follow the statements below for the exact conditions and data changes.
func _draw_frame_details() -> void:

	# Attachment
	### Run _pixel_rect(10, 87, 22, 5, METAL_LIGHT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(10, 87, 22, 5, METAL_LIGHT)
	### Run _pixel_rect(12, 89, 18, 3, METAL_SHADOW). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(12, 89, 18, 3, METAL_SHADOW)

	# Circular housing
	### Run _pixel_rect(11, 93, 20, 10, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(11, 93, 20, 10, OUTLINE)
	### Run _pixel_rect(14, 94, 14, 8, METAL_LIGHT). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(14, 94, 14, 8, METAL_LIGHT)

	### Run _pixel_rect( 16, 96, 10, 5, bar_color.darkened(0.25) ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(
		16,
		96,
		10,
		5,
		bar_color.darkened(0.25)
	)

	# Center emblem
	### Run _pixel_rect(19, 95, 4, 3, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(19, 95, 4, 3, OUTLINE)
	### Run _pixel_rect(19, 101, 4, 2, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(19, 101, 4, 2, OUTLINE)
	### Run _pixel_rect(16, 98, 3, 3, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(16, 98, 3, 3, OUTLINE)
	### Run _pixel_rect(23, 98, 3, 3, OUTLINE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(23, 98, 3, 3, OUTLINE)

	# Bottom trim
	### Run _pixel_rect(13, 105, 16, 3, METAL). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(13, 105, 16, 3, METAL)
	### Run _pixel_rect(16, 108, 10, 2, METAL_SHADOW). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_pixel_rect(16, 108, 10, 2, METAL_SHADOW)


# ==================================================
# STATUS EFFECTS
# ==================================================

### _draw_status_effect: Draws status effect. Follow the statements below for the exact conditions and data changes.
func _draw_status_effect() -> void:

	### Only run the indented branch when critical_active. Comparisons/and/or below decide eligibility.
	if critical_active:

		### Run _pixel_rect( 8, 8, 2, 75, Color("#FF5275") ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			8, 8, 2, 75,
			Color("#FF5275")
		)

		### Run _pixel_rect( 32, 8, 2, 75, Color("#FF5275") ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			32, 8, 2, 75,
			Color("#FF5275")
		)

	### Otherwise, try this condition: special_active. Comparisons/and/or below decide eligibility.
	elif special_active:

		### Run _pixel_rect( 8, 8, 2, 75, Color("#FFF1A8") ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			8, 8, 2, 75,
			Color("#FFF1A8")
		)

		### Run _pixel_rect( 32, 8, 2, 75, Color("#FFF1A8") ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			32, 8, 2, 75,
			Color("#FFF1A8")
		)

	### Otherwise, try this condition: deficient. Comparisons/and/or below decide eligibility.
	elif deficient:

		### Run _pixel_rect( 8, 8, 2, 75, Color("#F09948") ). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_pixel_rect(
			8, 8, 2, 75,
			Color("#F09948")
		)


# ==================================================