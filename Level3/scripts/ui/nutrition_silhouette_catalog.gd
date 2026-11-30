### SCRIPT PURPOSE: Lists the food textures eligible for each GO/GLOW/GROW silhouette gauge.
### HOW TO EDIT: Edit data/Level3/nutrition_silhouettes/catalog.tres. Put only matching food category textures in each array.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource
## Alpha masks made from this project's food sprites, grouped by nutrition category.
### go_foods: GO category texture pool used for randomized silhouette selection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var go_foods: Array[Texture2D] = []
### glow_foods: GLOW category texture pool used for randomized silhouette selection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var glow_foods: Array[Texture2D] = []
### grow_foods: GROW category texture pool used for randomized silhouette selection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_foods: Array[Texture2D] = []

### category_foods: Category foods. Follow the statements below for the exact conditions and data changes.
### Inputs: index: int. Callers supply these values; a value after = is the fallback when omitted.
func category_foods(index: int) -> Array[Texture2D]:
 ### Choose a branch by comparing index with the patterns below; _ is the default pattern.
 match index:
  ### Data/expression 0:return go_foods. Keep its ordering/keys consistent with the code that reads it.
  0:return go_foods
  ### Data/expression 1:return glow_foods. Keep its ordering/keys consistent with the code that reads it.
  1:return glow_foods
  ### Data/expression 2:return grow_foods. Keep its ordering/keys consistent with the code that reads it.
  2:return grow_foods
 ### Return an empty ordered list to the caller and stop this function.
 return []
