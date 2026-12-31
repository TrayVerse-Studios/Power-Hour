class_name InputDialog
extends Window
## A small text-entry popup. Nothing in the game opens it yet (same as Python).
##
##   var dialog: InputDialog = preload("res://ui/input_dialog.tscn").instantiate()
##   add_child(dialog)
##   var name_typed: Variant = await dialog.ask("Name?", InputDialog.Type.TEXT_INPUT)
##   # name_typed is a String, or null if the player closed the popup

enum Type { YES_NO, TEXT_INPUT }

signal finished(result: Variant)

var tm = TimeManager.new()

var _type := Type.YES_NO
var _banned: Variant = ""

@onready var prompt: Label = %Prompt
@onready var entry: LineEdit = %Entry
@onready var ok_button: Button = %OkButton
@onready var cancel_button: Button = %CancelButton
@onready var error_box: AcceptDialog = %ErrorBox
@onready var y_shortcut := Shortcut.new()
@onready var n_shortcut := Shortcut.new()
@onready var enter_shortcut := Shortcut.new()
@onready var back_shortcut := Shortcut.new()
@onready var y := InputEventKey.new()
@onready var n := InputEventKey.new()
@onready var enter1 := InputEventKey.new()
@onready var enter2 := InputEventKey.new()
@onready var back := InputEventKey.new()


func _ready() -> void:
	ok_button.pressed.connect(_on_submit)
	cancel_button.pressed.connect(_on_cancel)
	close_requested.connect(App.blank)
	entry.text_submitted.connect(_on_enter)  # the Enter key
	y.keycode = KEY_Y
	n.keycode = KEY_N
	enter1.keycode = KEY_ENTER
	enter2.keycode = KEY_KP_ENTER
	back.keycode = KEY_BACKSPACE

	y_shortcut.events = [y]
	n_shortcut.events = [n]
	enter_shortcut.events = [enter1, enter2]
	back_shortcut.events = [back]


## banned is a String of characters, or an Array of words.
func ask(text: String = "Enter value:", type: Type = Type.YES_NO, banned: Variant = "",
		window_title: String = "Input", ok_text: String = "Submit",
		cancel_text: String = "Close") -> Variant:
	_type = type
	_banned = banned
	title = window_title
	prompt.text = text
	if _type == Type.YES_NO:
		ok_button.text = "%s (Y)" % ok_text
		ok_button.shortcut = y_shortcut
		cancel_button.text = "%s (N)" % cancel_text
		cancel_button.shortcut = n_shortcut
	else:
		ok_button.text = "%s (Enter)" % ok_text
		ok_button.shortcut = enter_shortcut
		cancel_button.text = "%s (Backspace)" % cancel_text
		cancel_button.shortcut = back_shortcut
	cancel_button.visible = type == Type.YES_NO

	popup_centered()
	entry.grab_focus()
	var result: Variant = await finished
	queue_free()
	return result


func _on_enter(_text: String) -> void:
	if _type == Type.TEXT_INPUT:
		_on_submit()


func _on_submit() -> void:
	for item in _banned:  # loops over characters (String) or words (Array)
		if entry.text.contains(item):
			_show_error("Inputted word/character is invalid")
			return

	if entry.text.strip_edges().is_empty():
		_show_error("Please input a text")
		return

	finished.emit(entry.text)


func _on_cancel() -> void:
	finished.emit(null)


## Same wording as TrayError(0, message) from the trayverse package.
func _show_error(message: String) -> void:
	error_box.dialog_text = "Invalid input: %s (Error Code: 0)" % message
	error_box.popup_centered()
