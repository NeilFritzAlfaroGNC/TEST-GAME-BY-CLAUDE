### SCRIPT PURPOSE: Runs standalone Profile/Wardrobe and Shop: previews, gender filtering, buying, equipping, Save Look and page navigation.
### HOW TO EDIT: Edit Profile.tscn or Shop.tscn for margins/card placement. Edit catalog resources for stock/prices. Shop only buys; Profile equips owned compatible dresses. Save Look commits the draft.
### USED BY: res://Shared/scenes/character_codex/Profile.tscn, res://Shared/scenes/character_codex/Shop.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### Constant PAGES = the resource loaded from "res://Shared/scripts/character_codex/character_menu_pages.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const PAGES := preload("res://Shared/scripts/character_codex/character_menu_pages.gd")

### Constant EDITABLE_SCROLL = the resource loaded from "res://Shared/scripts/ui/editable_scene_scroll.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const EDITABLE_SCROLL := preload("res://Shared/scripts/ui/editable_scene_scroll.gd")

### Constant STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### Constant LOOK = the resource loaded from "res://Shared/scripts/shop/shop_look.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const LOOK := preload("res://Shared/scripts/shop/shop_look.gd")
### Constant EQUIPMENT = the resource loaded from "res://Shared/scripts/character_codex/character_equipment.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const EQUIPMENT := preload("res://Shared/scripts/character_codex/character_equipment.gd")
### Constant TOKENS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKENS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Constant CARD = the resource loaded from "res://Shared/scenes/shop/ShopItemCard.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const CARD := preload("res://Shared/scenes/shop/ShopItemCard.tscn")

### Named choices: enum Page { SHOP, PROFILE, CODEX }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum Page { SHOP, PROFILE, CODEX }

### standalone_navigation: Use separate saved page scenes when switching Profile/Codex/Shop.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var standalone_navigation: bool = false
### initial_page: Initial shared controller view: Shop or Profile. Standalone scenes set this to their intended page.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_enum("Shop", "Profile") var initial_page: int = 0

### catalog: StudentShopCatalog supplying available students, items and initial coin defaults.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var catalog: StudentShopCatalog = STATE.CATALOG
### return_scene_path: Node/scene/save path for return scene. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn") var return_scene_path := "res://Shared/scenes/level_map/level_map.tscn"
### preview_bounds: Target preview fitting rectangle (width, height); fitting preserves proportions.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var preview_bounds := Vector2(140, 166)

### Runtime state _students starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _students: Array[StudentShopStudent] = []
### Runtime state _student_index starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _student_index: int = 0
### Runtime state _outfit starts as &"classic_uniform". A normal var is not an Inspector setting; functions below update it during play.
var _outfit: StringName = &"classic_uniform"
### Runtime state _accessory is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _accessory: StringName
### Runtime state _draft_name starts as "". A normal var is not an Inspector setting; functions below update it during play.
var _draft_name: String = ""
var _name_edited := false
### Runtime state _selected is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _selected: Resource
### Runtime state _page starts as Page.SHOP. A normal var is not an Inspector setting; functions below update it during play.
var _page: Page = Page.SHOP
### Runtime state _try_on is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _try_on: StudentShopItem
### Runtime state _profile_entry is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _profile_entry: CodexTokenEntry
### Runtime state _profile_animations starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _profile_animations: Array[CodexAnimationData] = []
### Runtime state _profile_animation_index starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var _profile_animation_index: int = -1

### Wait until this node is ready, then store preview = the scene node $Shop/StudentPanel/PreviewArea/Preview (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var preview: AnimatedSprite2D = $Shop/StudentPanel/PreviewArea/Preview
### Wait until this node is ready, then store question = the scene node $Shop/StudentPanel/PreviewArea/Question (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var question: Label = $Shop/StudentPanel/PreviewArea/Question
### Wait until this node is ready, then store portrait = the node at "Shop/StudentPanel/Portrait" (or null if absent). Keep the node path/name valid if you rename scene children.
@onready var portrait: TextureRect = get_node_or_null("Shop/StudentPanel/Portrait")
### Wait until this node is ready, then store student_name = the scene node $Shop/StudentPanel/StudentName (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var student_name: LineEdit = $Shop/StudentPanel/StudentName
### Wait until this node is ready, then store grid = the scene node $Shop/MarketPanel/GridScroll/Grid (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var grid: Control = $Shop/MarketPanel/GridScroll/Grid
### Wait until this node is ready, then store empty = the scene node $Shop/MarketPanel/Empty (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var empty: Label = $Shop/MarketPanel/Empty
### Wait until this node is ready, then store status = the scene node $Status (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var status: Label = $Status
### Wait until this node is ready, then store codex = the node at "Codex" (or null if absent). Keep the node path/name valid if you rename scene children.
@onready var codex: Control = get_node_or_null("Codex")
### Wait until this node is ready, then store detail = the scene node $Shop/MarketPanel/Detail (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var detail: Control = $Shop/MarketPanel/Detail
### Wait until this node is ready, then store profile_tabs = the scene node $Shop/MarketPanel/ProfileTabs (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var profile_tabs: Control = $Shop/MarketPanel/ProfileTabs


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Local variable preview_area starts as the scene node $Shop/StudentPanel/PreviewArea (% uses a scene-unique name; $ uses a node path).
	var preview_area: Control = $Shop/StudentPanel/PreviewArea
	### Set preview_area.mouse_filter to Control.MOUSE_FILTER_STOP.
	preview_area.mouse_filter = Control.MOUSE_FILTER_STOP
	### Set preview_area.mouse_default_cursor_shape to Control.CURSOR_POINTING_HAND.
	preview_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	### Set preview_area.tooltip_text to "Click the dressed student to play their animation.".
	preview_area.tooltip_text = "Click the dressed student to play their animation."
	### Connect this signal to its callback: preview_area.gui_input.connect(_on_dress_preview_input). The callback runs when the event is emitted, not at connection time.
	preview_area.gui_input.connect(_on_dress_preview_input)
	### Connect this signal to its callback: preview.animation_finished.connect(_on_dress_animation_finished). The callback runs when the event is emitted, not at connection time.
	preview.animation_finished.connect(_on_dress_animation_finished)
	### Only run the indented branch when catalog == null. Comparisons/and/or below decide eligibility.
	if catalog == null:
		### Set catalog to STATE.CATALOG.
		catalog = STATE.CATALOG
	### Local variable student_ids starts as an empty ordered list.
	var student_ids: Array[StringName] = []
	### Repeat the indented block for student in catalog.students. The loop variable changes on each pass.
	for student in catalog.students:
		### Only run the indented branch when student != null and student.id != &"" and student.id not in student_ids. Comparisons/and/or below decide eligibility.
		if student != null and student.id != &"" and student.id not in student_ids:
			### Add an item to the end of this ordered list. _students.append(student)
			_students.append(student)
			### Add an item to the end of this ordered list. student_ids.append(student.id)
			student_ids.append(student.id)
	### Local variable look starts as LOOK.load_look().
	var look := LOOK.load_look()
	### Repeat the indented block for i in _students.size(). The loop variable changes on each pass.
	for i in _students.size():
		### Only run the indented branch when _students[i].id == look.get("student", &""). Comparisons/and/or below decide eligibility.
		if _students[i].id == look.get("student", &""):
			### Set _student_index to i.
			_student_index = i
	### Set _outfit to look.get("outfit", &"").
	_outfit = look.get("outfit", &"")
	### Only run the indented branch when _student() != null and _outfit in [&"", &"classic_uniform"]. Comparisons/and/or below decide eligibility.
	if _student() != null and _outfit in [&"", &"classic_uniform"]:
		### Set _outfit to catalog.default_outfit(_student().id).
		_outfit = catalog.default_outfit(_student().id)
	### Set _accessory to look.get("accessory", &"").
	_accessory = look.get("accessory", &"")
	### Set _draft_name to str(look.get("name", "")).
	_draft_name = str(look.get("name", ""))
	### Only run the indented branch when _draft_name.is_empty() and _student() != null. Comparisons/and/or below decide eligibility.
	if _draft_name.is_empty() and _student() != null:
		### Set _draft_name to _student().display_name.
		_draft_name = _student().display_name
	### Connect this signal to its callback: $Shop/StudentPanel/Previous.pressed.connect(_cycle_student.bind(-1)). The callback runs when the event is emitted, not at connection time.
	$Shop/StudentPanel/Previous.pressed.connect(_cycle_student.bind(-1))
	### Connect this signal to its callback: $Shop/StudentPanel/Next.pressed.connect(_cycle_student.bind(1)). The callback runs when the event is emitted, not at connection time.
	$Shop/StudentPanel/Next.pressed.connect(_cycle_student.bind(1))
	### Connect this signal to its callback: $Shop/StudentPanel/Equip.pressed.connect(_primary_action). The callback runs when the event is emitted, not at connection time.
	var primary := get_node_or_null("Shop/StudentPanel/Equip") as BaseButton
	if primary:
		primary.pressed.connect(_primary_action)
	### Connect this signal to its callback: $Shop/StudentPanel/SaveLook.pressed.connect(_save_look). The callback runs when the event is emitted, not at connection time.
	$Shop/StudentPanel/SaveLook.pressed.connect(_save_look)
	### Connect this signal to its callback: $Back.pressed.connect(_back). The callback runs when the event is emitted, not at connection time.
	$Back.pressed.connect(_back)
	### Connect this signal to its callback: $Navigation/Profile.pressed.connect(_show_profile). The callback runs when the event is emitted, not at connection time.
	$Navigation/Profile.pressed.connect(_show_profile)
	### Connect this signal to its callback: $Navigation/Codex.pressed.connect(_show_codex). The callback runs when the event is emitted, not at connection time.
	$Navigation/Codex.pressed.connect(_show_codex)
	### Connect this signal to its callback: $Navigation/Shop.pressed.connect(_show_shop). The callback runs when the event is emitted, not at connection time.
	$Navigation/Shop.pressed.connect(_show_shop)
	### Set $Navigation/Codex.disabled to codex == null and not standalone_navigation.
	$Navigation/Codex.disabled = codex == null and not standalone_navigation
	### Connect this signal to its callback: profile_tabs.get_node("Wardrobe").pressed.connect(_show_wardrobe). The callback runs when the event is emitted, not at connection time.
	profile_tabs.get_node("Wardrobe").pressed.connect(_show_wardrobe)
	### Connect this signal to its callback: detail.get_node("Content/Actions/Buy").pressed.connect(_buy_selected). The callback runs when the event is emitted, not at connection time.
	detail.get_node("Content/Actions/Buy").pressed.connect(_buy_selected)
	### Connect this signal to its callback: detail.get_node("Content/Actions/Equip").pressed.connect(_equip_selected). The callback runs when the event is emitted, not at connection time.
	detail.get_node("Content/Actions/Equip").pressed.connect(_equip_selected)
	### Connect this signal to its callback: student_name.text_changed.connect(_rename_student). The callback runs when the event is emitted, not at connection time.
	student_name.text_changed.connect(_rename_student)
	student_name.focus_exited.connect(_commit_name_edit)
	student_name.text_submitted.connect(func(_submitted_name: String) -> void: student_name.release_focus())
	### Run _restore_menu_draft(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_restore_menu_draft()
	### Only run the indented branch when initial_page == 1. Comparisons/and/or below decide eligibility.
	if initial_page == 1:
		### Run _show_profile(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_profile()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Run _show_shop(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_shop()


### _student: Student. Follow the statements below for the exact conditions and data changes.
func _student() -> StudentShopStudent:
	### Only run the indented branch when _students.is_empty(). Comparisons/and/or below decide eligibility.
	if _students.is_empty():
		### Return null (no object/value assigned) to the caller and stop this function.
		return null
	### Return _students[clampi(_student_index, 0, _students.size() - 1)] to the caller and stop this function.
	return _students[clampi(_student_index, 0, _students.size() - 1)]


### _is_wardrobe: Checks is wardrobe and returns true/false; callers use the result to allow or reject the next action.
func _is_wardrobe() -> bool:
	### Return _page == Page.PROFILE to the caller and stop this function.
	return _page == Page.PROFILE


### _rename_student: Rename student. Follow the statements below for the exact conditions and data changes.
### Inputs: value: String. Callers supply these values; a value after = is the fallback when omitted.
func _rename_student(value: String) -> void:
	### Only run the indented branch when _is_wardrobe() and _profile_entry == null. Comparisons/and/or below decide eligibility.
	if _is_wardrobe() and _profile_entry == null:
		### Set _draft_name to value.
		_draft_name = value
		_name_edited = true

### Tapping empty space also finishes editing, even when it cannot receive focus.
func _input(event: InputEvent) -> void:
	if not is_instance_valid(student_name) or not student_name.has_focus():
		return
	if event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
			return
	elif event is InputEventScreenTouch:
		if not event.pressed:
			return
	else:
		return
	if not Rect2(Vector2.ZERO, student_name.size).has_point(student_name.make_input_local(event).position):
		student_name.release_focus()

func _commit_name_edit() -> void:
	if _name_edited:
		_name_edited = false
		_save_look()


### _cycle_student: Cycles student. Follow the statements below for the exact conditions and data changes.
### Inputs: direction: int. Callers supply these values; a value after = is the fallback when omitted.
func _cycle_student(direction: int) -> void:
	### Only run the indented branch when _profile_entry != null and _try_on == null. Comparisons/and/or below decide eligibility.
	if _profile_entry != null and _try_on == null:
		### Only run the indented branch when not _profile_animations.is_empty(). Comparisons/and/or below decide eligibility.
		if not _profile_animations.is_empty():
			### Only run the indented branch when _profile_animation_index < 0. Comparisons/and/or below decide eligibility.
			if _profile_animation_index < 0:
				### Set _profile_animation_index to 0 if direction > 0 else _profile_animations.size() - 1; choose the first value when the condition is true, otherwise the second.
				_profile_animation_index = 0 if direction > 0 else _profile_animations.size() - 1
			### Fallback branch: run this only when the preceding if/elif conditions did not match.
			else:
				### Set _profile_animation_index to posmod(_profile_animation_index + direction, _profile_animations.size()).
				_profile_animation_index = posmod(_profile_animation_index + direction, _profile_animations.size())
			### Local variable animation starts as _profile_animations[_profile_animation_index].
			var animation := _profile_animations[_profile_animation_index]
			### Set preview.sprite_frames to animation.sprite_frames.
			preview.sprite_frames = animation.sprite_frames
			### Start the named animation or audio player; this does not move a character by itself. preview.play(animation.animation_name)
			preview.play(animation.animation_name)
			### Local variable texture starts as animation.sprite_frames.get_frame_texture(animation.animation_name, 0).
			var texture := animation.sprite_frames.get_frame_texture(animation.animation_name, 0)
			### Set preview.scale to Vector2.ONE * minf(preview_bounds.x / texture.get_width(), preview_bounds.y / texture.get_height()) (x and y coordinates).
			preview.scale = Vector2.ONE * minf(preview_bounds.x / texture.get_width(), preview_bounds.y / texture.get_height())
			### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", _profile_entry)
			get_node("/root/FoodVoice").call("play_entry", _profile_entry)
			### Set status.text to _profile_entry.display_name + " — " + animation.display_name.
			status.text = _profile_entry.display_name + " — " + animation.display_name
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when _students.is_empty(). Comparisons/and/or below decide eligibility.
	if _students.is_empty():
		### Stop this function now; no later statements in this call run.
		return
	### Set _student_index to posmod(_student_index + direction, _students.size()).
	_student_index = posmod(_student_index + direction, _students.size())
	### Set _draft_name to _student().display_name.
	_draft_name = _student().display_name
	### Repeat the indented block for category in [0, 1]. The loop variable changes on each pass.
	for category in [0, 1]:
		### Local variable item starts as catalog.find_item(_outfit if category == 0 else _accessory); choose the first value when the condition is true, otherwise the second.
		var item := catalog.find_item(_outfit if category == 0 else _accessory)
		### Only run the indented branch when item != null and not item.fits_student(_student().id). Comparisons/and/or below decide eligibility.
		if item != null and not item.fits_student(_student().id):
			### Only run the indented branch when category == 0. Comparisons/and/or below decide eligibility.
			if category == 0:
				### Set _outfit to catalog.default_outfit(_student().id).
				_outfit = catalog.default_outfit(_student().id)
			### Fallback branch: run this only when the preceding if/elif conditions did not match.
			else:
				### Set _accessory to &"".
				_accessory = &""
	### Only run the indented branch when _is_wardrobe(). Comparisons/and/or below decide eligibility.
	if _is_wardrobe():
		### Run _build_cards(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_build_cards()
	### Run _show_preview(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_preview()
	### Run _refresh_detail(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_detail()
	### Set status.text to "Student preview changed.".
	status.text = "Student preview changed."


### _show_preview: Displays preview. Follow the statements below for the exact conditions and data changes.
func _show_preview() -> void:
	### Local variable showing_token starts as _profile_entry != null and _try_on == null.
	var showing_token := _profile_entry != null and _try_on == null
	### Only run the indented branch when showing_token. Comparisons/and/or below decide eligibility.
	if showing_token:
		### Run LOOK.clear_layers(preview). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		LOOK.clear_layers(preview)
		### Set preview.visible to EQUIPMENT.apply_preview(preview, _profile_entry, preview_bounds). This controls display visibility; hidden nodes are not automatically removed.
		preview.visible = EQUIPMENT.apply_preview(preview, _profile_entry, preview_bounds)
		### Set student_name.text to _profile_entry.display_name.
		student_name.text = _profile_entry.display_name
		### Only run the indented branch when portrait != null. Comparisons/and/or below decide eligibility.
		if portrait != null:
			### Set portrait.texture to _profile_entry.icon.
			portrait.texture = _profile_entry.icon
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Local variable outfit starts as catalog.find_item(_outfit).
		var outfit := catalog.find_item(_outfit)
		### Local variable accessory starts as catalog.find_item(_accessory).
		var accessory := catalog.find_item(_accessory)
		### Only run the indented branch when _try_on != null and _student() != null and _try_on.fits_student(_student().id). Comparisons/and/or below decide eligibility.
		if _try_on != null and _student() != null and _try_on.fits_student(_student().id):
			### Only run the indented branch when _try_on.category == 0. Comparisons/and/or below decide eligibility.
			if _try_on.category == 0:
				### Set outfit to _try_on.
				outfit = _try_on
			### Fallback branch: run this only when the preceding if/elif conditions did not match.
			else:
				### Set accessory to _try_on.
				accessory = _try_on
		### Set preview.visible to LOOK.apply(preview, _student(), outfit, accessory, preview_bounds). This controls display visibility; hidden nodes are not automatically removed.
		preview.visible = LOOK.apply(preview, _student(), outfit, accessory, preview_bounds)
		### Set student_name.text to _draft_name.
		student_name.text = _draft_name
		### Only run the indented branch when portrait != null. Comparisons/and/or below decide eligibility.
		if portrait != null:
			### Set portrait.texture to _student().portrait if _student() != null else null; choose the first value when the condition is true, otherwise the second.
			portrait.texture = _student().portrait if _student() != null else null
			### Only run the indented branch when portrait.texture == null and preview.visible. Comparisons/and/or below decide eligibility.
			if portrait.texture == null and preview.visible:
				### Set portrait.texture to preview.sprite_frames.get_frame_texture(preview.animation, 0).
				portrait.texture = preview.sprite_frames.get_frame_texture(preview.animation, 0)
	### Set student_name.editable to _is_wardrobe() and not showing_token.
	student_name.editable = _is_wardrobe() and not showing_token
	### Set question.visible to not preview.visible. This controls display visibility; hidden nodes are not automatically removed.
	question.visible = not preview.visible
	### Local variable can_cycle starts as not _profile_animations.is_empty() if showing_token else _students.size() > 1; choose the first value when the condition is true, otherwise the second.
	var can_cycle := not _profile_animations.is_empty() if showing_token else _students.size() > 1
	### Set $Shop/StudentPanel/Previous.disabled to not can_cycle.
	$Shop/StudentPanel/Previous.disabled = not can_cycle
	### Set $Shop/StudentPanel/Next.disabled to not can_cycle.
	$Shop/StudentPanel/Next.disabled = not can_cycle
	### Set $Shop/StudentPanel/SaveLook.visible to _is_wardrobe(). This controls display visibility; hidden nodes are not automatically removed.
	$Shop/StudentPanel/SaveLook.visible = _is_wardrobe()
	### Set $Shop/StudentPanel/SaveLook.disabled to showing_token or _student() == null.
	$Shop/StudentPanel/SaveLook.disabled = showing_token or _student() == null


### _inventory_entries: Builds the entries appropriate to the active page/student; wardrobe ownership/compatibility filtering is applied here.
func _inventory_entries() -> Array[Resource]:
	### Local variable entries starts as an empty ordered list.
	var entries: Array[Resource] = []
	### Local variable seen starts as an empty ordered list.
	var seen: Array[StringName] = []
	### Repeat the indented block for item in catalog.items. The loop variable changes on each pass.
	for item in catalog.items:
		### Only run the indented branch when item == null or item.id in [&"", &"classic_uniform"] or item.id in seen. Comparisons/and/or below decide eligibility.
		if item == null or item.id in [&"", &"classic_uniform"] or item.id in seen:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Add an item to the end of this ordered list. seen.append(item.id)
		seen.append(item.id)
		### Only run the indented branch when _page == Page.PROFILE. Comparisons/and/or below decide eligibility.
		if _page == Page.PROFILE:
			### Only run the indented branch when item.category != 0 or _student() == null or not item.fits_student(_student().id). Comparisons/and/or below decide eligibility.
			if item.category != 0 or _student() == null or not item.fits_student(_student().id):
				### Skip the rest of this loop iteration and try the next item.
				continue
		### Only run the indented branch when (_page == Page.SHOP and item.available_in_shop) or (_page != Page.SHOP and STATE.is_owned(item, catalog)). Comparisons/and/or below decide eligibility.
		if (_page == Page.SHOP and item.available_in_shop) or (_page != Page.SHOP and STATE.is_owned(item, catalog)):
			### Add an item to the end of this ordered list. entries.append(item)
			entries.append(item)
	### Return entries to the caller and stop this function.
	return entries


### _entry_icon: Entry icon. Follow the statements below for the exact conditions and data changes.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _entry_icon(entry: Resource) -> Texture2D:
	### Only run the indented branch when entry is StudentShopItem. Comparisons/and/or below decide eligibility.
	if entry is StudentShopItem:
		### Return entry.get_icon() to the caller and stop this function.
		return entry.get_icon()
	### Return entry.get("icon") as Texture2D to the caller and stop this function.
	return entry.get("icon") as Texture2D


### _is_owned: Checks is owned and returns true/false; callers use the result to allow or reject the next action.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _is_owned(entry: Resource) -> bool:
	### Only run the indented branch when entry is CodexTokenEntry. Comparisons/and/or below decide eligibility.
	if entry is CodexTokenEntry:
		### Return TOKENS.is_unlocked(TOKENS.load_unlocks(), entry.id, TOKENS.INFO) to the caller and stop this function.
		return TOKENS.is_unlocked(TOKENS.load_unlocks(), entry.id, TOKENS.INFO)
	### Return STATE.is_owned(entry as StudentShopItem, catalog) to the caller and stop this function.
	return STATE.is_owned(entry as StudentShopItem, catalog)


### _is_equipped: Checks is equipped and returns true/false; callers use the result to allow or reject the next action.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _is_equipped(entry: Resource) -> bool:
	### Only run the indented branch when entry is CodexTokenEntry. Comparisons/and/or below decide eligibility.
	if entry is CodexTokenEntry:
		### Return _profile_entry != null and _profile_entry.id == entry.id to the caller and stop this function.
		return _profile_entry != null and _profile_entry.id == entry.id
	### Only run the indented branch when entry is StudentShopItem. Comparisons/and/or below decide eligibility.
	if entry is StudentShopItem:
		### Return _profile_entry == null and entry.id == (_outfit if entry.category == 0 else _accessory); choose the first value when the condition is true, otherwise the second to the caller and stop this function.
		return _profile_entry == null and entry.id == (_outfit if entry.category == 0 else _accessory)
	### Return false (disabled/no) to the caller and stop this function.
	return false


### _is_starting_uniform: Checks is starting uniform and returns true/false; callers use the result to allow or reject the next action.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _is_starting_uniform(entry: Resource) -> bool:
	### Return entry is StudentShopItem and entry.id in [&"girl_school_uniform", &"boy_school_uniform"] to the caller and stop this function.
	return entry is StudentShopItem and entry.id in [&"girl_school_uniform", &"boy_school_uniform"]


### _can_equip: Checks can equip and returns true/false; callers use the result to allow or reject the next action.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _can_equip(entry: Resource) -> bool:
	### Only run the indented branch when _is_starting_uniform(entry) and _is_equipped(entry). Comparisons/and/or below decide eligibility.
	if _is_starting_uniform(entry) and _is_equipped(entry):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Only run the indented branch when not _is_wardrobe() or not _is_owned(entry). Comparisons/and/or below decide eligibility.
	if not _is_wardrobe() or not _is_owned(entry):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Only run the indented branch when entry is CodexTokenEntry. Comparisons/and/or below decide eligibility.
	if entry is CodexTokenEntry:
		### Return true (enabled/yes) to the caller and stop this function.
		return true
	### Local variable item starts as entry as StudentShopItem.
	var item := entry as StudentShopItem
	### Return item != null and _student() != null and item.fits_student(_student().id) to the caller and stop this function.
	return item != null and _student() != null and item.fits_student(_student().id)


### _build_cards: Binds available item data/actions to the saved editable dress cards and updates their current contents.
func _build_cards() -> void:
	### Local variable entries starts as _inventory_entries().
	var entries := _inventory_entries()
	### Local variable scroll starts as grid.get_parent().
	var scroll: EDITABLE_SCROLL = grid.get_parent()
	### Set scroll.vertical_scroll_mode to ScrollContainer.SCROLL_MODE_DISABLED if entries.size() <= 6 else ScrollContainer.SCROLL_MODE_AUTO; choose the first value when the condition is true, otherwise the second.
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if entries.size() <= 6 else ScrollContainer.SCROLL_MODE_AUTO
	### Set grid.size_flags_vertical to Control.SIZE_EXPAND_FILL if entries.size() <= 6 else Control.SIZE_FILL; choose the first value when the condition is true, otherwise the second.
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL if entries.size() <= 6 else Control.SIZE_FILL
	### Only run the indented branch when _selected not in entries. Comparisons/and/or below decide eligibility.
	if _selected not in entries:
		### Set _selected to entries[0] if not entries.is_empty() else null; choose the first value when the condition is true, otherwise the second.
		_selected = entries[0] if not entries.is_empty() else null
	### Set empty.visible to entries.is_empty(). This controls display visibility; hidden nodes are not automatically removed.
	empty.visible = entries.is_empty()
	### Set empty.text to "No items available." if _page == Page.SHOP else "Your wardrobe is empty."; choose the first value when the condition is true, otherwise the second.
	empty.text = "No items available." if _page == Page.SHOP else "Your wardrobe is empty."
	# Reuse the visible scene instances; create extras only for larger wardrobes.
	### Repeat while grid.get_child_count() < entries.size() remains true; the body must make progress or wait to avoid an endless loop.
	while grid.get_child_count() < entries.size():
		### Local variable extra_card starts as a new node instance of CARD.
		var extra_card := CARD.instantiate() as Control
		### Attach the node to this parent so it enters the scene tree and receives callbacks. grid.add_child(extra_card)
		grid.add_child(extra_card)
		# Only extra wardrobe entries need automatic positions. The six scene cards stay editable.
		### Local variable index starts as grid.get_child_count() - 1.
		var index := grid.get_child_count() - 1
		### Local variable first_card starts as grid.get_child(0) as Control.
		var first_card := grid.get_child(0) as Control
		### Local variable second_card starts as grid.get_child(1) as Control.
		var second_card := grid.get_child(1) as Control
		### Local variable fourth_card starts as grid.get_child(3) as Control.
		var fourth_card := grid.get_child(3) as Control
		### Set extra_card.position to first_card.position + Vector2((index % 3) * (second_card.position.x - first_card.position.x), floori(float(index) / 3.0) * (fourth_card.p.... position is parent-local; global_position uses the canvas/world coordinate space.
		extra_card.position = first_card.position + Vector2((index % 3) * (second_card.position.x - first_card.position.x), floori(float(index) / 3.0) * (fourth_card.position.y - first_card.position.y))
		### Set extra_card.size to first_card.size.
		extra_card.size = first_card.size
		if not first_card.has_node("Margin/Content/Footer/Action"):
			var extra_action := extra_card.get_node_or_null("Margin/Content/Footer/Action")
			if extra_action:
				extra_action.free()
	### Repeat the indented block for index in grid.get_child_count(). The loop variable changes on each pass.
	for index in grid.get_child_count():
		### Local variable card starts as grid.get_child(index).
		var card = grid.get_child(index)
		### Set card.visible to index < entries.size(). This controls display visibility; hidden nodes are not automatically removed.
		card.visible = index < entries.size()
		### Local variable action_button starts as card.get_node("Margin/Content/Footer/Action").
		var action := card.get_node_or_null("Margin/Content/Footer/Action") as BaseButton
		### Only run the indented branch when card.has_meta("shop_action"). Comparisons/and/or below decide eligibility.
		if card.has_meta("shop_action"):
			### Run action_button.pressed.disconnect(card.get_meta("shop_action")). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			if action:
				action.pressed.disconnect(card.get_meta("shop_action"))
			### Run card.gui_input.disconnect(card.get_meta("shop_input")). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			card.gui_input.disconnect(card.get_meta("shop_input"))
			### Clear this runtime metadata key. card.remove_meta("shop_action")
			card.remove_meta("shop_action")
			### Clear this runtime metadata key. card.remove_meta("shop_input")
			card.remove_meta("shop_input")
		### Only run the indented branch when not card.visible. Comparisons/and/or below decide eligibility.
		if not card.visible:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable entry starts as entries[index].
		var entry: Resource = entries[index]
		### Local variable content starts as card.get_node("Margin/Content").
		var content := card.get_node("Margin/Content")
		### Local variable icon starts as _entry_icon(entry).
		var icon := _entry_icon(entry)
		### Set content.get_node("Art").texture to icon.
		content.get_node("Art").texture = icon
		### Set content.get_node("Art/Question").visible to icon == null. This controls display visibility; hidden nodes are not automatically removed.
		content.get_node("Art/Question").visible = icon == null
		### Set content.get_node("Title").text to str(entry.get("display_name")).
		content.get_node("Title").text = str(entry.get("display_name"))
		### Local variable owned starts as _is_owned(entry).
		var owned := _is_owned(entry)
		### Local variable equipped starts as _is_equipped(entry).
		var equipped := _is_equipped(entry)
		### Local variable price_coin starts as content.get_node_or_null("Footer/PriceCoin") as Control.
		var price_coin := content.get_node_or_null("Footer/PriceCoin") as Control
		### Only run the indented branch when price_coin != null. Comparisons/and/or below decide eligibility.
		if price_coin != null:
			### Set price_coin.visible to _page == Page.SHOP and not owned. This controls display visibility; hidden nodes are not automatically removed.
			price_coin.visible = _page == Page.SHOP and not owned
			### Local variable price_label starts as content.get_node("Footer/Price").
			var price_label: Label = content.get_node("Footer/Price")
			### Set price_label.offset_left to price_coin.position.x + price_coin.size.x * price_coin.scale.x + 2.0 if price_coin.visible else 0.0; choose the first value when the condition is true, otherwise the second.
			if _page != Page.SHOP:
				price_label.offset_left = price_coin.position.x + price_coin.size.x * price_coin.scale.x + 2.0 if price_coin.visible else 0.0
		### Only run the indented branch when _page == Page.SHOP. Comparisons/and/or below decide eligibility.
		if _page == Page.SHOP:
			### Local variable item starts as entry as StudentShopItem.
			var item := entry as StudentShopItem
			### Set content.get_node("Footer/Price").text to "Owned" if owned else str(item.price); choose the first value when the condition is true, otherwise the second.
			content.get_node("Footer/Price").text = "Owned" if owned else str(item.price)
			if action:
				### Set action.text to "Buy".
				if action is Button:
					action.text = "Buy"
				### Set action.visible to not owned. This controls display visibility; hidden nodes are not automatically removed.
				action.visible = not owned
				### Set action.disabled to owned or STATE.balance(catalog) < item.price.
				action.disabled = owned or STATE.balance(catalog) < item.price
				if action is TextureButton:
					action.self_modulate.a = 0.5 if action.disabled else 1.0
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Set content.get_node("Footer/Price").text to "Equipped" if equipped else "Owned"; choose the first value when the condition is true, otherwise the second.
			content.get_node("Footer/Price").text = "Equipped" if equipped else "Owned"
			var equipped_badge := content.get_node_or_null("Footer/EquippedBadge") as TextureRect
			if equipped_badge:
				equipped_badge.visible = equipped
				content.get_node("Footer/Price").visible = not equipped
			if action:
				### Set action.text to "Equip".
				if action is Button:
					action.text = "Equip"
				### Set action.visible to not equipped. This controls display visibility; hidden nodes are not automatically removed.
				action.visible = not equipped
				### Set action.disabled to not _can_equip(entry).
				action.disabled = not _can_equip(entry)
		_update_owned_badge(content.get_node("Footer"))
		### Local variable action_callback starts as _item_action.bind(entry).
		var action_callback := _item_action.bind(entry)
		### Local variable input_callback starts as _card_input.bind(entry).
		var input_callback := _card_input.bind(entry)
		### Connect this signal to its callback: action.pressed.connect(action_callback). The callback runs when the event is emitted, not at connection time.
		if action:
			action.pressed.connect(action_callback)
		### Connect this signal to its callback: card.gui_input.connect(input_callback). The callback runs when the event is emitted, not at connection time.
		card.gui_input.connect(input_callback)
		### Store runtime metadata on this object for another callback/system to read. card.set_meta("shop_action", action_callback)
		card.set_meta("shop_action", action_callback)
		### Store runtime metadata on this object for another callback/system to read. card.set_meta("shop_input", input_callback)
		card.set_meta("shop_input", input_callback)
		### Only run the indented branch when not card.has_meta("base_panel_style"). Comparisons/and/or below decide eligibility.
		if not card.has_meta("base_panel_style"):
			### Store runtime metadata on this object for another callback/system to read. card.set_meta("base_panel_style", card.get_theme_stylebox("panel"))
			card.set_meta("base_panel_style", card.get_theme_stylebox("panel"))
		### Run card.add_theme_stylebox_override("panel", card.get_meta("base_panel_style")). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		card.add_theme_stylebox_override("panel", card.get_meta("base_panel_style"))
		### Only run the indented branch when _selected == entry. Comparisons/and/or below decide eligibility.
		if _selected == entry:
			### Local variable panel_style starts as card.get_theme_stylebox("panel").
			var panel_style: StyleBox = card.get_theme_stylebox("panel")
			### Only run the indented branch when panel_style is StyleBoxFlat. Comparisons/and/or below decide eligibility.
			if panel_style is StyleBoxFlat:
				### Local variable style starts as panel_style.duplicate() as StyleBoxFlat.
				var style := panel_style.duplicate() as StyleBoxFlat
				### Set style.border_color to Color("#ffd170") (red, green, blue, alpha; alpha controls opacity).
				style.border_color = Color("#ffd170")
				### Run card.add_theme_stylebox_override("panel", style). Arguments supply this call inputs; see the named function definition for its detailed behavior.
				card.add_theme_stylebox_override("panel", style)
	### Local variable extent starts as Vector2.ZERO (x and y coordinates).
	var extent := Vector2.ZERO
	### Repeat the indented block for child in grid.get_children(). The loop variable changes on each pass.
	for child in grid.get_children():
		### Only run the indented branch when child.visible. Comparisons/and/or below decide eligibility.
		if child.visible:
			### Set extent to extent.max(child.position + child.size).
			extent = extent.max(child.position + child.size)
	### Set grid.custom_minimum_size to extent.
	grid.custom_minimum_size = extent
	### Run _refresh_detail(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_detail()


### _card_input: Card input. Follow the statements below for the exact conditions and data changes.
### Inputs: event: InputEvent, entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _card_input(event: InputEvent, entry: Resource) -> void:
	### Only run the indented branch when event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		### Set _selected to entry.
		_selected = entry
		### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", entry)
		get_node("/root/FoodVoice").call("play_entry", entry)
		### Set _try_on to null (no object/value assigned).
		_try_on = null
		### Run _show_preview(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_preview()
		### Run _build_cards(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_build_cards()


### _item_action: Item action. Follow the statements below for the exact conditions and data changes.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func _item_action(entry: Resource) -> void:
	### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", entry)
	get_node("/root/FoodVoice").call("play_entry", entry)
	### Set _selected to entry.
	_selected = entry
	### Only run the indented branch when _page == Page.SHOP. Comparisons/and/or below decide eligibility.
	if _page == Page.SHOP:
		### Run _buy_selected(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_buy_selected()
	### Otherwise, try this condition: _is_wardrobe(). Comparisons/and/or below decide eligibility.
	elif _is_wardrobe():
		### Run _equip_selected(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_equip_selected()


### _refresh_detail: Refreshes detail. Follow the statements below for the exact conditions and data changes.
func _refresh_detail() -> void:
	### Set $Header/Wallet/Coins.text to str(STATE.balance(catalog)).
	$Header/Wallet/Coins.text = str(STATE.balance(catalog))
	### Local variable content starts as detail.get_node("Content").
	var content := detail.get_node("Content")
	### Local variable has_item starts as _selected != null.
	var has_item := _selected != null
	### Local variable owned starts as has_item and _is_owned(_selected).
	var owned := has_item and _is_owned(_selected)
	### Local variable equipped starts as has_item and _is_equipped(_selected).
	var equipped := has_item and _is_equipped(_selected)
	### Local variable shop_item starts as _selected as StudentShopItem.
	var shop_item := _selected as StudentShopItem
	### Set content.get_node("Art").texture to _entry_icon(_selected) if has_item else null; choose the first value when the condition is true, otherwise the second.
	content.get_node("Art").texture = _entry_icon(_selected) if has_item else null
	### Set content.get_node("Art/Question").visible to not has_item or _entry_icon(_selected) == null. This controls display visibility; hidden nodes are not automatically removed.
	content.get_node("Art/Question").visible = not has_item or _entry_icon(_selected) == null
	### Set content.get_node("Title").text to str(_selected.get("display_name")) if has_item else "Wardrobe"; choose the first value when the condition is true, otherwise the second.
	content.get_node("Title").text = str(_selected.get("display_name")) if has_item else "Wardrobe"
	### Set content.get_node("DescriptionScroll/Description").text to str(_selected.get("description")) if has_item else "Choose an item to see its details."; choose the first value when the condition is true, otherwise the second.
	content.get_node("DescriptionScroll/Description").text = str(_selected.get("description")) if has_item else "Choose an item to see its details."
	### Local variable buy starts as content.get_node("Actions/Buy").
	var buy: BaseButton = content.get_node("Actions/Buy")
	### Local variable equip starts as content.get_node("Actions/Equip").
	var equip: BaseButton = content.get_node("Actions/Equip")
	### Local variable actions starts as content.get_node("Actions").
	var actions: Control = content.get_node("Actions")
	### Set buy.visible to _page == Page.SHOP and has_item and not owned. This controls display visibility; hidden nodes are not automatically removed.
	buy.visible = _page == Page.SHOP and has_item and not owned
	### Set buy.disabled to shop_item == null or owned or STATE.balance(catalog) < shop_item.price.
	buy.disabled = shop_item == null or owned or STATE.balance(catalog) < shop_item.price
	var buy_image := buy.get_node_or_null("BuyImage") as CanvasItem
	if buy_image:
		buy_image.modulate.a = 0.5 if buy.disabled else 1.0
	### Set equip.visible to _is_wardrobe() and has_item. This controls display visibility; hidden nodes are not automatically removed.
	equip.visible = _is_wardrobe() and has_item
	### Set equip.disabled to not _can_equip(_selected).
	equip.disabled = not _can_equip(_selected)
	### Set equip.text to "Equipped" if equipped and _is_starting_uniform(_selected) else ("Unequip" if equipped else "Equip"); choose the first value when the condition is true, otherwise the second.
	if equip is TextureButton:
		equip.texture_normal = preload("res://Shared/assets/New Update/Profile/Equipped.png") if equipped else preload("res://Shared/assets/New Update/Profile/Equip.png")
		equip.accessibility_name = "Equip" if not equipped else ("Equipped" if equip.disabled else "Unequip")
		equip.self_modulate.a = 0.5 if equip.disabled and not equipped else 1.0
	elif equip is Button:
		equip.text = "Equipped" if equipped and _is_starting_uniform(_selected) else ("Unequip" if equipped else "Equip")
	### Set actions.visible to buy.visible or equip.visible. This controls display visibility; hidden nodes are not automatically removed.
	actions.visible = buy.visible or equip.visible
	### Only run the indented branch when _page == Page.SHOP. Comparisons/and/or below decide eligibility.
	if _page == Page.SHOP:
		### Set content.get_node("Price").text to ("Owned" if owned else "%d coins" % shop_item.price) if shop_item != null else ""; choose the first value when the condition is true, otherwise the second.
		content.get_node("Price").text = ("Owned" if owned else "%d coins" % shop_item.price) if shop_item != null else ""
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Set content.get_node("Price").text to ("Equipped" if equipped else "Owned") if has_item else ""; choose the first value when the condition is true, otherwise the second.
		content.get_node("Price").text = ("Equipped" if equipped else "Owned") if has_item else ""
	_update_owned_badge(content)
	### Local variable primary starts as the scene node $Shop/StudentPanel/Equip (% uses a scene-unique name; $ uses a node path).
	var primary := get_node_or_null("Shop/StudentPanel/Equip") as BaseButton
	if primary == null:
		return
	### Set primary.visible to _page == Page.SHOP or _is_wardrobe(). This controls display visibility; hidden nodes are not automatically removed.
	primary.visible = _page == Page.SHOP or _is_wardrobe()
	### Set primary.text to "Preview" if _page == Page.SHOP else ("Equipped" if equipped and _is_starting_uniform(_selected) else ("Unequip" if equipped else "Equip")); choose the first value when the condition is true, otherwise the second.
	if primary is Button:
		primary.text = "Preview" if _page == Page.SHOP else ("Equipped" if equipped and _is_starting_uniform(_selected) else ("Unequip" if equipped else "Equip"))
	### Set primary.disabled to (shop_item == null or _student() == null or not shop_item.fits_student(_student().id)) if _page == Page.SHOP else not _can_equip(_selected); choose the first value when the condition is true, otherwise the second.
	primary.disabled = (shop_item == null or _student() == null or not shop_item.fits_student(_student().id)) if _page == Page.SHOP else not _can_equip(_selected)
	if primary is TextureButton:
		primary.self_modulate.a = 0.5 if primary.disabled else 1.0
		if _is_wardrobe():
			primary.texture_normal = (
				preload("res://Shared/assets/New Update/Profile/Equipped.png") if equipped
				else preload("res://Shared/assets/New Update/Profile/Equip.png")
			)
			primary.accessibility_name = "Equip" if not equipped else ("Equipped" if primary.disabled else "Unequip")
			primary.self_modulate.a = 1.0 if equipped or not primary.disabled else 0.5


### Keep numeric prices and other statuses as text. Only Owned uses this badge.
func _update_owned_badge(container: Control) -> void:
	var badge := container.get_node_or_null("OwnedBadge") as TextureRect
	if badge == null:
		return
	var label: Label = container.get_node("Price")
	badge.visible = label.text == "Owned"
	var equipped_badge := container.get_node_or_null("EquippedBadge") as TextureRect
	label.visible = not badge.visible and (equipped_badge == null or not equipped_badge.visible)


### _primary_action: Primary action. Follow the statements below for the exact conditions and data changes.
func _primary_action() -> void:
	### Only run the indented branch when _page == Page.SHOP. Comparisons/and/or below decide eligibility.
	if _page == Page.SHOP:
		### Run _preview_selected(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_preview_selected()
	### Otherwise, try this condition: _is_wardrobe(). Comparisons/and/or below decide eligibility.
	elif _is_wardrobe():
		### Run _equip_selected(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_equip_selected()


### _preview_selected: Preview selected. Follow the statements below for the exact conditions and data changes.
func _preview_selected() -> void:
	### Local variable item starts as _selected as StudentShopItem.
	var item := _selected as StudentShopItem
	### Only run the indented branch when _page != Page.SHOP or item == null or _student() == null or not item.fits_student(_student().id). Comparisons/and/or below decide eligibility.
	if _page != Page.SHOP or item == null or _student() == null or not item.fits_student(_student().id):
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not item.has_preview_art(). Comparisons/and/or below decide eligibility.
	if not item.has_preview_art():
		### Set status.text to "Outfit shown in details. Dressed-student artwork is not assigned yet.".
		status.text = "Outfit shown in details. Dressed-student artwork is not assigned yet."
		### Stop this function now; no later statements in this call run.
		return
	### Set _try_on to item.
	_try_on = item
	### Run _show_preview(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_preview()
	### Set status.text to "Preview only. Equip items in Profile > Wardrobe.".
	status.text = "Preview only. Equip items in Profile > Wardrobe."


### _buy_selected: Buy selected. Follow the statements below for the exact conditions and data changes.
func _buy_selected() -> void:
	### Local variable item starts as _selected as StudentShopItem.
	var item := _selected as StudentShopItem
	### Only run the indented branch when _page != Page.SHOP or item == null. Comparisons/and/or below decide eligibility.
	if _page != Page.SHOP or item == null:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable error starts as STATE.buy(item.id, catalog).
	var error := STATE.buy(item.id, catalog)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set status.text to "Not enough coins." if error == ERR_UNAUTHORIZED else "Purchase could not be saved."; choose the first value when the condition is true, otherwise the second.
		status.text = "Not enough coins." if error == ERR_UNAUTHORIZED else "Purchase could not be saved."
		### Stop this function now; no later statements in this call run.
		return
	### Set status.text to item.display_name + " purchased. Find it in Profile > Wardrobe.".
	status.text = item.display_name + " purchased. Find it in Profile > Wardrobe."
	### Run _build_cards(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build_cards()


### _equip_selected: Updates the draft outfit selection for a compatible owned item; Save Look handles persistence.
func _equip_selected() -> void:
	### Only run the indented branch when not _can_equip(_selected). Comparisons/and/or below decide eligibility.
	if not _can_equip(_selected):
		### Stop this function now; no later statements in this call run.
		return
	### Set _try_on to null (no object/value assigned).
	_try_on = null
	### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", _selected)
	get_node("/root/FoodVoice").call("play_entry", _selected)
	### Local variable equipped starts as _is_equipped(_selected).
	var equipped := _is_equipped(_selected)
	### Only run the indented branch when _selected is CodexTokenEntry. Comparisons/and/or below decide eligibility.
	if _selected is CodexTokenEntry:
		### Local variable entry starts as _selected as CodexTokenEntry.
		var entry := _selected as CodexTokenEntry
		### Only run the indented branch when EQUIPMENT.save_id(&"" if equipped else entry.id) != OK. Comparisons/and/or below decide eligibility.
		if EQUIPMENT.save_id(&"" if equipped else entry.id) != OK:
			### Set status.text to "Could not save character selection.".
			status.text = "Could not save character selection."
			### Stop this function now; no later statements in this call run.
			return
		### Run _set_profile_entry(null if equipped else entry). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_set_profile_entry(null if equipped else entry)
		### Set status.text to "Character unequipped." if equipped else entry.display_name + " equipped."; choose the first value when the condition is true, otherwise the second.
		status.text = "Character unequipped." if equipped else entry.display_name + " equipped."
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Local variable item starts as _selected as StudentShopItem.
		var item := _selected as StudentShopItem
		### Set _profile_entry to null (no object/value assigned).
		_profile_entry = null
		### Only run the indented branch when item.category == 0. Comparisons/and/or below decide eligibility.
		if item.category == 0:
			### Set _outfit to catalog.default_outfit(_student().id) if equipped else item.id; choose the first value when the condition is true, otherwise the second.
			_outfit = catalog.default_outfit(_student().id) if equipped else item.id
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Set _accessory to &"" if equipped else item.id; choose the first value when the condition is true, otherwise the second.
			_accessory = &"" if equipped else item.id
		### Set status.text to "Returned to school uniform. Save Look to apply." if equipped and item.category == 0 else "Preview updated. Save Look to apply."; choose the first value when the condition is true, otherwise the second.
		status.text = "Returned to school uniform. Save Look to apply." if equipped and item.category == 0 else "Preview updated. Save Look to apply."
		### Only run the indented branch when not item.use_icon_as_preview and not item.has_preview_art(). Comparisons/and/or below decide eligibility.
		if not item.use_icon_as_preview and not item.has_preview_art():
			### Set status.text to "Outfit selected. Dressed-student artwork is not assigned yet.".
			status.text = "Outfit selected. Dressed-student artwork is not assigned yet."
	### Run _show_preview(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_preview()
	### Run _build_cards(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build_cards()


### _save_look: Commits the selected student/name/outfit to the save so other screens use the chosen look.
func _save_look() -> void:
	### Only run the indented branch when not _is_wardrobe() or _student() == null or _profile_entry != null. Comparisons/and/or below decide eligibility.
	if not _is_wardrobe() or _student() == null or _profile_entry != null:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable error starts as LOOK.save_look(_student().id, _outfit, _accessory, _draft_name, catalog).
	var error := LOOK.save_look(_student().id, _outfit, _accessory, _draft_name, catalog)
	### Set status.text to "Look saved. Your character is ready on the map." if error == OK else "The look could not be saved."; choose the first value when the condition is true, otherwise the second.
	status.text = "Look saved. Your character is ready on the map." if error == OK else "The look could not be saved."
	### Only run the indented branch when error == OK. Comparisons/and/or below decide eligibility.
	if error == OK:
		### Local variable outfit starts as catalog.find_item(_outfit).
		var outfit := catalog.find_item(_outfit)
		### Only run the indented branch when outfit != null and not outfit.use_icon_as_preview and not outfit.has_preview_art(). Comparisons/and/or below decide eligibility.
		if outfit != null and not outfit.use_icon_as_preview and not outfit.has_preview_art():
			### Set status.text to "Look saved. Dressed-student artwork still needs assigning.".
			status.text = "Look saved. Dressed-student artwork still needs assigning."


### _show_shop: Displays shop. Follow the statements below for the exact conditions and data changes.
func _show_shop() -> void:
	### Only run the indented branch when standalone_navigation and scene_file_path != PAGES.SHOP. Comparisons/and/or below decide eligibility.
	if standalone_navigation and scene_file_path != PAGES.SHOP:
		### Run _open_menu_page(PAGES.SHOP). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_open_menu_page(PAGES.SHOP)
		### Stop this function now; no later statements in this call run.
		return
	### Set _page to Page.SHOP.
	_page = Page.SHOP
	### Set _try_on to null (no object/value assigned).
	_try_on = null
	### Run _refresh_page(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_page()
	### Set status.text to "Win levels to earn coins. Purchases appear in Profile > Wardrobe.".
	status.text = "Win levels to earn coins. Purchases appear in Profile > Wardrobe."


### _show_profile: Displays profile. Follow the statements below for the exact conditions and data changes.
func _show_profile() -> void:
	### Only run the indented branch when standalone_navigation and scene_file_path != PAGES.PROFILE. Comparisons/and/or below decide eligibility.
	if standalone_navigation and scene_file_path != PAGES.PROFILE:
		### Run _open_menu_page(PAGES.PROFILE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_open_menu_page(PAGES.PROFILE)
		### Stop this function now; no later statements in this call run.
		return
	### Run _set_profile_entry(null). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_profile_entry(null)
	### Set _page to Page.PROFILE.
	_page = Page.PROFILE
	### Set _try_on to null (no object/value assigned).
	_try_on = null
	### Run _refresh_page(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_page()
	### Set status.text to "Customize your student and save your look.".
	status.text = "Customize your student and save your look."


### _show_wardrobe: Displays wardrobe. Follow the statements below for the exact conditions and data changes.
func _show_wardrobe() -> void:
	### Only run the indented branch when _page != Page.PROFILE. Comparisons/and/or below decide eligibility.
	if _page != Page.PROFILE:
		### Stop this function now; no later statements in this call run.
		return
	### Run _refresh_page(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_page()
	### Set status.text to "Customize your student and save your look.".
	status.text = "Customize your student and save your look."



### _show_codex: Displays codex. Follow the statements below for the exact conditions and data changes.
func _show_codex() -> void:
	### Only run the indented branch when standalone_navigation. Comparisons/and/or below decide eligibility.
	if standalone_navigation:
		### Run _open_menu_page(PAGES.CODEX). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_open_menu_page(PAGES.CODEX)
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when codex == null. Comparisons/and/or below decide eligibility.
	if codex == null:
		### Stop this function now; no later statements in this call run.
		return
	### Set _page to Page.CODEX.
	_page = Page.CODEX
	### Set _try_on to null (no object/value assigned).
	_try_on = null
	### Run _refresh_page(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_page()
	### Set status.text to "".
	status.text = ""


### _refresh_page: Refreshes page. Follow the statements below for the exact conditions and data changes.
func _refresh_page() -> void:
	### Local variable character_page starts as _page != Page.CODEX.
	var character_page := _page != Page.CODEX
	### Set $Shop.visible to character_page. This controls display visibility; hidden nodes are not automatically removed.
	$Shop.visible = character_page
	### Only run the indented branch when codex != null. Comparisons/and/or below decide eligibility.
	if codex != null:
		### Set codex.visible to _page == Page.CODEX. This controls display visibility; hidden nodes are not automatically removed.
		codex.visible = _page == Page.CODEX
	var header_title := get_node_or_null("Header/Title") as Label
	if header_title != null:
		header_title.text = "CODEX" if _page == Page.CODEX else "CHARACTER EDIT / STUDENT SHOP"
	### Run $Navigation/Profile.set_pressed_no_signal(_page == Page.PROFILE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	$Navigation/Profile.set_pressed_no_signal(_page == Page.PROFILE)
	### Run $Navigation/Codex.set_pressed_no_signal(_page == Page.CODEX). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	$Navigation/Codex.set_pressed_no_signal(_page == Page.CODEX)
	### Run $Navigation/Shop.set_pressed_no_signal(_page == Page.SHOP). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	$Navigation/Shop.set_pressed_no_signal(_page == Page.SHOP)
	### Set $Shop/MarketPanel/ShopTitle.visible to _page == Page.SHOP. This controls display visibility; hidden nodes are not automatically removed.
	var shop_title := get_node_or_null("Shop/MarketPanel/StudentShop") as CanvasItem
	if shop_title == null:
		shop_title = get_node_or_null("Shop/MarketPanel/ShopTitle") as CanvasItem
	if shop_title:
		shop_title.visible = _page == Page.SHOP
	### Set profile_tabs.visible to _page == Page.PROFILE. This controls display visibility; hidden nodes are not automatically removed.
	profile_tabs.visible = _page == Page.PROFILE
	### Run profile_tabs.get_node("Wardrobe").set_pressed_no_signal(_page == Page.PROFILE). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	profile_tabs.get_node("Wardrobe").set_pressed_no_signal(_page == Page.PROFILE)
	### Set $Shop/MarketPanel/GridScroll.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	$Shop/MarketPanel/GridScroll.visible = true
	### Set detail.visible to true (enabled/yes). This controls display visibility; hidden nodes are not automatically removed.
	detail.visible = true
	### Only run the indented branch when _page == Page.CODEX. Comparisons/and/or below decide eligibility.
	if _page == Page.CODEX:
		### Stop this function now; no later statements in this call run.
		return
	### Run _show_preview(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_show_preview()
	### Run _build_cards(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build_cards()


### _set_profile_entry: Updates profile entry. Follow the statements below for the exact conditions and data changes.
### Inputs: entry: CodexTokenEntry. Callers supply these values; a value after = is the fallback when omitted.
func _set_profile_entry(entry: CodexTokenEntry) -> void:
	### Set _profile_entry to entry.
	_profile_entry = entry
	### Empty this list/dictionary before rebuilding it. _profile_animations.clear()
	_profile_animations.clear()
	### Set _profile_animation_index to -1.
	_profile_animation_index = -1
	### Only run the indented branch when entry != null. Comparisons/and/or below decide eligibility.
	if entry != null:
		### Local variable unlocks starts as TOKENS.load_unlocks().
		var unlocks := TOKENS.load_unlocks()
		### Repeat the indented block for animation in entry.animations. The loop variable changes on each pass.
		for animation in entry.animations:
			### Only run the indented branch when animation != null and animation.sprite_frames != null and TOKENS.is_unlocked(unlocks, entry.id, animation.animation_name). Comparisons/and/or below decide eligibility.
			if animation != null and animation.sprite_frames != null and TOKENS.is_unlocked(unlocks, entry.id, animation.animation_name):
				### Only run the indented branch when animation.sprite_frames.has_animation(animation.animation_name) and animation.sprite_frames.get_frame_count(animation.animation_name) > 0. Comparisons/and/or below decide eligibility.
				if animation.sprite_frames.has_animation(animation.animation_name) and animation.sprite_frames.get_frame_count(animation.animation_name) > 0:
					### Add an item to the end of this ordered list. _profile_animations.append(animation)
					_profile_animations.append(animation)


### _back: Back. Follow the statements below for the exact conditions and data changes.
func _back() -> void:
	### Only run the indented branch when get_tree().has_meta(PAGES.DRAFT_META). Comparisons/and/or below decide eligibility.
	if get_tree().has_meta(PAGES.DRAFT_META):
		### Clear this runtime metadata key. get_tree().remove_meta(PAGES.DRAFT_META)
		get_tree().remove_meta(PAGES.DRAFT_META)
	### Local variable error starts as get_tree().change_scene_to_file(return_scene_path).
	var error := get_tree().change_scene_to_file(return_scene_path)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set status.text to "Could not open the level map.".
		status.text = "Could not open the level map."


### _on_dress_preview_input: Signal/event handler for dress preview input. The connection (usually in _ready) decides when this runs.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _on_dress_preview_input(event: InputEvent) -> void:
	### Local variable clicked starts as event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed.
	var clicked: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	### Local variable touched starts as event is InputEventScreenTouch and event.pressed.
	var touched: bool = event is InputEventScreenTouch and event.pressed
	### Only run the indented branch when not clicked and not touched. Comparisons/and/or below decide eligibility.
	if not clicked and not touched:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when _page == Page.CODEX. Comparisons/and/or below decide eligibility.
	if _page == Page.CODEX:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when _profile_entry != null and _try_on == null. Comparisons/and/or below decide eligibility.
	if _profile_entry != null and _try_on == null:
		### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", _profile_entry)
		get_node("/root/FoodVoice").call("play_entry", _profile_entry)
		### Stop this function now; no later statements in this call run.
		return
	### Local variable outfit starts as catalog.find_item(_outfit).
	var outfit := catalog.find_item(_outfit)
	### Only run the indented branch when _try_on != null and _try_on.category == 0. Comparisons/and/or below decide eligibility.
	if _try_on != null and _try_on.category == 0:
		### Set outfit to _try_on.
		outfit = _try_on
	### Only run the indented branch when outfit == null or outfit.preview_mode != 1 or outfit.get_preview_frames() == null. Comparisons/and/or below decide eligibility.
	if outfit == null or outfit.preview_mode != 1 or outfit.get_preview_frames() == null:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable frames starts as outfit.get_preview_frames().
	var frames := outfit.get_preview_frames()
	### Only run the indented branch when not frames.has_animation(&"animation") or frames.get_frame_count(&"animation") == 0. Comparisons/and/or below decide eligibility.
	if not frames.has_animation(&"animation") or frames.get_frame_count(&"animation") == 0:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable dimensions starts as Vector2.ZERO (x and y coordinates).
	var dimensions := Vector2.ZERO
	### Repeat the indented block for index in frames.get_frame_count(&"animation"). The loop variable changes on each pass.
	for index in frames.get_frame_count(&"animation"):
		### Local variable texture starts as frames.get_frame_texture(&"animation", index).
		var texture := frames.get_frame_texture(&"animation", index)
		### Only run the indented branch when texture != null. Comparisons/and/or below decide eligibility.
		if texture != null:
			### Set dimensions to dimensions.max(texture.get_size()).
			dimensions = dimensions.max(texture.get_size())
	### Only run the indented branch when dimensions.x <= 0.0 or dimensions.y <= 0.0. Comparisons/and/or below decide eligibility.
	if dimensions.x <= 0.0 or dimensions.y <= 0.0:
		### Stop this function now; no later statements in this call run.
		return
	### Set preview.scale to Vector2.ONE * minf(preview_bounds.x / dimensions.x, preview_bounds.y / dimensions.y) * outfit.preview_scale (x and y coordinates).
	preview.scale = Vector2.ONE * minf(preview_bounds.x / dimensions.x, preview_bounds.y / dimensions.y) * outfit.preview_scale
	### Set preview.sprite_frames to frames.
	preview.sprite_frames = frames
	### Start the named animation or audio player; this does not move a character by itself. preview.play(&"animation")
	preview.play(&"animation")


### _on_dress_animation_finished: Signal/event handler for dress animation finished. The connection (usually in _ready) decides when this runs.
func _on_dress_animation_finished() -> void:
	### Only run the indented branch when preview.animation == &"animation". Comparisons/and/or below decide eligibility.
	if preview.animation == &"animation":
		### Run _show_preview(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_show_preview()


### _open_menu_page: Opens menu page. Follow the statements below for the exact conditions and data changes.
### Inputs: path: String. Callers supply these values; a value after = is the fallback when omitted.
func _open_menu_page(path: String) -> void:
	### Local variable draft starts as {"student_index": _student_index, "outfit": _outfit, "accessory": _accessory, "name": _draft_name}.
	var draft := {"student_index": _student_index, "outfit": _outfit, "accessory": _accessory, "name": _draft_name}
	### Only run the indented branch when _selected is StudentShopItem. Comparisons/and/or below decide eligibility.
	if _selected is StudentShopItem:
		### Set draft["selected"] to _selected.id.
		draft["selected"] = _selected.id
	### Store runtime metadata on this object for another callback/system to read. get_tree().set_meta(PAGES.DRAFT_META, draft)
	get_tree().set_meta(PAGES.DRAFT_META, draft)
	### Local variable error starts as get_tree().change_scene_to_file(path).
	var error := get_tree().change_scene_to_file(path)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Set status.text to "Could not open the character page.".
		status.text = "Could not open the character page."


### _restore_menu_draft: Restores menu draft. Follow the statements below for the exact conditions and data changes.
func _restore_menu_draft() -> void:
	### Only run the indented branch when not standalone_navigation or not get_tree().has_meta(PAGES.DRAFT_META). Comparisons/and/or below decide eligibility.
	if not standalone_navigation or not get_tree().has_meta(PAGES.DRAFT_META):
		### Stop this function now; no later statements in this call run.
		return
	### Local variable draft starts as get_tree().get_meta(PAGES.DRAFT_META).
	var draft: Dictionary = get_tree().get_meta(PAGES.DRAFT_META)
	### Set _student_index to a value constrained to the lower/upper bounds in clampi(int(draft.get("student_index", 0)), 0, maxi(0, _students.size()-1)).
	_student_index = clampi(int(draft.get("student_index", 0)), 0, maxi(0, _students.size()-1))
	### Set _outfit to draft.get("outfit", _outfit).
	_outfit = draft.get("outfit", _outfit)
	### Set _accessory to draft.get("accessory", _accessory).
	_accessory = draft.get("accessory", _accessory)
	### Set _draft_name to draft.get("name", _draft_name).
	_draft_name = draft.get("name", _draft_name)
	### Set _selected to catalog.find_item(draft.get("selected", &"")).
	_selected = catalog.find_item(draft.get("selected", &""))
