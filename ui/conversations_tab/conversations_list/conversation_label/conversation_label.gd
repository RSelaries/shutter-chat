class_name ConversationLabel
extends PanelContainer


signal open_conversation(conversation_name: StringName)


const SCENE = preload("uid://cv0nididdfxra")


var conversation_name: StringName
var group: Dictionary


@onready var conversation_icon: TextureRect = %ConversationIcon
@onready var group_name: Label = %ConversationName
@onready var conversation_status: Label = %ConversationStatus
@onready var open_conversation_btn: Button = %OpenConversationBtn


func _ready() -> void:
	ConversationsTab.conversation_updated.connect(_on_conversation_updated)
	open_conversation_btn.pressed.connect(open_conversation.emit.bind(conversation_name))
	
	group = Conversations.conversations[conversation_name].group
	group_name.text = group.name
	conversation_icon.texture = group.icon
	_on_conversation_updated(conversation_name)


func _on_conversation_updated(conv_name: StringName) -> void:
	# Don't update if it's not this conversation
	if conv_name != conversation_name: return
	
	# Go to top of list
	get_parent().move_child(self, 0)
	
	# Update group name
	group_name.text = group.name
	
	# Update status message
	var messages_non_lus: int = group.unread
	if messages_non_lus == 0:
		if group.log.is_empty():
			conversation_status.text = "Nouvelle conversation"
			return
		var last_message: String = group.log[-1].get("text") as String
		if last_message != "":
			conversation_status.text = "%s" % last_message
			return
	else:
		var plural: String = "s" if messages_non_lus > 1 else ""
		conversation_status.text = "Vous avez %s message%s non lu%s." % [messages_non_lus, plural, plural]
