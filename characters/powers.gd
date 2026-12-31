class_name Powers
extends RefCounted
## The POWERS dictionary.

const ALL := {
	"electrokinesis": {
		"name": "Electrokinesis",
		"colours": [Color("#0184E1"), Color("#004B81")],
		"backstory": "fell into a vat of electric eels",
		"skills": {
			"attacks": {
					"zap": {
					"name": "Zap",
					"desc": "Sparks of electricity",
					"unlocked": true,
					"level": 1,
					"cost": 0,
					"required": []
				}
			}
		}
	},
	"pyrokinesis": {
		"name": "Pyrokinesis",
		"colours": [Color("#e10101"), Color("#810000")],
		"backstory": "fell into a volcano",
		"skills": {
			"attacks": {
				"flame": {
					"name": "Flame",
					"desc": "A small flame",
					"unlocked": true,
					"level": 1,
					"cost": 0,
					"required": []
				}
			}
		}
	},
	"spider": {
		"name": "Spider Physiology",
		"colours": [Color("#e10101"), Color("#810000")],
		"backstory": "was bitten by a radioactive spider",
		"skills": {
			"attacks": {
					"punch": {
					"name": "Punch",
					"desc": "A punch was some strength",
					"unlocked": true,
					"level": 1,
					"cost": 0,
					"required": []
				}
			}
		}
	},
}


## "static" means you call it on the class: Powers.copy_of("base").
## Constants are read-only, so hand out a deep copy (Python's deepcopy).
static func copy_of(id: String) -> Dictionary:
	return ALL[id].duplicate(true)

static func random_power() -> Dictionary:
	var power = ALL.keys()[randi() % ALL.size()]
	return copy_of(power)
