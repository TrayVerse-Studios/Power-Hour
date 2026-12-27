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


func _ready() -> void:
	ok_button.pressed.connect(_on_submit)
	cancel_button.pressed.connect(_on_cancel)
	close_requested.connect(_on_cancel)
	entry.text_submitted.connect(_on_enter)  # the Enter key


## banned is a String of characters, or an Array of words.
func ask(text: String = "Enter value:", type: Type = Type.YES_NO, banned: Variant = "",
		window_title: String = "Input", ok_text: String = "Submit",
		cancel_text: String = "Close") -> Variant:
	_type = type
	_banned = banned
	title = window_title
	prompt.text = text
	ok_button.text = ok_text
	cancel_button.text = cancel_text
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
