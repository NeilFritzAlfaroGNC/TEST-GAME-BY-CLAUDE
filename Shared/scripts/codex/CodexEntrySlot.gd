### SCRIPT PURPOSE: Controls an individual clickable Codex token, locked appearance and hover/press pop animation.
### HOW TO EDIT: Edit the token scene for its visual nodes; edit Token Animation settings for pop timing and scale. Show Entry Name controls visible captions.
### USED BY: res://Shared/scenes/character_codex/Codex.tscn, res://Shared/scenes/character_codex/CodexPanel.tscn, res://Shared/scenes/character_codex/CodexTokenSlot.tscn, res://Shared/scenes/victory/reward_cell.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type CodexEntrySlot so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name CodexEntrySlot
### Inherit Button: this base supplies the node/resource behavior used by the script.
extends Button
## One square button in the Codex grid. Codex.gd supplies an entry (or empty state)
## and listens to slot_selected to update the detail page.
##
## Three states, all driven by set_entry() / set_empty():
##   empty    - nothing assigned yet; disabled, neutral "?" placeholder
##   locked   - an entry exists but is not unlocked; shows "?" and hides its name
##   unlocked - shows the entry's icon (or "?" when it has no art yet) and name
##
## Selection: the slot is a toggle button sharing a ButtonGroup created by
## Codex.gd, so the "pressed" stylebox in this scene is the selected look and
## exactly one slot stays highlighted at a time.

## Emitted when the player activates this slot (mouse, touch or controller).
### Declare slot_selected(slot: CodexEntrySlot), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal slot_selected(slot: CodexEntrySlot)

### Constant UNKNOWN_TEXT = "?". Used as a shared fixed value; change its definition rather than assigning it later.
const UNKNOWN_TEXT := "?"
### Inspector heading @export_group("Token Animation"). This organizes fields; it does not change their values or gameplay.
@export_group("Token Animation")
### hover_pop_time: Seconds used to animate the Codex token hover scale.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,1.0,0.01) var hover_pop_time: float = 0.08
### hover_scale: Token hover size multiplier; 1.05 is five percent larger.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0,2.0,0.01) var hover_scale: float = 1.05
### pressed_scale: Token pressed size multiplier; below 1 makes the press shrink.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.5,1.0,0.01) var pressed_scale: float = 0.96

### Wait until this node is ready, then store _icon = the scene node $Icon (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var _icon: TextureRect = $Icon
### Wait until this node is ready, then store _mark = the scene node $LockedMark (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var _mark: Label = $LockedMark
### Wait until this node is ready, then store _name_label = the scene node $NameLabel (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var _name_label: Label = $NameLabel

## The entry this slot shows, or null for an empty slot.
### show_entry_name: Toggle show entry name. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_entry_name := true
### Runtime state entry starts as null (no object/value assigned). A normal var is not an Inspector setting; functions below update it during play.
var entry: CodexEntryData = null

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Connect this signal to its callback: pressed.connect(_on_pressed). The callback runs when the event is emitted, not at connection time.
	pressed.connect(_on_pressed)
	### Connect this signal to its callback: mouse_entered.connect(_pop.bind(hover_scale)). The callback runs when the event is emitted, not at connection time.
	mouse_entered.connect(_pop.bind(hover_scale))
	### Connect this signal to its callback: mouse_exited.connect(_pop.bind(1.0)). The callback runs when the event is emitted, not at connection time.
	mouse_exited.connect(_pop.bind(1.0))
	### Connect this signal to its callback: button_down.connect(_pop.bind(pressed_scale)). The callback runs when the event is emitted, not at connection time.
	button_down.connect(_pop.bind(pressed_scale))
	### Connect this signal to its callback: button_up.connect(_pop.bind(hover_scale)). The callback runs when the event is emitted, not at connection time.
	button_up.connect(_pop.bind(hover_scale))
	### Connect this signal to its callback: resized.connect(_recenter_pivot). The callback runs when the event is emitted, not at connection time.
	resized.connect(_recenter_pivot)
	### Run _recenter_pivot(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_recenter_pivot()
	### Run _refresh(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh()

## Show a real (locked or unlocked) entry.
### set_entry: Updates entry. Follow the statements below for the exact conditions and data changes.
### Inputs: new_entry: CodexEntryData. Callers supply these values; a value after = is the fallback when omitted.
func set_entry(new_entry: CodexEntryData) -> void:
	### Set entry to new_entry.
	entry = new_entry
	### Set disabled to entry == null.
	disabled = entry == null
	### Run _refresh(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh()

## Show the neutral "nothing here yet" placeholder.
### set_empty: Updates empty. Follow the statements below for the exact conditions and data changes.
func set_empty() -> void:
	### Set entry to null (no object/value assigned).
	entry = null
	### Set disabled to true (enabled/yes).
	disabled = true
	### Run _refresh(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_refresh()

### _refresh: Refreshes . Follow the statements below for the exact conditions and data changes.
func _refresh() -> void:
	# set_entry()/set_empty() can run before this node is ready (the grid builds
	# slots and configures them within the same frame), in which case the
	# @onready children below are still null. _ready() refreshes again.
	### Only run the indented branch when _icon == null. Comparisons/and/or below decide eligibility.
	if _icon == null:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable unlocked starts as entry != null and entry.unlocked.
	var unlocked := entry != null and entry.unlocked
	### Local variable icon_texture starts as entry.icon if unlocked else null; choose the first value when the condition is true, otherwise the second.
	var icon_texture: Texture2D = entry.icon if unlocked else null
	### Set _icon.texture to icon_texture.
	_icon.texture = icon_texture
	### Set _icon.visible to icon_texture != null. This controls display visibility; hidden nodes are not automatically removed.
	_icon.visible = icon_texture != null
	# No art yet (or still locked) falls back to the neutral mark.
	### Set _mark.visible to icon_texture == null. This controls display visibility; hidden nodes are not automatically removed.
	_mark.visible = icon_texture == null
	### Set _mark.text to UNKNOWN_TEXT.
	_mark.text = UNKNOWN_TEXT
	### Local variable entry_name starts as entry.display_name if unlocked else ""; choose the first value when the condition is true, otherwise the second.
	var entry_name := entry.display_name if unlocked else ""
	### Set _name_label.text to entry_name.
	_name_label.text = entry_name
	### Set _name_label.visible to show_entry_name and not entry_name.is_empty(). This controls display visibility; hidden nodes are not automatically removed.
	_name_label.visible = show_entry_name and not entry_name.is_empty()
	### Set tooltip_text to entry_name if show_entry_name else ""; choose the first value when the condition is true, otherwise the second.
	tooltip_text = entry_name if show_entry_name else ""

### _on_pressed: Signal/event handler for pressed. The connection (usually in _ready) decides when this runs.
func _on_pressed() -> void:
	### Broadcast this event to connected listeners: slot_selected.emit(self). Listeners may update UI, count progress or finish the run.
	slot_selected.emit(self)

## Small scale pop used for hover / press feedback.
### _pop: Pop. Follow the statements below for the exact conditions and data changes.
### Inputs: target: float. Callers supply these values; a value after = is the fallback when omitted.
func _pop(target: float) -> void:
	### Only run the indented branch when disabled. Comparisons/and/or below decide eligibility.
	if disabled:
		### Stop this function now; no later statements in this call run.
		return
	### Run _recenter_pivot(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_recenter_pivot()
	### Local variable tween starts as create_tween().
	var tween := create_tween()
	### Animate this property toward a target over the specified duration. tween.tween_property(self, "scale", Vector2(target, target), hover_pop_time)
	tween.tween_property(self, "scale", Vector2(target, target), hover_pop_time)

### _recenter_pivot: Recenter pivot. Follow the statements below for the exact conditions and data changes.
func _recenter_pivot() -> void:
	### Set pivot_offset to size * 0.5.
	pivot_offset = size * 0.5
