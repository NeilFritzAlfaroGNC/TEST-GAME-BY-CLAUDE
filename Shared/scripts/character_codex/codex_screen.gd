### SCRIPT PURPOSE: Connects the standalone Codex navigation buttons to Profile, Shop and the level map.
### HOW TO EDIT: Change Return Scene Path on the root for a different Back destination. Edit button placement in the Codex scene.
### USED BY: res://Shared/scenes/character_codex/Codex.tscn.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit Control: this base supplies the node/resource behavior used by the script.
extends Control
### Constant PAGES = the resource loaded from "res://Shared/scripts/character_codex/character_menu_pages.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const PAGES := preload("res://Shared/scripts/character_codex/character_menu_pages.gd")
### Constant STATE = the resource loaded from "res://Shared/scripts/shop/shop_state.gd". Used as a shared fixed value; change its definition rather than assigning it later.
const STATE := preload("res://Shared/scripts/shop/shop_state.gd")
### return_scene_path: Node/scene/save path for return scene. Keep node paths matched to the saved hierarchy; res:// is project data and user:// is player saves.
### Edit the owning scene/resource Inspector for this exported value. A saved override takes priority over the script default.
@export_file("*.tscn") var return_scene_path := "res://Shared/scenes/level_map/level_map.tscn"
### _ready: Godot calls this once after this node and its children enter the scene tree; connect signals and prepare references here.
func _ready() -> void:
 ### Set $Header/Wallet/Coins.text to str(STATE.balance()).
 $Header/Wallet/Coins.text = str(STATE.balance())
 ### Connect this signal to its callback: $Back.pressed.connect(_back). The callback runs when the event is emitted, not at connection time.
 $Back.pressed.connect(_back)
 ### Connect this signal to its callback: $Navigation/Profile.pressed.connect(_navigate.bind(PAGES.PROFILE)). The callback runs when the event is emitted, not at connection time.
 $Navigation/Profile.pressed.connect(_navigate.bind(PAGES.PROFILE))
 ### Run $Navigation/Codex.set_pressed_no_signal(true). Arguments supply this call inputs; see the named function definition for its detailed behavior.
 $Navigation/Codex.set_pressed_no_signal(true)
 ### Connect this signal to its callback: $Navigation/Shop.pressed.connect(_navigate.bind(PAGES.SHOP)). The callback runs when the event is emitted, not at connection time.
 $Navigation/Shop.pressed.connect(_navigate.bind(PAGES.SHOP))
### _navigate: Navigate. Follow the statements below for the exact conditions and data changes.
### Inputs: path: String. Callers supply these values; a value after = is the fallback when omitted.
func _navigate(path: String) -> void:
 ### Local variable error starts as get_tree().change_scene_to_file(path).
 var error := get_tree().change_scene_to_file(path)
 ### Only run the indented branch when error != OK:push_error("Could not open character page: "+error_string(error)). Comparisons/and/or below decide eligibility.
 if error != OK:push_error("Could not open character page: "+error_string(error))
### _back: Back. Follow the statements below for the exact conditions and data changes.
func _back() -> void:
 ### Only run the indented branch when get_tree().has_meta(PAGES.DRAFT_META):get_tree().remove_meta(PAGES.DRAFT_META). Comparisons/and/or below decide eligibility.
 if get_tree().has_meta(PAGES.DRAFT_META):get_tree().remove_meta(PAGES.DRAFT_META)
 ### Run _navigate(return_scene_path). Arguments supply this call inputs; see the named function definition for its detailed behavior.
 _navigate(return_scene_path)
