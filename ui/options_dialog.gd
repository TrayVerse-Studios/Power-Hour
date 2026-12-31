class_name OptionsDialog
extends Window
## A question with a row of answer buttons. It cannot be closed without picking.

signal chosen(result: Variant)

@onready var question: Label = %Question
@onready var button_row: HBoxContainer = %ButtonRow

var keys: Array = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0]

func _ready() -> void:
	close_requested.connect(App.blank)

## Each choice is either a String, or [button_text, value_to_return].
## Use as: var answer = await dialog.ask("Pick one", ["A", ["B", 2]])
func ask(text: String, choices: Array, pause: bool = false) -> Variant:
	if pause:
		process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().paused = true
		always_on_top = true

	assert(1 <= choices.size() or choices.size() <= 10, "No more than 10 choices and no less than 0")
	question.text = text

	for i in choices.size():
		var choice: Variant = choices[i]
		var key: int = 0 if i == 9 else i + 1
		var button_text := "Option %d" % key
		var value: Variant = choice


		if choice is String:
			button_text = "%s (%d)" % [choice, key]
		elif choice is Array:
			# GDScript has no exceptions; assert() stops a debug run instead.
			assert(choice.size() in [1, 2], "An option list is [text] or [text, value]")
			button_text = "%s (%d)" % [str(choice[0]), key]
			value = choice[-1]

		var button := Button.new()
		button.text = button_text
		var shortcut := Shortcut.new()
		var input_key := InputEventKey.new()
		input_key.keycode = keys[i]
		shortcut.events = [input_key]
		button.shortcut = shortcut
		# bind() fixes the argument now, like lambda o=option: ... in Python.
		button.pressed.connect(_pick.bind(value))
		button_row.add_child(button)

	popup_centered()
	var result: Variant = await chosen
	queue_free()  # delete this popup at the end of the frame
	get_tree().paused = false
	return result


func _pick(value: Variant) -> void:
	chosen.emit(value)