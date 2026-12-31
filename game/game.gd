class_name Game
extends Control
## The main game screen.

signal advance_pressed

# preload() loads a scene when the script loads; instantiate() makes a copy of it.
const OPTIONS_DIALOG := preload("res://ui/options_dialog.tscn")
const EVENT_DIALOG := preload("res://ui/event_dialog.tscn")
const INPUT_DIALOG := preload("res://ui/input_dialog.tscn")
const TIMETABLE := preload("res://game/timetable.tscn")
const CALENDAR := preload("res://game/calendar.tscn")

# %Name finds a node marked "Access as Unique Name" in the scene editor.
@onready var time_manager: TimeManager = %TimeManager
@onready var calendar: Calendar = %Calendar
@onready var day_count_label: Label = %DayCountLabel
@onready var day_label: Label = %DayLabel
@onready var clock_label: Label = %ClockLabel
@onready var calendar_button: Button = %CalendarButton
@onready var timetable_button: Button = %TimetableButton
@onready var playing: bool = false
# @onready var advance_button: Button = %AdvanceButton


func _ready() -> void:
	# advance_button.pressed.connect(proceed)
	time_manager.clock_changed.connect(_on_clock_changed)
	time_manager.day_changed.connect(_on_day_changed)
	calendar_button.pressed.connect(_calendar)
	timetable_button.pressed.connect(_timetable)
	time_manager.start_new()

	intro()

func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_ESCAPE):
		quit_game()
	
	if time_manager.time_format(false) == "07:30" and not calendar.is_holiday(time_manager.day_count): # School leave notification
		pass

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		quit_game()

## The test popup that Python's play() shows.
func _run_test_question() -> void:
	# "await" pauses this function (not the game) until the popup has an answer.
	var test: Array[Variant] = []
	test.append(await options("As a test, please select an option",
		["Hi", ["Greetings", "Salutations"], ["1", 1], ["3.1415926", 3.1415926], ["True", true]]))
	test.append(await input("As a test, please select an option"))
	test.append(await input("As a test, please select an option", INPUT_DIALOG.Type.TEXT_INPUT))
	for answer in test:
		print(answer)


func proceed() -> void:
	advance_pressed.emit()


#func ready_for_advance() -> void:
#	advance_button.disabled = false
#	advance_button.grab_focus()


## Use as: await wait_for_advance()   (Python: self.wait())
func wait_for_advance() -> void:
	await advance_pressed


## Shows one message (a String) or several in turn (an Array of Strings).
## Use as: await event_msg("Something happened")
func event_msg(msg: Variant) -> void:
	var dialog: EventDialog = EVENT_DIALOG.instantiate()
	add_child(dialog)
	await dialog.show_messages(msg)


## Asks a question and returns the picked value. See OptionsDialog.ask().
func options(text: String, choices: Array, pause: bool = false) -> Variant:
	var dialog: OptionsDialog = OPTIONS_DIALOG.instantiate()
	add_child(dialog)
	return await dialog.ask(text, choices, pause)


func input(text: String = "Enter value:", type = INPUT_DIALOG.Type.YES_NO, banned: Variant = "",
		window_title: String = "Input", ok_text: String = "Submit",
		cancel_text: String = "Close", pause: bool = false) -> Variant:
	pause = pause and (not time_manager.paused())
	if pause and (not time_manager.paused()):
		time_manager.pause()
	var dialog: InputDialog = INPUT_DIALOG.instantiate()
	add_child(dialog)
	var output: Variant = await dialog.ask(text, type, banned, window_title, ok_text, cancel_text)
	if pause and time_manager.paused():
		time_manager.resume()
	return output.strip_edges()


func _calendar() -> void:
	var cal: Calendar = CALENDAR.instantiate()
	add_child(cal)
	# Hand over the in-game date so the calendar opens on the right month.
	cal.show_calendar({"year": time_manager.year, "month": time_manager.month_count, "day": time_manager.date})


func _timetable() -> void:
	var timetable: TimeTable = TIMETABLE.instantiate()
	add_child(timetable)
	timetable.show_timetable()


func _on_clock_changed(time_text: String) -> void:
	clock_label.text = time_text


func _on_day_changed(day_name: String, day_count: int, date: int, month_name: String, year: int) -> void:
	var suffix := "st" if (str(date)[-1] == "1" and date != 11) else "nd" if (str(date)[-1] == "2" and date != 12) else "rd" if (str(date)[-1] == "3" and date != 13) else "th"
	day_label.text = "%s, %d%s %s %d" % [day_name, date, suffix, month_name, year]
	day_count_label.text = "Day %d" % day_count


func intro() -> void:
	time_manager.pause()
	var _fname: String = await input("What is your first name?", InputDialog.Type.TEXT_INPUT, "", "Enter First Name")
	_fname = _fname.capitalize()
	var _lname: String = await input("What is your last name?", InputDialog.Type.TEXT_INPUT, "", "Enter Last Name")
	_lname = _lname.capitalize()
	var _name: String = "%s %s" % [_fname, _lname]
	var _gender: Player.Gender = await options("Hello, %s! What is your gender?" % _name, [["Male", Player.Gender.MALE], ["Female", Player.Gender.FEMALE], ["Non-binary", Player.Gender.NON_BINARY]])
	var _power: Dictionary = Powers.random_power()
	var _alias: String = await input("Your power is %s. What is your superhero alias?" % _power["name"].to_lower(), InputDialog.Type.TEXT_INPUT, "", "Enter Alias")
	_alias = _alias.capitalize()
	var player = Player.new(_fname, _lname, _gender, _alias, _power)

	var _msg: Array = [
		"There was once a %s named %s." % ["boy" if player.is_male else "girl" if player.is_female else "person", player.char_name],
		"%s was an ordinary teenager until %s %s, giving her the power of %s." % [player.char_fname, player.pronouns[0], player.power["backstory"], player.power["name"].to_lower()],
		"After refining %s, %s grew into the hero of Tide City..." % [player.pronouns[2], player.char_name],
		"the one and only...",
		"%s" % player.char_alias
		]

	await event_msg(_msg)
	play()

func play() -> void:
	playing = true
	time_manager.resume()

func quit_game() -> void:
	var quit: Variant = await options("Quit game?", [["Quit To Main Menu", "menu"], ["Quit To Desktop", "desktop"], ["Cancel", "cancel"]], true)
	if quit == "menu":
		time_manager.timer.stop()
		App.go_to_main_menu()
	elif quit == "desktop":
		get_tree().quit()
