extends Node
## Autoload ("singleton"): Godot creates this once at startup and keeps it alive
## while scenes change. It holds what was global in power_hour.py.

const MAIN_MENU_SCENE := "res://main_menu/main_menu.tscn"
const GAME_SCENE := "res://game/game.tscn"

## Python: player = Player(fname="", lname="", gender="non-binary", alias="")
var player := Player.new("", "", Player.Gender.NON_BINARY, "")


func _ready() -> void:
	# Stop Godot quitting by itself, so that closing the window during a game
	# can go back to the main menu (see _notification below).
	get_tree().auto_accept_quit = false


## Godot calls this for engine events. This one is the window's X button.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if get_tree().current_scene is Game:
			# Deferred: the tree is still passing this notification round, and
			# scenes cannot be swapped until it has finished.
			go_to_main_menu.call_deferred()
		else:
			get_tree().quit()


func _unhandled_key_input(event: InputEvent) -> void:
	# "echo" is the auto-repeat you get from holding a key down.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()


func toggle_fullscreen() -> void:
	var window := get_window()
	if window.mode == Window.MODE_FULLSCREEN:
		window.mode = Window.MODE_MAXIMIZED
	else:
		window.mode = Window.MODE_FULLSCREEN


func start_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)


func go_to_main_menu() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func blank() -> void:
	pass
