class_name Characters
extends RefCounted


const DEFAULT_PFP = preload("uid://dfe02qgf7gydp")
const JOHN_PORK_PFP = preload("uid://id4vw41duqgn")
const SOYJACK_PFP = preload("uid://bowiyrwjbn7qg")


const characters_list: Dictionary[StringName, Dictionary] = {
	"player": PLAYER,
	"ami_1": AMI_1,
	"ennemi_1": ENNEMI_1,
	"daron": DARON,
	"educ": EDUC,
}

const DARON = { "display_name": "Le daron", "pfp": DEFAULT_PFP }
const PLAYER = { "display_name": "Toi", "pfp": DEFAULT_PFP }
const AMI_1 = { "display_name": "John Pork (Ami 1)", "pfp": JOHN_PORK_PFP }
const ENNEMI_1 = { "display_name": "Mamadou des Doucettes", "pfp": SOYJACK_PFP }
const EDUC = { "display_name": "Victor (educ)", "pfp": DEFAULT_PFP }


static var player_name: String = "Athavan"


# Used for DialogueManager
var name: String = "characters"


static func get_player_name() -> String:
	return player_name


static func get_character_name(character_id: StringName) -> String:
	if characters_list.has(character_id):
		return characters_list[character_id].get(&"display_name")
	else:
		return "Nom pas trouvé"


static func get_character_pfp(character_id: StringName) -> Texture2D:
	var dict = characters_list.get(character_id)
	if dict:
		return dict.get(&"pfp")
	return null
