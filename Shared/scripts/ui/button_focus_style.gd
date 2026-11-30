### PURPOSE: Remove the extra rectangular focus overlay from game buttons without changing keyboard/controller navigation.
### SCENE LINK: ButtonFocusStyle autoload in project.godot; covers menus, pause, results and buttons created dynamically.
extends Node

var _empty_focus := StyleBoxEmpty.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_node_added)
	_apply_branch(get_tree().root)

### Delay one call until the button's scene/script has finished applying its own theme.
func _node_added(node: Node) -> void:
	if node is Button:
		_apply_if_alive.call_deferred(node.get_instance_id())

func _apply_if_alive(instance_id: int) -> void:
	var node := instance_from_id(instance_id)
	if is_instance_valid(node) and node is Button:
		node.add_theme_stylebox_override("focus", _empty_focus)

func _apply_branch(node: Node) -> void:
	if node is Button:
		node.add_theme_stylebox_override("focus", _empty_focus)
	for child in node.get_children():
		_apply_branch(child)
