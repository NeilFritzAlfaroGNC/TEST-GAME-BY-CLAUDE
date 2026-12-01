### SCRIPT PURPOSE: Keeps menu music, global clicks, eating sounds and result jingles available across scene changes.
### HOW TO EDIT: Open Shared/scenes/audio/game_audio.tscn. Edit player Stream/Volume dB; remove a level path from Battle Scenes to allow the shared music there. Detailed audio instructions appear below.
### USED BY: res://Shared/scenes/audio/game_audio.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Node: this base supplies the node/resource behavior used by the script.
extends Node
### GAME AUDIO: this script belongs to res://Shared/scenes/audio/game_audio.tscn.
### project.godot registers that scene as the GameAudio autoload, so it survives scene changes.
### Music, Click, Eaten and Result are real AudioStreamPlayer nodes in that scene.
### Select those nodes in Godot to change their Stream or Volume dB. FoodVoice is separate.
### Declare effect_played(kind: StringName), an event others may connect to. Declaring it does not emit it; .emit below sends the event.
signal effect_played(kind: StringName)

### These exported switches appear on the GameAudio scene root in the Inspector.
### Music Enabled controls background music; Sounds Enabled controls clicks, eating and results.
### music_enabled: Enable background music; the silent scene list and result jingle still control where it can play.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var music_enabled: bool = true
### sounds_enabled: Enable clicks, eating and win/lose effects; FoodVoice has its own switch.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var sounds_enabled: bool = true
### win_sound: AudioStream played for a confirmed victory.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var win_sound: AudioStream
### lose_sound: AudioStream played for a confirmed loss.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export var lose_sound: AudioStream
### HOW TO ALLOW MUSIC IN A LEVEL:
### battle_scenes is the list of scenes where background music is SILENT.
### Open game_audio.tscn, select GameAudio, expand Battle Scenes and remove the desired level path.
### For example, remove res://Level1/scenes/battle/battle_scene_level1_classic.tscn
### to let Level 1 use the same music as the menus. Keep Music Enabled checked.
### Editing the exported list in the Inspector also works if this script's defaults are overridden.
### To silence another scene, add its exact res:// scene path to this list.
### This list ONLY controls where music is muted; level recognition below is separate.
### battle_scenes: Paths where music must stay silent. Removing a level here allows its music without disabling restart-on-entry behavior.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn") var battle_scenes: Array[String] = [
	"res://Level1/scenes/battle/battle_scene_level1_classic.tscn",
	"res://Level2/scenes/battle/battle_scene_level2_canteen.tscn",
	"res://Level3/scenes/battle/battle_scene_level3.tscn"
]
### Restart the shared track from zero on entering or leaving any actual level, including Retry.
### Menu-to-menu navigation keeps the current track position. Turn this off to keep continuous music.
@export var restart_music_on_level_change: bool = true
### These identify gameplay levels even after you remove them from the silent Battle Scenes list.
### If a level scene is moved/renamed, update its path here too. Do not remove these to enable music.
const LEVEL_SCENES: Array[String] = [
	"res://Level1/scenes/battle/battle_scene_level1_classic.tscn",
	"res://Level2/scenes/battle/battle_scene_level2_canteen.tscn",
	"res://Level3/scenes/battle/battle_scene_level3.tscn"
]
### Remember the previous main scene so leaving a level is detected, not just entering one.
var _previous_scene_path: String = ""
### $Music means the child node named Music. Keep these names matched to game_audio.tscn.
### Wait until this node is ready, then store music = the scene node $Music (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var music: AudioStreamPlayer = $Music
### Wait until this node is ready, then store click = the scene node $Click (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var click: AudioStreamPlayer = $Click
### Wait until this node is ready, then store eaten = the scene node $Eaten (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var eaten: AudioStreamPlayer = $Eaten
### Wait until this node is ready, then store result = the scene node $Result (% uses a scene-unique name; $ uses a node path). Keep the node path/name valid if you rename scene children.
@onready var result: AudioStreamPlayer = $Result
### Runtime state _outcome starts as &"". A normal var is not an Inspector setting; functions below update it during play.
var _outcome: StringName = &""
### Runtime state _last_pointer_source starts as &"". A normal var is not an Inspector setting; functions below update it during play.
var _last_pointer_source: StringName = &""
### Runtime state _last_pointer_time starts as -1000. A normal var is not an Inspector setting; functions below update it during play.
var _last_pointer_time: int = -1000

### Run once when the autoload starts. Duplicate music so looping does not modify the source WAV.
### This loop setup expects an AudioStreamWAV (the current music.wav), not MP3 or Ogg.
### Scene changes refresh music automatically; finished result jingles allow music to resume.
### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
### Save the master mute preference separately from level progress.
const SOUND_SETTINGS := "user://sound_settings.cfg"

func set_sound_muted(muted: bool) -> void:
	AudioServer.set_bus_mute(0, muted)
	var settings := ConfigFile.new()
	settings.set_value("audio", "muted", muted)
	if settings.save(SOUND_SETTINGS) != OK:
		push_warning("Could not save sound preference.")

func _ready() -> void:
	var settings := ConfigFile.new()
	if settings.load(SOUND_SETTINGS) == OK:
		AudioServer.set_bus_mute(0, settings.get_value("audio", "muted", false))
	### Local variable loop starts as music.stream.duplicate() as AudioStreamWAV.
	var loop := music.stream.duplicate() as AudioStreamWAV
	### Only run the indented branch when loop. Comparisons/and/or below decide eligibility.
	if loop:
		### Set loop.loop_mode to AudioStreamWAV.LOOP_FORWARD.
		loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
		### Set loop.loop_begin to 0.
		loop.loop_begin = 0
		### Set loop.loop_end to roundi(loop.get_length() * loop.mix_rate).
		loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
		### Set music.stream to loop.
		music.stream = loop
	### Connect this signal to its callback: get_tree().scene_changed.connect(_scene_changed). The callback runs when the event is emitted, not at connection time.
	get_tree().scene_changed.connect(_scene_changed)
	### Connect this signal to its callback: result.finished.connect(_update_music). The callback runs when the event is emitted, not at connection time.
	result.finished.connect(_update_music)
	### Schedule call_deferred("_update_music") for a safe deferred call after the current work, rather than mutating the scene tree immediately.
	call_deferred("_update_music")

### A left mouse press or screen touch plays Click anywhere, including while paused.
### The scene root uses Process Mode = Always so pausing gameplay does not pause this listener.
### Android can create a mouse event from a touch; the short check prevents two click sounds.
### No input is consumed here, so buttons and food dragging still receive the same event.
### _input: Receives input before GUI handling; check event type and pressed state before changing gameplay.
### Inputs: event: InputEvent. Callers supply these values; a value after = is the fallback when omitted.
func _input(event: InputEvent) -> void:
	### Local variable source starts as &"".
	var source: StringName = &""
	### Only run the indented branch when event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed. Comparisons/and/or below decide eligibility.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		### Set source to &"emulated" if event.device == -1 else &"mouse"; choose the first value when the condition is true, otherwise the second.
		source = &"emulated" if event.device == -1 else &"mouse"
	### Otherwise, try this condition: event is InputEventScreenTouch and event.pressed. Comparisons/and/or below decide eligibility.
	elif event is InputEventScreenTouch and event.pressed:
		### Set source to &"touch".
		source = &"touch"
	### Only run the indented branch when source == &"". Comparisons/and/or below decide eligibility.
	if source == &"":
		### Stop this function now; no later statements in this call run.
		return
	### Local variable now starts as Time.get_ticks_msec().
	var now := Time.get_ticks_msec()
	### Local variable duplicate_touch starts as source != &"mouse" and _last_pointer_source != &"mouse" and source != _last_pointer_source and now - _last_pointer_time < 100.
	var duplicate_touch := source != &"mouse" and _last_pointer_source != &"mouse" and source != _last_pointer_source and now - _last_pointer_time < 100
	### Set _last_pointer_source to source.
	_last_pointer_source = source
	### Set _last_pointer_time to now.
	_last_pointer_time = now
	### Only run the indented branch when not duplicate_touch and sounds_enabled. Comparisons/and/or below decide eligibility.
	if not duplicate_touch and sounds_enabled:
		### Start the named animation or audio player; this does not move a character by itself. click.play()
		click.play()
		### Broadcast this event to connected listeners: effect_played.emit(&"click"). Listeners may update UI, count progress or finish the run.
		effect_played.emit(&"click")

### Read the MAIN scene path. Child overlays (such as Pause) do not count as a scene change.
### _scene_path: Scene path. Follow the statements below for the exact conditions and data changes.
func _scene_path() -> String:
	### Local variable scene starts as get_tree().current_scene.
	var scene := get_tree().current_scene
	### Return scene.scene_file_path if scene else ""; choose the first value when the condition is true, otherwise the second to the caller and stop this function.
	return scene.scene_file_path if scene else ""

### Refresh music after a main scene change. Pausing or opening an overlay does not restart it.
### Level detection is independent of Battle Scenes: that editable list only decides muting.
func _scene_changed() -> void:
	### Read the new main scene and identify both ends of the transition.
	var path := _scene_path()
	var entering_level := path in LEVEL_SCENES
	var leaving_level := _previous_scene_path in LEVEL_SCENES
	### Stopping resets the playback cursor. _update_music starts at zero if the new scene permits it.
	### If a win/lose jingle is playing, music waits until it finishes, then starts from zero.
	if restart_music_on_level_change and (entering_level or leaving_level):
		music.stop()
	### Save this path for the next scene change, including a reload of the same level.
	_previous_scene_path = path
	### A fresh level/retry clears the outcome even when that level is allowed to play music.
	if entering_level or path in battle_scenes:
		_outcome = &""
		result.stop()
	### Keep an existing victory/loss outcome latched so changing to its result screen cannot replay it.
	elif path == "res://Shared/scenes/victory/victory_screen.tscn":
		play_win()
	elif path == "res://Shared/scenes/ui/game_over.tscn":
		play_lose()
	else:
		_outcome = &""
	### Apply the existing enabled/muted-scene/jingle rules after resetting the cursor.
	_update_music()

### MUSIC RULE: play only when enabled, outside the silent-scene list and after any result sound.
### To use the SAME background music in a level, remove its path from Battle Scenes (explained above).
### To replace the shared track, assign another WAV to Music > Stream in game_audio.tscn.
### To support DIFFERENT tracks per level, add a scene-to-stream selection here before music.play();
### that is a future code change, not an existing Inspector option.
### _update_music: Updates music. Follow the statements below for the exact conditions and data changes.
func _update_music() -> void:
	### Only run the indented branch when music_enabled and _scene_path() not in battle_scenes and not result.playing. Comparisons/and/or below decide eligibility.
	if music_enabled and _scene_path() not in battle_scenes and not result.playing:
		### Only run the indented branch when not music.playing. Comparisons/and/or below decide eligibility.
		if not music.playing:
			### Start the named animation or audio player; this does not move a character by itself. music.play()
			music.play()
	### Fallback branch: run this only when the preceding if/elif conditions did not match.
	else:
		### Stop this player/timer; this does not free its node. music.stop()
		music.stop()

### Call this ONLY after a food drop is accepted, not every frame while dragging.
### Example from any scene script:
### var audio := get_node_or_null("/root/GameAudio")
### if audio:
###     audio.call("play_eaten")
### The null check keeps the caller safe if this autoload is temporarily disabled.
### play_eaten: Plays eaten. Follow the statements below for the exact conditions and data changes.
func play_eaten() -> void:
	### Only run the indented branch when sounds_enabled. Comparisons/and/or below decide eligibility.
	if sounds_enabled:
		### Start the named animation or audio player; this does not move a character by itself. eaten.play()
		eaten.play()
		### Broadcast this event to connected listeners: effect_played.emit(&"eaten"). Listeners may update UI, count progress or finish the run.
		effect_played.emit(&"eaten")

### Call once when gameplay confirms victory. Win Sound is assigned on the GameAudio scene root.
### play_win: Plays win. Follow the statements below for the exact conditions and data changes.
func play_win() -> void:
	### Run _play_result(&"win", win_sound). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_play_result(&"win", win_sound)

### Call once when gameplay confirms defeat. Lose Sound is assigned on the GameAudio scene root.
### play_lose: Plays lose. Follow the statements below for the exact conditions and data changes.
func play_lose() -> void:
	### Run _play_result(&"lose", lose_sound). Arguments supply this call inputs; see the named function definition for its detailed behavior.
	_play_result(&"lose", lose_sound)

### Share one result player, temporarily stop music, and ignore repeated outcome requests.
### effect_played announces which effect started; it does not play a second sound.
### _play_result: Plays result. Follow the statements below for the exact conditions and data changes.
### Inputs: kind: StringName, stream: AudioStream. Callers supply these values; a value after = is the fallback when omitted.
func _play_result(kind: StringName, stream: AudioStream) -> void:
	### Only run the indented branch when _outcome != &"". Comparisons/and/or below decide eligibility.
	if _outcome != &"":
		### Stop this function now; no later statements in this call run.
		return
	### Set _outcome to kind.
	_outcome = kind
	### Only run the indented branch when sounds_enabled. Comparisons/and/or below decide eligibility.
	if sounds_enabled:
		### Stop this player/timer; this does not free its node. music.stop()
		music.stop()
		### Set result.stream to stream.
		result.stream = stream
		### Start the named animation or audio player; this does not move a character by itself. result.play()
		result.play()
		### Broadcast this event to connected listeners: effect_played.emit(kind). Listeners may update UI, count progress or finish the run.
		effect_played.emit(kind)
