### SCRIPT PURPOSE: Fits the tutorial panel height and child positions around its text and buttons.
### HOW TO EDIT: Edit the spacing calculations in fit if you need a different dialogue margin; callers can disable their auto-fit option for manual placement.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted
const PAGES := preload("res://Shared/scripts/ui/tutorial_text_pages.gd")
## Fits variable tutorial text without any Container locking the scene children.
### fit: Fits . Follow the statements below for the exact conditions and data changes.
### Inputs: panel: Panel. Callers supply these values; a value after = is the fallback when omitted.
static func fit(panel: Panel) -> void:
 ### Local variable column starts as panel.get_node("VBox").
 var column: Control = panel.get_node("VBox")
 ### Local variable heading starts as column.get_node("Label").
 var heading: Label = column.get_node("Label")
 ### Local variable message starts as column.get_node("Label2").
 var message: Label = column.get_node("Label2")
 ### Local variable buttons starts as column.get_node("HBox").
 var buttons: Control = column.get_node("HBox")
 ### Local variable right starts as panel.size.x - column.position.x * 2.0.
 var right := panel.size.x - column.position.x * 2.0
 ### Set column.size.x to right.
 column.size.x = right
 ### Set heading.size.x to right.
 heading.size.x = right * PAGES.HEADING_WIDTH_RATIO
 heading.position.x = (right - heading.size.x) * 0.5
 ### Set message.size.x to right.
 message.size.x = right
 ### Set message.size.y to the larger value from maxf(56.0,message.get_minimum_size().y).
 message.size.y = maxf(PAGES.BODY_HEIGHT, message.get_minimum_size().y)
 ### Set buttons.position.y to message.position.y + message.size.y + 8.0.
 buttons.position.y = message.position.y + message.size.y + 8.0
 ### Set buttons.size.x to right.
 buttons.size.x = right
 ### Use the sizes saved in the scene and center the visible buttons as a row.
 var visible_buttons := buttons.get_children().filter(func(child): return child is Button and child.visible)
 var gap := 12.0
 var row_width := gap * maxi(0, visible_buttons.size() - 1)
 var row_height := 0.0
 for child in visible_buttons:
  row_width += child.size.x * child.scale.x
  row_height = maxf(row_height, child.size.y * child.scale.y)
 var x := (right - row_width) * 0.5
 for child in visible_buttons:
  var scaled_size: Vector2 = child.size * child.scale
  var pivot_shift: Vector2 = child.pivot_offset * (Vector2.ONE - child.scale)
  child.position = Vector2(x, (row_height - scaled_size.y) * 0.5) - pivot_shift
  x += scaled_size.x + gap
 buttons.size.y = row_height
 column.size.y = buttons.position.y + buttons.size.y
 ### The floral frame needs room below the buttons for its lower border.
 panel.size.y = maxf(200.0, column.position.y + column.size.y + 40.0)
