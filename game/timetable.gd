class_name TimeTable
extends Window
## The school timetable: five days across, six lessons down, plus
## registration, break and lunch.

## Index 0 is Monday.
const DAYS: Array[String] = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]

## Every row of the table, in the order it is shown.
const PERIODS: Array[Dictionary] = [
	{"name": "Registration", "start": "08:30", "end": "08:50"},
	{"name": "Period 1", "start": "08:50", "end": "09:50"},
	{"name": "Period 2", "start": "09:50", "end": "10:50"},
	{"name": "Break", "start": "10:50", "end": "11:10"},
	{"name": "Period 3", "start": "11:10", "end": "12:10"},
	{"name": "Period 4", "start": "12:10", "end": "13:10"},
	{"name": "Lunch", "start": "13:10", "end": "14:00"},
	{"name": "Period 5", "start": "14:00", "end": "15:00"},
	{"name": "Period 6", "start": "15:00", "end": "16:00"},
]

## Rows with the same thing every day, so they get one wide cell instead of
## five repeats.
const WHOLE_WEEK_ROWS: Array[String] = ["Break", "Lunch"]

## What each day looks like. Add or change lessons here.
const TIMETABLE: Dictionary = {
	"Monday": {
		"Registration": {"subject": "Form Time", "teacher": "Mrs Devlin"},
		"Period 1": {"subject": "Maths", "teacher": "Mr Whitlock"},
		"Period 2": {"subject": "English", "teacher": "Ms Ellery"},
		"Period 3": {"subject": "Biology", "teacher": "Dr Sato"},
		"Period 4": {"subject": "History", "teacher": "Mr Bexley"},
		"Period 5": {"subject": "French", "teacher": "Mme Laurent"},
		"Period 6": {"subject": "PE", "teacher": "Mr Pike"},
	},
	"Tuesday": {
		"Registration": {"subject": "Form Time", "teacher": "Mrs Devlin"},
		"Period 1": {"subject": "English", "teacher": "Ms Ellery"},
		"Period 2": {"subject": "Maths", "teacher": "Mr Whitlock"},
		"Period 3": {"subject": "Chemistry", "teacher": "Dr Sato"},
		"Period 4": {"subject": "Geography", "teacher": "Mrs Okonjo"},
		"Period 5": {"subject": "Art", "teacher": "Ms Aird"},
		"Period 6": {"subject": "Computing", "teacher": "Mr Castell"},
	},
	"Wednesday": {
		"Registration": {"subject": "Form Time", "teacher": "Mrs Devlin"},
		"Period 1": {"subject": "Maths", "teacher": "Mr Whitlock"},
		"Period 2": {"subject": "Physics", "teacher": "Dr Sato"},
		"Period 3": {"subject": "English", "teacher": "Ms Ellery"},
		"Period 4": {"subject": "French", "teacher": "Mme Laurent"},
		"Period 5": {"subject": "History", "teacher": "Mr Bexley"},
		"Period 6": {"subject": "PE", "teacher": "Mr Pike"},
	},
	"Thursday": {
		"Registration": {"subject": "Form Time", "teacher": "Mrs Devlin"},
		"Period 1": {"subject": "Biology", "teacher": "Dr Sato"},
		"Period 2": {"subject": "Maths", "teacher": "Mr Whitlock"},
		"Period 3": {"subject": "English", "teacher": "Ms Ellery"},
		"Period 4": {"subject": "Computing", "teacher": "Mr Castell"},
		"Period 5": {"subject": "Geography", "teacher": "Mrs Okonjo"},
		"Period 6": {"subject": "Art", "teacher": "Ms Aird"},
	},
	"Friday": {
		"Registration": {"subject": "Form Time", "teacher": "Mrs Devlin"},
		"Period 1": {"subject": "Maths", "teacher": "Mr Whitlock"},
		"Period 2": {"subject": "English", "teacher": "Ms Ellery"},
		"Period 3": {"subject": "Chemistry", "teacher": "Dr Sato"},
		"Period 4": {"subject": "History", "teacher": "Mr Bexley"},
		"Period 5": {"subject": "RE", "teacher": "Mr Achebe"},
		"Period 6": {"subject": "Physics", "teacher": "Dr Sato"},
	},
}

const TEXT_COLOUR := Color(0.863, 0.894, 0.933)
const DIM_COLOUR := Color(0.55, 0.65, 0.74)
const LESSON_BG := Color(0.09, 0.13, 0.18)
const LESSON_BORDER := Color(0.17, 0.25, 0.33)
const REST_BG := Color(0.13, 0.16, 0.2)
const TIME_BG := Color(0.05, 0.08, 0.11)
const HEADING_BG := Color(0.122, 0.416, 0.647)

const TIME_COLUMN_WIDTH := 210
const CELL_SEPARATION := 6

@onready var rows: VBoxContainer = %Rows
@onready var close_button: Button = %CloseButton


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	_build()


## Opens the timetable on top of the game.
func show_timetable() -> void:
	popup_centered()


func _build() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	rows.add_child(_heading_row())
	for period in PERIODS:
		rows.add_child(_period_row(period))


## The M T W T F row at the top of the table.
func _heading_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", CELL_SEPARATION)
	row.add_child(_heading_cell("Time", TIME_COLUMN_WIDTH, false))
	for day in DAYS:
		row.add_child(_heading_cell(day, 0, true))
	return row


func _heading_cell(text: String, width: int, expand: bool) -> PanelContainer:
	var cell := _panel(HEADING_BG, Color(0, 0, 0, 0))
	cell.size_flags_vertical = Control.SIZE_FILL
	if width > 0:
		cell.custom_minimum_size = Vector2(width, 0)
	if expand:
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var label := _label(text, 20, TEXT_COLOUR)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cell.add_child(label)
	return cell


## One row of the table: its time, then either five lessons or one wide cell.
func _period_row(period: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", CELL_SEPARATION)
	row.add_child(_time_cell(period))
	var period_name := str(period["name"])
	if period_name in WHOLE_WEEK_ROWS:
		row.add_child(_whole_week_cell(period_name))
	else:
		for day in DAYS:
			row.add_child(_lesson_cell(day, period_name))
	return row


func _time_cell(period: Dictionary) -> PanelContainer:
	var cell := _panel(TIME_BG, Color(0, 0, 0, 0))
	cell.custom_minimum_size = Vector2(TIME_COLUMN_WIDTH, 0)
	cell.size_flags_horizontal = Control.SIZE_FILL

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.add_child(_label(str(period["name"]), 17, TEXT_COLOUR))
	box.add_child(_label("%s - %s" % [period["start"], period["end"]], 15, DIM_COLOUR))
	cell.add_child(box)
	return cell


func _whole_week_cell(period_name: String) -> PanelContainer:
	var cell := _panel(REST_BG, Color(0, 0, 0, 0))
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var label := _label(period_name, 18, DIM_COLOUR)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cell.add_child(label)
	return cell


## The subject and who teaches it on one day.
func _lesson_cell(day: String, period_name: String) -> PanelContainer:
	var cell := _panel(LESSON_BG, LESSON_BORDER)
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var subject := "Free"
	var teacher := ""
	if TIMETABLE.has(day) and TIMETABLE[day].has(period_name):
		var lesson: Dictionary = TIMETABLE[day][period_name]
		subject = str(lesson.get("subject", subject))
		teacher = str(lesson.get("teacher", ""))

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	box.add_child(_label(subject, 19, TEXT_COLOUR))
	if not teacher.is_empty():
		box.add_child(_label(teacher, 15, DIM_COLOUR))
	cell.add_child(box)
	return cell


func _panel(background: Color, border: Color) -> PanelContainer:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	if border.a > 0.0:
		style.border_color = border
		style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(10)

	var cell := PanelContainer.new()
	cell.add_theme_stylebox_override("panel", style)
	cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return cell


func _label(text: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	return label


func _on_close_pressed() -> void:
	queue_free()
