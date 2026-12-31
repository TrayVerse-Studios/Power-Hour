class_name Player
extends RefCounted
## Data about the player. RefCounted (not Node) because it is never on screen.

enum Gender { MALE, FEMALE, NON_BINARY }

## Player's first name
var char_fname: String

## Player's last name
var char_lname: String

## Player's full name
var char_name: String

## Player's gender
var gender: Gender

## Is player male
var is_male: bool

## Is player female
var is_female: bool

## Is player non-binary
var is_non_binary: bool

## Pronouns
var ALL_PRONOUNS: Dictionary = {
	"male": ["he", "him", "his", "his", "himself"],
	"female": ["she", "her", "her", "hers", "herself"],
	"non-binary": ["they", "them", "their", "theirs", "themselves"]
}

## Player's pronouns
var pronouns: Array

## Player's superhero alias
var char_alias: String

## Player's power
var power: Dictionary

## Player's relationships
var relationships: Dictionary = {}

## Player's fame (0 to 100)
var fame: int = 0

## Player's morality (-100 to 100)
var morality: int = 0

## Player's level (1 to 50)
var level: int = 1

## Player's XP
var xp: int = 0

## Levels
var max_xp: int = 100

## Player's skill points
## Used to unlock abilities
var skill_points: int = 0


## _init is Python's __init__; it runs on Player.new(...).
func _init(fname: String, lname: String, player_gender: Gender,
		alias: String = "", starting_power: Dictionary = {}) -> void:
	char_fname = fname
	char_lname = lname
	char_name = ("%s %s" % [fname, lname]).strip_edges()
	gender = player_gender
	is_male = gender == Gender.MALE
	is_female = gender == Gender.FEMALE
	is_non_binary = gender == Gender.NON_BINARY
	pronouns = ALL_PRONOUNS["male"] if is_male else ALL_PRONOUNS["female"] if is_female else ALL_PRONOUNS["non-binary"]
	char_alias = alias
	power = Powers.random_power() if starting_power.is_empty() else starting_power


func fix_fame() -> void:
	fame = clampi(fame, 0, 100)


func fix_morality() -> void:
	morality = clampi(morality, -100, 100)

func set_level() -> void:
	if xp == max_xp:
		xp = 0
		level += 1
		skill_points += 3
		max_xp *= 1.25

func _process(delta: float) -> void:
	fix_fame()
	fix_morality()
	set_level()
