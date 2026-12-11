# Conversations
extends Node


const START_CONVERSATION = &"start_conversation"
const GROUPE_BAGARRE = &"groupe_bagarre"
const DARON = &"daron"
const EDUC = &"educ"


## A dictionnary of all groups
var groups = {
	"ami_1": {
		"name": Characters.AMI_1.display_name,
		"icon": Characters.AMI_1.pfp,
		"unread": 0, "log": [], "node": null,
	},
	"groupe_bagarre": {
		"name": ', '.join([Characters.AMI_1.display_name, Characters.ENNEMI_1.display_name]),
		"icon": Characters.SOYJACK_PFP,
		"unread": 0, "log": [], "node": null,
	},
	"daron": {
		"name": Characters.DARON.display_name,
		"icon": Characters.DARON.pfp,
		"unread": 0, "log": [], "node": null,
	},
	"educ": {
		"name": Characters.EDUC.display_name,
		"icon": Characters.EDUC.pfp,
		"unread": 0, "log": [], "node": null,
	},
}
## A dictionnary of all conversations [DialogueResource]s.
var conversations: Dictionary[StringName, Dictionary] = {
	START_CONVERSATION: {
		"group": groups.ami_1,
		"resource": preload("uid://bkr51cajdsf6r"),
	},
	GROUPE_BAGARRE: {
		"group": groups.groupe_bagarre,
		"resource": preload("uid://dlp1kx7q38we"),
	},
	DARON: {
		"group": groups.daron,
		"resource": preload("uid://ly8q8e040acu"),
	},
	EDUC: {
		"group": groups.educ,
		"resource": preload("uid://bk8t7t3atvnrx"),
	},
}


func start_conv(conversation_name: StringName, cue: String) -> void:
	ConversationsTab.start_conv(conversation_name, cue)
