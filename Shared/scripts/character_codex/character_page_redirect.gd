### SCRIPT PURPOSE: Redirects an older character-page scene to its current standalone replacement.
### HOW TO EDIT: Select the scene root and change Target Scene in the Inspector. Keep the redirect if older buttons still open this scene.
### USED BY: res://Shared/scenes/character_codex/CharacterCodex.tscn, res://Shared/scenes/character_codex/CharacterEdit.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control
### target_scene: Scene template(s) for target scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn") var target_scene: String
### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
 ### Schedule call_deferred("_open") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
 call_deferred("_open")
### _open: Opens . Follow the statements below for the exact conditions and data changes.
func _open() -> void:
 ### Local variable error starts as get_tree().change_scene_to_file(target_scene).
 var error := get_tree().change_scene_to_file(target_scene)
 ### Only run the indented branch when error != OK:push_error("Could not open character page: "+error_string(error)). Comparisons/and/or below decide eligibility.
 if error != OK:push_error("Could not open character page: "+error_string(error))
