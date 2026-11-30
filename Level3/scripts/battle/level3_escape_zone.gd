### SCRIPT PURPOSE: Detects a sick child entering an escape zone, but only allows departure when nutrition is empty.
### HOW TO EDIT: Edit Enable Escape Detection and Battle Controller Path. Walking into the zone alone must not remove a child whose bars are still positive.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Area2D: this base supplies the node/resource behavior used by the script.
extends Area2D
### Register the type Level3EscapeZone so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level3EscapeZone

### battle_controller_path: Node/scene/save path for battle controller. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_node_path("Node") var battle_controller_path: NodePath = ^".."
### enable_escape_detection: Toggle enable escape detection. True enables the named option; false disables it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_escape_detection: bool = true
### print_escape_debug: Print escape-zone diagnostics to Output.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var print_escape_debug: bool = true
### Runtime state battle_controller is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var battle_controller: Node

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Set battle_controller to the node at battle_controller_path (or null if absent).
	battle_controller = get_node_or_null(battle_controller_path)
	### Set collision_layer to 0.
	collision_layer = 0
	### Set collision_mask to 2.
	collision_mask = 2
	### Set monitoring to true (enabled/yes).
	monitoring = true
	### Connect this signal to its callback: body_entered.connect(_on_monster_body_entered). The callback runs when the event is emitted, not at connection time.
	body_entered.connect(_on_monster_body_entered)
	### Only run the indented branch when battle_controller == null. Comparisons/and/or below decide eligibility.
	if battle_controller == null:
		### Write this diagnostic message to Godot Output/Debugger: push_error("[Level3Escape] Battle controller missing."). This message alone does not change gameplay.
		push_error("[Level3Escape] Battle controller missing.")

### _on_monster_body_entered: Signal/event handler for monster body entered. The connection (usually in _ready) decides when this runs.
### Inputs: body: Node2D. Callers supply these values; a value after = is the fallback when omitted.
func _on_monster_body_entered(body: Node2D) -> void:
	### Only run the indented branch when not enable_escape_detection or not body is Level3NutritionMonster. Comparisons/and/or below decide eligibility.
	if not enable_escape_detection or not body is Level3NutritionMonster:
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when not body.is_active or body.is_cured or not body.has_empty_nutrition_bar() or not is_instance_valid(battle_controller). Comparisons/and/or below decide eligibility.
	if not body.is_active or body.is_cured or not body.has_empty_nutrition_bar() or not is_instance_valid(battle_controller):
		### Stop this function now; no later statements in this call run.
		return
	### Only run the indented branch when battle_controller.battle_finished. Comparisons/and/or below decide eligibility.
	if battle_controller.battle_finished:
		### Stop this function now; no later statements in this call run.
		return
	### Run battle_controller._on_monster_escaped(body). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	battle_controller._on_monster_escaped(body)
	### Only run the indented branch when print_escape_debug. Comparisons/and/or below decide eligibility.
	if print_escape_debug:
		### Write this diagnostic message to Godot Output/Debugger: print("[Level3Escape] Uncured monster escaped: ", battle_controller.escaped_count). This message alone does not change gameplay.
		print("[Level3Escape] Uncured monster escaped: ", battle_controller.escaped_count)
