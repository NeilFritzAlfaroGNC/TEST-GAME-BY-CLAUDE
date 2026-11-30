### SCRIPT PURPOSE: Displays Codex categories, paged entry tokens, readable details and separately unlocked animation tokens.
### HOW TO EDIT: Edit Entries on the Codex panel; edit Token Layout for columns, spacing and page size. Edit saved scene nodes for appearance. Auto Layout Details can reposition details at runtime.
### USED BY: res://Shared/scenes/character_codex/Codex.tscn, res://Shared/scenes/character_codex/CodexPanel.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Panel: this base supplies the node/resource behavior used by the script.
extends Panel

### Constant EDITABLE_LAYOUT = the resource loaded from "res://Shared/scripts/ui/editable_dynamic_layout.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const EDITABLE_LAYOUT := preload("res://Shared/scripts/ui/editable_dynamic_layout.gd")

### Constant EDITABLE_SCROLL = the resource loaded from "res://Shared/scripts/ui/editable_scene_scroll.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const EDITABLE_SCROLL := preload("res://Shared/scripts/ui/editable_scene_scroll.gd")

### Constant TOKEN_SLOT = the resource loaded from "res://Shared/scenes/character_codex/CodexTokenSlot.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_SLOT := preload("res://Shared/scenes/character_codex/CodexTokenSlot.tscn")
### Constant ANIMATION_SLOT = the resource loaded from "res://Shared/scenes/character_codex/AnimationTokenSlot.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const ANIMATION_SLOT := preload("res://Shared/scenes/character_codex/AnimationTokenSlot.tscn")
### Constant TOKEN_UNLOCKS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKEN_UNLOCKS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Constant CATEGORIES = [&"healthy_foods", &"junk_enemies", &"sick_child"]. Used as a shared fixed value; change its definition rather than assigning it later.
const CATEGORIES := [&"healthy_foods", &"junk_enemies", &"sick_child"]
### Inspector heading @export_group("Token Layout"). This organizes fields; it does not change their values or gameplay.
@export_group("Token Layout")
### page_size: Entries displayed on one Codex page.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,12,1) var page_size: int = 12
### token_columns: Number of entry token columns in the paged Codex grid.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,12,1) var token_columns: int = 6
### token_spacing: Token spacing layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var token_spacing := Vector2(12,12)
### animation_columns: Number of animation token columns under the selected Codex entry.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1,12,1) var animation_columns: int = 6
### animation_spacing: Animation spacing layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animation_spacing := Vector2(8,8)
### auto_layout_details: Toggle auto layout details. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var auto_layout_details: bool = true
### animation_preview_size: Animation preview size layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(16.0,300.0,1.0,"suffix:px") var animation_preview_size: float = 100.0
### Inspector heading @export_group("Entries"). This organizes fields; it does not change their values or gameplay.
@export_group("Entries")

### database: CodexDatabase reference retained for compatibility; inspect the active entry selection logic below before changing it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var database: CodexDatabase
### codex_entries: CodexTokenEntry resources shown by this panel; categories and animation arrays come from these entries.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var codex_entries: Array[CodexTokenEntry] = []

### Wait until this node is ready, then store scroll = the scene node $Details/Scroll (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var scroll: EDITABLE_SCROLL = $Details/Scroll
### Wait until this node is ready, then store title = the scene node $Details/Scroll/Content/Name (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var title: Label = $Details/Scroll/Content/Name
### Wait until this node is ready, then store animation_title = the scene node $Details/Scroll/Content.get_node_or_null("AnimationTitle") as Label (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var animation_title: Label = $Details/Scroll/Content.get_node_or_null("AnimationTitle") as Label
### Wait until this node is ready, then store art = the scene node $Details/Scroll/Content/Art (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var art: TextureRect = $Details/Scroll/Content/Art
### Wait until this node is ready, then store preview = the scene node $Details/Scroll/Content/Art/Preview (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var preview: AnimatedSprite2D = $Details/Scroll/Content/Art/Preview
### Wait until this node is ready, then store stats = the scene node $Details/Scroll/Content/Stats (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var stats: Label = $Details/Scroll/Content/Stats
### Wait until this node is ready, then store details = the scene node $Details/Scroll/Content/Text (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var details: Label = $Details/Scroll/Content/Text
### Wait until this node is ready, then store animations = the scene node $Details/Scroll/Content/Animations (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var animations: Control = $Details/Scroll/Content/Animations
### Runtime state _category starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _category := 0
### Runtime state _page starts as 0. A normal var is not an Inspector setting; functions below update it during play.
var _page := 0
### Runtime state _slots starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _slots: Array[CodexEntrySlot] = []


### Runtime state _animation_arrows is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _animation_arrows: Control
### Runtime state _unlocked_animations starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _unlocked_animations: Array[CodexAnimationData] = []
### Runtime state _unlocked_animation_buttons starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _unlocked_animation_buttons: Array[Button] = []
### Runtime state _animation_index starts as -1. A normal var is not an Inspector setting; functions below update it during play.
var _animation_index := -1
### Runtime state _animation_entry_name starts as "". A normal var is not an Inspector setting; functions below update it during play.
var _animation_entry_name := ""
### Runtime state _voice_entry is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _voice_entry: CodexEntryData


### _build_animation_arrows: Prepares animation arrows. Follow the statements below for the exact conditions and data changes.
func _build_animation_arrows() -> void:
	### Set _animation_arrows to the scene node $Details/Scroll/Content/AnimationArrows (% uses a scene-unique name; $ uses a node path).
	_animation_arrows = $Details/Scroll/Content/AnimationArrows
	### Hide this CanvasItem; it remains in the scene tree. _animation_arrows.hide()
	_animation_arrows.hide()
	### Connect this signal to its callback: _animation_arrows.get_node("Previous").pressed.connect(_cycle_animation.bind(-1)). The callback runs when the event is emitted, not at connection time.
	_animation_arrows.get_node("Previous").pressed.connect(_cycle_animation.bind(-1))
	### Connect this signal to its callback: _animation_arrows.get_node("Next").pressed.connect(_cycle_animation.bind(1)). The callback runs when the event is emitted, not at connection time.
	_animation_arrows.get_node("Next").pressed.connect(_cycle_animation.bind(1))

### _cycle_animation: Cycles animation. Follow the statements below for the exact conditions and data changes.
### Inputs: direction: int. Callers supply these values; a value after = is the fallback when omitted.
func _cycle_animation(direction: int) -> void:
	### Only run the indented branch when _unlocked_animations.is_empty(). Comparisons/and/or below decide eligibility.
	if _unlocked_animations.is_empty():
		### Stop this function now; no later statements in this call run.
		return
	### Local variable index starts as _animation_index + direction.
	var index := _animation_index + direction
	### Only run the indented branch when _animation_index < 0. Comparisons/and/or below decide eligibility.
	if _animation_index < 0:
		### Set index to 0 if direction > 0 else _unlocked_animations.size() - 1; choose the first value when the condition is true, otherwise the second.
		index = 0 if direction > 0 else _unlocked_animations.size() - 1
	### Run _select_animation(posmod(index, _unlocked_animations.size())). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_select_animation(posmod(index, _unlocked_animations.size()))


### _select_animation: Selects animation. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func _select_animation(index: int) -> void:
	### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", _voice_entry)
	get_node("/root/FoodVoice").call("play_entry", _voice_entry)
	### Set _animation_index to index.
	_animation_index = index
	### Run _unlocked_animation_buttons[index].set_pressed_no_signal(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_unlocked_animation_buttons[index].set_pressed_no_signal(true)
	### Run _play_animation(_unlocked_animations[index], _animation_entry_name). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_play_animation(_unlocked_animations[index], _animation_entry_name)


### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set art.mouse_filter to Control.MOUSE_FILTER_STOP.
	art.mouse_filter = Control.MOUSE_FILTER_STOP
	### Connect this signal to its callback: art.gui_input.connect(_food_preview_voice_input). The callback runs when the event is emitted, not at connection time.
	art.gui_input.connect(_food_preview_voice_input)
	### Run _build_animation_arrows(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build_animation_arrows()
	### Repeat the indented block for child in $Tabs.get_children(). The loop variable changes on each pass.
	for child in $Tabs.get_children():
		### Local variable tab starts as child as Button.
		var tab := child as Button
		### Connect this signal to its callback: tab.pressed.connect(_set_category.bind(tab.get_index())). The callback runs when the event is emitted, not at connection time.
		tab.pressed.connect(_set_category.bind(tab.get_index()))
	### Connect this signal to its callback: $Previous.pressed.connect(_move_page.bind(-1)). The callback runs when the event is emitted, not at connection time.
	$Previous.pressed.connect(_move_page.bind(-1))
	### Connect this signal to its callback: $Next.pressed.connect(_move_page.bind(1)). The callback runs when the event is emitted, not at connection time.
	$Next.pressed.connect(_move_page.bind(1))
	### Run _set_category(0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_set_category(0)


### _set_category: Updates category. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func _set_category(index: int) -> void:
	### Set _category to index.
	_category = index
	### Set _page to 0.
	_page = 0
	### Repeat the indented block for child in $Tabs.get_children(). The loop variable changes on each pass.
	for child in $Tabs.get_children():
		### Local variable tab starts as child as Button.
		var tab := child as Button
		### Run tab.set_pressed_no_signal(tab.get_index() == index). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		tab.set_pressed_no_signal(tab.get_index() == index)
	### Run _build_slots(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_build_slots()
	### Run _refresh_page(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_page()


### _build_slots: Prepares slots. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
func _build_slots() -> void:
	### Only run the indented branch when not _slots.is_empty():return. Comparisons/and/or below decide eligibility.
	if not _slots.is_empty():return
	### Local variable group starts as a new ButtonGroup object.
	var group := ButtonGroup.new()
	### Repeat the indented block for child in $Grid.get_children(). The loop variable changes on each pass.
	for child in $Grid.get_children():
		### Only run the indented branch when child is CodexEntrySlot. Comparisons/and/or below decide eligibility.
		if child is CodexEntrySlot:
			### Set child.button_group to group.
			child.button_group = group
			### Connect this signal to its callback: child.slot_selected.connect(_show_entry). The callback runs when the event is emitted, not at connection time.
			child.slot_selected.connect(_show_entry)
			### Add an item to the end of this ordered list. _slots.append(child)
			_slots.append(child)
	### Repeat the indented block for i in range(_slots.size(),page_size). The loop variable changes on each pass.
	for i in range(_slots.size(),page_size):
		### Local variable slot starts as a new node instance of TOKEN_SLOT.
		var slot := TOKEN_SLOT.instantiate() as CodexEntrySlot
		### Set slot.button_group to group.
		slot.button_group = group
		### Attach the node to this parent so it enters the scene tree and receives callbacks. $Grid.add_child(slot)
		$Grid.add_child(slot)
		### Connect this signal to its callback: slot.slot_selected.connect(_show_entry). The callback runs when the event is emitted, not at connection time.
		slot.slot_selected.connect(_show_entry)
		### Add an item to the end of this ordered list. _slots.append(slot)
		_slots.append(slot)
	### Repeat the indented block for i in range(_slots.size()):_slots[i].visible = i < page_size. The loop variable changes on each pass.
	for i in range(_slots.size()):_slots[i].visible = i < page_size
	# Default saved positions stay editable; extra slots and changed layout settings opt into reflow.
	### Only run the indented branch when page_size != 12 or token_columns != 6 or token_spacing != Vector2(12,12). Comparisons/and/or below decide eligibility.
	if page_size != 12 or token_columns != 6 or token_spacing != Vector2(12,12):
		### Run EDITABLE_LAYOUT.grid($Grid,token_columns,token_spacing). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		EDITABLE_LAYOUT.grid($Grid,token_columns,token_spacing)

### _move_page: Moves page. Follow the statements below for the exact conditions and data changes.
### Inputs: direction: int. Callers supply these values; a value after = is the fallback when omitted.
func _move_page(direction: int) -> void:
	### Increase _page by direction.
	_page += direction
	### Run _refresh_page(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh_page()


### _refresh_page: Refreshes page. Follow the statements below for the exact conditions and data changes.
func _refresh_page() -> void:
	### Local variable entries starts as an empty ordered list.
	var entries: Array[CodexEntryData] = []
	### Only run the indented branch when database != null. Comparisons/and/or below decide eligibility.
	if database != null:
		### Set entries to database.entries_in_category(CATEGORIES[_category]).
		entries = database.entries_in_category(CATEGORIES[_category])
	### Local variable config starts as TOKEN_UNLOCKS.load_unlocks().
	var config := TOKEN_UNLOCKS.load_unlocks()
	### Only run the indented branch when CATEGORIES[_category] != &"junk_enemies". Comparisons/and/or below decide eligibility.
	if CATEGORIES[_category] != &"junk_enemies":
		### Repeat the indented block for i in range(entries.size()). The loop variable changes on each pass.
		for i in range(entries.size()):
			### Only run the indented branch when entries[i] is CodexTokenEntry. Comparisons/and/or below decide eligibility.
			if entries[i] is CodexTokenEntry:
				### Local variable entry starts as entries[i].duplicate() as CodexEntryData.
				var entry := entries[i].duplicate() as CodexEntryData
				### Set entry.unlocked to TOKEN_UNLOCKS.is_unlocked(config, entry.id, TOKEN_UNLOCKS.INFO).
				entry.unlocked = TOKEN_UNLOCKS.is_unlocked(config, entry.id, TOKEN_UNLOCKS.INFO)
				### Set entries[i] to entry.
				entries[i] = entry
	### Otherwise, try this condition: CATEGORIES[_category] == &"junk_enemies". Comparisons/and/or below decide eligibility.
	elif CATEGORIES[_category] == &"junk_enemies":
		### Repeat the indented block for token: CodexTokenEntry in codex_entries. The loop variable changes on each pass.
		for token: CodexTokenEntry in codex_entries:
			### Only run the indented branch when token == null or token.category != CATEGORIES[_category]. Comparisons/and/or below decide eligibility.
			if token == null or token.category != CATEGORIES[_category]:
				### Skip the rest of this loop iteration and try the next item.
				continue
			### Local variable entry starts as token.duplicate() as CodexEntryData.
			var entry := token.duplicate() as CodexEntryData
			### Set entry.unlocked to TOKEN_UNLOCKS.is_unlocked(config, entry.id, TOKEN_UNLOCKS.INFO).
			entry.unlocked = TOKEN_UNLOCKS.is_unlocked(config, entry.id, TOKEN_UNLOCKS.INFO)
			### Add an item to the end of this ordered list. entries.append(entry)
			entries.append(entry)
	### Local variable last starts as the larger value from maxi(0, ceili(float(entries.size()) / page_size) - 1).
	var last := maxi(0, ceili(float(entries.size()) / page_size) - 1)
	### Set _page to a value constrained to the lower/upper bounds in clampi(_page, 0, last).
	_page = clampi(_page, 0, last)
	### Set $Previous.disabled to _page == 0.
	$Previous.disabled = _page == 0
	### Set $Next.disabled to _page == last.
	$Next.disabled = _page == last
	### Set $Page.text to "%d / %d" % [_page + 1, last + 1].
	$Page.text = "%d / %d" % [_page + 1, last + 1]
	### Repeat the indented block for i in range(page_size). The loop variable changes on each pass.
	for i in range(page_size):
		### Local variable index starts as _page * page_size + i.
		var index := _page * page_size + i
		### Local variable slot starts as _slots[i].
		var slot := _slots[i]
		### Run slot.set_pressed_no_signal(false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		slot.set_pressed_no_signal(false)
		### Only run the indented branch when index < entries.size(). Comparisons/and/or below decide eligibility.
		if index < entries.size():
			### Run slot.set_entry(entries[index]). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			slot.set_entry(entries[index])
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Run slot.set_empty(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			slot.set_empty()
	### Run _reset_details(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_reset_details()
	### Schedule call_deferred("_layout_entry_details") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_layout_entry_details")
	### Set details.text to "No entries in this category yet." if entries.is_empty() else "Select an entry."; choose the first value when the condition is true, otherwise the second.
	details.text = "No entries in this category yet." if entries.is_empty() else "Select an entry."



### _reset_details: Resets details. Follow the statements below for the exact conditions and data changes.
func _reset_details() -> void:
	### Set _voice_entry to null (no object/value assigned).
	_voice_entry = null
	### Hide this CanvasItem; it remains in the scene tree. _animation_arrows.hide()
	_animation_arrows.hide()
	### Empty this list/dictionary before rebuilding it. _unlocked_animations.clear()
	_unlocked_animations.clear()
	### Empty this list/dictionary before rebuilding it. _unlocked_animation_buttons.clear()
	_unlocked_animation_buttons.clear()
	### Set _animation_index to -1.
	_animation_index = -1
	### Set scroll.scroll_vertical to 0.
	scroll.scroll_vertical = 0
	### Set title.text to "".
	title.text = ""
	### Only run the indented branch when animation_title != null. Comparisons/and/or below decide eligibility.
	if animation_title != null:
		### Hide this CanvasItem; it remains in the scene tree. animation_title.hide()
		animation_title.hide()
	### Set stats.text to "".
	stats.text = ""
	### Hide this CanvasItem; it remains in the scene tree. stats.hide()
	stats.hide()
	### Set art.texture to null (no object/value assigned).
	art.texture = null
	### Hide this CanvasItem; it remains in the scene tree. art.hide()
	art.hide()
	### Stop this player/timer; this does not free its node. preview.stop()
	preview.stop()
	### Hide this CanvasItem; it remains in the scene tree. preview.hide()
	preview.hide()
	### Hide this CanvasItem; it remains in the scene tree. animations.get_node("Heading").hide()
	animations.get_node("Heading").hide()
	### Set animations.get_node("Tokens").custom_minimum_size to Vector2.ZERO (x and y coordinates).
	animations.get_node("Tokens").custom_minimum_size = Vector2.ZERO
	### Set animations.get_node("Tokens").size.y to 0.0.
	animations.get_node("Tokens").size.y = 0.0
	### Repeat the indented block for button in animations.get_node("Tokens").get_children(). The loop variable changes on each pass.
	for button in animations.get_node("Tokens").get_children():
		### Run animations.get_node("Tokens").remove_child(button). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		animations.get_node("Tokens").remove_child(button)
		### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. button.queue_free()
		button.queue_free()


### _show_entry: Displays entry. Follow the statements below for the exact conditions and data changes.
### Inputs: slot: CodexEntrySlot. Callers supply these values; a value after = is the fallback when omitted.
func _show_entry(slot: CodexEntrySlot) -> void:
	### Schedule call_deferred("_layout_entry_details") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_layout_entry_details")
	### Local variable entry starts as slot.entry.
	var entry := slot.entry
	### Only run the indented branch when entry == null. Comparisons/and/or below decide eligibility.
	if entry == null:
		### Stop this function now; no later statements in this call run.
		return
	### Run _reset_details(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_reset_details()
	### Set title.text to entry.display_title() if entry.unlocked else "Undiscovered"; choose the first value when the condition is true, otherwise the second.
	title.text = entry.display_title() if entry.unlocked else "Undiscovered"
	### Local variable token starts as entry as CodexTokenEntry.
	var token := entry as CodexTokenEntry
	### Only run the indented branch when not entry.unlocked. Comparisons/and/or below decide eligibility.
	if not entry.unlocked:
		### Set details.text to "Collect a blank token and win the battle to reveal it." if token != null and entry.category == &"junk_enemies" else "Undiscovered entry"; choose the first value when the condition is true, otherwise the second.
		details.text = "Collect a blank token and win the battle to reveal it." if token != null and entry.category == &"junk_enemies" else "Undiscovered entry"
		### Only run the indented branch when token != null and entry.category == &"healthy_foods". Comparisons/and/or below decide eligibility.
		if token != null and entry.category == &"healthy_foods":
			### Set details.text to "Sort this food correctly and clear Level 2 to unlock it.".
			details.text = "Sort this food correctly and clear Level 2 to unlock it."
		### Otherwise, try this condition: token != null and entry.category == &"sick_child". Comparisons/and/or below decide eligibility.
		elif token != null and entry.category == &"sick_child":
			### Set details.text to "Collect a blank token and clear Level 3 to unlock this child.".
			details.text = "Collect a blank token and clear Level 3 to unlock this child."
		### Stop this function now; no later statements in this call run.
		return

	### Set _voice_entry to entry.
	_voice_entry = entry
	### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", entry)
	get_node("/root/FoodVoice").call("play_entry", entry)
	### Set art.texture to entry.large_image if entry.large_image != null else entry.icon; choose the first value when the condition is true, otherwise the second.
	art.texture = entry.large_image if entry.large_image != null else entry.icon
	### Set art.visible to art.texture != null. This controls display visibility; hidden nodes are not automatically removed.
	art.visible = art.texture != null
	### Set details.text to entry.display_description().
	details.text = entry.display_description()
	### Only run the indented branch when not entry.ability_description.is_empty(). Comparisons/and/or below decide eligibility.
	if not entry.ability_description.is_empty():
		### Increase details.text by "\n\nAbility — " + entry.ability_description.
		details.text += "\n\nAbility — " + entry.ability_description
	### Local variable lines starts as PackedStringArray().
	var lines := PackedStringArray()
	### Repeat the indented block for stat: Dictionary in entry.visible_stat_rows(). The loop variable changes on each pass.
	for stat: Dictionary in entry.visible_stat_rows():
		### Add an item to the end of this ordered list. lines.append("%s %s" % [stat["label"], stat["value"]])
		lines.append("%s  %s" % [stat["label"], stat["value"]])
	### Only run the indented branch when token != null. Comparisons/and/or below decide eligibility.
	if token != null:
		### Run _add_animations(token, TOKEN_UNLOCKS.load_unlocks()). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_add_animations(token, TOKEN_UNLOCKS.load_unlocks())
	### Set stats.text to " · ".join(lines).
	stats.text = "   ·   ".join(lines)
	### Set stats.visible to not lines.is_empty(). This controls display visibility; hidden nodes are not automatically removed.
	stats.visible = not lines.is_empty()


### _add_animations: Add animations. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: entry: CodexTokenEntry, config: ConfigFile. Callers supply these values; a value after = is the fallback when omitted.
func _add_animations(entry: CodexTokenEntry, config: ConfigFile) -> void:
	### Only run the indented branch when entry.animations.is_empty(). Comparisons/and/or below decide eligibility.
	if entry.animations.is_empty():
		### Stop this function now; no later statements in this call run.
		return
	### Set _animation_entry_name to entry.display_title().
	_animation_entry_name = entry.display_title()
	### Show this CanvasItem again. animations.get_node("Heading").show()
	animations.get_node("Heading").show()
	### Local variable row starts as animations.get_node("Tokens").
	var row: Control = animations.get_node("Tokens")
	### Local variable group starts as a new ButtonGroup object.
	var group := ButtonGroup.new()
	### Repeat the indented block for animation in entry.animations. The loop variable changes on each pass.
	for animation in entry.animations:
		### Only run the indented branch when animation == null. Comparisons/and/or below decide eligibility.
		if animation == null:
			### Skip the rest of this loop iteration and try the next item.
			continue
		### Local variable button starts as a new node instance of ANIMATION_SLOT.
		var button := ANIMATION_SLOT.instantiate() as Button
		### Set button.button_group to group.
		button.button_group = group
		### Local variable icon starts as button.get_node("Icon") as TextureRect.
		var icon := button.get_node("Icon") as TextureRect
		### Set icon.texture to animation.token_icon if animation.token_icon != null else entry.icon; choose the first value when the condition is true, otherwise the second.
		icon.texture = animation.token_icon if animation.token_icon != null else entry.icon
		### Local variable unlocked starts as TOKEN_UNLOCKS.is_unlocked(config, entry.id, animation.animation_name).
		var unlocked := TOKEN_UNLOCKS.is_unlocked(config, entry.id, animation.animation_name)
		### Local variable has_frames starts as animation.sprite_frames != null and animation.sprite_frames.has_animation(animation.animation_name).
		var has_frames := animation.sprite_frames != null and animation.sprite_frames.has_animation(animation.animation_name)
		### Set button.disabled to not unlocked or not has_frames.
		button.disabled = not unlocked or not has_frames
		### Only run the indented branch when not unlocked. Comparisons/and/or below decide eligibility.
		if not unlocked:
			### Set button.tooltip_text to "Sort this food correctly and clear Level 2" if entry.category == &"healthy_foods" else "Collect its token and win"; choose the first value when the condition is true, otherwise the second.
			button.tooltip_text = "Sort this food correctly and clear Level 2" if entry.category == &"healthy_foods" else "Collect its token and win"
		### Otherwise, try this condition: not has_frames. Comparisons/and/or below decide eligibility.
		elif not has_frames:
			### Set button.tooltip_text to "%s · Animation unavailable" % animation.display_name.
			button.tooltip_text = "%s · Animation unavailable" % animation.display_name
		### Fallback branch: run this only when the preceding if/elif conditions did not match.
		else:
			### Set button.tooltip_text to animation.display_name.
			button.tooltip_text = animation.display_name
		### Set icon.visible to unlocked and icon.texture != null. This controls display visibility; hidden nodes are not automatically removed.
		icon.visible = unlocked and icon.texture != null
		### Set button.text to "?" if not unlocked else ""; choose the first value when the condition is true, otherwise the second.
		button.text = "?" if not unlocked else ""
		### Only run the indented branch when not button.disabled. Comparisons/and/or below decide eligibility.
		if not button.disabled:
			### Connect this signal to its callback: button.pressed.connect(_select_animation.bind(_unlocked_animations.size())). The callback runs when the event is emitted, not at connection time.
			button.pressed.connect(_select_animation.bind(_unlocked_animations.size()))
			### Add an item to the end of this ordered list. _unlocked_animations.append(animation)
			_unlocked_animations.append(animation)
			### Add an item to the end of this ordered list. _unlocked_animation_buttons.append(button)
			_unlocked_animation_buttons.append(button)
		### Attach the node to this parent so it enters the scene tree and receives callbacks. row.add_child(button)
		row.add_child(button)
	### Run EDITABLE_LAYOUT.grid(row,animation_columns,animation_spacing). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	EDITABLE_LAYOUT.grid(row,animation_columns,animation_spacing)
	### Set row.size.y to the larger value from maxf(0.0,row.custom_minimum_size.y).
	row.size.y = maxf(0.0,row.custom_minimum_size.y)
	### Set _animation_arrows.visible to not _unlocked_animations.is_empty(). This controls display visibility; hidden nodes are not automatically removed.
	_animation_arrows.visible = not _unlocked_animations.is_empty()


### _play_animation: Plays animation. Follow the statements below for the exact conditions and data changes.
### Inputs: animation: CodexAnimationData, entry_name: String. Callers supply these values; a value after = is the fallback when omitted.
func _play_animation(animation: CodexAnimationData, entry_name: String) -> void:
	### Only run the indented branch when animation.sprite_frames.get_frame_count(animation.animation_name) == 0. Comparisons/and/or below decide eligibility.
	if animation.sprite_frames.get_frame_count(animation.animation_name) == 0:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable frame starts as animation.sprite_frames.get_frame_texture(animation.animation_name, 0).
	var frame := animation.sprite_frames.get_frame_texture(animation.animation_name, 0)
	### Only run the indented branch when frame == null. Comparisons/and/or below decide eligibility.
	if frame == null:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable scale_factor starts as the smaller value from minf(animation_preview_size / maxf(frame.get_width(), frame.get_height()), 1.0).
	var scale_factor := minf(animation_preview_size / maxf(frame.get_width(), frame.get_height()), 1.0)
	### Set art.texture to null (no object/value assigned).
	art.texture = null
	### Show this CanvasItem again. art.show()
	art.show()
	### Set preview.scale to Vector2.ONE * scale_factor (x and y coordinates).
	preview.scale = Vector2.ONE * scale_factor
	### Set preview.sprite_frames to animation.sprite_frames.
	preview.sprite_frames = animation.sprite_frames
	### Show this CanvasItem again. preview.show()
	preview.show()
	### Start the named animation or audio player; this does not move a character by itself. preview.play(animation.animation_name)
	preview.play(animation.animation_name)
	### Only run the indented branch when animation_title != null. Comparisons/and/or below decide eligibility.
	if animation_title != null:
		### Set animation_title.text to "%s %s" % [entry_name, animation.display_name].
		animation_title.text = "%s %s" % [entry_name, animation.display_name]
		### Show this CanvasItem again. animation_title.show()
		animation_title.show()
	### Set scroll.scroll_vertical to 0.
	scroll.scroll_vertical = 0
	### Schedule call_deferred("_layout_entry_details") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_layout_entry_details")


### _food_preview_voice_input: Food preview voice input. Follow the statements below for the exact conditions and data changes.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _food_preview_voice_input(event: InputEvent) -> void:
	### Local variable mouse_press starts as event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed.
	var mouse_press: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	### Local variable touch_press starts as event is InputEventScreenTouch and event.pressed.
	var touch_press: bool = event is InputEventScreenTouch and event.pressed
	### Only run the indented branch when mouse_press or touch_press. Comparisons/and/or below decide eligibility.
	if mouse_press or touch_press:
		### Invoke the method named by the string at runtime; spelling must match the target script. get_node("/root/FoodVoice").call("play_entry", _voice_entry)
		get_node("/root/FoodVoice").call("play_entry", _voice_entry)


### _layout_entry_details: Layout entry details. Follow the statements below for the exact conditions and data changes.
func _layout_entry_details() -> void:
	### Only run the indented branch when not auto_layout_details:return. Comparisons/and/or below decide eligibility.
	if not auto_layout_details:return
	### Local variable content starts as the scene node $Details/Scroll/Content (% uses a scene-unique name; $ uses a node path).
	var content: Control = $Details/Scroll/Content
	### Set content.size.x to the larger value from maxf(1.0, scroll.size.x - 8.0).
	content.size.x = maxf(1.0, scroll.size.x - 8.0)
	### Set animations.size.x to content.size.x.
	animations.size.x = content.size.x
	### Only run the indented branch when animations.get_child_count() > 0. Comparisons/and/or below decide eligibility.
	if animations.get_child_count() > 0:
		### Repeat the indented block for child in animations.get_children(). The loop variable changes on each pass.
		for child in animations.get_children():
			### Only run the indented branch when child is Control: child.size.x = animations.size.x. Comparisons/and/or below decide eligibility.
			if child is Control: child.size.x = animations.size.x
		### Run EDITABLE_LAYOUT.vertical(animations, 8.0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		EDITABLE_LAYOUT.vertical(animations, 8.0)
	### Run EDITABLE_LAYOUT.vertical(content, 8.0). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	EDITABLE_LAYOUT.vertical(content, 8.0)
	### Set content.custom_minimum_size.y to content.size.y.
	content.custom_minimum_size.y = content.size.y
