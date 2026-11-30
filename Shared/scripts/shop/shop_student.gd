### SCRIPT PURPOSE: Defines a selectable student identity, portrait, still texture and animation frames.
### HOW TO EDIT: Edit the student resource in data/shop and assign the correct animation name. The ID links this student to compatible outfits.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type StudentShopStudent so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name StudentShopStudent
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource

### id: Persistent resource identifier. Saved ownership/unlocks refer to this key; renaming a display label is safer than changing an existing ID.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var id: StringName
### display_name: Displayed display name. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var display_name: String = ""
### portrait: Small student portrait image; only used by screens that include the portrait node.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var portrait: Texture2D
### texture: Still student texture fallback when no usable animation frames are assigned.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var texture: Texture2D
### sprite_frames: SpriteFrames resource containing the animation frames available to this data entry/student.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sprite_frames: SpriteFrames
### animation_name: Exact animation key in the assigned SpriteFrames; spelling/case must match the resource.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animation_name: StringName = &"run"
