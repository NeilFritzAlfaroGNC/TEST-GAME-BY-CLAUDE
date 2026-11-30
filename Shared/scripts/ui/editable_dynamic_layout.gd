### SCRIPT PURPOSE: Positions dynamic lists in rows/columns using ordinary editable Control nodes instead of Containers.
### HOW TO EDIT: Edit separation/spacing passed to vertical/grid at the caller. These helpers can move nodes during play even though saved nodes are freely movable in the editor.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted

# Only generated/changing content is laid out at runtime. Saved scene nodes remain free in the editor.
### vertical: Vertical. Follow the statements below for the exact conditions and data changes.
### Inputs: column: Control, separation: float = 8.0, center_in_parent: bool = false. Callers supply these values; a value after = is the fallback when omitted.
static func vertical(column: Control, separation: float = 8.0, center_in_parent: bool = false) -> void:
 ### Local variable width starts as column.size.x.
 var width:=column.size.x
 ### Repeat the indented block for child in column.get_children(). The loop variable changes on each pass.
 for child in column.get_children():
  ### Only run the indented branch when child is Control and child.visible:width=maxf(width,child.custom_minimum_size.x). Comparisons/and/or below decide eligibility.
  if child is Control and child.visible:width=maxf(width,child.custom_minimum_size.x)
 ### Local variable y starts as 0.0.
 var y:=0.0
 ### Repeat the indented block for node in column.get_children(). The loop variable changes on each pass.
 for node in column.get_children():
  ### Only run the indented branch when not node is Control or not node.visible:continue. Comparisons/and/or below decide eligibility.
  if not node is Control or not node.visible:continue
  ### Local variable child starts as node as Control.
  var child:=node as Control
  ### Only run the indented branch when child.size_flags_horizontal & Control.SIZE_FILL:child.size.x=width. Comparisons/and/or below decide eligibility.
  if child.size_flags_horizontal & Control.SIZE_FILL:child.size.x=width
  ### Fallback branch: run this only when the preceding if/elif conditions did not match.
  else:child.position.x=(width-child.size.x)*0.5
  ### Local variable minimum starts as child.get_combined_minimum_size().
  var minimum:=child.get_combined_minimum_size()
  ### Local variable height starts as minimum.y if child is Label else maxf(child.size.y,minimum.y); choose the first value when the condition is true, otherwise the second.
  var height:=minimum.y if child is Label else maxf(child.size.y,minimum.y)
  ### Set child.position.y to y.
  child.position.y=y
  ### Set child.size.y to height.
  child.size.y=height
  ### Increase y by height+separation.
  y+=height+separation
 ### Set column.size to Vector2(width,maxf(0.0,y-separation)) (x and y coordinates).
 column.size=Vector2(width,maxf(0.0,y-separation))
 ### Only run the indented branch when center_in_parent and column.get_parent() is Control. Comparisons/and/or below decide eligibility.
 if center_in_parent and column.get_parent() is Control:
  ### Set column.position to (column.get_parent().size-column.size)*0.5. position is parent-local; global_position uses the canvas/world coordinate space.
  column.position=(column.get_parent().size-column.size)*0.5

### grid: Grid. Follow the statements below for the exact conditions and data changes.
### Inputs: parent: Control, columns: int, spacing: Vector2. Callers supply these values; a value after = is the fallback when omitted.
static func grid(parent: Control, columns: int, spacing: Vector2) -> void:
 ### Local variable cell starts as Vector2.ZERO (x and y coordinates).
 var cell:=Vector2.ZERO
 ### Repeat the indented block for child in parent.get_children(). The loop variable changes on each pass.
 for child in parent.get_children():
  ### Only run the indented branch when child is Control:cell=cell.max(child.get_combined_minimum_size().max(child.size)). Comparisons/and/or below decide eligibility.
  if child is Control:cell=cell.max(child.get_combined_minimum_size().max(child.size))
 ### Local variable index starts as 0.
 var index:=0
 ### Repeat the indented block for child in parent.get_children(). The loop variable changes on each pass.
 for child in parent.get_children():
  ### Only run the indented branch when child is Control. Comparisons/and/or below decide eligibility.
  if child is Control:
   ### Set child.position to Vector2(index%columns,floori(float(index)/columns))*(cell+spacing) (x and y coordinates). position is parent-local; global_position uses the canvas/world coordinate space.
   child.position=Vector2(index%columns,floori(float(index)/columns))*(cell+spacing)
   ### Set child.size to cell.
   child.size=cell
   ### Increase index by 1.
   index+=1
 ### Set parent.custom_minimum_size to Vector2(columns*cell.x+(columns-1)*spacing.x,ceili(float(index)/columns)*(cell.y+spacing.y)-spacing.y) (x and y coordinates).
 parent.custom_minimum_size=Vector2(columns*cell.x+(columns-1)*spacing.x,ceili(float(index)/columns)*(cell.y+spacing.y)-spacing.y)
