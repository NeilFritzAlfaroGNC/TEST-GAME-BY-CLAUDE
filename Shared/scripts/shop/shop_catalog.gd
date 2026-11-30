### SCRIPT PURPOSE: Defines the shop student list, dress list, initial coins and default outfit lookup.
### HOW TO EDIT: Edit data/shop/catalog.tres and its linked item/student resources. Starting Coins is the initial fallback for a new wallet, not an automatic grant to existing saves.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type StudentShopCatalog so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name StudentShopCatalog
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource

### starting_coins: New-wallet starting balance; existing saved coins are loaded instead of overwritten.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 1000000, 1) var starting_coins: int = 0
### students: Student resource list used by character selection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var students: Array[StudentShopStudent] = []
### items: Item resource list used by the shop/wardrobe.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var items: Array[StudentShopItem] = []


### find_student: Looks up a student resource by its stable ID.
### Inputs: id: StringName. Callers supply these values; a value after = is the fallback when omitted.
func find_student(id: StringName) -> StudentShopStudent:
	### Repeat the indented block for student in students. The loop variable changes on each pass.
	for student in students:
		### Only run the indented branch when student != null and student.id == id. Comparisons/and/or below decide eligibility.
		if student != null and student.id == id:
			### Return student to the caller and stop this function.
			return student
	### Return null (no object/value assigned) to the caller and stop this function.
	return null


### find_item: Looks up an item resource by its stable ID.
### Inputs: id: StringName. Callers supply these values; a value after = is the fallback when omitted.
func find_item(id: StringName) -> StudentShopItem:
	### Repeat the indented block for item in items. The loop variable changes on each pass.
	for item in items:
		### Only run the indented branch when item != null and item.id == id. Comparisons/and/or below decide eligibility.
		if item != null and item.id == id:
			### Return item to the caller and stop this function.
			return item
	### Return null (no object/value assigned) to the caller and stop this function.
	return null


### default_outfit: Finds the configured starting outfit compatible with this student.
### Inputs: student_id: StringName. Callers supply these values; a value after = is the fallback when omitted.
func default_outfit(student_id: StringName) -> StringName:
	### Local variable id starts as &"boy_school_uniform" if student_id == &"student_male" else &"girl_school_uniform"; choose the first value when the condition is true, otherwise the second.
	var id: StringName = &"boy_school_uniform" if student_id == &"student_male" else &"girl_school_uniform"
	### Return id if find_item(id) != null else &"classic_uniform"; choose the first value when the condition is true, otherwise the second to the caller and stop this function.
	return id if find_item(id) != null else &"classic_uniform"
