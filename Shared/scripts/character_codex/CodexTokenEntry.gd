### SCRIPT PURPOSE: Extends the basic Codex entry with its list of unlockable animation resources.
### HOW TO EDIT: Expand Animations in a CodexTokenEntry resource. Each item is a CodexAnimationData with its own frames and animation ID.
### USED BY: res://Shared/scenes/character_codex/Codex.tscn, res://Shared/scenes/character_codex/CodexPanel.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type CodexTokenEntry so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name CodexTokenEntry
### Inherit CodexEntryData: this base supplies the node/resource behavior used by the script.
extends CodexEntryData

### animations: Animation-unlock resources belonging to this Codex entry, not the enemy scene itself.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var animations: Array[CodexAnimationData] = []
