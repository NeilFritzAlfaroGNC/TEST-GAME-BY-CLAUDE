### SCRIPT PURPOSE: Defines one monster type count, speed bonus, spawn delays and feeding requirement in a difficulty profile.
### HOW TO EDIT: Edit this resource through LevelDifficulty > difficulty > Monsters. Movement Speed is an additive bonus, not absolute speed; -1/0 preserve base speed. Animation multiplier is 1 + max(bonus,0)/100 in configure_student_spawn.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type Level1MonsterSpawnConfig so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name Level1MonsterSpawnConfig
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource

### enabled: Enable this resource entry; disabled monster configurations are excluded from the difficulty schedule.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enabled := true
### monster_scene: Scene template(s) for monster scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var monster_scene: PackedScene
## Added to the monster scene's base speed. Use -1 or 0 for no bonus.
### movement_speed: ADDITIVE monster speed bonus: -1/0 use the base; +100 also doubles normal walk animation, +200 triples it.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(-1.0, 500.0, 1.0, "or_greater", "suffix:px/s") var movement_speed := -1.0
### monster_count: Number of this monster type scheduled for the difficulty; zero contributes no spawns.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1, "or_greater") var monster_count := 1
### spawn_interval: Spawn interval timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1, "or_greater", "suffix:s") var spawn_interval := 2.0
### spawn_interval_variation: Random extra wait added to Spawn Interval after this monster type is spawned.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 60.0, 0.1, "or_greater", "suffix:s") var spawn_interval_variation := 2.0
### initial_spawn_delay: Initial spawn delay timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 60.0, 0.1, "or_greater", "suffix:s") var initial_spawn_delay := 0.0
### foods_required: Accepted foods needed to defeat this monster; the feed counter advances once per consumed food.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 20, 1, "or_greater") var foods_required := 1
