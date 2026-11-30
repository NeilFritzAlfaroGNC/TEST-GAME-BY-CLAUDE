### SCRIPT PURPOSE: Adds mouse-wheel/touch scrolling and clipping to a freely editable Control node.
### HOW TO EDIT: Edit Horizontal/Vertical Scroll Mode on GridScroll or another attached Control. Child positions define content extent. _gui_input contains wheel speed; _input contains touch threshold.
### USED BY: res://Shared/scenes/character_codex/Codex.tscn, res://Shared/scenes/character_codex/CodexPanel.tscn, res://Shared/scenes/character_codex/Profile.tscn, res://Shared/scenes/character_codex/Shop.tscn. Also used by 2 more scenes; search this script path to find them.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Run this script in the editor too, so Inspector/preview changes can update before Play. Editor guards below prevent gameplay work while editing.
@tool
### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### horizontal_scroll_mode: Horizontal scroll policy. Disabled keeps the horizontal offset at zero.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Disabled", "Auto", "Always", "Never", "Reserve") var horizontal_scroll_mode: int = 0
### vertical_scroll_mode: Vertical scroll policy. Disabled prevents vertical scrolling.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Disabled", "Auto", "Always", "Never", "Reserve") var vertical_scroll_mode: int = 1
### Runtime state scroll_horizontal starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var scroll_horizontal: int = 0:
 ### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
 set(value):
  ### Set scroll_horizontal to the larger value from maxi(0,value).
  scroll_horizontal = maxi(0,value)
  ### Only run the indented branch when is_inside_tree() and not Engine.is_editor_hint(): _apply_offset(). Comparisons/and/or below decide eligibility.
  if is_inside_tree() and not Engine.is_editor_hint(): _apply_offset()
### Runtime state scroll_vertical starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var scroll_vertical: int = 0:
 ### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
 set(value):
  ### Set scroll_vertical to the larger value from maxi(0,value).
  scroll_vertical = maxi(0,value)
  ### Only run the indented branch when is_inside_tree() and not Engine.is_editor_hint(): _apply_offset(). Comparisons/and/or below decide eligibility.
  if is_inside_tree() and not Engine.is_editor_hint(): _apply_offset()
### Runtime state _applied starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _applied := Vector2.ZERO
### Runtime state _maximum starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _maximum := Vector2.ZERO
### Runtime state _touch_index starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var _touch_index := -1
### Runtime state _touch_start starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _touch_start := Vector2.ZERO
### Runtime state _touch_last starts as Vector2.ZERO (x and y coordinates). A normal var is not an Inspector setting; functions below update it during play.
var _touch_last := Vector2.ZERO

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
 ### Set clip_contents to true (enabled/yes).
 clip_contents = true
 ### Only run the indented branch when has_meta("editable_scroll_horizontal_mode"):horizontal_scroll_mode=int(get_meta("editable_scroll_horizontal_mode")). Comparisons/and/or below decide eligibility.
 if has_meta("editable_scroll_horizontal_mode"):horizontal_scroll_mode=int(get_meta("editable_scroll_horizontal_mode"))
 ### Only run the indented branch when has_meta("editable_scroll_vertical_mode"):vertical_scroll_mode=int(get_meta("editable_scroll_vertical_mode")). Comparisons/and/or below decide eligibility.
 if has_meta("editable_scroll_vertical_mode"):vertical_scroll_mode=int(get_meta("editable_scroll_vertical_mode"))
 ### Enable/disable the corresponding per-frame, physics or input callback: set_process(not Engine.is_editor_hint())
 set_process(not Engine.is_editor_hint())
 ### Enable/disable the corresponding per-frame, physics or input callback: set_process_input(not Engine.is_editor_hint())
 set_process_input(not Engine.is_editor_hint())

### _process: Godot calls this each rendered frame while processing is enabled. delta is elapsed seconds; multiply rates by it for consistent timing.
### Inputs: _delta: float. Callers supply these values; a value after = is the fallback when omitted.
func _process(_delta: float) -> void:
 ### Local variable extent starts as Vector2.ZERO (x and y coordinates).
 var extent := Vector2.ZERO
 ### Repeat the indented block for child in get_children(). The loop variable changes on each pass.
 for child in get_children():
  ### Only run the indented branch when child is Control and child.visible. Comparisons/and/or below decide eligibility.
  if child is Control and child.visible:
   ### Only run the indented branch when child is Label. Comparisons/and/or below decide eligibility.
   if child is Label:
    ### Set child.size.y to child.get_combined_minimum_size().y.
    child.size.y=child.get_combined_minimum_size().y
   ### Set extent to extent.max(child.position+_applied+child.size.max(child.custom_minimum_size)).
   extent=extent.max(child.position+_applied+child.size.max(child.custom_minimum_size))
 ### Set _maximum to (extent-size).max(Vector2.ZERO).
 _maximum=(extent-size).max(Vector2.ZERO)
 ### Local variable wanted starts as Vector2(clampi(scroll_horizontal,0,int(_maximum.x)) if horizontal_scroll_mode!=0 else 0,clampi(scroll_vertical,0,int(_maximum.y)) if vert... (x and y coordinates).
 var wanted:=Vector2(clampi(scroll_horizontal,0,int(_maximum.x)) if horizontal_scroll_mode!=0 else 0,clampi(scroll_vertical,0,int(_maximum.y)) if vertical_scroll_mode!=0 else 0)
 ### Set scroll_horizontal to int(wanted.x).
 scroll_horizontal=int(wanted.x)
 ### Set scroll_vertical to int(wanted.y).
 scroll_vertical=int(wanted.y)
 ### Run _apply_offset(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
 _apply_offset()
 ### Request another _draw call so changed drawing values become visible.
 queue_redraw()

### _apply_offset: Applies offset. Follow the statements below for the exact conditions and data changes.
func _apply_offset() -> void:
 ### Local variable wanted starts as Vector2(scroll_horizontal,scroll_vertical) (x and y coordinates).
 var wanted:=Vector2(scroll_horizontal,scroll_vertical)
 ### Local variable difference starts as wanted-_applied.
 var difference:=wanted-_applied
 ### Only run the indented branch when difference.is_zero_approx():return. Comparisons/and/or below decide eligibility.
 if difference.is_zero_approx():return
 ### Repeat the indented block for child in get_children(). The loop variable changes on each pass.
 for child in get_children():
  ### Only run the indented branch when child is Control:child.position-=difference. Comparisons/and/or below decide eligibility.
  if child is Control:child.position-=difference
 ### Set _applied to wanted.
 _applied=wanted

### _gui_input: Receives pointer/key input aimed at this Control. accept_event prevents the same GUI event continuing to other controls.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _gui_input(event: InputEvent) -> void:
 ### Only run the indented branch when event is InputEventMouseButton and event.pressed and vertical_scroll_mode!=0. Comparisons/and/or below decide eligibility.
 if event is InputEventMouseButton and event.pressed and vertical_scroll_mode!=0:
  ### Only run the indented branch when event.button_index==MOUSE_BUTTON_WHEEL_DOWN. Comparisons/and/or below decide eligibility.
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
   ### Set scroll_vertical to the smaller value from mini(int(_maximum.y),scroll_vertical+40).
   scroll_vertical=mini(int(_maximum.y),scroll_vertical+40)
   ### Run accept_event(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
   accept_event()
  ### Otherwise, try this condition: event.button_index==MOUSE_BUTTON_WHEEL_UP. Comparisons/and/or below decide eligibility.
  elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
   ### Set scroll_vertical to the larger value from maxi(0,scroll_vertical-40).
   scroll_vertical=maxi(0,scroll_vertical-40)
   ### Run accept_event(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
   accept_event()
 ### Only run the indented branch when event is InputEventPanGesture and vertical_scroll_mode!=0. Comparisons/and/or below decide eligibility.
 if event is InputEventPanGesture and vertical_scroll_mode!=0:
  ### Set scroll_vertical to a value constrained to the lower/upper bounds in clampi(scroll_vertical+int(event.delta.y*24.0),0,int(_maximum.y)).
  scroll_vertical=clampi(scroll_vertical+int(event.delta.y*24.0),0,int(_maximum.y))
  ### Run accept_event(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
  accept_event()

### _input: Receives input before GUI handling; check event type and pressed state before changing gameplay.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _input(event: InputEvent) -> void:
 ### Only run the indented branch when not is_visible_in_tree() or vertical_scroll_mode==0:return. Comparisons/and/or below decide eligibility.
 if not is_visible_in_tree() or vertical_scroll_mode==0:return
 ### Only run the indented branch when event is InputEventScreenTouch. Comparisons/and/or below decide eligibility.
 if event is InputEventScreenTouch:
  ### Only run the indented branch when event.pressed and get_global_rect().has_point(event.position). Comparisons/and/or below decide eligibility.
  if event.pressed and get_global_rect().has_point(event.position):
   ### Set _touch_index to event.index.
   _touch_index=event.index
   ### Set _touch_start to event.position.
   _touch_start=event.position
   ### Set _touch_last to event.position.
   _touch_last=event.position
  ### Otherwise, try this condition: not event.pressed and event.index==_touch_index:_touch_index=-1. Comparisons/and/or below decide eligibility.
  elif not event.pressed and event.index==_touch_index:_touch_index=-1
 ### Otherwise, try this condition: event is InputEventScreenDrag and event.index==_touch_index. Comparisons/and/or below decide eligibility.
 elif event is InputEventScreenDrag and event.index==_touch_index:
  ### Only run the indented branch when event.position.distance_to(_touch_start)>8.0. Comparisons/and/or below decide eligibility.
  if event.position.distance_to(_touch_start)>8.0:
   ### Set scroll_vertical to a value constrained to the lower/upper bounds in clampi(scroll_vertical-int(event.position.y-_touch_last.y),0,int(_maximum.y)).
   scroll_vertical=clampi(scroll_vertical-int(event.position.y-_touch_last.y),0,int(_maximum.y))
  ### Set _touch_last to event.position.
  _touch_last=event.position

### _draw: Godot calls this to rebuild custom drawing. Change draw inputs, then call queue_redraw to request another draw.
func _draw() -> void:
 ### Only run the indented branch when Engine.is_editor_hint() or vertical_scroll_mode==0 or _maximum.y<=0.0:return. Comparisons/and/or below decide eligibility.
 if Engine.is_editor_hint() or vertical_scroll_mode==0 or _maximum.y<=0.0:return
 ### Local variable thumb starts as the larger value from maxf(16.0,size.y*size.y/(size.y+_maximum.y)).
 var thumb:=maxf(16.0,size.y*size.y/(size.y+_maximum.y))
 ### Local variable y starts as float(scroll_vertical)/_maximum.y*(size.y-thumb).
 var y:=float(scroll_vertical)/_maximum.y*(size.y-thumb)
 ### Draw this primitive using its position/size/color arguments: draw_style_box(get_theme_stylebox("scroll","VScrollBar"),Rect2(size.x-5,0,5,size.y)). Change those arguments for its appearance.
 draw_style_box(get_theme_stylebox("scroll","VScrollBar"),Rect2(size.x-5,0,5,size.y))
 ### Draw this primitive using its position/size/color arguments: draw_style_box(get_theme_stylebox("grabber","VScrollBar"),Rect2(size.x-5,y,5,thumb)). Change those arguments for its appearance.
 draw_style_box(get_theme_stylebox("grabber","VScrollBar"),Rect2(size.x-5,y,5,thumb))
