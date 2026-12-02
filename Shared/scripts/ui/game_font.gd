### PURPOSE: Keep one font across menus, stories, levels, dynamically spawned labels and shared result screens.
### SCENE LINK: Autoload GameFont in project.godot. Edit the main_menu root's Game-wide Font fields in main_menu_screen.tscn.
extends Node

const MENU_SCENE: String = "res://Shared/scenes/main_menu/main_menu_screen.tscn"
var _engine_default_font: Font = ThemeDB.fallback_font
var active_font: Font = _engine_default_font

### Read saved Inspector overrides without instantiating the menu or triggering its gameplay scripts.
func _ready() -> void:
	var menu: PackedScene = load(MENU_SCENE)
	var state := menu.get_state()
	var chosen: Font = null
	var typed_name: String = ""
	for property in range(state.get_node_property_count(0)):
		var property_name := state.get_node_property_name(0, property)
		if property_name == &"game_font_file":
			chosen = state.get_node_property_value(0, property) as Font
		elif property_name == &"game_font_name":
			typed_name = str(state.get_node_property_value(0, property))
	get_tree().node_added.connect(_on_node_added)
	configure_font(chosen, typed_name)

### Priority: selected font resource, typed system-font name, then Godot's original default font captured before any override.
func configure_font(chosen: Font, typed_name: String) -> void:
	active_font = chosen
	if active_font == null and not typed_name.strip_edges().is_empty():
		var system_font := SystemFont.new()
		system_font.font_names = PackedStringArray([typed_name.strip_edges()])
		active_font = system_font
	if active_font == null:
		active_font = _engine_default_font
	ThemeDB.fallback_font = active_font
	_apply_branch(get_tree().root)

### Nodes created later also receive the selected font, after their own initialization has finished.
func _on_node_added(node: Node) -> void:
	_apply_if_alive.call_deferred(node.get_instance_id())

### Store an instance ID rather than a Node reference: a temporary preview may be freed before the deferred call runs.
func _apply_if_alive(instance_id: int) -> void:
	var node := instance_from_id(instance_id)
	if is_instance_valid(node) and node is Node:
		_apply_font(node)

func _apply_branch(node: Node) -> void:
	_apply_font(node)
	for child in node.get_children():
		_apply_branch(child)

### Local theme overrides win over older embedded tutorial themes. Preserve every size, outline, color and layout value.
func _apply_font(node: Node) -> void:
	if not is_instance_valid(node):
		return
	if node is Control:
		for key in [&"font", &"normal_font", &"bold_font", &"italics_font", &"bold_italics_font", &"mono_font", &"title_font", &"font_separator"]:
			node.add_theme_font_override(key, active_font)
		if node.has_meta("game_font_embolden"):
			var bold_font := FontVariation.new()
			bold_font.base_font = active_font
			bold_font.variation_embolden = float(node.get_meta("game_font_embolden"))
			node.add_theme_font_override(&"font", bold_font)
		### LabelSettings takes precedence over Control themes; duplicate it to avoid editing the saved/shared resource.
		if node is Label and node.label_settings != null:
			if not node.has_meta("game_font_local_settings"):
				node.label_settings = node.label_settings.duplicate()
				node.set_meta("game_font_local_settings", true)
			node.label_settings.font = active_font
	elif node is Label3D:
		node.font = active_font
