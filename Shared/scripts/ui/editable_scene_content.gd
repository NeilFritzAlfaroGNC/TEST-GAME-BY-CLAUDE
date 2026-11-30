### SCRIPT PURPOSE: Obtains an existing local scene node or instantiates a template when that node is absent.
### HOW TO EDIT: Edit the saved local node when present. The template is the fallback, not necessarily the version currently visible in the parent scene.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted
## Reuses local scene content; the template is a fallback for newly created actors.
### obtain: Obtain. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: parent: Node, path: NodePath, template: PackedScene. Callers supply these values; a value after = is the fallback when omitted.
static func obtain(parent: Node, path: NodePath, template: PackedScene) -> Node:
 ### Local variable node starts as parent.get_node_or_null(path).
 var node := parent.get_node_or_null(path)
 ### Only run the indented branch when node == null. Comparisons/and/or below decide eligibility.
 if node == null:
  ### Set node to a new node instance of template.
  node = template.instantiate()
  ### Set node.name to path.get_name(path.get_name_count()-1).
  node.name = path.get_name(path.get_name_count()-1)
  ### Attach the node to this parent so it enters the scene tree and receives callbacks. parent.add_child(node)
  parent.add_child(node)
 ### Return node to the caller and stop this function.
 return node
