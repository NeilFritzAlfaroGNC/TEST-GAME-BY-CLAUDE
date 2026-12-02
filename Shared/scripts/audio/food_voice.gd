### SCRIPT PURPOSE: Plays the spoken food names when food is clicked, held or dragged in gameplay and Codex.
### HOW TO EDIT: Open Shared/scenes/audio/food_voice.tscn; edit Voices to assign each recording. Rice and Bean have separate keys. Duplicate Event Delay stops one gesture repeating the voice.
### USED BY: res://Shared/scenes/audio/food_voice.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit AudioStreamPlayer: this base supplies the node/resource behavior used by the script.
extends AudioStreamPlayer
## One voice channel for food interactions everywhere in the game.
### Declare food_voice_started(food_id: StringName), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal food_voice_started(food_id: StringName)

### voice_enabled: Enable/disable spoken food names without changing other game sounds.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var voice_enabled: bool = true
### duplicate_event_delay: Duplicate event delay timing; seconds are used unless the export hint or calculation below specifies another unit.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_range(0.0, 1.0, 0.01) var duplicate_event_delay: float = 0.15
### voices: Food ID to AudioStream map; assign the corresponding recording for each food, including separate Rice/Bean keys.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var voices: Dictionary[StringName, AudioStream] = {
	&"apple": preload("res://Shared/assets/Voice Over/Food Voice/Apple.mp3"),
	&"avocado": preload("res://Shared/assets/Voice Over/Food Voice/Avocado.mp3"),
	&"banana": preload("res://Shared/assets/Voice Over/Food Voice/Banana.mp3"),
	&"bean": preload("res://Shared/assets/Voice Over/Food Voice/Bean.mp3"),
	&"beefstake": preload("res://Shared/assets/Voice Over/Food Voice/Beef steak.mp3"),
	&"biscuit": preload("res://Shared/assets/Voice Over/Food Voice/Biscuit.mp3"),
	&"bread": preload("res://Shared/assets/Voice Over/Food Voice/Bread.mp3"),
	&"broccoli": preload("res://Shared/assets/Voice Over/Food Voice/Broccoli.mp3"),
	&"carrot": preload("res://Shared/assets/Voice Over/Food Voice/Carrot.mp3"),
	&"chicken": preload("res://Shared/assets/Voice Over/Food Voice/Chicken.mp3"),
	&"corn": preload("res://Shared/assets/Voice Over/Food Voice/Corn.mp3"),
	&"crab": preload("res://Shared/assets/Voice Over/Food Voice/Crab.mp3"),
	&"egg": preload("res://Shared/assets/Voice Over/Food Voice/Hard Boiled Egg.mp3"),
	&"eggplant": preload("res://Shared/assets/Voice Over/Food Voice/Eggplant.mp3"),
	&"fish": preload("res://Shared/assets/Voice Over/Food Voice/Fish.mp3"),
	&"mango": preload("res://Shared/assets/Voice Over/Food Voice/Mango.mp3"),
	&"milk": preload("res://Shared/assets/Voice Over/Food Voice/Milk.mp3"),
	&"mungo_bean": preload("res://Shared/assets/Voice Over/Food Voice/Mungo Bean.mp3"),
	&"noodle": preload("res://Shared/assets/Voice Over/Food Voice/Noodles.mp3"),
	&"oats": preload("res://Shared/assets/Voice Over/Food Voice/Oats.mp3"),
	&"pancake": preload("res://Shared/assets/Voice Over/Food Voice/Pancake.mp3"),
	&"papaya": preload("res://Shared/assets/Voice Over/Food Voice/Papaya.mp3"),
	&"pineapple": preload("res://Shared/assets/Voice Over/Food Voice/Pineapple.mp3"),
	&"potato": preload("res://Shared/assets/Voice Over/Food Voice/Potato.mp3"),
	&"rice": preload("res://Shared/assets/Voice Over/Food Voice/Rice.mp3"),
	&"shrimp": preload("res://Shared/assets/Voice Over/Food Voice/Shrimp.mp3"),
	&"strawberry": preload("res://Shared/assets/Voice Over/Food Voice/Strawberry.mp3"),
	&"sweet_potato": preload("res://Shared/assets/Voice Over/Food Voice/Sweet Potato.mp3"),
	&"taro_root": preload("res://Shared/assets/Voice Over/Food Voice/Taro Root.mp3"),
	&"tofu": preload("res://Shared/assets/Voice Over/Food Voice/Tofu.mp3")
}

### Runtime state _last_food is declared here; its type constrains values assigned later. A normal var is not an Inspector setting; functions below update it during play.
var _last_food: StringName
### Runtime state _last_started_ms starts as -10000. A normal var is not an Inspector setting; functions below update it during play.
var _last_started_ms: int = -10000


### _food_id: Food id. Follow the statements below for the exact conditions and data changes.
### Inputs: value: String. Callers supply these values; a value after = is the fallback when omitted.
func _food_id(value: String) -> StringName:
	### Local variable id starts as value.strip_edges().to_lower().replace(" ", "_").replace("-", "_").trim_suffix("_cafeteria").
	var id := value.strip_edges().to_lower().replace(" ", "_").replace("-", "_").trim_suffix("_cafeteria")
	### Local variable aliases starts as {"beans": "bean", "oat": "oats", "checken": "chicken", "hard_boiled_egg": "egg", "noodles": "noodle", "beefsteak": "beefstake", "beef_steak": "beefstake", "mung_bean": "mungo_bean"}.
	var aliases := {"beans": "bean", "oat": "oats", "checken": "chicken", "hard_boiled_egg": "egg", "noodles": "noodle", "beefsteak": "beefstake", "beef_steak": "beefstake", "mung_bean": "mungo_bean"}
	### Return StringName(aliases.get(id, id)) to the caller and stop this function.
	return StringName(aliases.get(id, id))


### play_food: Plays food. Follow the statements below for the exact conditions and data changes.
### Inputs: food_name: String. Callers supply these values; a value after = is the fallback when omitted.
func play_food(food_name: String) -> bool:
	### Only run the indented branch when not voice_enabled. Comparisons/and/or below decide eligibility.
	if not voice_enabled:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable id starts as _food_id(food_name).
	var id := _food_id(food_name)
	### Local variable clip starts as voices.get(id) as AudioStream.
	var clip := voices.get(id) as AudioStream
	### Only run the indented branch when clip == null. Comparisons/and/or below decide eligibility.
	if clip == null:
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Local variable now starts as Time.get_ticks_msec().
	var now := Time.get_ticks_msec()
	### Only run the indented branch when id == _last_food and (playing or now - _last_started_ms < int(duplicate_event_delay * 1000.0)). Comparisons/and/or below decide eligibility.
	if id == _last_food and (playing or now - _last_started_ms < int(duplicate_event_delay * 1000.0)):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Only run the indented branch when clip is AudioStreamMP3 and clip.loop. Comparisons/and/or below decide eligibility.
	if clip is AudioStreamMP3 and clip.loop:
		### Set clip to clip.duplicate() as AudioStreamMP3.
		clip = clip.duplicate() as AudioStreamMP3
		### Set clip.loop to false (disabled/no).
		clip.loop = false
	### Run stop(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	stop()
	### Set stream to clip.
	stream = clip
	### Set _last_food to id.
	_last_food = id
	### Set _last_started_ms to now.
	_last_started_ms = now
	### Run play(). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	play()
	### Broadcast this event to connected listeners: food_voice_started.emit(id). Listeners may update UI, count progress or finish the run.
	food_voice_started.emit(id)
	### Return true (enabled/yes) to the caller and stop this function.
	return true


### play_node: Plays node. Follow the statements below for the exact conditions and data changes.
### Inputs: food: Node. Callers supply these values; a value after = is the fallback when omitted.
func play_node(food: Node) -> bool:
	### Only run the indented branch when not is_instance_valid(food). Comparisons/and/or below decide eligibility.
	if not is_instance_valid(food):
		### Return false (disabled/no) to the caller and stop this function.
		return false
	### Only run the indented branch when food is FoodData and not food.food_name.strip_edges().is_empty(). Comparisons/and/or below decide eligibility.
	if food is FoodData and not food.food_name.strip_edges().is_empty():
		### Return play_food(food.food_name) to the caller and stop this function.
		return play_food(food.food_name)
	### Only run the indented branch when not food.scene_file_path.is_empty(). Comparisons/and/or below decide eligibility.
	if not food.scene_file_path.is_empty():
		### Return play_food(food.scene_file_path.get_file().get_basename()) to the caller and stop this function.
		return play_food(food.scene_file_path.get_file().get_basename())
	### Return false (disabled/no) to the caller and stop this function.
	return false


### play_entry: Plays entry. Follow the statements below for the exact conditions and data changes.
### Inputs: entry: Resource. Callers supply these values; a value after = is the fallback when omitted.
func play_entry(entry: Resource) -> bool:
	### Only run the indented branch when entry is CodexEntryData and entry.category == &"healthy_foods". Comparisons/and/or below decide eligibility.
	if entry is CodexEntryData and entry.category == &"healthy_foods":
		### Return play_food(String(entry.id)) to the caller and stop this function.
		return play_food(String(entry.id))
	### Return false (disabled/no) to the caller and stop this function.
	return false
