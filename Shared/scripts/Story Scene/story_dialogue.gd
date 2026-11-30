### SCRIPT PURPOSE: Stores one story dialogue line and its speaker name.
### HOW TO EDIT: Edit Speaker Name and Dialogue Line on the resource inside a StoryPage; this resource contains text, not dialogue timing.
### USED BY: res://Level3/scenes/story/story_scene_level3.tscn, res://Level2/scenes/story/canteen_story_scene.tscn, res://Level1/scenes/story/cafeteria_story_scene.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource
### Register the type StoryDialogue so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name StoryDialogue

### speaker_name: Name displayed above this story line.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var speaker_name: String = ""
### dialogue_line: Spoken/written line shown by the story typewriter. Change the resource text rather than typing it into the controller.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var dialogue_line: String = ""
