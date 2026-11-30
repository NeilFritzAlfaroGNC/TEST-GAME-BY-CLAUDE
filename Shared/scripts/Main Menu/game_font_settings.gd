### PURPOSE: Select a font file, or type an installed font name to copy and bundle it for every game platform.
### SCENE LINK: Attached to main_menu in Shared/scenes/main_menu/main_menu_screen.tscn. GameFont reads its saved properties at startup.
@tool
extends Control

@export_group("Game-wide Font")
### A bundled font resource selected directly or generated from the typed name. This has priority during gameplay.
@export var game_font_file: Font
### Type a full installed font family, for example Times New Roman. In the editor, it is copied into Shared/assets/Fonts/Imported.
### Wait briefly for the import message, then save this scene. Clearing both fields restores Godot's default font.
@export var game_font_name: String = "":
	set(value):
		game_font_name = value
		if Engine.is_editor_hint():
			_import_wait = 0.6

var _import_wait: float = -1.0

### Debounce typing so a partial name does not trigger an import for every keystroke.
func _process(delta: float) -> void:
	if not Engine.is_editor_hint() or _import_wait < 0.0:
		return
	_import_wait -= delta
	if _import_wait <= 0.0:
		_import_wait = -1.0
		import_typed_font()

### The editor imports; exported games only load the bundled resource and never need the original computer's fonts.
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	set_process(false)
	var manager := get_node_or_null("/root/GameFont")
	if manager != null:
		manager.call("configure_font", game_font_file, game_font_name)

### Copies the exact installed font file and saves a FontFile resource with its data embedded, making export inclusion reliable.
func import_typed_font() -> bool:
	if not Engine.is_editor_hint():
		return false
	var requested := game_font_name.strip_edges()
	if requested.is_empty():
		return false
	var family := ""
	for installed in OS.get_system_fonts():
		if installed.nocasecmp_to(requested) == 0:
			family = installed
			break
	if family.is_empty():
		push_warning("Font not installed: %s. The previously selected font has been kept." % requested)
		return false
	var source := OS.get_system_font_path(family)
	if source.is_empty() or not FileAccess.file_exists(source):
		push_warning("Cannot find the font file for: " + family)
		return false
	var folder := "res://Shared/assets/Fonts/Imported/" + family.validate_filename()
	var absolute_folder := ProjectSettings.globalize_path(folder)
	if DirAccess.make_dir_recursive_absolute(absolute_folder) != OK:
		push_error("Cannot create the font import folder: " + folder)
		return false
	var copied_path := folder.path_join(source.get_file())
	var resource_path := folder.path_join("bundled_font.tres")
	if not FileAccess.file_exists(copied_path):
		if DirAccess.copy_absolute(source, ProjectSettings.globalize_path(copied_path)) != OK:
			push_error("Could not copy the installed font: " + family)
			return false
	### Load the copied bytes directly; no dependency on waiting for an editor background import or system-font fallback.
	var bundled := FontFile.new()
	if bundled.load_dynamic_font(copied_path) != OK:
		push_error("Could not load the copied font: " + copied_path)
		return false
	if ResourceSaver.save(bundled, resource_path) != OK:
		push_error("Could not save the bundled font resource: " + resource_path)
		return false
	### Register the newly saved font before the menu is saved; refresh the editor so its UID survives scene changes.
	var font_uid := ResourceLoader.get_resource_uid(resource_path)
	if font_uid != ResourceUID.INVALID_ID:
		if ResourceUID.has_id(font_uid):
			ResourceUID.set_id(font_uid, resource_path)
		else:
			ResourceUID.add_id(font_uid, resource_path)
	if Engine.has_singleton("EditorInterface"):
		var font_editor := Engine.get_singleton("EditorInterface")
		var filesystem := font_editor.call("get_resource_filesystem") as EditorFileSystem
		filesystem.update_file(resource_path)
		filesystem.scan()
	game_font_file = ResourceLoader.load(resource_path, "FontFile", ResourceLoader.CACHE_MODE_REPLACE) as Font
	if game_font_file == null:
		return false
	### Flag the menu as modified so saving it retains the automatically selected font for future runs and exports.
	if Engine.has_singleton("EditorInterface"):
		var editor := Engine.get_singleton("EditorInterface")
		editor.call("mark_scene_as_unsaved")
	notify_property_list_changed()
	print("Font imported: %s. Save Main Menu Screen to use it throughout the game and exports." % family)
	return true
