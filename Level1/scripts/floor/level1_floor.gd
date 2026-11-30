### SCRIPT PURPOSE: Enables/disables a floor and updates its related collision/spawning state.
### HOW TO EDIT: Select the floor root and change Floor Enabled. Keep child node paths consistent so floor state reaches both physical and spawn nodes.
### USED BY: res://Level1/scenes/battle/battle_scene_level1_classic.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Run this script in the editor too, so Inspector/preview changes can update before Play. Editor guards below prevent gameplay work while editing.
@tool
### Inherit Node2D: this base supplies the node/resource behavior used by the script.
extends Node2D
### Register the type Level1Floor so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1Floor

# ==================================================
# LEVEL 1 - MANUALLY ADJUSTABLE FLOOR
# GODOT 4.7.1
# ==================================================
#
# The floor now uses manually placed:
#
# Platform
# LeftWall
# RightWall
#
# Each is a StaticBody2D with a
# CollisionShape2D and RectangleShape2D.
#
# This script does NOT create collisions.
# This script does NOT draw gray platforms.
#
# Move or resize collisions directly
# using the Godot 2D editor.
#
# The existing EnemySpawner is preserved.
#
# LEVEL 1 ONLY.
# ==================================================


# ==================================================
# INSPECTOR SETTINGS
# ==================================================

### Inspector heading @export_group("Floor Settings"). This organizes fields; it does not change their values or gameplay.
@export_group("Floor Settings")

### floor_enabled: Enable this floor and propagate its state to related scene children.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var floor_enabled: bool = true:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set floor_enabled to value.
		floor_enabled = value
		### Only run the indented branch when is_inside_tree(). Comparisons/and/or below decide eligibility.
		if is_inside_tree():
			### Run _update_floor_state(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
			_update_floor_state()


### Inspector heading @export_group("Debug"). This organizes fields; it does not change their values or gameplay.
@export_group("Debug")

### show_debug_messages: Toggle show debug messages. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var show_debug_messages: bool = false


# ==================================================
# INITIALIZATION
# ==================================================

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Only run the indented branch when Engine.is_editor_hint(). Comparisons/and/or below decide eligibility.
	if Engine.is_editor_hint():
		### Stop this function now; no later statements in this call run.
		return

	### Run _update_floor_state(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_update_floor_state()

	### Only run the indented branch when show_debug_messages. Comparisons/and/or below decide eligibility.
	if show_debug_messages:
		### Write this diagnostic message to Godot Output/Debugger: print( "[Level1Floor] Ready: ", name ). This message alone does not change gameplay.
		print(
			"[Level1Floor] Ready: ",
			name
		)


# ==================================================
# ENABLE / DISABLE FLOOR COLLISIONS
# ==================================================

### _update_floor_state: Updates floor state. Follow the statements below for the exact conditions and data changes.
func _update_floor_state() -> void:
	### Only run the indented branch when Engine.is_editor_hint(). Comparisons/and/or below decide eligibility.
	if Engine.is_editor_hint():
		### Stop this function now; no later statements in this call run.
		return

	### Repeat the indented block for body_name in [ "Platform", "LeftWall", "RightWall" ]. The loop variable changes on each pass.
	for body_name in [
		"Platform",
		"LeftWall",
		"RightWall"
	]:
		### Local variable body starts as ( get_node_or_null(body_name) as StaticBody2D ).
		var body: StaticBody2D = (
			get_node_or_null(body_name)
			as StaticBody2D
		)

		### Only run the indented branch when not is_instance_valid(body). Comparisons/and/or below decide eligibility.
		if not is_instance_valid(body):
			### Write this diagnostic message to Godot Output/Debugger: push_warning( "[Level1Floor] Missing collision body: " + body_name + " on " + name ). This message alone does not change gameplay.
			push_warning(
				"[Level1Floor] Missing collision body: "
				+ body_name
				+ " on "
				+ name
			)
			### Skip the rest of this loop iteration and try the next item.
			continue

		### Repeat the indented block for child in body.get_children(). The loop variable changes on each pass.
		for child in body.get_children():
			### Only run the indented branch when child is CollisionShape2D. Comparisons/and/or below decide eligibility.
			if child is CollisionShape2D:
				### Local variable collision starts as ( child as CollisionShape2D ).
				var collision: CollisionShape2D = (
					child as CollisionShape2D
				)

				### Queue a property update until a safe time (useful while physics callbacks are running). collision.set_deferred( "disabled", not floor_enabled )
				collision.set_deferred(
					"disabled",
					not floor_enabled
				)
