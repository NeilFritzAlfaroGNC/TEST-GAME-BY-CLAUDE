extends RefCounted

### Share these limits with tutorial_dialogue_layout.gd so pages fit the floral frame.
const BODY_HEIGHT := 56.0
const HEADING_WIDTH_RATIO := 0.55

var _heading_size := 0
var _messages: Array[String] = []
var _index := 0
var _next_visible := true
var _next_caption := "Next"

func start(panel: Panel, width: float, title: String, body: String,
		show_next: bool, caption: String) -> void:
	var column: Control = panel.get_node("VBox")
	var text_width := maxf(1.0, width - column.position.x * 2.0)
	var heading: Label = column.get_node("Label")
	### Keep the step counter attached to its heading on every body page.
	if _heading_size == 0:
		_heading_size = heading.get_theme_font_size("font_size")
	var font := heading.get_theme_font("font")
	var available := text_width * HEADING_WIDTH_RATIO - 8.0
	var font_size := _heading_size
	while font_size > 1 and font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > available:
		font_size -= 1
	heading.add_theme_font_size_override("font_size", font_size)
	heading.text = title
	### A blank line marks an authored page break. Unmarked text still fits automatically.
	_messages.clear()
	if body.contains("\n\n"):
		for page in body.split("\n\n", false):
			_messages.append(page.strip_edges())
	if _messages.is_empty():
		_messages = _split(body, column.get_node("Label2"), text_width, BODY_HEIGHT)
	_index = 0
	_next_visible = show_next
	_next_caption = caption
	_show(panel)

func has_more() -> bool:
	return _index + 1 < _messages.size()

### Consume Next while the current tutorial step still has unread text.
func advance(panel: Panel) -> bool:
	if not has_more():
		return false
	_index += 1
	_show(panel)
	return true

func _show(panel: Panel) -> void:
	panel.get_node("VBox/Label2").text = _messages[_index] if _index < _messages.size() else ""
	var next: Button = panel.get_node("VBox/HBox/Next")
	next.call("set_caption", "Next" if has_more() else _next_caption)
	next.visible = has_more() or _next_visible

func _split(text: String, label: Label, width: float, height: float) -> Array[String]:
	var pages: Array[String] = []
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var line_spacing := maxf(0, label.get_theme_constant("line_spacing"))
	var line_height := font.get_height(font_size)
	var max_lines := maxi(1, floori((height + line_spacing) / (line_height + line_spacing)))
	var remaining := text.strip_edges()
	while not remaining.is_empty():
		var low := 1
		var high := remaining.length()
		while low < high:
			var mid := (low + high + 1) >> 1
			var bounds := font.get_multiline_string_size(remaining.left(mid), HORIZONTAL_ALIGNMENT_LEFT,
				width, font_size, -1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE)
			if bounds.y <= line_height * max_lines + 0.1:
				low = mid
			else:
				high = mid - 1
		### Prefer a word boundary so ordinary words stay intact across pages.
		var end := low
		if end < remaining.length() and remaining.substr(end, 1).strip_edges() != "":
			var boundary := end
			while boundary > 0 and remaining.substr(boundary - 1, 1).strip_edges() != "":
				boundary -= 1
			if boundary > 0:
				end = boundary
		pages.append(remaining.left(end).strip_edges())
		remaining = remaining.substr(end).strip_edges()
	if pages.is_empty():
		pages.append("")
	return pages
