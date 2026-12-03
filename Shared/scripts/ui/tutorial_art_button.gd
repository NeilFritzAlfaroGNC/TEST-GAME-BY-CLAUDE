extends Button
### Assign artwork in the Inspector. A missing image keeps the button caption usable.
@export var artwork: Texture2D
@export var continue_artwork: Texture2D
@export var lets_play_artwork: Texture2D

func _ready() -> void:
	set_caption(accessibility_name if not accessibility_name.is_empty() else text)

func set_caption(caption: String) -> void:
	var image: Texture2D
	match caption:
		"Next", "Skip Tutorial":
			image = artwork
		"Continue":
			image = continue_artwork
		"Let's play!":
			image = lets_play_artwork
	accessibility_name = caption
	text = "" if image else caption
	### Animate the artwork independently so the button's clickable area stays steady.
	var button_image := get_node_or_null("ButtonImage") as TextureRect
	if button_image:
		button_image.texture = image
		button_image.visible = image != null
		if image:
			var empty := StyleBoxEmpty.new()
			for state in ["normal", "hover", "pressed", "disabled"]:
				add_theme_stylebox_override(state, empty)
			return
	var style := StyleBoxTexture.new()
	style.texture = image
	for state in ["normal", "hover", "pressed", "disabled"]:
		if image:
			add_theme_stylebox_override(state, style)
		else:
			remove_theme_stylebox_override(state)
