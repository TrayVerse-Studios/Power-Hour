class_name Calendar
extends Window
## A calendar app: one page per month, with events stored against each day.
##
## The story runs from the first day of the 2026/27 school year to the last
## day of the 2027/28 school year, so only those months get a page.

const GameDate := preload("res://game/game_date.gd")

## The days the calendar covers.
const FIRST_YEAR := 2026
const FIRST_MONTH := 9
const FIRST_DAY := 1
const LAST_YEAR := 2028
const LAST_MONTH := 7
const LAST_DAY := 31

const WEEKDAY_HEADERS: Array[String] = ["M", "T", "W", "T", "F", "S", "S"]

const HEADER_COLOUR := Color(0.55, 0.65, 0.74)
const EVENT_COLOUR := Color(0.98, 0.78, 0.32)
const TODAY_COLOUR := Color(0.16, 0.5, 0.78)

## Date cells are dark rather than the button blue, so the events stand out.
const CELL_COLOURS := {
	"normal": Color(0.09, 0.13, 0.18),
	"hover": Color(0.13, 0.19, 0.26),
	"pressed": Color(0.17, 0.24, 0.32),
}

## Every school holiday in the game's two years, taken from the term dates
## Wolverhampton Council publishes for 2026/27 and 2027/28.
const SCHOOL_HOLIDAYS: Array[Dictionary] = [
	{"name": "Autumn Half Term", "start": "2026-10-24", "end": "2026-11-01"},
	{"name": "Christmas Holidays", "start": "2026-12-19", "end": "2027-01-03"},
	{"name": "Spring Half Term", "start": "2027-02-13", "end": "2027-02-21"},
	{"name": "Easter Holidays", "start": "2027-03-26", "end": "2027-04-11"},
	{"name": "Summer Half Term", "start": "2027-05-29", "end": "2027-06-06"},
	{"name": "Summer Holidays", "start": "2027-07-22", "end": "2027-09-01"},
	{"name": "Autumn Half Term", "start": "2027-10-23", "end": "2027-10-31"},
	{"name": "Christmas Holidays", "start": "2027-12-18", "end": "2028-01-03"},
	{"name": "Spring Half Term", "start": "2028-02-12", "end": "2028-02-20"},
	{"name": "Easter Holidays", "start": "2028-04-08", "end": "2028-04-23"},
	{"name": "Summer Half Term", "start": "2028-05-27", "end": "2028-06-04"},
	{"name": "Summer Holidays", "start": "2028-07-22", "end": "2028-09-04"}
]

## date ("2026-10-26") -> Array of events on that day.
## Each event is {"name": "Autumn Half Term", "time": ""}: an empty time
## marks an all-day event.
var events: Dictionary = {}

var current_year := FIRST_YEAR
var current_month := FIRST_MONTH

## The in-game "today", or {} if the calendar was not told.
var today: Dictionary = {}

@onready var month_label: Label = %MonthLabel
@onready var day_grid: GridContainer = %DayGrid
@onready var previous_button: Button = %PreviousButton
@onready var next_button: Button = %NextButton
@onready var close_button: Button = %CloseButton
@onready var events_panel: PanelContainer = %EventsPanel
@onready var events_list: VBoxContainer = %EventsList


func _ready() -> void:
	_load_school_holidays()
	events_panel.add_theme_stylebox_override("panel", _panel_style())
	events_panel.hide()
	previous_button.pressed.connect(_on_previous_pressed)
	next_button.pressed.connect(_on_next_pressed)
	close_button.pressed.connect(_on_close_pressed)
	show_page(FIRST_YEAR, FIRST_MONTH)


## Opens the calendar. Pass the in-game date ({"year": ., "month": ., "day": .})
## and it opens on that month with today's date highlighted.
func show_calendar(today_date: Dictionary = {}) -> void:
	today = today_date
	if today.is_empty():
		current_year = FIRST_YEAR
		current_month = FIRST_MONTH
	else:
		current_year = int(today.get("year", FIRST_YEAR))
		current_month = int(today.get("month", FIRST_MONTH))
		_clamp_page()
	show_page(current_year, current_month)
	popup_centered()


## Draws one page: the month and year at the top, then the grid of days.
func show_page(year: int, month: int) -> void:
	current_year = year
	current_month = month
	events_panel.hide()
	month_label.text = "%s %d" % [GameDate.month_name(month), year]
	previous_button.disabled = _is_first_page()
	next_button.disabled = _is_last_page()
	# The theme greys the text of a disabled arrow, but it is a clear enough
	# hint to fade the whole thing.
	previous_button.modulate.a = 0.35 if previous_button.disabled else 1.0
	next_button.modulate.a = 0.35 if next_button.disabled else 1.0
	_build_grid()


## The events on a date ("2026-10-26"), all-day ones first and then by time.
func get_events(date: String) -> Array[Dictionary]:
	var day_events: Array[Dictionary] = []
	if events.has(date):
		for event in events[date]:
			day_events.append(event)
	day_events.sort_custom(_event_before)
	return day_events


## Adds an event to a date. Leave time as "" for an all-day event.
func add_event(date: String, event_name: String, time: String = "") -> void:
	if not events.has(date):
		events[date] = []
	events[date].append({"name": event_name, "time": time})


## Removes every event with this name on this date.
func remove_event(date: String, event_name: String) -> void:
	if not events.has(date):
		return
	var kept: Array = []
	for event in events[date]:
		if event["name"] != event_name:
			kept.append(event)
	events[date] = kept


func _build_grid() -> void:
	for child in day_grid.get_children():
		day_grid.remove_child(child)
		child.queue_free()

	for header in WEEKDAY_HEADERS:
		day_grid.add_child(_header_label(header))

	# Empty cells push the 1st under the right weekday.
	for _blank in GameDate.weekday_index(current_year, current_month, 1):
		day_grid.add_child(_blank_cell())

	var total_days := GameDate.days_in_month(current_year, current_month)
	for day in total_days:
		if _day_in_range(current_year, current_month, day + 1):
			var cell := _day_cell(day + 1)
			day_grid.add_child(cell)
			_paint_cell(cell, day + 1)
		elif _before_first_date(current_year, current_month, day + 1):
			# Keeps the month's first day under the right weekday.
			day_grid.add_child(_blank_cell())

	# Pad out the last week so the row is a full one.
	while day_grid.get_child_count() % 7 != 0:
		day_grid.add_child(_blank_cell())


func _header_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", HEADER_COLOUR)
	return label


## An empty space in the grid. It fills its column but not its row, so weeks
## that hold no dates of their own collapse instead of leaving a gap.
func _blank_cell() -> Control:
	var cell := Control.new()
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return cell


## One date in the grid: the number, plus the first event on that day.
func _day_cell(day: int) -> Button:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(_on_day_pressed.bind(day, button))

	# A Button is not a container, so the contents are anchored by hand.
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 10
	box.offset_top = 4
	box.offset_right = -10
	box.offset_bottom = -4
	button.add_child(box)

	var number := Label.new()
	number.text = str(day)
	number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(number)

	var day_events := get_events(GameDate.iso(current_year, current_month, day))
	if not day_events.is_empty():
		box.add_child(_event_label(day_events))

	return button


func _event_label(day_events: Array[Dictionary]) -> Label:
	var label := Label.new()
	label.text = str(day_events[0]["name"])
	if day_events.size() > 1:
		label.text += " +%d" % (day_events.size() - 1)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", EVENT_COLOUR)
	return label


## Colours a date cell, and makes today brighter than the days around it.
## This waits until the cell is in the tree, where the theme can be read.
func _paint_cell(button: Button, day: int) -> void:
	var is_today := _is_today(day)
	for state in CELL_COLOURS:
		var style: StyleBox = button.get_theme_stylebox(state)
		if style is StyleBoxFlat:
			var flat := style.duplicate() as StyleBoxFlat
			var colour: Color = CELL_COLOURS[state]
			if is_today:
				colour = TODAY_COLOUR
			flat.bg_color = colour
			button.add_theme_stylebox_override(state, flat)


func _is_today(day: int) -> bool:
	return (not today.is_empty()
		and int(today.get("year", 0)) == current_year
		and int(today.get("month", 0)) == current_month
		and int(today.get("day", 0)) == day)


## Shows the events for a date in a panel beside the date that was clicked.
func _show_events(date: String, button: Button) -> void:
	for child in events_list.get_children():
		events_list.remove_child(child)
		child.queue_free()

	var parts := date.split("-")
	var year := int(parts[0])
	var month := int(parts[1])
	var day := int(parts[2])

	events_list.add_child(_list_label(
		"%s, %s" % [GameDate.weekday_name(year, month, day), GameDate.pretty(year, month, day)],
		20, HEADER_COLOUR))

	var day_events := get_events(date)
	if day_events.is_empty():
		events_list.add_child(_list_label("No events", 18, HEADER_COLOUR))
	for event in day_events:
		var time := str(event["time"])
		var text := "%s (all day)" % event["name"]
		if not time.is_empty():
			text = "%s (%s)" % [event["name"], time]
		events_list.add_child(_list_label(text, 18, EVENT_COLOUR))

	events_panel.reset_size()
	_place_panel(button)


func _list_label(text: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	return label


## Sits the panel beside the clicked date, flipping sides near the edge.
func _place_panel(button: Button) -> void:
	events_panel.show()
	var cell := button.get_global_rect()
	var panel_size := events_panel.size
	var gap := 8.0
	var position_x := cell.end.x + gap
	if position_x + panel_size.x > size.x - 16.0:
		position_x = cell.position.x - panel_size.x - gap
	var position_y := clampf(cell.position.y, 16.0, size.y - panel_size.y - 16.0)
	events_panel.global_position = Vector2(position_x, position_y)


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.13)
	style.border_color = Color(0.24, 0.35, 0.44)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	return style


func _event_before(a: Dictionary, b: Dictionary) -> bool:
	var a_time := str(a["time"])
	var b_time := str(b["time"])
	if a_time == b_time:
		return false
	if a_time.is_empty():
		return true
	if b_time.is_empty():
		return false
	return a_time < b_time


## Spreads each holiday across every date it covers.
func _load_school_holidays() -> void:
	for holiday in SCHOOL_HOLIDAYS:
		var start := _parse_iso(str(holiday["start"]))
		var finish := _parse_iso(str(holiday["end"]))
		var number := GameDate.day_number(start["year"], start["month"], start["day"])
		var last := GameDate.day_number(finish["year"], finish["month"], finish["day"])
		while number <= last:
			var date := GameDate.from_day_number(number)
			add_event(GameDate.iso(date["year"], date["month"], date["day"]), str(holiday["name"]))
			number += 1


func is_holiday(day: int) -> bool:
	var holidays: Array = []
	for holiday in SCHOOL_HOLIDAYS:
		var start := _parse_iso(str(holiday["start"]))
		var finish := _parse_iso(str(holiday["end"]))
		var number := GameDate.day_number(start["year"], start["month"], start["day"])
		var last := GameDate.day_number(finish["year"], finish["month"], finish["day"])
		holidays.append([number, last])
	
	var isHoliday := false
	for holiday in holidays:
		isHoliday = isHoliday or (holiday[0] <= day and day <= holiday[1])

	return isHoliday


func _parse_iso(date: String) -> Dictionary:
	var parts := date.split("-")
	return {"year": int(parts[0]), "month": int(parts[1]), "day": int(parts[2])}


func _day_in_range(year: int, month: int, day: int) -> bool:
	return (not _before_first_date(year, month, day)
		and not _after_last_date(year, month, day))


func _before_first_date(year: int, month: int, day: int) -> bool:
	return GameDate.day_number(year, month, day) < GameDate.day_number(FIRST_YEAR, FIRST_MONTH, FIRST_DAY)


func _after_last_date(year: int, month: int, day: int) -> bool:
	return GameDate.day_number(year, month, day) > GameDate.day_number(LAST_YEAR, LAST_MONTH, LAST_DAY)


func _is_first_page() -> bool:
	return _page_number() <= FIRST_YEAR * 12 + FIRST_MONTH


func _is_last_page() -> bool:
	return _page_number() >= LAST_YEAR * 12 + LAST_MONTH


## Months counted from year zero, so pages can be added up and compared.
func _page_number() -> int:
	return current_year * 12 + current_month


func _page_year(page: int) -> int:
	return floori(float(page - 1) / 12.0)


func _page_month(page: int) -> int:
	return page - 12 * _page_year(page)


func _clamp_page() -> void:
	var page := clampi(_page_number(), FIRST_YEAR * 12 + FIRST_MONTH, LAST_YEAR * 12 + LAST_MONTH)
	current_year = _page_year(page)
	current_month = _page_month(page)


func _on_previous_pressed() -> void:
	var page := _page_number() - 1
	show_page(_page_year(page), _page_month(page))


func _on_next_pressed() -> void:
	var page := _page_number() + 1
	show_page(_page_year(page), _page_month(page))


func _on_day_pressed(day: int, button: Button) -> void:
	_show_events(GameDate.iso(current_year, current_month, day), button)


## Clicking anywhere but the panel closes it.
func _unhandled_input(event: InputEvent) -> void:
	if events_panel.visible and event is InputEventMouseButton and event.pressed:
		events_panel.hide()


func _on_close_pressed() -> void:
	queue_free()
