### SCRIPT PURPOSE: Stores one story illustration and the ordered dialogue resources shown with it.
### HOW TO EDIT: Edit Story Image and Dialogues on the resource; reorder the array to change the conversation order.
### USED BY: res://Level3/scenes/story/story_scene_level3.tscn, res://Level2/scenes/story/canteen_story_scene.tscn, res://Level1/scenes/story/cafeteria_story_scene.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource
### Register the type StoryPage so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name StoryPage

### story_image: Illustration texture for this story page.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var story_image: Texture2D
### dialogues: Ordered StoryDialogue resources displayed over this page image.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var dialogues: Array[StoryDialogue] = []
