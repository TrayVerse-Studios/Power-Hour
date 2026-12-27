class_name OptionsDialog
extends Window
## A question with a row of answer buttons. It cannot be closed without picking.

signal chosen(result: Variant)

@onready var question: Label = %Question
@onready var button_row: HBoxContainer = %ButtonRow


## Each choice is either a String, or [button_text, value_to_return].
## Use as: var answer = await dialog.ask("Pick one", ["A", ["B", 2]])
func ask(text: String, choices: Array) -> Variant:
	question.text = text

	for i in choices.size():
		var choice: Variant = choices[i]
		var button_text := "Option Index %d" % i
		var value: Variant = choice

		if choice is String:
			button_text = choice
		elif choice is Array:
			# GDScript has no exceptions; assert() stops a debug run instead.
			assert(choice.size() in [1, 2], "An option list is [text] or [text, value]")
			button_text = str(choice[0])
			value = choice[-1]

		var button := Button.new()
		button.text = button_text
		# bind() fixes the argument now, like lambda o=option: ... in Python.
		button.pressed.connect(_pick.bind(value))
		button_row.add_child(button)

	popup_centered()
	var result: Variant = await chosen
	queue_free()  # delete this popup at the end of the frame
	return result


func _pick(value: Variant) -> void:
	chosen.emit(value)
