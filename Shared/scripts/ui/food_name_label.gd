### Brief name display for foods in all levels and the Level 2 drag preview. Each food scene contains its own editable FoodNameLabel.
### Edit Display Duration on the label to change how long it stays visible after pickup/click.
extends Label

@export_range(0.0,10.0,0.1,"suffix:s") var display_duration: float = 1.2
@export_range(0.0,40.0,1.0,"suffix:px") var gap_below_food: float = 2.0
@export_range(0.0,20.0,1.0,"suffix:px") var screen_margin: float = 2.0
var _food: AnimatedSprite2D
### Level 2 drags a TextureRect preview rather than its original food sprite.
var _preview_image: TextureRect
var _remaining: float = 0.0
var _texture_bounds: Dictionary = {}

func _ready() -> void:
	_food = get_parent() as AnimatedSprite2D
	_preview_image = get_parent().get_node_or_null("FoodImage") as TextureRect
	### The label follows the food in world coordinates but keeps a readable, unscaled font size.
	set_as_top_level(true)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	set_process(false)

### Called only when a valid food is selected; repeated clicks restart the short display time.
func show_food_name(food_name: String = "") -> void:
	if (not is_instance_valid(_food) and not is_instance_valid(_preview_image)) or display_duration <= 0.0:
		return
	text = food_name.strip_edges().capitalize()
	if text.is_empty() and is_instance_valid(_food):
		### Some original Level 1 foods are plain AnimatedSprite2D scenes, without FoodData fields.
		for property in _food.get_property_list():
			if property.name == "food_name":
				text = String(_food.get("food_name")).strip_edges().capitalize()
				break
		if text.is_empty():
			text = _food.scene_file_path.get_file().get_basename().trim_suffix("_cafeteria").capitalize()
	if text.is_empty():
		text = "Food"
	### Keep the saved egg identifier while showing its full food name to players.
	var food_display_names := {"egg": "Hard Boiled Egg", "beefstake": "Beefsteak", "mungo bean": "Mung Bean", "noodle": "Noodles"}
	text = food_display_names.get(text.to_lower(), text)
	_remaining = display_duration
	size = get_minimum_size()
	_update_food_position()
	show()
	set_process(true)

func _process(delta: float) -> void:
	_remaining = maxf(0.0, _remaining - delta)
	if _remaining <= 0.0 or (not is_instance_valid(_food) and not is_instance_valid(_preview_image)):
		hide()
		set_process(false)
		return
	_update_food_position()

### Ignore transparent sprite padding when finding the bottom of the actual fruit/food image.
func _food_bounds() -> Rect2:
	if is_instance_valid(_preview_image):
		return _drag_preview_bounds()
	if _food.sprite_frames == null or not _food.sprite_frames.has_animation(_food.animation):
		return Rect2(_food.global_position, Vector2.ZERO)
	if _food.sprite_frames.get_frame_count(_food.animation) <= _food.frame:
		return Rect2(_food.global_position, Vector2.ZERO)
	var texture := _food.sprite_frames.get_frame_texture(_food.animation, _food.frame)
	if texture == null:
		return Rect2(_food.global_position, Vector2.ZERO)
	var key := texture.get_instance_id()
	if not _texture_bounds.has(key):
		var image := texture.get_image()
		_texture_bounds[key] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO, texture.get_size())
	var bounds: Rect2 = _texture_bounds[key]
	bounds.position += _food.offset - (texture.get_size() * 0.5 if _food.centered else Vector2.ZERO)
	return _food.get_global_transform() * bounds

### Follow dragging food without changing its position, collision, scale, animations or feeding behavior.
func _update_food_position() -> void:
	var bounds := _food_bounds()
	var position_below := Vector2(bounds.get_center().x - size.x * 0.5, bounds.end.y + gap_below_food)
	### Keep the short name readable at the screen edges, including the bottom conveyor.
	var canvas := get_canvas_transform()
	var screen_point := canvas * position_below
	var screen_size := size * canvas.get_scale().abs()
	var viewport := get_viewport_rect()
	screen_point.x = clampf(screen_point.x, viewport.position.x + screen_margin, maxf(viewport.position.x + screen_margin, viewport.end.x - screen_size.x - screen_margin))
	screen_point.y = clampf(screen_point.y, viewport.position.y + screen_margin, maxf(viewport.position.y + screen_margin, viewport.end.y - screen_size.y - screen_margin))
	global_position = canvas.affine_inverse() * screen_point

### Fit the image's opaque pixels to the Level 2 KEEP_ASPECT_CENTERED preview rectangle.
func _drag_preview_bounds() -> Rect2:
	var texture := _preview_image.texture
	if texture == null:
		return _preview_image.get_global_rect()
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return _preview_image.get_global_rect()
	var key := texture.get_instance_id()
	if not _texture_bounds.has(key):
		var image := texture.get_image()
		_texture_bounds[key] = Rect2(image.get_used_rect()) if image != null else Rect2(Vector2.ZERO, texture_size)
	var bounds: Rect2 = _texture_bounds[key]
	var fit := minf(_preview_image.size.x / texture_size.x, _preview_image.size.y / texture_size.y)
	bounds.position = (_preview_image.size - texture_size * fit) * 0.5 + bounds.position * fit
	bounds.size *= fit
	return _preview_image.get_global_transform() * bounds
