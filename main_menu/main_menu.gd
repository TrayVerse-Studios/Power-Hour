class_name MainMenu
extends Control
## The title screen: one "Play" button.

# @onready fills the variable in once the child nodes exist.
# $PlayButton is shorthand for get_node("PlayButton").
@onready var play_button: Button = $PlayButton


func _ready() -> void:
	# A signal is Godot's version of command=... on a button.
	play_button.pressed.connect(App.start_game)
