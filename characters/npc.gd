class_name NPC
extends RefCounted
## A non-player character. None are created yet (same as Python).

enum Type { HUMAN, METAHUMAN, ALIEN, CYBERNETIC }
enum Alignment { HERO, ANTI_HERO, CIVILIAN, WILDCARD, VILLAIN }

const ALIGNMENT_DEFAULTS := {
	Alignment.HERO: 50,
	Alignment.ANTI_HERO: 10,
	Alignment.CIVILIAN: 0,
	Alignment.WILDCARD: -10,
	Alignment.VILLAIN: -50,
}

var char_fname: String
var char_lname: String
var char_name: String
var gender: Player.Gender
var type: Type
var alignment: Alignment
var char_alias: String
var power: Dictionary
var relationships: Dictionary
var fame: int
var morality: int


## Pass null for npc_morality to use the default for the alignment.
func _init(fname: String, lname: String, npc_gender: Player.Gender, npc_type: Type,
		npc_alignment: Alignment, alias: String = "", starting_power: Dictionary = {},
		starting_relationships: Dictionary = {}, starting_fame: int = 0,
		npc_morality: Variant = null) -> void:
	char_fname = fname
	char_lname = lname
	char_name = ("%s %s" % [fname, lname]).strip_edges()
	gender = npc_gender
	type = npc_type
	alignment = npc_alignment
	char_alias = alias
	power = Powers.copy_of("base") if starting_power.is_empty() else starting_power
	relationships = starting_relationships.duplicate(true)
	fame = starting_fame
	morality = ALIGNMENT_DEFAULTS[alignment] if npc_morality == null else int(npc_morality)
