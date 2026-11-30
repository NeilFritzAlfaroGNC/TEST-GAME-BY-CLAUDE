### SCRIPT PURPOSE: Stores the standalone Profile, Shop and Codex scene paths for menu navigation.
### HOW TO EDIT: Edit the path constants only if a page is moved. res:// starts at the Godot project folder.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted
### Constant PROFILE = "res://Shared/scenes/character_codex/Profile.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const PROFILE := "res://Shared/scenes/character_codex/Profile.tscn"
### Constant CODEX = "res://Shared/scenes/character_codex/Codex.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const CODEX := "res://Shared/scenes/character_codex/Codex.tscn"
### Constant SHOP = "res://Shared/scenes/character_codex/Shop.tscn". Used as a shared fixed value; change its definition rather than assigning it later.
const SHOP := "res://Shared/scenes/character_codex/Shop.tscn"
### Constant DRAFT_META = &"food_heroes_character_menu_draft". Used as a shared fixed value; change its definition rather than assigning it later.
const DRAFT_META := &"food_heroes_character_menu_draft"
