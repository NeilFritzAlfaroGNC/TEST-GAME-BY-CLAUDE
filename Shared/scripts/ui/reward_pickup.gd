### SCRIPT PURPOSE: Provides the reusable reward button template and totals gold entries in collected rewards.
### HOW TO EDIT: Edit Shared/scenes/ui/reward_pickup.tscn and coin.tscn for pickup art. The gold reward prefix is a data format shared with reward commit code.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted

### Constant COIN = the resource loaded from "res://Shared/scenes/ui/coin.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const COIN := preload("res://Shared/scenes/ui/coin.tscn")


### create: Creates or obtains . Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
static func create() -> Button:
	### Return the resource loaded from "res://Shared/scenes/ui/reward_pickup.tscn").instantiate() as Button to the caller and stop this function.
	return preload("res://Shared/scenes/ui/reward_pickup.tscn").instantiate() as Button



### gold_total: Gold total. Follow the statements below for the exact conditions and data changes.
### Inputs: rewards: Array[StringName]. Callers supply these values; a value after = is the fallback when omitted.
static func gold_total(rewards: Array[StringName]) -> int:
	### Local variable total starts as 0.
	var total := 0
	### Repeat the indented block for reward in rewards. The loop variable changes on each pass.
	for reward in rewards:
		### Only run the indented branch when String(reward).begins_with("gold:"). Comparisons/and/or below decide eligibility.
		if String(reward).begins_with("gold:"):
			### Increase total by the larger value from maxi(0, int(String(reward).get_slice(":", 1))).
			total += maxi(0, int(String(reward).get_slice(":", 1)))
	### Return total to the caller and stop this function.
	return total
