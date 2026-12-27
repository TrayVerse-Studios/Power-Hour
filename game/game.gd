class_name Game
extends Control
## The main game screen.

signal advance_pressed

# preload() loads a scene when the script loads; instantiate() makes a copy of it.
const OPTIONS_DIALOG := preload("res://ui/options_dialog.tscn")
const EVENT_DIALOG := preload("res://ui/event_dialog.tscn")
const INPUT_DIALOG := preload("res://ui/input_dialog.tscn")

# %Name finds a node marked "Access as Unique Name" in the scene editor.
@onready var time_manager: TimeManager = %TimeManager
@onready var day_count_label: Label = %DayCountLabel
@onready var day_label: Label = %DayLabel
@onready var clock_label: Label = %ClockLabel
@onready var advance_button: Button = %AdvanceButton


func _ready() -> void:
	advance_button.pressed.connect(proceed)
	time_manager.clock_changed.connect(_on_clock_changed)
	time_manager.day_changed.connect(_on_day_changed)
	time_manager.start_new()
	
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
	time_manager.resume()



## The test popup that Python's play() shows.
func _run_test_question() -> void:
	# "await" pauses this function (not the game) until the popup has an answer.
	var test: Variant = await options("As a test, please select an option",
		["Hi", ["Greetings", "Salutations"], ["1", 1], ["3.1415926", 3.1415926], ["True", true]])
	print(test)


func proceed() -> void:
	advance_pressed.emit()


func ready_for_advance() -> void:
	advance_button.disabled = false
	advance_button.grab_focus()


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
func options(text: String, choices: Array) -> Variant:
	var dialog: OptionsDialog = OPTIONS_DIALOG.instantiate()
	add_child(dialog)
	return await dialog.ask(text, choices)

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


func _on_clock_changed(time_text: String) -> void:
	clock_label.text = time_text


func _on_day_changed(day_name: String, day_count: int) -> void:
	day_label.text = day_name
	day_count_label.text = "Day %d" % day_count
