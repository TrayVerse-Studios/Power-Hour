class_name Powers
extends RefCounted
## The POWERS dictionary.

const ALL := {
	"electricity": {
		"name": "Electrokinesis",
		"colours": [Color("#0184E1"), Color("#004B81")],
		"backstory": "fell into a vat of electric eels"
	},
}


## "static" means you call it on the class: Powers.copy_of("base").
## Constants are read-only, so hand out a deep copy (Python's deepcopy).
static func copy_of(id: String) -> Dictionary:
	return ALL[id].duplicate(true)

static func random_power() -> Dictionary:
	var power = ALL.keys()[randi() % ALL.size()]
	return copy_of(power)
