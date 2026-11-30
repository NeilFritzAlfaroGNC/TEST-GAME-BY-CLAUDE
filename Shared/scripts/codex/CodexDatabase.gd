### SCRIPT PURPOSE: Stores Codex entries and provides category labels and category-based filtering.
### HOW TO EDIT: Add entry resources to Entries; keep category IDs consistent with the filtering functions below.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type CodexDatabase so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name CodexDatabase
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource
## The Codex's content registry. The .tres resource stores entries; category
## labels are listed here and need matching category buttons in Codex.tscn.
##
## SHIPS EMPTY ON PURPOSE — all five categories contain zero entries until you
## add your own CodexEntryData resources to `entries`. The Codex UI reads only
## from this resource, so adding content never requires touching the interface.
##
## The default instance lives at res://data/codex/codex_database.tres.

## The categories the Codex knows about, and the label shown for each.
## The order of this dictionary is the order the Codex lists them in.
##
## To add a sixth category: add a key here AND a button with matching
## `metadata/category` in scenes/codex/Codex.tscn. No code changes needed.
### Constant CATEGORY_LABELS = { &"fruits": "Fruits", &"junk_foods": "Junk Foods", &"enemies": "Enemies", &"items": "Items", &"environment": "Environment", }. Used as a shared fixed value; change its definition rather than assigning it later.
const CATEGORY_LABELS := {
	&"fruits": "Fruits",
	&"junk_foods": "Junk Foods",
	&"enemies": "Enemies",
	&"items": "Items",
	&"environment": "Environment",
}

## Every entry in the Codex, across all categories. Empty by default.
### entries: CodexEntryData resources available in this database.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var entries: Array[CodexEntryData] = []

## Category ids in display order.
### category_ids: Category ids. Follow the statements below for the exact conditions and data changes.
func category_ids() -> Array:
	### Return CATEGORY_LABELS.keys() to the caller and stop this function.
	return CATEGORY_LABELS.keys()

## Display label for a category id (falls back to a capitalised version of the id).
### category_label: Category label. Follow the statements below for the exact conditions and data changes.
### Inputs: category: StringName. Callers supply these values; a value after = is the fallback when omitted.
func category_label(category: StringName) -> String:
	### Return CATEGORY_LABELS.get(category, String(category).capitalize()) to the caller and stop this function.
	return CATEGORY_LABELS.get(category, String(category).capitalize())

## True when `category` is one of the known category ids.
### has_category: Checks has category and returns true/false; callers use the result to allow or reject the next action.
### Inputs: category: StringName. Callers supply these values; a value after = is the fallback when omitted.
func has_category(category: StringName) -> bool:
	### Return CATEGORY_LABELS.has(category) to the caller and stop this function.
	return CATEGORY_LABELS.has(category)

## Every entry filed under `category`, in the order they were added.
### entries_in_category: Entries in category. Follow the statements below for the exact conditions and data changes.
### Inputs: category: StringName. Callers supply these values; a value after = is the fallback when omitted.
func entries_in_category(category: StringName) -> Array[CodexEntryData]:
	### Local variable result starts as an empty ordered list.
	var result: Array[CodexEntryData] = []
	### Repeat the indented block for entry: CodexEntryData in entries. The loop variable changes on each pass.
	for entry: CodexEntryData in entries:
		### Only run the indented branch when entry != null and entry.category == category. Comparisons/and/or below decide eligibility.
		if entry != null and entry.category == category:
			### Add an item to the end of this ordered list. result.append(entry)
			result.append(entry)
	### Return result to the caller and stop this function.
	return result
