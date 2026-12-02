extends "res://scripts/field_menu.gd"
## The living city's map (owner, 2026-12-02; docs/past-city-crossing-design.md).
## A list of the city's places until the painted bird's-eye map arrives
## (ChatGPT, #352 part B). Each place says what it is and offers one action;
## Main does the work (`chose`). Close walks the Square; the archway there
## opens this again.
signal chose(id: String)

var _intro: Label
var _scroll: ScrollContainer
var _rows: VBoxContainer
var _note := ""


func _init() -> void:
	super()
	_heading.text = "The Living City"
	_symbol.visible = false
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_body.add_child(column)
	_intro = text_label("", 17, Kit.MUTED)
	column.add_child(_intro)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 10)
	_scroll.add_child(_rows)


## Shows the city's places (PastCity.sites). `note`: a line above them (what
## just happened).
func open(sites: Array[Dictionary], note := "") -> void:
	_note = note
	show_sites(sites)
	begin_open()


func show_sites(sites: Array[Dictionary]) -> void:
	_intro.text = (_note + "
" if _note != "" else "Lamps are lit along the square, the fountain runs, and people go about their day. ") + "Where to? (Close this to walk the Square; the archway brings it back.)"
	for child in _rows.get_children():
		child.queue_free()
	var first: Button = null
	for site: Dictionary in sites:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		_rows.add_child(row)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		if site["title"] != "":
			var title := text_label(site["title"], 20, Kit.AMBER)
			title.add_theme_font_override("font", Kit.HEADING)
			words.add_child(title)
		words.add_child(text_label(site["text"], 16))
		if site["action"] != "":
			var button := action_button(site["action"])
			button.custom_minimum_size = Vector2(170, 48)
			button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			button.disabled = not site["enabled"]
			Kit.Brass.apply(button, Kit.Brass.Edge.RIGHT, 6)
			var id: String = site["id"]
			button.pressed.connect(func(): chose.emit(id))
			row.add_child(button)
			if first == null and not button.disabled:
				first = button
	if first:
		first.grab_focus.call_deferred()


## A line above the places, after something happened (a purchase, a rest).
func say(note: String, sites: Array[Dictionary]) -> void:
	_note = note
	show_sites(sites)
