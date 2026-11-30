### SCRIPT PURPOSE: Spawns mystery token and animated coin pickups, accepts manual clicks and delays automatic collection until configured.
### HOW TO EDIT: Edit Pickup Mode, Automatic Pickup Delay, token/coin chances and Coins Per Drop on CodexTokenDrops. Victory commits rewards; discard removes unconfirmed rewards after a loss.
### USED BY: res://Level3/scenes/battle/battle_scene_level3.tscn, res://Level2/scenes/battle/battle_scene_level2_canteen.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit CanvasLayer: this base supplies the node/resource behavior used by the script.
extends CanvasLayer

### Constant TOKENS = the resource loaded from "res://Shared/scripts/codex/codex_token_unlocks.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const TOKENS := preload("res://Shared/scripts/codex/codex_token_unlocks.gd")
### Constant PICKUP = the resource loaded from "res://Shared/scripts/ui/reward_pickup.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const PICKUP := preload("res://Shared/scripts/ui/reward_pickup.gd")
### Constant SHOP_STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP_STATE := preload("res://Shared/scripts/shop/shop_state.gd")

### Named choices: enum PickupMode { MANUAL, AUTOMATIC, ON_VICTORY }. These numeric enum values may be saved in resources; reordering existing choices can reinterpret saved values.
enum PickupMode { MANUAL, AUTOMATIC, ON_VICTORY }

### token_pickup_mode: Choose the pickup policy; automatic mode still allows clicking before its delay expires.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var token_pickup_mode: PickupMode = PickupMode.AUTOMATIC
### automatic_pickup_delay: Seconds a pickup remains available for manual clicking before automatic collection.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 30.0, 0.1, "or_greater", "suffix:s") var automatic_pickup_delay := 1.0
### drop_chance: Token drop probability from 0 to 1; reward eligibility still excludes already unlocked/reserved rewards.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 1.0, 0.01) var drop_chance := 0.25

### Inspector heading @export_group("Pickup Presentation"). This organizes fields; it does not change their values or gameplay.
@export_group("Pickup Presentation")
### pickup_scene: Scene template(s) for pickup scene. Assign compatible .tscn resources in the Inspector rather than image files.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var pickup_scene: PackedScene = preload("res://Shared/scenes/ui/reward_pickup.tscn")
### coin_drop_offset: Coin drop offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var coin_drop_offset := Vector2(22,0)
### token_drop_offset: Token drop offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var token_drop_offset := Vector2(-22,0)
### pickup_origin_offset: Pickup origin offset layout/position value. Check whether the caller applies it at runtime before moving saved nodes.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var pickup_origin_offset := Vector2(20,40)
### manual_victory_pickup_time: Time allowed for manual pickup handling during victory before the final collection step.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0,30.0,0.1,"suffix:s") var manual_victory_pickup_time: float = 4.0

### Inspector heading @export_group("Coin Drops"). This organizes fields; it does not change their values or gameplay.
@export_group("Coin Drops")
### coin_drop_chance: Coin drop probability from 0 to 1; 0.5 means a 50 percent chance per eligible offer.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 1.0, 0.01) var coin_drop_chance: float = 0.5
### coins_per_drop: Coins granted for one collected gold pickup after victory confirms the reward.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(1, 1000, 1) var coins_per_drop: int = 5

### Runtime state _drops starts as an empty key/value dictionary. A normal var is not an Inspector setting; functions below update it during play.
var _drops: Dictionary = {}
### Runtime state _pending starts as an empty ordered list. A normal var is not an Inspector setting; functions below update it during play.
var _pending: Array[StringName] = []


### offer: Offer. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: id: StringName, at: Vector2, allow_coin: bool = true. Callers supply these values; a value after = is the fallback when omitted.
func offer(id: StringName, at: Vector2, allow_coin: bool = true) -> void:
	### Only run the indented branch when allow_coin and randf() < coin_drop_chance. Comparisons/and/or below decide eligibility.
	if allow_coin and randf() < coin_drop_chance:
		### Run _spawn_pickup(StringName("gold:%d" % coins_per_drop), at + coin_drop_offset, true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
		_spawn_pickup(StringName("gold:%d" % coins_per_drop), at + coin_drop_offset, true)
	### Only run the indented branch when id == &"" or randf() >= drop_chance. Comparisons/and/or below decide eligibility.
	if id == &"" or randf() >= drop_chance:
		### Stop this function now; no later statements in this call run.
		return
	### Local variable reserved starts as _pending.duplicate().
	var reserved: Array[StringName] = _pending.duplicate()
	### Repeat the indented block for key: StringName in _drops.values(). The loop variable changes on each pass.
	for key: StringName in _drops.values():
		### Add an item to the end of this ordered list. reserved.append(key)
		reserved.append(key)
	### Local variable reward starts as TOKENS.reserve_reward(id, reserved).
	var reward := TOKENS.reserve_reward(id, reserved)
	### Only run the indented branch when reward == &"". Comparisons/and/or below decide eligibility.
	if reward == &"":
		### Stop this function now; no later statements in this call run.
		return
	### Run _spawn_pickup(reward, at + token_drop_offset, false). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_spawn_pickup(reward, at + token_drop_offset, false)


### _spawn_pickup: Spawns pickup. Follow the statements below for the exact conditions and data changes. Instantiation creates a runtime copy; edit the referenced .tscn for its template appearance.
### Inputs: reward: StringName, at: Vector2, gold: bool. Callers supply these values; a value after = is the fallback when omitted.
func _spawn_pickup(reward: StringName, at: Vector2, gold: bool) -> void:
	### Local variable pickup starts as a new node instance of pickup_scene.
	var pickup := pickup_scene.instantiate() as Button
	### Set pickup.tooltip_text to "Collect coins" if gold else "Collect token"; choose the first value when the condition is true, otherwise the second.
	pickup.tooltip_text = "Collect coins" if gold else "Collect token"
	### Run add_child(pickup). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	add_child(pickup)
	### Local variable bounds starts as get_viewport().get_visible_rect().
	var bounds := get_viewport().get_visible_rect()
	### Set pickup.position to (at - pickup_origin_offset).clamp(bounds.position, bounds.end - pickup.size). position is parent-local; global_position uses the canvas/world coordinate space.
	pickup.position = (at - pickup_origin_offset).clamp(bounds.position, bounds.end - pickup.size)
	### Set _drops[pickup] to reward.
	_drops[pickup] = reward
	### Connect this signal to its callback: pickup.pressed.connect(_collect.bind(pickup)). The callback runs when the event is emitted, not at connection time.
	pickup.pressed.connect(_collect.bind(pickup))
	### Only run the indented branch when token_pickup_mode == PickupMode.AUTOMATIC. Comparisons/and/or below decide eligibility.
	if token_pickup_mode == PickupMode.AUTOMATIC:
		### Local variable pickup_ref starts as weakref(pickup).
		var pickup_ref: WeakRef = weakref(pickup)
		### Connect this signal to its callback: get_tree().create_timer(automatic_pickup_delay, false).timeout.connect(func(): var button := pickup_ref.get_ref() as Button if button != .... The callback runs when the event is emitted, not at connection time.
		get_tree().create_timer(automatic_pickup_delay, false).timeout.connect(func():
			var button := pickup_ref.get_ref() as Button
			if button != null:
				_collect(button)
		)


### _collect: Collect. Follow the statements below for the exact conditions and data changes.
### Inputs: pickup: Button. Callers supply these values; a value after = is the fallback when omitted.
func _collect(pickup: Button) -> void:
	### Only run the indented branch when not _drops.has(pickup). Comparisons/and/or below decide eligibility.
	if not _drops.has(pickup):
		### Stop this function now; no later statements in this call run.
		return
	### Add an item to the end of this ordered list. _pending.append(_drops[pickup])
	_pending.append(_drops[pickup])
	### Remove the matching item/key from this collection. _drops.erase(pickup)
	_drops.erase(pickup)
	### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. pickup.queue_free()
	pickup.queue_free()


### discard: Removes unconfirmed battle pickups/rewards so a lost run does not grant them.
func discard() -> void:
	### Repeat the indented block for pickup: Button in _drops. The loop variable changes on each pass.
	for pickup: Button in _drops:
		### Remove this node safely at the end of the frame; later code must not keep using it without an instance-valid check. pickup.queue_free()
		pickup.queue_free()
	### Empty this list/dictionary before rebuilding it. _drops.clear()
	_drops.clear()
	### Empty this list/dictionary before rebuilding it. _pending.clear()
	_pending.clear()


### finish_victory: Collects remaining eligible pickups according to the pickup mode and commits confirmed rewards for a win.
func finish_victory() -> PackedStringArray:
	### Only run the indented branch when token_pickup_mode == PickupMode.ON_VICTORY. Comparisons/and/or below decide eligibility.
	if token_pickup_mode == PickupMode.ON_VICTORY:
		### Repeat the indented block for reward: StringName in _drops.values(). The loop variable changes on each pass.
		for reward: StringName in _drops.values():
			### Add an item to the end of this ordered list. _pending.append(reward)
			_pending.append(reward)
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Local variable remaining starts as automatic_pickup_delay if token_pickup_mode == PickupMode.AUTOMATIC else manual_victory_pickup_time; choose the first value when the condition is true, otherwise the second.
		var remaining := automatic_pickup_delay if token_pickup_mode == PickupMode.AUTOMATIC else manual_victory_pickup_time
		### Repeat while not _drops.is_empty() and remaining > 0.0 remains true; the body must make progress or wait to avoid an endless loop.
		while not _drops.is_empty() and remaining > 0.0:
			### Pause this function until get_tree().process_frame. Other scene processing can continue; this is not a whole-game sleep.
			await get_tree().process_frame
			### Only run the indented branch when not get_tree().paused. Comparisons/and/or below decide eligibility.
			if not get_tree().paused:
				### Decrease remaining by get_process_delta_time().
				remaining -= get_process_delta_time()
		### Only run the indented branch when token_pickup_mode == PickupMode.AUTOMATIC. Comparisons/and/or below decide eligibility.
		if token_pickup_mode == PickupMode.AUTOMATIC:
			### Repeat the indented block for reward: StringName in _drops.values(). The loop variable changes on each pass.
			for reward: StringName in _drops.values():
				### Add an item to the end of this ordered list. _pending.append(reward)
				_pending.append(reward)
	### Local variable rewards starts as TOKENS.commit_victory(_pending).
	var rewards := TOKENS.commit_victory(_pending)
	### Local variable coin_error starts as SHOP_STATE.award_drop_coins(self, PICKUP.gold_total(_pending)).
	var coin_error := SHOP_STATE.award_drop_coins(self, PICKUP.gold_total(_pending))
	### Only run the indented branch when coin_error != OK. Comparisons/and/or below decide eligibility.
	if coin_error != OK:
		### Write this diagnostic message to Godot Output/Debugger: push_error("Could not save dropped coins: " + error_string(coin_error)). This message alone does not change gameplay.
		push_error("Could not save dropped coins: " + error_string(coin_error))
	### Run discard(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	discard()
	### Return rewards to the caller and stop this function.
	return rewards
