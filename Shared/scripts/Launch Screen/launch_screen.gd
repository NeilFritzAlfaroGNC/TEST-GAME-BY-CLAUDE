### SCRIPT PURPOSE: Shows the launch screen for a configured duration, fades it, then opens the main menu.
### HOW TO EDIT: Edit Display Duration and Fade Duration on the launch scene root. The scene-change path below chooses the next screen.
### USED BY: res://Shared/scenes/main_menu/launch_screen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control

### display_duration: Display duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,30.0,0.05,"suffix:s") var display_duration: float = 0.5
### fade_duration: Fade duration timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,10.0,0.01,"suffix:s") var fade_duration: float = 0.18

### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
	### Local variable tween starts as create_tween().
	var tween := create_tween()
	### Set modulate.a to 0.0.
	modulate.a = 0.0
	### Animate this property toward a target over the specified duration. tween.tween_property(self, "modulate:a", 1.0, fade_duration)
	tween.tween_property(self, "modulate:a", 1.0, fade_duration)
	### Run tween.tween_interval(display_duration). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	tween.tween_interval(display_duration)
	### Animate this property toward a target over the specified duration. tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	### Run the callback when this tween reaches this step. tween.tween_callback(func(): get_tree().change_scene_to_file("res://Shared/scenes/main_menu/main_menu_screen.tscn"))
	tween.tween_callback(func(): get_tree().change_scene_to_file("res://Shared/scenes/main_menu/main_menu_screen.tscn"))
