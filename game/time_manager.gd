class_name TimeManager
extends Node
## The in-game clock: one real second is one game minute.

## Signals let this node announce a change without knowing who is listening.
signal clock_changed(time_text: String)
signal day_changed(day_name: String, day_count: int, date: int, month_name: String, year: int)

const GameDate := preload("res://game/game_date.gd")

const DAYS: Array[String] = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]

const DEBUG_SPEED: float = 1844674407370955161

## [Month, Amount of days]
const MONTHS := [
	["January", 31],
	["February", 28],
	["March", 31],
	["April", 30],
	["May", 31],
	["June", 30],
	["July", 31],
	["August", 31],
	["September", 30],
	["October", 31],
	["November", 30],
	["December", 31]
]

enum Format { HOUR_12, HOUR_24 }

## @export shows the variable in the Inspector when this node is selected.
@export var format: Format = Format.HOUR_12

var day_count := 1
var hour := 6
var minute := 0

## Month (9=Sept, 3=Mar, etc.)
var month_count := 9

## Date (7th, 12th, 1st, etc.)
var date := 7

var year := 2026

## A "getter": worked out from day_count each time it is read.
var day: String:
	get:
		return DAYS[(day_count - 1) % DAYS.size()]

var month: String:
	get:
		return MONTHS[month_count - 1][0]

# A Timer node replaces tkinter's self.after(1000, ...).
@onready var timer: Timer = $Timer

func _ready() -> void:
	timer.timeout.connect(advance_minute)


func time_format(formatted: bool = true) -> String:
	# %02d means "a whole number, padded with zeros to 2 digits".
	if format == Format.HOUR_24 or not formatted:
		return "%02d:%02d" % [hour, minute]
	var hours := hour % 12
	if hours == 0:
		hours = 12
	var suffix := "AM" if hour < 12 else "PM"
	return "%02d:%02d %s" % [hours, minute, suffix]


## Starts a new game: Day 1, 6:00, and the clock running.
func start_new() -> void:
	day_count = 1
	hour = 6
	minute = 0
	tick_day()
	tick_clock()
	timer.start(1 / DEBUG_SPEED)


func advance_year() -> void:
	month_count %= 12
	year += 1


func advance_month() -> void:
	month_count += 1
	date = 1
	if month_count > 12:
		advance_year()


func advance_day() -> void:
	day_count += 1
	date += 1
	hour %= 24
	minute = 0
	if date > GameDate.days_in_month(year, month_count):
		advance_month()
	tick_day()


func advance_hour() -> void:
	hour += 1
	minute %= 60
	if hour >= 24:
		advance_day()


func advance_minute() -> void:
	minute += 1
	if minute >= 60:
		advance_hour()
	tick_clock()


func tick_clock() -> void:
	clock_changed.emit(time_format())


func tick_day() -> void:
	day_changed.emit(day, day_count, date, month, year)

func paused() -> bool:
	return timer.paused

## A paused Timer remembers how long it had left.
func pause() -> void:
	timer.paused = true


func resume() -> void:
	timer.paused = false


## Note the order: minutes first, then hours (same as the Python).
func set_clock(minutes: int, hours: int) -> void:
	minute = minutes
	hour = hours
	tick_clock()
	timer.start(1 / DEBUG_SPEED)


## Skips time forward. Overflow carries into hours and days.
func add_clock(minutes: int = 0, hours: int = 0) -> void:
	var total := hour * 60 + minute + hours * 60 + minutes
	var days_passed := floori(total / 1440.0)  # 1440 minutes in a day
	total = posmod(total, 1440)
	hour = floori(total / 60.0)
	minute = total % 60
	if days_passed != 0:
		add_day(days_passed)
	tick_clock()


func add_day(days: int) -> void:
	day_count += days
	tick_day()
