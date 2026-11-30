### SCRIPT PURPOSE: Defines a Codex entry identity, category, art, descriptions and optional stat rows.
### HOW TO EDIT: Edit the entry resource in the Inspector. A stat value of -1 hides its row. Keep saved entry IDs stable so existing unlocks still match.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Register the type CodexEntryData so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name CodexEntryData
### Inherit Resource: this base supplies the node/resource behavior used by the script.
extends Resource
## Data for one Codex card. CodexDatabase stores these Resources, and Codex.gd
## uses unlocked to decide whether real names, art, text and stats are displayed.
##
## EVERY field is optional. An entry that only sets a display_name and a
## category is perfectly valid; any stat left at STAT_UNSET is simply not shown
## by the Codex, and any texture left empty falls back to the neutral "?"
## placeholder.
##
## This project ships with NO entries: the Codex is an empty system you fill in
## yourself. To add content, create a new CodexEntryData resource
## (FileSystem -> right-click -> New Resource -> CodexEntryData), set its fields
## in the Inspector, and append it to `entries` on
## res://data/codex/codex_database.tres.
##
## Nothing here is specific to fruits, junk foods, enemies or any other content
## type: the class only knows about generic fields.

## Sentinel meaning "this stat is not defined for this entry".
## Leave a stat at this value and the Codex hides that row entirely.
### Constant STAT_UNSET = -1.0. Used as a shared fixed value; change its definition rather than assigning it later.
const STAT_UNSET := -1.0

## Text shown instead of a locked/unknown value.
### Constant UNKNOWN_TEXT = "???". Used as a shared fixed value; change its definition rather than assigning it later.
const UNKNOWN_TEXT := "???"

## The stats the Codex can display, in the order they appear on the right page.
## Keys match the metadata on the Stat* rows in scenes/codex/Codex.tscn.
### Constant STAT_KEYS = [&"cost", &"cooldown", &"damage", &"range", &"health"]. Used as a shared fixed value; change its definition rather than assigning it later.
const STAT_KEYS := [&"cost", &"cooldown", &"damage", &"range", &"health"]

## Human-readable label for each stat key.
### Constant STAT_LABELS = { &"cost": "Cost", &"cooldown": "Cooldown", &"damage": "Damage", &"range": "Range", &"health": "Health", }. Used as a shared fixed value; change its definition rather than assigning it later.
const STAT_LABELS := {
	&"cost": "Cost",
	&"cooldown": "Cooldown",
	&"damage": "Damage",
	&"range": "Range",
	&"health": "Health",
}

### Inspector heading @export_group("Identity"). This organizes fields; it does not change their values or gameplay.
@export_group("Identity")
## Stable identifier used for lookups and (later) save data, e.g. &"example_entry".
### id: Persistent resource identifier. Saved ownership/unlocks refer to this key; renaming a display label is safer than changing an existing ID.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var id: StringName = &""
## The entry's name. Ignored while `unlocked` is false — the Codex shows "???".
### display_name: Displayed display name. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var display_name: String = ""
## Which Codex category this entry belongs to. Must be one of the keys in
## CodexDatabase.CATEGORY_LABELS (e.g. &"fruits", &"enemies").
### category: Category choice used by the owning resource; use the matching enum/category IDs in the filtering code.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var category: StringName = &""
## Undiscovered entries appear as a "?" slot and hide all of their information
## behind "???" until this is true.
### unlocked: Base data flag for this Codex entry; saved token unlock checks can also determine its discovered state.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var unlocked: bool = false

### Inspector heading @export_group("Art"). This organizes fields; it does not change their values or gameplay.
@export_group("Art")
## Small texture drawn inside the grid slot. Optional.
### icon: Small texture used on item/token cards.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var icon: Texture2D
## Large texture drawn on the right page. Optional.
### large_image: Larger still image used in the entry details.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var large_image: Texture2D

### Inspector heading @export_group("Text"). This organizes fields; it does not change their values or gameplay.
@export_group("Text")
## Free-form description. Optional.
### description: Displayed description. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var description: String = ""
## Free-form "special ability" text. Optional.
### ability_description: Displayed ability description. Edit the Inspector field for the attached scene/resource; keep formatting placeholders if present.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_multiline var ability_description: String = ""

### Inspector heading @export_group("Stats (leave at -1 to hide the row)"). This organizes fields; it does not change their values or gameplay.
@export_group("Stats (leave at -1 to hide the row)")
### cost: Optional displayed Codex stat; -1 hides this row. It is not automatically a live shop price.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var cost: float = STAT_UNSET
### cooldown: Optional displayed Codex stat; -1 hides this row. Changing it does not automatically alter actor cooldown logic.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var cooldown: float = STAT_UNSET
### damage: Optional displayed Codex stat; -1 hides this row. It does not automatically change gameplay damage.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var damage: float = STAT_UNSET
## Shown as the "Range" stat row. Named attack_range because `range` is a
## built-in GDScript function name.
### attack_range: Optional displayed Codex stat; -1 hides this row. It does not automatically resize a hitbox.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var attack_range: float = STAT_UNSET
### health: Optional displayed Codex stat; -1 hides this row. Actor health is controlled separately.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var health: float = STAT_UNSET

## True when this entry defines the given stat.
### has_stat: Checks has stat and returns true/false; callers use the result to allow or reject the next action.
### Inputs: stat: StringName. Callers supply these values; a value after = is the fallback when omitted.
func has_stat(stat: StringName) -> bool:
	### Return get_stat(stat) != STAT_UNSET to the caller and stop this function.
	return get_stat(stat) != STAT_UNSET

## Raw value of a stat, or STAT_UNSET when it is not defined.
### get_stat: Returns stat. Follow the statements below for the exact conditions and data changes.
### Inputs: stat: StringName. Callers supply these values; a value after = is the fallback when omitted.
func get_stat(stat: StringName) -> float:
	### Choose a branch by comparing stat with the patterns below; _ is the default pattern.
	match stat:
		### Match this case/pattern &"cost", then run its indented block.
		&"cost":
			### Return cost to the caller and stop this function.
			return cost
		### Match this case/pattern &"cooldown", then run its indented block.
		&"cooldown":
			### Return cooldown to the caller and stop this function.
			return cooldown
		### Match this case/pattern &"damage", then run its indented block.
		&"damage":
			### Return damage to the caller and stop this function.
			return damage
		### Match this case/pattern &"range", then run its indented block.
		&"range":
			### Return attack_range to the caller and stop this function.
			return attack_range
		### Match this case/pattern &"health", then run its indented block.
		&"health":
			### Return health to the caller and stop this function.
			return health
	### Return STAT_UNSET to the caller and stop this function.
	return STAT_UNSET

## Only the stats this entry actually defines, as [{key, label, value}].
## Returns an empty array while the entry is locked.
### visible_stat_rows: Visible stat rows. Follow the statements below for the exact conditions and data changes.
func visible_stat_rows() -> Array:
	### Local variable rows starts as an empty ordered list.
	var rows: Array = []
	### Only run the indented branch when not unlocked. Comparisons/and/or below decide eligibility.
	if not unlocked:
		### Return rows to the caller and stop this function.
		return rows
	### Repeat the indented block for key: StringName in STAT_KEYS. The loop variable changes on each pass.
	for key: StringName in STAT_KEYS:
		### Only run the indented branch when has_stat(key). Comparisons/and/or below decide eligibility.
		if has_stat(key):
			### Add an item to the end of this ordered list. rows.append({ "key": key, "label": STAT_LABELS[key], "value": format_stat(get_stat(key)), })
			rows.append({
				"key": key,
				"label": STAT_LABELS[key],
				"value": format_stat(get_stat(key)),
			})
	### Return rows to the caller and stop this function.
	return rows

## Numbers print without a trailing ".0", so 50 stays "50" and 1.5 stays "1.5".
### format_stat: Format stat. Follow the statements below for the exact conditions and data changes.
### Inputs: value: float. Callers supply these values; a value after = is the fallback when omitted.
static func format_stat(value: float) -> String:
	### Only run the indented branch when is_equal_approx(value, roundf(value)). Comparisons/and/or below decide eligibility.
	if is_equal_approx(value, roundf(value)):
		### Return str(int(roundf(value))) to the caller and stop this function.
		return str(int(roundf(value)))
	### Return String.num(value, 2) to the caller and stop this function.
	return String.num(value, 2)

## Title for the right page: the real name only once the entry is unlocked.
### display_title: Display title. Follow the statements below for the exact conditions and data changes.
func display_title() -> String:
	### Only run the indented branch when not unlocked or display_name.strip_edges().is_empty(). Comparisons/and/or below decide eligibility.
	if not unlocked or display_name.strip_edges().is_empty():
		### Return UNKNOWN_TEXT to the caller and stop this function.
		return UNKNOWN_TEXT
	### Return display_name to the caller and stop this function.
	return display_name

## Description for the right page, or "???" when locked/empty.
### display_description: Display description. Follow the statements below for the exact conditions and data changes.
func display_description() -> String:
	### Only run the indented branch when not unlocked or description.strip_edges().is_empty(). Comparisons/and/or below decide eligibility.
	if not unlocked or description.strip_edges().is_empty():
		### Return UNKNOWN_TEXT to the caller and stop this function.
		return UNKNOWN_TEXT
	### Return description to the caller and stop this function.
	return description

## Ability text for the right page, or "???" when locked/empty.
### display_ability: Display ability. Follow the statements below for the exact conditions and data changes.
func display_ability() -> String:
	### Only run the indented branch when not unlocked or ability_description.strip_edges().is_empty(). Comparisons/and/or below decide eligibility.
	if not unlocked or ability_description.strip_edges().is_empty():
		### Return UNKNOWN_TEXT to the caller and stop this function.
		return UNKNOWN_TEXT
	### Return ability_description to the caller and stop this function.
	return ability_description
