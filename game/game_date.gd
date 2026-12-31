extends RefCounted
## Date helpers shared by the clock and the calendar.
##
## A date is a plain Dictionary: {"year": 2026, "month": 9, "day": 7}.
## Godot's Time class does the hard work, so leap years look after themselves.

const MONTH_NAMES: Array[String] = [
	"January", "February", "March", "April", "May", "June",
	"July", "August", "September", "October", "November", "December"
]

## Index 0 is Monday, index 6 is Sunday.
const WEEKDAY_NAMES: Array[String] = [
	"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
]

const SECONDS_PER_DAY := 86400


## How many days have passed since 1 January 1970.
## Comparing two of these numbers tells you which date comes first.
static func day_number(year: int, month: int, day: int) -> int:
	var unix_time := Time.get_unix_time_from_datetime_dict(
		{"year": year, "month": month, "day": day})
	return int(unix_time) / SECONDS_PER_DAY


## Turns a day number back into a date Dictionary.
static func from_day_number(number: int) -> Dictionary:
	var date := Time.get_datetime_dict_from_unix_time(number * SECONDS_PER_DAY)
	return {"year": date["year"], "month": date["month"], "day": date["day"]}


## 28, 29, 30 or 31, depending on the month and whether it is a leap year.
static func days_in_month(year: int, month: int) -> int:
	var next_year := year if month < 12 else year + 1
	var next_month := month + 1 if month < 12 else 1
	return day_number(next_year, next_month, 1) - day_number(year, month, 1)


## 0 for Monday, 6 for Sunday: the calendar's M T W T F S S row.
static func weekday_index(year: int, month: int, day: int) -> int:
	return posmod(day_number(year, month, day) + 3, 7)


static func weekday_name(year: int, month: int, day: int) -> String:
	return WEEKDAY_NAMES[weekday_index(year, month, day)]


static func month_name(month: int) -> String:
	return MONTH_NAMES[month - 1]


## "2026-09-07": used as the key for a day's events.
static func iso(year: int, month: int, day: int) -> String:
	return "%04d-%02d-%02d" % [year, month, day]


## "1st", "2nd", "3rd", "11th" and so on.
static func ordinal(day: int) -> String:
	var suffix := "th"
	if day % 100 < 11 or day % 100 > 13:
		match day % 10:
			1:
				suffix = "st"
			2:
				suffix = "nd"
			3:
				suffix = "rd"
	return "%d%s" % [day, suffix]


## "7th September 2026"
static func pretty(year: int, month: int, day: int) -> String:
	return "%s %s %d" % [ordinal(day), month_name(month), year]
