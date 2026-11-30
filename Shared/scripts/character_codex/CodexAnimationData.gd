### SCRIPT PURPOSE: Defines one animation unlock inside an enemy, food or child Codex entry. This is data, not a live actor.
### HOW TO EDIT: Edit a CodexAnimationData resource: Display Name, Sprite Frames, Animation Name and Token Icon. The selected animation name must exist in its SpriteFrames.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type CodexAnimationData so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name CodexAnimationData
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource

### display_name: Displayed display name. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var display_name: String = "Attack"
### sprite_frames: SpriteFrames resource containing the animation frames available to this data entry/student.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sprite_frames: SpriteFrames
### animation_name: Exact animation key in the assigned SpriteFrames; spelling/case must match the resource.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animation_name: StringName = &"attack"
### extra_token_copies_required: Additional-copy requirement retained in the animation resource; actual token award/unlock behavior is implemented in codex_token_unlocks.gd.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 99, 1, "or_greater") var extra_token_copies_required: int = 1
### token_icon: Optional texture override for the animation token; callers may fall back to the main entry icon.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var token_icon: Texture2D

# Older animation resources serialized a total instead of extra copies.
### tokens_required: Stored compatibility alias; its getter/setter map to Extra Token Copies Required below.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_storage var tokens_required: int:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Only run the indented branch when value > 0. Comparisons/and/or below decide eligibility.
		if value > 0:
			### Set extra_token_copies_required to value - 1.
			extra_token_copies_required = value - 1
	### Property getter: returns the computed value when another line reads this property.
	get:
		### Return 0 to the caller and stop this function.
		return 0
