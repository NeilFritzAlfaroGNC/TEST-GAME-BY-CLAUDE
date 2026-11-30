### SCRIPT PURPOSE: Stores one difficulty list of monster spawn configurations.
### HOW TO EDIT: Edit the Easy/Normal/Hard .tres profile under data/Level1/difficulty. Keep profiles separate if their values should be independent.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type Level1DifficultyProfile so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1DifficultyProfile
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource

### monsters: Ordered spawn configuration resources for this difficulty, each with its own monster scene/count/timing.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var monsters: Array[Level1MonsterSpawnConfig] = []
