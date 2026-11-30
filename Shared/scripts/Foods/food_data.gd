### SCRIPT PURPOSE: Defines shared food identity, GO/GLOW/GROW categories, nutrition and legacy effect data used by food scenes.
### HOW TO EDIT: Open the food scene for the level you want and edit its FoodData root. Some legacy fields remain for compatibility; a field only affects gameplay if that level reads it. _validate_property controls which fields the Inspector shows.
### USED BY: res://Shared/scenes/foods/glow/apple.tscn, res://Shared/scenes/foods/glow/banana.tscn, res://Shared/scenes/foods/glow/carrot.tscn, res://Shared/scenes/foods/glow/mango.tscn. Also used by 26 more scenes; search this script path to find them.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.


### Run this script in the editor too, so Inspector/preview changes can update before Play. Editor guards below prevent gameplay work while editing.
@tool
### Inherit AnimatedSprite2D: this base supplies the node/resource behavior used by the script.
extends AnimatedSprite2D
### Register the type FoodData so other scripts/resources can refer to it by name. Keep this name in sync with its callers.
class_name FoodData


# ==================================================
# FOOD ENUMS
# ==================================================

### Named choices: enum FoodRarity { NORMAL, LEGENDARY }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum FoodRarity {
	NORMAL,
	LEGENDARY
}

### Named choices: enum FoodCategory { GO, GLOW, GROW, WHOA }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum FoodCategory {
	GO,
	GLOW,
	GROW,
	WHOA
}

### Named choices: enum Level1Buff { NONE, DAMAGE_BOOST, SPEED_BOOST, COOLDOWN_REDUCTION, KNOCKBACK, STUN, FREEZE, BURN }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum Level1Buff {
	NONE,
	DAMAGE_BOOST,
	SPEED_BOOST,
	COOLDOWN_REDUCTION,
	KNOCKBACK,
	STUN,
	FREEZE,
	BURN
}


### Constant MAX_ORIGINAL_FOODS = 4. Used as a shared fixed value; change its definition rather than assigning it later.
const MAX_ORIGINAL_FOODS: int = 4


# ==================================================
# FOOD IDENTITY
# ==================================================

### Inspector heading @export_group("Food Information"). This organizes fields; it does not change their values or gameplay.
@export_group("Food Information")

### food_name: Food identifier/name used by category data and food-voice lookup; keep it consistent with the intended food.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_name: String = ""

### food_rarity: Normal uses one category; Legendary uses the selected category flags.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var food_rarity: FoodRarity = FoodRarity.NORMAL:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set food_rarity to value.
		food_rarity = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### normal_category: Category used by a normal food: GO, GLOW, GROW or the retained WHOA option.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var normal_category: FoodCategory = FoodCategory.GO:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set normal_category to value.
		normal_category = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### legendary_categories: Bit flags allowing multiple category choices for a legendary food.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_flags("GO", "GLOW", "GROW", "WHOA")
var legendary_categories: int = 0:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set legendary_categories to value.
		legendary_categories = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()


### Inspector heading @export_group("Level 1 - GO", "l1_go_"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 1 - GO", "l1_go_")

### l1_go_nutrition_restore: Per-category food data: l1 go nutrition restore. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1)
var l1_go_nutrition_restore: int = 20

### l1_go_charge_gain: Per-category food data: l1 go charge gain. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1)
var l1_go_charge_gain: int = 25

### l1_go_throw_damage: Per-category food data: l1 go throw damage. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 999, 1)
var l1_go_throw_damage: int = 10

### l1_go_buff: Per-category food data: l1 go buff. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var l1_go_buff: Level1Buff = Level1Buff.NONE:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set l1_go_buff to value.
		l1_go_buff = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### l1_go_buff_duration: Per-category food data: l1 go buff duration. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 60.0, 0.1)
var l1_go_buff_duration: float = 0.0

### l1_go_buff_strength: Per-category food data: l1 go buff strength. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 999.0, 0.1)
var l1_go_buff_strength: float = 0.0


# ==================================================
# CAFETERIA LEVEL 1 — GLOW
# ==================================================

### Inspector heading @export_group("Level 1 - GLOW", "l1_glow_"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 1 - GLOW", "l1_glow_")

### l1_glow_nutrition_restore: Per-category food data: l1 glow nutrition restore. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1)
var l1_glow_nutrition_restore: int = 20

### l1_glow_charge_gain: Per-category food data: l1 glow charge gain. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1)
var l1_glow_charge_gain: int = 25

### l1_glow_throw_damage: Per-category food data: l1 glow throw damage. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 999, 1)
var l1_glow_throw_damage: int = 10

### l1_glow_buff: Per-category food data: l1 glow buff. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var l1_glow_buff: Level1Buff = Level1Buff.NONE:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set l1_glow_buff to value.
		l1_glow_buff = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### l1_glow_buff_duration: Per-category food data: l1 glow buff duration. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 60.0, 0.1)
var l1_glow_buff_duration: float = 0.0

### l1_glow_buff_strength: Per-category food data: l1 glow buff strength. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 999.0, 0.1)
var l1_glow_buff_strength: float = 0.0


# ==================================================
# CAFETERIA LEVEL 1 — GROW
# ==================================================

### Inspector heading @export_group("Level 1 - GROW", "l1_grow_"). This organizes fields; it does not change their values or gameplay.
@export_group("Level 1 - GROW", "l1_grow_")

### l1_grow_nutrition_restore: Per-category food data: l1 grow nutrition restore. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1)
var l1_grow_nutrition_restore: int = 20

### l1_grow_charge_gain: Per-category food data: l1 grow charge gain. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 100, 1)
var l1_grow_charge_gain: int = 25

### l1_grow_throw_damage: Per-category food data: l1 grow throw damage. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0, 999, 1)
var l1_grow_throw_damage: int = 10

### l1_grow_buff: Per-category food data: l1 grow buff. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var l1_grow_buff: Level1Buff = Level1Buff.NONE:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set l1_grow_buff to value.
		l1_grow_buff = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### l1_grow_buff_duration: Per-category food data: l1 grow buff duration. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 60.0, 0.1)
var l1_grow_buff_duration: float = 0.0

### l1_grow_buff_strength: Per-category food data: l1 grow buff strength. Read get_level1_stats for the returned field; only consumers that read this field apply it to gameplay.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 999.0, 0.1)
var l1_grow_buff_strength: float = 0.0


# ==================================================
# GO — ENERGY EFFECTS
# ==================================================

### Inspector heading @export_group("Legacy GO - Energy"). This organizes fields; it does not change their values or gameplay.
@export_group("Legacy GO - Energy")


# --------------------------------------------------
# 1. INSTANT ENERGY RESTORATION
# --------------------------------------------------

### Inspector heading @export_subgroup("Instant Energy"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Instant Energy")

### energy_restore: Legacy food-effect data for energy restore. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var energy_restore: float = 20.0


# --------------------------------------------------
# 2. ENERGY OVER TIME
# --------------------------------------------------

### Inspector heading @export_subgroup("Energy Over Time"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Energy Over Time")

### enable_energy_over_time: Legacy food-effect data for enable energy over time. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_energy_over_time: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_energy_over_time to value.
		enable_energy_over_time = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### energy_over_time_rate: Legacy food-effect data for energy over time rate. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var energy_over_time_rate: float = 5.0

### energy_over_time_duration: Legacy food-effect data for energy over time duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var energy_over_time_duration: float = 5.0


# --------------------------------------------------
# 3. REGENERATION BOOST
# --------------------------------------------------

### Inspector heading @export_subgroup("Regeneration Boost"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Regeneration Boost")

### enable_regeneration_boost: Legacy food-effect data for enable regeneration boost. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_regeneration_boost: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_regeneration_boost to value.
		enable_regeneration_boost = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### regeneration_bonus: Legacy food-effect data for regeneration bonus. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var regeneration_bonus: float = 1.0

### regeneration_boost_duration: Legacy food-effect data for regeneration boost duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var regeneration_boost_duration: float = 10.0


# --------------------------------------------------
# 4. ENERGY DISCOUNT
# --------------------------------------------------

### Inspector heading @export_subgroup("Energy Discount"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Energy Discount")

### enable_energy_discount: Legacy food-effect data for enable energy discount. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_energy_discount: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_energy_discount to value.
		enable_energy_discount = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### energy_discount_percent: Legacy food-effect data for energy discount percent. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 100.0, 1.0)
var energy_discount_percent: float = 20.0

### energy_discount_duration: Legacy food-effect data for energy discount duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var energy_discount_duration: float = 10.0


# --------------------------------------------------
# 5. ENERGY PROTECTION
# --------------------------------------------------

### Inspector heading @export_subgroup("Energy Protection"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Energy Protection")

### enable_energy_protection: Legacy food-effect data for enable energy protection. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_energy_protection: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_energy_protection to value.
		enable_energy_protection = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### energy_protection_charges: Legacy food-effect data for energy protection charges. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 10, 1)
var energy_protection_charges: int = 1


# ==================================================
# GLOW — ATTACK EFFECTS
# ==================================================

### Inspector heading @export_group("Legacy GLOW - Attack"). This organizes fields; it does not change their values or gameplay.
@export_group("Legacy GLOW - Attack")


# --------------------------------------------------
# BASE ATTACK
# --------------------------------------------------

### energy_cost: Legacy food-effect data for energy cost. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var energy_cost: float = 10.0

### base_damage: Legacy food-effect data for base damage. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var base_damage: float = 10.0


# --------------------------------------------------
# 1. FREEZE
# --------------------------------------------------

### Inspector heading @export_subgroup("Freeze"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Freeze")

### enable_freeze: Legacy food-effect data for enable freeze. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_freeze: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_freeze to value.
		enable_freeze = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### freeze_duration: Legacy food-effect data for freeze duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var freeze_duration: float = 3.0


# --------------------------------------------------
# 2. STUN
# --------------------------------------------------

### Inspector heading @export_subgroup("Stun"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Stun")

### enable_stun: Legacy food-effect data for enable stun. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_stun: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_stun to value.
		enable_stun = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### stun_duration: Legacy food-effect data for stun duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var stun_duration: float = 2.0


# --------------------------------------------------
# 3. BURN
# --------------------------------------------------

### Inspector heading @export_subgroup("Burn"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Burn")

### enable_burn: Legacy food-effect data for enable burn. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_burn: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_burn to value.
		enable_burn = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### burn_tick_damage: Legacy food-effect data for burn tick damage. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var burn_tick_damage: float = 2.0

### burn_duration: Legacy food-effect data for burn duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var burn_duration: float = 5.0

### burn_tick_count: Legacy food-effect data for burn tick count. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100, 1)
var burn_tick_count: int = 5

### burn_tick_interval: Legacy food-effect data for burn tick interval. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.1, 60.0, 0.1)
var burn_tick_interval: float = 2.0


# --------------------------------------------------
# 4. KNOCKBACK
# --------------------------------------------------

### Inspector heading @export_subgroup("Knockback"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Knockback")

### enable_knockback: Legacy food-effect data for enable knockback. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var enable_knockback: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set enable_knockback to value.
		enable_knockback = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### knockback_strength: Legacy food-effect data for knockback strength. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var knockback_strength: float = 100.0


# ==================================================
# GROW — FIVE BUFF EFFECTS
# ==================================================

### Inspector heading @export_group("Legacy GROW - Buff"). This organizes fields; it does not change their values or gameplay.
@export_group("Legacy GROW - Buff")


# --------------------------------------------------
# 1. DAMAGE
# --------------------------------------------------

### Inspector heading @export_subgroup("1. Damage"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("1. Damage")

### grow_enable_damage: Legacy food-effect data for grow enable damage. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_enable_damage: bool = true:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set grow_enable_damage to value.
		grow_enable_damage = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### damage_bonus: Legacy food-effect data for damage bonus. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var damage_bonus: float = 10.0


# --------------------------------------------------
# 2. ENLARGE
# --------------------------------------------------

### Inspector heading @export_subgroup("2. Enlarge"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("2. Enlarge")

### grow_enable_enlarge: Legacy food-effect data for grow enable enlarge. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_enable_enlarge: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set grow_enable_enlarge to value.
		grow_enable_enlarge = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### grow_size_multiplier: Legacy food-effect data for grow size multiplier. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1.0, 10.0, 0.1)
var grow_size_multiplier: float = 2.5


# --------------------------------------------------
# 3. KNOCKBACK
# --------------------------------------------------

### Inspector heading @export_subgroup("3. Knockback"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("3. Knockback")

### grow_enable_knockback: Legacy food-effect data for grow enable knockback. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_enable_knockback: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set grow_enable_knockback to value.
		grow_enable_knockback = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### grow_knockback_strength: Legacy food-effect data for grow knockback strength. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 2000.0, 1.0)
var grow_knockback_strength: float = 250.0


# --------------------------------------------------
# 4. STUN
# --------------------------------------------------

### Inspector heading @export_subgroup("4. Stun"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("4. Stun")

### grow_enable_stun: Legacy food-effect data for grow enable stun. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_enable_stun: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set grow_enable_stun to value.
		grow_enable_stun = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

### grow_stun_duration: Legacy food-effect data for grow stun duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 30.0, 0.1)
var grow_stun_duration: float = 2.0


# --------------------------------------------------
# 5. FLOPPING TRAJECTORY
# --------------------------------------------------

### Inspector heading @export_subgroup("5. Flopping Trajectory"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("5. Flopping Trajectory")

### grow_enable_flopping: Legacy food-effect data for grow enable flopping. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_enable_flopping: bool = false:
	### Property setter: runs when this property is assigned. value is the incoming value; the body validates/stores it or refreshes the UI.
	set(value):
		### Set grow_enable_flopping to value.
		grow_enable_flopping = value
		### Ask the Inspector to rebuild this object property list after a setting changes.
		notify_property_list_changed()

# Maximum number of different enemies
# a single projectile can damage.
### grow_flop_max_hits: Legacy food-effect data for grow flop max hits. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 20, 1)
var grow_flop_max_hits: int = 5

# Maximum distance to search for
# another unhit enemy.
### grow_flop_bounce_range: Legacy food-effect data for grow flop bounce range. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(50.0, 1000.0, 10.0)
var grow_flop_bounce_range: float = 250.0

# Time needed to bounce toward
# the next enemy.
### grow_flop_bounce_duration: Legacy food-effect data for grow flop bounce duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.05, 2.0, 0.05)
var grow_flop_bounce_duration: float = 0.3

# Height of the curved bouncing path.
### grow_flop_bounce_height: Legacy food-effect data for grow flop bounce height. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 300.0, 5.0)
var grow_flop_bounce_height: float = 65.0

# When no other enemy is available,
# bounce randomly once before disappearing.
### grow_flop_random_fallback: Legacy food-effect data for grow flop random fallback. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var grow_flop_random_fallback: bool = true


# --------------------------------------------------
# GROW DURATION AND USES
# --------------------------------------------------

### Inspector heading @export_subgroup("Duration and Uses"). This organizes fields; it does not change their values or gameplay.
@export_subgroup("Duration and Uses")

# How long the player has to use the buff.
### buff_duration: Legacy food-effect data for buff duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 120.0, 0.5)
var buff_duration: float = 5.0

# Number of GLOW attacks that can use the buff.
### buff_uses: Legacy food-effect data for buff uses. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 100, 1)
var buff_uses: int = 1


# ==================================================
# WHOA — RISK AND REWARD
# ==================================================

### Inspector heading @export_group("Legacy WHOA - Risk and Reward"). This organizes fields; it does not change their values or gameplay.
@export_group("Legacy WHOA - Risk and Reward")

### whoa_energy_restore: Legacy food-effect data for whoa energy restore. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var whoa_energy_restore: float = 0.0

### whoa_energy_cost: Legacy food-effect data for whoa energy cost. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var whoa_energy_cost: float = 0.0

### whoa_debuff_duration: Legacy food-effect data for whoa debuff duration. Edit here only for a system that reads this field; the current feeding/category checks do not automatically apply every legacy effect.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var whoa_debuff_duration: float = 0.0


# ==================================================
# FOOD COMBINATION DATA
# ==================================================

# One original food counts as one ingredient.
# Existing combination data is retained.
# New GROW combination gameplay will be added later.

### Runtime state original_food_count starts as 1. A normal var is not an Inspector setting; functions below update it during play.
var original_food_count: int = 1

### Runtime state inherited_go_effects starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var inherited_go_effects: Array[Dictionary] = []

### Runtime state inherited_grow_effects starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var inherited_grow_effects: Array[Dictionary] = []
### Runtime state inherited_level1_stats starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var inherited_level1_stats: Array[Dictionary] = []


# ==================================================
# CHECK IF FOOD IS COMBINED
# ==================================================

### is_combined: Checks is combined and returns true/false; callers use the result to allow or reject the next action.
func is_combined() -> bool:
	### Return original_food_count > 1 to the caller and stop this function.
	return original_food_count > 1


# ==================================================
# CHECK FOOD CATEGORY
# ==================================================

### has_category: Checks has category and returns true/false; callers use the result to allow or reject the next action.
### Inputs: category: FoodCategory. Callers supply these values; a value after = is the fallback when omitted.
func has_category(
	category: FoodCategory
) -> bool:

	### Only run the indented branch when food_rarity == FoodRarity.NORMAL. Comparisons/and/or below decide eligibility.
	if food_rarity == FoodRarity.NORMAL:
		### Return normal_category == category to the caller and stop this function.
		return normal_category == category

	# Legendary foods may belong to
	# multiple food categories.
	### Return ( legendary_categories & (1 << category) ) != 0 to the caller and stop this function.
	return (
		legendary_categories
		& (1 << category)
	) != 0


# ==================================================
# GET FOOD CATEGORY NAMES
# ==================================================

### get_selected_category_names: Returns selected category names. Follow the statements below for the exact conditions and data changes.
func get_selected_category_names() -> Array[String]:

	### Local variable category_names starts as an empty ordered list.
	var category_names: Array[String] = []

	### Only run the indented branch when food_rarity == FoodRarity.NORMAL. Comparisons/and/or below decide eligibility.
	if food_rarity == FoodRarity.NORMAL:

		### Add an item to the end of this ordered list. category_names.append( FoodCategory.keys()[normal_category] )
		category_names.append(
			FoodCategory.keys()[normal_category]
		)

	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:

		### Repeat the indented block for category in FoodCategory.size(). The loop variable changes on each pass.
		for category in FoodCategory.size():

			### Only run the indented branch when has_category(category). Comparisons/and/or below decide eligibility.
			if has_category(category):

				### Add an item to the end of this ordered list. category_names.append( FoodCategory.keys()[category] )
				category_names.append(
					FoodCategory.keys()[category]
				)

	### Return category_names to the caller and stop this function.
	return category_names


### has_level1_nutrition_category: Checks has level1 nutrition category and returns true/false; callers use the result to allow or reject the next action.
func has_level1_nutrition_category() -> bool:

	### Return ( has_category(FoodCategory.GO) or has_category(FoodCategory.GLOW) or has_category(FoodCategory.GROW) ) to the caller and stop this function.
	return (
		has_category(FoodCategory.GO)
		or has_category(FoodCategory.GLOW)
		or has_category(FoodCategory.GROW)
	)


### get_level1_categories: Returns level1 categories. Follow the statements below for the exact conditions and data changes.
func get_level1_categories() -> Array[int]:

	### Local variable categories starts as an empty ordered list.
	var categories: Array[int] = []

	### Repeat the indented block for category in [ FoodCategory.GO, FoodCategory.GLOW, FoodCategory.GROW ]. The loop variable changes on each pass.
	for category in [
		FoodCategory.GO,
		FoodCategory.GLOW,
		FoodCategory.GROW
	]:

		### Only run the indented branch when has_category(category). Comparisons/and/or below decide eligibility.
		if has_category(category):
			### Add an item to the end of this ordered list. categories.append(category)
			categories.append(category)

	### Return categories to the caller and stop this function.
	return categories


# ==================================================
# LEVEL 1 FOOD STAT LOOKUP
# ==================================================
#
# Returns the properties for ONE category.
#
# GO   = 0
# GLOW = 1
# GROW = 2
#
# Returns {} when the food does not contain
# the requested category.
# ==================================================

### get_level1_stats: Returns level1 stats. Follow the statements below for the exact conditions and data changes.
### Inputs: category: int. Callers supply these values; a value after = is the fallback when omitted.
func get_level1_stats(category: int) -> Dictionary:

	### Only run the indented branch when not has_level1_nutrition_category(). Comparisons/and/or below decide eligibility.
	if not has_level1_nutrition_category():
		### Return an empty key/value dictionary to the caller and stop this function.
		return {}

	### Local variable statistics starts as an empty key/value dictionary.
	var statistics: Dictionary = {}

	### Choose a branch by comparing category with the patterns below; _ is the default pattern.
	match category:

		### Match this case/pattern FoodCategory.GO, then run its indented block.
		FoodCategory.GO:

			### Only run the indented branch when not has_category(FoodCategory.GO). Comparisons/and/or below decide eligibility.
			if not has_category(FoodCategory.GO):
				### Return an empty key/value dictionary to the caller and stop this function.
				return {}

			### Set statistics to { "nutrition_restore": l1_go_nutrition_restore, "charge_gain": l1_go_charge_gain, "throw_damage": l1_go_throw_damage, "buff_id": _get_lev....
			statistics = {
				"nutrition_restore":
					l1_go_nutrition_restore,
				"charge_gain":
					l1_go_charge_gain,
				"throw_damage":
					l1_go_throw_damage,
				"buff_id":
					_get_level1_buff_name(l1_go_buff),
				"buff_duration":
					l1_go_buff_duration,
				"buff_strength":
					l1_go_buff_strength
			}

		### Match this case/pattern FoodCategory.GLOW, then run its indented block.
		FoodCategory.GLOW:

			### Only run the indented branch when not has_category(FoodCategory.GLOW). Comparisons/and/or below decide eligibility.
			if not has_category(FoodCategory.GLOW):
				### Return an empty key/value dictionary to the caller and stop this function.
				return {}

			### Set statistics to { "nutrition_restore": l1_glow_nutrition_restore, "charge_gain": l1_glow_charge_gain, "throw_damage": l1_glow_throw_damage, "buff_id": _g....
			statistics = {
				"nutrition_restore":
					l1_glow_nutrition_restore,
				"charge_gain":
					l1_glow_charge_gain,
				"throw_damage":
					l1_glow_throw_damage,
				"buff_id":
					_get_level1_buff_name(l1_glow_buff),
				"buff_duration":
					l1_glow_buff_duration,
				"buff_strength":
					l1_glow_buff_strength
			}

		### Match this case/pattern FoodCategory.GROW, then run its indented block.
		FoodCategory.GROW:

			### Only run the indented branch when not has_category(FoodCategory.GROW). Comparisons/and/or below decide eligibility.
			if not has_category(FoodCategory.GROW):
				### Return an empty key/value dictionary to the caller and stop this function.
				return {}

			### Set statistics to { "nutrition_restore": l1_grow_nutrition_restore, "charge_gain": l1_grow_charge_gain, "throw_damage": l1_grow_throw_damage, "buff_id": _g....
			statistics = {
				"nutrition_restore":
					l1_grow_nutrition_restore,
				"charge_gain":
					l1_grow_charge_gain,
				"throw_damage":
					l1_grow_throw_damage,
				"buff_id":
					_get_level1_buff_name(l1_grow_buff),
				"buff_duration":
					l1_grow_buff_duration,
				"buff_strength":
					l1_grow_buff_strength
			}

		### Match this case/pattern _, then run its indented block.
		_:
			### Return an empty key/value dictionary to the caller and stop this function.
			return {}

	### Set statistics["category"] to category.
	statistics["category"] = category
	### Set statistics["food_name"] to food_name.
	statistics["food_name"] = food_name

	### Return statistics to the caller and stop this function.
	return statistics


# ==================================================
# LEVEL 1 ALL FOOD STATS
# ==================================================

### get_all_level1_stats: Returns all level1 stats. Follow the statements below for the exact conditions and data changes.
func get_all_level1_stats() -> Array[Dictionary]:

	### Local variable results starts as an empty ordered list.
	var results: Array[Dictionary] = []

	### Repeat the indented block for category in get_level1_categories(). The loop variable changes on each pass.
	for category in get_level1_categories():

		### Local variable statistics starts as ( get_level1_stats(category) ).
		var statistics: Dictionary = (
			get_level1_stats(category)
		)

		### Only run the indented branch when not statistics.is_empty(). Comparisons/and/or below decide eligibility.
		if not statistics.is_empty():
			### Add an item to the end of this ordered list. results.append(statistics)
			results.append(statistics)

	### Return results to the caller and stop this function.
	return results


# ==================================================
# LEVEL 1 BUFF NAME
# ==================================================

### _get_level1_buff_name: Returns level1 buff name. Follow the statements below for the exact conditions and data changes.
### Inputs: buff: Level1Buff. Callers supply these values; a value after = is the fallback when omitted.
func _get_level1_buff_name(
	buff: Level1Buff
) -> String:

	### Choose a branch by comparing buff with the patterns below; _ is the default pattern.
	match buff:

		### Match this case/pattern Level1Buff.DAMAGE_BOOST, then run its indented block.
		Level1Buff.DAMAGE_BOOST:
			### Return "damage_boost" to the caller and stop this function.
			return "damage_boost"

		### Match this case/pattern Level1Buff.SPEED_BOOST, then run its indented block.
		Level1Buff.SPEED_BOOST:
			### Return "speed_boost" to the caller and stop this function.
			return "speed_boost"

		### Match this case/pattern Level1Buff.COOLDOWN_REDUCTION, then run its indented block.
		Level1Buff.COOLDOWN_REDUCTION:
			### Return "cooldown_reduction" to the caller and stop this function.
			return "cooldown_reduction"

		### Match this case/pattern Level1Buff.KNOCKBACK, then run its indented block.
		Level1Buff.KNOCKBACK:
			### Return "knockback" to the caller and stop this function.
			return "knockback"

		### Match this case/pattern Level1Buff.STUN, then run its indented block.
		Level1Buff.STUN:
			### Return "stun" to the caller and stop this function.
			return "stun"

		### Match this case/pattern Level1Buff.FREEZE, then run its indented block.
		Level1Buff.FREEZE:
			### Return "freeze" to the caller and stop this function.
			return "freeze"

		### Match this case/pattern Level1Buff.BURN, then run its indented block.
		Level1Buff.BURN:
			### Return "burn" to the caller and stop this function.
			return "burn"

	### Return "" to the caller and stop this function.
	return ""


# ==================================================
# GO — GET OWN EFFECTS
# ==================================================

### get_own_go_effects: Returns own go effects. Follow the statements below for the exact conditions and data changes.
func get_own_go_effects() -> Array[Dictionary]:

	### Local variable effects starts as an empty ordered list.
	var effects: Array[Dictionary] = []

	### Only run the indented branch when not has_category(FoodCategory.GO). Comparisons/and/or below decide eligibility.
	if not has_category(FoodCategory.GO):
		### Return effects to the caller and stop this function.
		return effects

	# ----------------------------------------------
	# INSTANT ENERGY RESTORATION
	# ----------------------------------------------

	### Only run the indented branch when energy_restore > 0.0. Comparisons/and/or below decide eligibility.
	if energy_restore > 0.0:

		### Add an item to the end of this ordered list. effects.append({ "type": "instant_restore", "amount": energy_restore })
		effects.append({
			"type": "instant_restore",
			"amount": energy_restore
		})

	# ----------------------------------------------
	# ENERGY OVER TIME
	# ----------------------------------------------

	### Only run the indented branch when enable_energy_over_time. Comparisons/and/or below decide eligibility.
	if enable_energy_over_time:

		### Add an item to the end of this ordered list. effects.append({ "type": "energy_over_time", "rate": energy_over_time_rate, "duration": energy_over_time_duration })
		effects.append({
			"type": "energy_over_time",
			"rate": energy_over_time_rate,
			"duration": energy_over_time_duration
		})

	# ----------------------------------------------
	# REGENERATION BOOST
	# ----------------------------------------------

	### Only run the indented branch when enable_regeneration_boost. Comparisons/and/or below decide eligibility.
	if enable_regeneration_boost:

		### Add an item to the end of this ordered list. effects.append({ "type": "regeneration_boost", "bonus": regeneration_bonus, "duration": regeneration_boost_duration })
		effects.append({
			"type": "regeneration_boost",
			"bonus": regeneration_bonus,
			"duration": regeneration_boost_duration
		})

	# ----------------------------------------------
	# ENERGY DISCOUNT
	# ----------------------------------------------

	### Only run the indented branch when enable_energy_discount. Comparisons/and/or below decide eligibility.
	if enable_energy_discount:

		### Add an item to the end of this ordered list. effects.append({ "type": "energy_discount", "percent": energy_discount_percent, "duration": energy_discount_duration })
		effects.append({
			"type": "energy_discount",
			"percent": energy_discount_percent,
			"duration": energy_discount_duration
		})

	# ----------------------------------------------
	# ENERGY PROTECTION
	# ----------------------------------------------

	### Only run the indented branch when enable_energy_protection. Comparisons/and/or below decide eligibility.
	if enable_energy_protection:

		### Add an item to the end of this ordered list. effects.append({ "type": "energy_protection", "charges": energy_protection_charges })
		effects.append({
			"type": "energy_protection",
			"charges": energy_protection_charges
		})

	### Return effects to the caller and stop this function.
	return effects


# ==================================================
# GO — GET ALL EFFECTS
# ==================================================

### get_all_go_effects: Returns all go effects. Follow the statements below for the exact conditions and data changes.
func get_all_go_effects() -> Array[Dictionary]:

	### Local variable effects starts as ( get_own_go_effects() ).
	var effects: Array[Dictionary] = (
		get_own_go_effects()
	)

	### Repeat the indented block for inherited_effect in inherited_go_effects. The loop variable changes on each pass.
	for inherited_effect in inherited_go_effects:

		### Add an item to the end of this ordered list. effects.append( inherited_effect.duplicate(true) )
		effects.append(
			inherited_effect.duplicate(true)
		)

	### Return effects to the caller and stop this function.
	return effects


# ==================================================
# GO — ABSORB EFFECTS FROM ANOTHER FOOD
# ==================================================

### absorb_go_effects: Absorb go effects. Follow the statements below for the exact conditions and data changes.
### Inputs: effects: Array[Dictionary], food_count: int. Callers supply these values; a value after = is the fallback when omitted.
func absorb_go_effects(
	effects: Array[Dictionary],
	food_count: int
) -> void:

	### Repeat the indented block for effect in effects. The loop variable changes on each pass.
	for effect in effects:

		### Add an item to the end of this ordered list. inherited_go_effects.append( effect.duplicate(true) )
		inherited_go_effects.append(
			effect.duplicate(true)
		)

	### Increase original_food_count by food_count.
	original_food_count += food_count


# ==================================================
# GROW — GET OWN EFFECTS
# ==================================================

### get_own_grow_effects: Returns own grow effects. Follow the statements below for the exact conditions and data changes.
func get_own_grow_effects() -> Array[Dictionary]:

	### Local variable effects starts as an empty ordered list.
	var effects: Array[Dictionary] = []

	### Only run the indented branch when not has_category(FoodCategory.GROW). Comparisons/and/or below decide eligibility.
	if not has_category(FoodCategory.GROW):
		### Return effects to the caller and stop this function.
		return effects

	# ----------------------------------------------
	# 1. DAMAGE
	# ----------------------------------------------

	### Only run the indented branch when grow_enable_damage and damage_bonus > 0.0. Comparisons/and/or below decide eligibility.
	if grow_enable_damage and damage_bonus > 0.0:

		### Add an item to the end of this ordered list. effects.append({ "type": "damage", "value": damage_bonus, "duration": buff_duration, "uses": buff_uses })
		effects.append({
			"type": "damage",
			"value": damage_bonus,
			"duration": buff_duration,
			"uses": buff_uses
		})

	# ----------------------------------------------
	# 2. ENLARGE
	# ----------------------------------------------

	### Only run the indented branch when ( grow_enable_enlarge and grow_size_multiplier > 1.0 ). Comparisons/and/or below decide eligibility.
	if (
		grow_enable_enlarge
		and grow_size_multiplier > 1.0
	):

		### Add an item to the end of this ordered list. effects.append({ "type": "enlarge", "value": grow_size_multiplier, "duration": buff_duration, "uses": buff_uses })
		effects.append({
			"type": "enlarge",
			"value": grow_size_multiplier,
			"duration": buff_duration,
			"uses": buff_uses
		})

	# ----------------------------------------------
	# 3. KNOCKBACK
	# ----------------------------------------------

	### Only run the indented branch when ( grow_enable_knockback and grow_knockback_strength > 0.0 ). Comparisons/and/or below decide eligibility.
	if (
		grow_enable_knockback
		and grow_knockback_strength > 0.0
	):

		### Add an item to the end of this ordered list. effects.append({ "type": "knockback", "value": grow_knockback_strength, "duration": buff_duration, "uses": buff_uses })
		effects.append({
			"type": "knockback",
			"value": grow_knockback_strength,
			"duration": buff_duration,
			"uses": buff_uses
		})

	# ----------------------------------------------
	# 4. STUN
	# ----------------------------------------------

	### Only run the indented branch when ( grow_enable_stun and grow_stun_duration > 0.0 ). Comparisons/and/or below decide eligibility.
	if (
		grow_enable_stun
		and grow_stun_duration > 0.0
	):

		### Add an item to the end of this ordered list. effects.append({ "type": "stun", "value": grow_stun_duration, "duration": buff_duration, "uses": buff_uses })
		effects.append({
			"type": "stun",
			"value": grow_stun_duration,
			"duration": buff_duration,
			"uses": buff_uses
		})

	# ----------------------------------------------
	# 5. FLOPPING TRAJECTORY
	# ----------------------------------------------

	### Only run the indented branch when grow_enable_flopping. Comparisons/and/or below decide eligibility.
	if grow_enable_flopping:

		### Add an item to the end of this ordered list. effects.append({ "type": "flopping", "value": float(grow_flop_max_hits), "duration": buff_duration, "uses": buff_uses, "settings": { "bou...
		effects.append({
			"type": "flopping",
			"value": float(grow_flop_max_hits),
			"duration": buff_duration,
			"uses": buff_uses,
			"settings": {
				"bounce_range": grow_flop_bounce_range,
				"bounce_duration": grow_flop_bounce_duration,
				"bounce_height": grow_flop_bounce_height,
				"random_fallback": grow_flop_random_fallback
			}
		})

	### Return effects to the caller and stop this function.
	return effects


# ==================================================
# GROW — GET ALL EFFECTS
# ==================================================

### get_all_grow_effects: Returns all grow effects. Follow the statements below for the exact conditions and data changes.
func get_all_grow_effects() -> Array[Dictionary]:

	### Local variable effects starts as ( get_own_grow_effects() ).
	var effects: Array[Dictionary] = (
		get_own_grow_effects()
	)

	### Repeat the indented block for inherited_effect in inherited_grow_effects. The loop variable changes on each pass.
	for inherited_effect in inherited_grow_effects:

		### Add an item to the end of this ordered list. effects.append( inherited_effect.duplicate(true) )
		effects.append(
			inherited_effect.duplicate(true)
		)

	### Return effects to the caller and stop this function.
	return effects


# ==================================================
# GROW — ABSORB EFFECTS FROM ANOTHER FOOD
# ==================================================

### absorb_grow_effects: Absorb grow effects. Follow the statements below for the exact conditions and data changes.
### Inputs: effects: Array[Dictionary], food_count: int. Callers supply these values; a value after = is the fallback when omitted.
func absorb_grow_effects(
	effects: Array[Dictionary],
	food_count: int
) -> void:

	### Repeat the indented block for effect in effects. The loop variable changes on each pass.
	for effect in effects:

		### Add an item to the end of this ordered list. inherited_grow_effects.append( effect.duplicate(true) )
		inherited_grow_effects.append(
			effect.duplicate(true)
		)

	### Increase original_food_count by food_count.
	original_food_count += food_count


# ==================================================
# DYNAMIC INSPECTOR VISIBILITY
# ==================================================

### _validate_property: Customizes Inspector property visibility/metadata. It does not itself apply a food effect during gameplay.
### Inputs: property: Dictionary. Callers supply these values; a value after = is the fallback when omitted.
func _validate_property(
	property: Dictionary
) -> void:

	# FIXED:
	# Do not use "name" as a local variable,
	# because Node already has a name property.

	### Local variable property_name starts as str( property.get("name", "") ).
	var property_name: String = str(
		property.get("name", "")
	)

	# ----------------------------------------------
	# FOOD CATEGORY SELECTION
	# ----------------------------------------------

	### Only run the indented branch when property_name == "normal_category". Comparisons/and/or below decide eligibility.
	if property_name == "normal_category":

		### Only run the indented branch when food_rarity != FoodRarity.NORMAL. Comparisons/and/or below decide eligibility.
		if food_rarity != FoodRarity.NORMAL:

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when property_name == "legendary_categories". Comparisons/and/or below decide eligibility.
	if property_name == "legendary_categories":

		### Only run the indented branch when food_rarity != FoodRarity.LEGENDARY. Comparisons/and/or below decide eligibility.
		if food_rarity != FoodRarity.LEGENDARY:

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when property_name.begins_with("l1_go_"). Comparisons/and/or below decide eligibility.
	if property_name.begins_with("l1_go_"):

		### Only run the indented branch when not has_category(FoodCategory.GO). Comparisons/and/or below decide eligibility.
		if not has_category(FoodCategory.GO):
			### Set property.usage & to ~PROPERTY_USAGE_EDITOR.
			property.usage &= ~PROPERTY_USAGE_EDITOR

		### Otherwise, try this condition: property_name in [ "l1_go_buff_duration", "l1_go_buff_strength" ] and l1_go_buff == Level1Buff.NONE. Comparisons/and/or below decide eligibility.
		elif property_name in [
			"l1_go_buff_duration",
			"l1_go_buff_strength"
		] and l1_go_buff == Level1Buff.NONE:
			### Set property.usage & to ~PROPERTY_USAGE_EDITOR.
			property.usage &= ~PROPERTY_USAGE_EDITOR

		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when property_name.begins_with("l1_glow_"). Comparisons/and/or below decide eligibility.
	if property_name.begins_with("l1_glow_"):

		### Only run the indented branch when not has_category(FoodCategory.GLOW). Comparisons/and/or below decide eligibility.
		if not has_category(FoodCategory.GLOW):
			### Set property.usage & to ~PROPERTY_USAGE_EDITOR.
			property.usage &= ~PROPERTY_USAGE_EDITOR

		### Otherwise, try this condition: property_name in [ "l1_glow_buff_duration", "l1_glow_buff_strength" ] and l1_glow_buff == Level1Buff.NONE. Comparisons/and/or below decide eligibility.
		elif property_name in [
			"l1_glow_buff_duration",
			"l1_glow_buff_strength"
		] and l1_glow_buff == Level1Buff.NONE:
			### Set property.usage & to ~PROPERTY_USAGE_EDITOR.
			property.usage &= ~PROPERTY_USAGE_EDITOR

		### Stop this function now; no later statements in this call run.
		return

	### Only run the indented branch when property_name.begins_with("l1_grow_"). Comparisons/and/or below decide eligibility.
	if property_name.begins_with("l1_grow_"):

		### Only run the indented branch when not has_category(FoodCategory.GROW). Comparisons/and/or below decide eligibility.
		if not has_category(FoodCategory.GROW):
			### Set property.usage & to ~PROPERTY_USAGE_EDITOR.
			property.usage &= ~PROPERTY_USAGE_EDITOR

		### Otherwise, try this condition: property_name in [ "l1_grow_buff_duration", "l1_grow_buff_strength" ] and l1_grow_buff == Level1Buff.NONE. Comparisons/and/or below decide eligibility.
		elif property_name in [
			"l1_grow_buff_duration",
			"l1_grow_buff_strength"
		] and l1_grow_buff == Level1Buff.NONE:
			### Set property.usage & to ~PROPERTY_USAGE_EDITOR.
			property.usage &= ~PROPERTY_USAGE_EDITOR

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# CATEGORY FLAGS
	# ----------------------------------------------

	### Local variable is_go starts as has_category( FoodCategory.GO ).
	var is_go: bool = has_category(
		FoodCategory.GO
	)

	### Local variable is_glow starts as has_category( FoodCategory.GLOW ).
	var is_glow: bool = has_category(
		FoodCategory.GLOW
	)

	### Local variable is_grow starts as has_category( FoodCategory.GROW ).
	var is_grow: bool = has_category(
		FoodCategory.GROW
	)

	### Local variable is_whoa starts as has_category( FoodCategory.WHOA ).
	var is_whoa: bool = has_category(
		FoodCategory.WHOA
	)

	# ==================================================
	# GO INSPECTOR PROPERTIES
	# ==================================================

	### Only run the indented branch when property_name in [ "energy_restore", "enable_energy_over_time", "enable_regeneration_boost", "enable_energy_discount", "enable_energy_pro.... Comparisons/and/or below decide eligibility.
	if property_name in [
		"energy_restore",
		"enable_energy_over_time",
		"enable_regeneration_boost",
		"enable_energy_discount",
		"enable_energy_protection"
	]:

		### Only run the indented branch when not is_go. Comparisons/and/or below decide eligibility.
		if not is_go:

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# ENERGY OVER TIME
	# ----------------------------------------------

	### Only run the indented branch when property_name in [ "energy_over_time_rate", "energy_over_time_duration" ]. Comparisons/and/or below decide eligibility.
	if property_name in [
		"energy_over_time_rate",
		"energy_over_time_duration"
	]:

		### Only run the indented branch when ( not is_go or not enable_energy_over_time ). Comparisons/and/or below decide eligibility.
		if (
			not is_go
			or not enable_energy_over_time
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# REGENERATION BOOST
	# ----------------------------------------------

	### Only run the indented branch when property_name in [ "regeneration_bonus", "regeneration_boost_duration" ]. Comparisons/and/or below decide eligibility.
	if property_name in [
		"regeneration_bonus",
		"regeneration_boost_duration"
	]:

		### Only run the indented branch when ( not is_go or not enable_regeneration_boost ). Comparisons/and/or below decide eligibility.
		if (
			not is_go
			or not enable_regeneration_boost
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# ENERGY DISCOUNT
	# ----------------------------------------------

	### Only run the indented branch when property_name in [ "energy_discount_percent", "energy_discount_duration" ]. Comparisons/and/or below decide eligibility.
	if property_name in [
		"energy_discount_percent",
		"energy_discount_duration"
	]:

		### Only run the indented branch when ( not is_go or not enable_energy_discount ). Comparisons/and/or below decide eligibility.
		if (
			not is_go
			or not enable_energy_discount
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# ENERGY PROTECTION
	# ----------------------------------------------

	### Only run the indented branch when property_name == "energy_protection_charges". Comparisons/and/or below decide eligibility.
	if property_name == "energy_protection_charges":

		### Only run the indented branch when ( not is_go or not enable_energy_protection ). Comparisons/and/or below decide eligibility.
		if (
			not is_go
			or not enable_energy_protection
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ==================================================
	# GLOW INSPECTOR PROPERTIES
	# ==================================================

	### Only run the indented branch when property_name in [ "energy_cost", "base_damage", "enable_freeze", "enable_stun", "enable_burn", "enable_knockback" ]. Comparisons/and/or below decide eligibility.
	if property_name in [
		"energy_cost",
		"base_damage",
		"enable_freeze",
		"enable_stun",
		"enable_burn",
		"enable_knockback"
	]:

		### Only run the indented branch when not is_glow. Comparisons/and/or below decide eligibility.
		if not is_glow:

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# FREEZE
	# ----------------------------------------------

	### Only run the indented branch when property_name == "freeze_duration". Comparisons/and/or below decide eligibility.
	if property_name == "freeze_duration":

		### Only run the indented branch when ( not is_glow or not enable_freeze ). Comparisons/and/or below decide eligibility.
		if (
			not is_glow
			or not enable_freeze
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# STUN
	# ----------------------------------------------

	### Only run the indented branch when property_name == "stun_duration". Comparisons/and/or below decide eligibility.
	if property_name == "stun_duration":

		### Only run the indented branch when ( not is_glow or not enable_stun ). Comparisons/and/or below decide eligibility.
		if (
			not is_glow
			or not enable_stun
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# BURN
	# ----------------------------------------------

	### Only run the indented branch when property_name in [ "burn_tick_damage", "burn_duration", "burn_tick_count", "burn_tick_interval" ]. Comparisons/and/or below decide eligibility.
	if property_name in [
		"burn_tick_damage",
		"burn_duration",
		"burn_tick_count",
		"burn_tick_interval"
	]:

		### Only run the indented branch when ( not is_glow or not enable_burn ). Comparisons/and/or below decide eligibility.
		if (
			not is_glow
			or not enable_burn
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# KNOCKBACK
	# ----------------------------------------------

	### Only run the indented branch when property_name == "knockback_strength". Comparisons/and/or below decide eligibility.
	if property_name == "knockback_strength":

		### Only run the indented branch when ( not is_glow or not enable_knockback ). Comparisons/and/or below decide eligibility.
		if (
			not is_glow
			or not enable_knockback
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ==================================================
	# GROW INSPECTOR PROPERTIES
	# ==================================================

	# Main GROW checkboxes and settings.
	### Only run the indented branch when property_name in [ "grow_enable_damage", "grow_enable_enlarge", "grow_enable_knockback", "grow_enable_stun", "grow_enable_flopping", "buf.... Comparisons/and/or below decide eligibility.
	if property_name in [
		"grow_enable_damage",
		"grow_enable_enlarge",
		"grow_enable_knockback",
		"grow_enable_stun",
		"grow_enable_flopping",
		"buff_duration",
		"buff_uses"
	]:

		### Only run the indented branch when not is_grow. Comparisons/and/or below decide eligibility.
		if not is_grow:

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# 1. DAMAGE
	# ----------------------------------------------

	### Only run the indented branch when property_name == "damage_bonus". Comparisons/and/or below decide eligibility.
	if property_name == "damage_bonus":

		### Only run the indented branch when ( not is_grow or not grow_enable_damage ). Comparisons/and/or below decide eligibility.
		if (
			not is_grow
			or not grow_enable_damage
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# 2. ENLARGE
	# ----------------------------------------------

	### Only run the indented branch when property_name == "grow_size_multiplier". Comparisons/and/or below decide eligibility.
	if property_name == "grow_size_multiplier":

		### Only run the indented branch when ( not is_grow or not grow_enable_enlarge ). Comparisons/and/or below decide eligibility.
		if (
			not is_grow
			or not grow_enable_enlarge
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# 3. KNOCKBACK
	# ----------------------------------------------

	### Only run the indented branch when property_name == "grow_knockback_strength". Comparisons/and/or below decide eligibility.
	if property_name == "grow_knockback_strength":

		### Only run the indented branch when ( not is_grow or not grow_enable_knockback ). Comparisons/and/or below decide eligibility.
		if (
			not is_grow
			or not grow_enable_knockback
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# 4. STUN
	# ----------------------------------------------

	### Only run the indented branch when property_name == "grow_stun_duration". Comparisons/and/or below decide eligibility.
	if property_name == "grow_stun_duration":

		### Only run the indented branch when ( not is_grow or not grow_enable_stun ). Comparisons/and/or below decide eligibility.
		if (
			not is_grow
			or not grow_enable_stun
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ----------------------------------------------
	# 5. FLOPPING TRAJECTORY
	# ----------------------------------------------

	### Only run the indented branch when property_name in [ "grow_flop_max_hits", "grow_flop_bounce_range", "grow_flop_bounce_duration", "grow_flop_bounce_height", "grow_flop_ran.... Comparisons/and/or below decide eligibility.
	if property_name in [
		"grow_flop_max_hits",
		"grow_flop_bounce_range",
		"grow_flop_bounce_duration",
		"grow_flop_bounce_height",
		"grow_flop_random_fallback"
	]:

		### Only run the indented branch when ( not is_grow or not grow_enable_flopping ). Comparisons/and/or below decide eligibility.
		if (
			not is_grow
			or not grow_enable_flopping
		):

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return

	# ==================================================
	# WHOA INSPECTOR PROPERTIES
	# ==================================================

	### Only run the indented branch when property_name in [ "whoa_energy_restore", "whoa_energy_cost", "whoa_debuff_duration" ]. Comparisons/and/or below decide eligibility.
	if property_name in [
		"whoa_energy_restore",
		"whoa_energy_cost",
		"whoa_debuff_duration"
	]:

		### Only run the indented branch when not is_whoa. Comparisons/and/or below decide eligibility.
		if not is_whoa:

			### Set property.usage to ( PROPERTY_USAGE_NO_EDITOR ).
			property.usage = (
				PROPERTY_USAGE_NO_EDITOR
			)

		### Stop this function now; no later statements in this call run.
		return
