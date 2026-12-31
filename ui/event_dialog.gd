class_name EventDialog
extends Window
## Shows story messages one at a time.

signal _button_pressed

@onready var message_label: Label = %Message
@onready var button: Button = %AdvanceButton
@onready var shortcut := Shortcut.new()
@onready var enter1 := InputEventKey.new()
@onready var enter2 := InputEventKey.new()

func _ready() -> void:
	button.pressed.connect(_button_pressed.emit)
	# The window's X only works once the last message is showing.
	close_requested.connect(_on_close_requested)

	enter1.keycode = KEY_ENTER
	enter2.keycode = KEY_KP_ENTER
	shortcut.events = [enter1, enter2]
	button.shortcut = shortcut

func _on_enter(_text: String) -> void:
	_button_pressed.emit()

## msg is a String, or an Array of Strings.
func show_messages(msg: Variant) -> void:
	var messages: Array = msg if msg is Array else [msg]
	popup_centered()

	for i in messages.size():
		message_label.text = str(messages[i])
		button.text = "%s (Enter)" % ["Continue" if i == messages.size() - 1 else "Advance"]
		await _button_pressed

	queue_free()


func _on_close_requested() -> void:
	if button.text == "Continue":
		_button_pressed.emit()
