### SCRIPT PURPOSE: Fits the tutorial panel height and child positions around its text and buttons.
### HOW TO EDIT: Edit the spacing calculations in fit if you need a different dialogue margin; callers can disable their auto-fit option for manual placement.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted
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
 heading.size.x = right
 ### Set message.size.x to right.
 message.size.x = right
 ### Set message.size.y to the larger value from maxf(56.0,message.get_minimum_size().y).
 message.size.y = maxf(56.0,message.get_minimum_size().y)
 ### Set buttons.position.y to message.position.y + message.size.y + 8.0.
 buttons.position.y = message.position.y + message.size.y + 8.0
 ### Set buttons.size.x to right.
 buttons.size.x = right
 ### Local variable x starts as right.
 var x := right
 ### Local variable reversed starts as buttons.get_children().
 var reversed := buttons.get_children()
 ### Run reversed.reverse(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
 reversed.reverse()
 ### Repeat the indented block for child in reversed. The loop variable changes on each pass.
 for child in reversed:
  ### Only run the indented branch when not child is Control or not child.visible:continue. Comparisons/and/or below decide eligibility.
  if not child is Control or not child.visible:continue
  ### Decrease x by child.size.x.
  x -= child.size.x
  ### Set child.position.x to x.
  child.position.x = x
  ### Decrease x by 10.0.
  x -= 10.0
 ### Set column.size.y to buttons.position.y + buttons.size.y.
 column.size.y = buttons.position.y + buttons.size.y
 ### Set panel.size.y to column.position.y * 2.0 + column.size.y.
 panel.size.y = column.position.y * 2.0 + column.size.y
