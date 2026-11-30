### SCRIPT PURPOSE: Manages the saved coin wallet, purchases, ownership and victory/drop coin rewards.
### HOW TO EDIT: Edit item prices and victory/drop amounts in their resources/controllers. buy subtracts coins only after validation; save_config writes a temporary file before replacing the save.
### USED BY: helper/resource script; search its path or class_name to find callers and .tres resources.
### READING: indentation defines blocks; = assigns, == compares, := infers a type, and : Type restricts values.
### Inspector edits belong to the owning .tscn/.tres. Saved overrides take priority over defaults written in this script.
### Comments explain the existing code only; changing text after ### does not change game behavior.

### Inherit RefCounted: this base supplies the node/resource behavior used by the script.
extends RefCounted

### Constant CATALOG = the resource loaded from "res://data/shop/catalog.tres". Used as a shared fixed value; change its definition rather than assigning it later.
const CATALOG: StudentShopCatalog = preload("res://data/shop/catalog.tres")
### Constant SAVE_PATH = "user://student_shop.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const SAVE_PATH := "user://student_shop.cfg"
### Constant EQUIPMENT_PATH = "user://character_codex.cfg". Used as a shared fixed value; change its definition rather than assigning it later.
const EQUIPMENT_PATH := "user://character_codex.cfg"
### Constant VICTORY_META = &"shop_victory_coins". Used as a shared fixed value; change its definition rather than assigning it later.
const VICTORY_META := &"shop_victory_coins"
### Constant AWARDED_META = &"shop_coins_awarded". Used as a shared fixed value; change its definition rather than assigning it later.
const AWARDED_META := &"shop_coins_awarded"


### _load: Reads this helper save/config data and initializes its new-save defaults when the file is absent.
### Inputs: catalog: StudentShopCatalog. Callers supply these values; a value after = is the fallback when omitted.
static func _load(catalog: StudentShopCatalog) -> ConfigFile:
	### Local variable config starts as a new ConfigFile object.
	var config := ConfigFile.new()
	### Local variable error starts as config.load(SAVE_PATH).
	var error := config.load(SAVE_PATH)
	### Store runtime metadata on this object for another callback/system to read. config.set_meta("read_error", OK if error == ERR_FILE_NOT_FOUND else error)
	config.set_meta("read_error", OK if error == ERR_FILE_NOT_FOUND else error)
	### Only run the indented branch when error == ERR_FILE_NOT_FOUND. Comparisons/and/or below decide eligibility.
	if error == ERR_FILE_NOT_FOUND:
		### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("wallet", "coins", catalog.starting_coins)
		config.set_value("wallet", "coins", catalog.starting_coins)
	### Return config to the caller and stop this function.
	return config


### save_config: Saves to a temporary file and renames it over the target only after a successful write.
### Inputs: config: ConfigFile, path: String. Callers supply these values; a value after = is the fallback when omitted.
static func save_config(config: ConfigFile, path: String) -> Error:
	### Local variable temporary starts as path + ".tmp".
	var temporary := path + ".tmp"
	### Local variable error starts as config.save(temporary).
	var error := config.save(temporary)
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Return error to the caller and stop this function.
		return error
	### Return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path)) to the caller and stop this function.
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(path))


### balance: Reads the saved coin wallet and returns a non-negative coin count.
### Inputs: catalog: StudentShopCatalog = CATALOG. Callers supply these values; a value after = is the fallback when omitted.
static func balance(catalog: StudentShopCatalog = CATALOG) -> int:
	### Return the larger value from maxi(0, int(_load(catalog).get_value("wallet", "coins", 0))) to the caller and stop this function.
	return maxi(0, int(_load(catalog).get_value("wallet", "coins", 0)))


### is_owned: Checks whether the resource is initially owned or its saved ownership key has been unlocked.
### Inputs: item: StudentShopItem, catalog: StudentShopCatalog = CATALOG. Callers supply these values; a value after = is the fallback when omitted.
static func is_owned(item: StudentShopItem, catalog: StudentShopCatalog = CATALOG) -> bool:
	### Return item != null and ( item.initially_owned or bool(_load(catalog).get_value("owned", String(item.id), false)) ) to the caller and stop this function.
	return item != null and (
		item.initially_owned or bool(_load(catalog).get_value("owned", String(item.id), false))
	)


### buy: Validates the item and wallet, subtracts its price, marks ownership and saves the transaction.
### Inputs: id: StringName, catalog: StudentShopCatalog = CATALOG. Callers supply these values; a value after = is the fallback when omitted.
static func buy(id: StringName, catalog: StudentShopCatalog = CATALOG) -> Error:
	### Local variable item starts as catalog.find_item(id).
	var item := catalog.find_item(id)
	### Only run the indented branch when item == null or item.id == &"" or item.price < 0. Comparisons/and/or below decide eligibility.
	if item == null or item.id == &"" or item.price < 0:
		### Return ERR_INVALID_PARAMETER to the caller and stop this function.
		return ERR_INVALID_PARAMETER
	### Only run the indented branch when not item.available_in_shop. Comparisons/and/or below decide eligibility.
	if not item.available_in_shop:
		### Return ERR_UNAVAILABLE to the caller and stop this function.
		return ERR_UNAVAILABLE
	### Local variable config starts as _load(catalog).
	var config := _load(catalog)
	### Local variable error starts as config.get_meta("read_error").
	var error: Error = config.get_meta("read_error")
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Return error to the caller and stop this function.
		return error
	### Only run the indented branch when item.initially_owned or bool(config.get_value("owned", String(id), false)). Comparisons/and/or below decide eligibility.
	if item.initially_owned or bool(config.get_value("owned", String(id), false)):
		### Return OK to the caller and stop this function.
		return OK
	### Local variable coins starts as the larger value from maxi(0, int(config.get_value("wallet", "coins", 0))).
	var coins := maxi(0, int(config.get_value("wallet", "coins", 0)))
	### Only run the indented branch when coins < item.price. Comparisons/and/or below decide eligibility.
	if coins < item.price:
		### Return ERR_UNAUTHORIZED to the caller and stop this function.
		return ERR_UNAUTHORIZED
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("wallet", "coins", coins - item.price)
	config.set_value("wallet", "coins", coins - item.price)
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("owned", String(id), true)
	config.set_value("owned", String(id), true)
	### Return save_config(config, SAVE_PATH) to the caller and stop this function.
	return save_config(config, SAVE_PATH)


### award_victory: Adds the victory coin reward once for the supplied battle context and records the amount for the result screen.
### Inputs: context: Node, amount: int. Callers supply these values; a value after = is the fallback when omitted.
static func award_victory(context: Node, amount: int) -> Error:
	### Only run the indented branch when context.has_meta(AWARDED_META). Comparisons/and/or below decide eligibility.
	if context.has_meta(AWARDED_META):
		### Return OK to the caller and stop this function.
		return OK
	### Only run the indented branch when amount < 0. Comparisons/and/or below decide eligibility.
	if amount < 0:
		### Return ERR_INVALID_PARAMETER to the caller and stop this function.
		return ERR_INVALID_PARAMETER
	### Local variable config starts as _load(CATALOG).
	var config := _load(CATALOG)
	### Local variable error starts as config.get_meta("read_error").
	var error: Error = config.get_meta("read_error")
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Return error to the caller and stop this function.
		return error
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("wallet", "coins", maxi(0, int(config.get_value("wallet", "coins", 0))) + amount)
	config.set_value("wallet", "coins", maxi(0, int(config.get_value("wallet", "coins", 0))) + amount)
	### Set error to save_config(config, SAVE_PATH).
	error = save_config(config, SAVE_PATH)
	### Only run the indented branch when error == OK. Comparisons/and/or below decide eligibility.
	if error == OK:
		### Store runtime metadata on this object for another callback/system to read. context.set_meta(AWARDED_META, true)
		context.set_meta(AWARDED_META, true)
		### Local variable progress starts as context.get_node_or_null("/root/ProgressManager").
		var progress := context.get_node_or_null("/root/ProgressManager")
		### Only run the indented branch when progress != null. Comparisons/and/or below decide eligibility.
		if progress != null:
			### Store runtime metadata on this object for another callback/system to read. progress.set_meta(VICTORY_META, amount)
			progress.set_meta(VICTORY_META, amount)
	### Return error to the caller and stop this function.
	return error


### reset_all: Clears the saved data owned by this helper. Read the paths below before adding or removing reset targets.
static func reset_all() -> Error:
	### Repeat the indented block for path in [SAVE_PATH, EQUIPMENT_PATH, SAVE_PATH + ".tmp", EQUIPMENT_PATH + ".tmp"]. The loop variable changes on each pass.
	for path in [SAVE_PATH, EQUIPMENT_PATH, SAVE_PATH + ".tmp", EQUIPMENT_PATH + ".tmp"]:
		### Only run the indented branch when FileAccess.file_exists(path). Comparisons/and/or below decide eligibility.
		if FileAccess.file_exists(path):
			### Local variable error starts as DirAccess.remove_absolute(ProjectSettings.globalize_path(path)).
			var error := DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
			if error != OK:
				### Return error to the caller and stop this function.
				return error
	### Return OK to the caller and stop this function.
	return OK


### award_drop_coins: Award drop coins. Follow the statements below for the exact conditions and data changes.
### Inputs: context: Node, amount: int. Callers supply these values; a value after = is the fallback when omitted.
static func award_drop_coins(context: Node, amount: int) -> Error:
	### Only run the indented branch when amount <= 0. Comparisons/and/or below decide eligibility.
	if amount <= 0:
		### Return OK to the caller and stop this function.
		return OK
	### Local variable config starts as _load(CATALOG).
	var config := _load(CATALOG)
	### Local variable error starts as config.get_meta("read_error").
	var error: Error = config.get_meta("read_error")
	### Only run the indented branch when error != OK. Comparisons/and/or below decide eligibility.
	if error != OK:
		### Return error to the caller and stop this function.
		return error
	### Write the section/key/value in this ConfigFile; saving the file is a separate operation. config.set_value("wallet", "coins", maxi(0, int(config.get_value("wallet", "coins", 0))) + amount)
	config.set_value("wallet", "coins", maxi(0, int(config.get_value("wallet", "coins", 0))) + amount)
	### Set error to save_config(config, SAVE_PATH).
	error = save_config(config, SAVE_PATH)
	### Only run the indented branch when error == OK. Comparisons/and/or below decide eligibility.
	if error == OK:
		### Local variable progress starts as context.get_node_or_null("/root/ProgressManager").
		var progress := context.get_node_or_null("/root/ProgressManager")
		### Only run the indented branch when progress != null. Comparisons/and/or below decide eligibility.
		if progress != null:
			### Store runtime metadata on this object for another callback/system to read. progress.set_meta(VICTORY_META, int(progress.get_meta(VICTORY_META, 0)) + amount)
			progress.set_meta(VICTORY_META, int(progress.get_meta(VICTORY_META, 0)) + amount)
	### Return error to the caller and stop this function.
	return error
