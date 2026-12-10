# Conversations
extends Node


const START_CONVERSATION = &"start_conversation"
const CREATION_GROUPE = &"creation_groupe"


## A dictionnary of all groups
var groups = {
	"ami_1": {
		"name": "Ami 1",
		"icon": Characters.JOHN_PORK_PFP,
		"unread": 0, "log": [], "node": null
	},
	"groupe_rixe": {
		"name": ', '.join([Characters.AMI_1.display_name, Characters.ENNEMI_1.display_name]),
		"icon": Characters.SOYJACK_PFP,
		"unread": 0, "log": [], "node": null,
	},
}
## A dictionnary of all conversations [DialogueResource]s.
var conversations: Dictionary[StringName, Dictionary] = {
	&"start_conversation": {
		"group": groups.ami_1,
		"resource": preload("uid://bkr51cajdsf6r"),
	},
	&"creation_groupe": {
		"group": groups.groupe_rixe,
		"resource": preload("uid://dlp1kx7q38we"),
	},
}


func start_conv(conversation_name: StringName, cue: String) -> void:
	ConversationsTab.start_conv(conversation_name, cue)
