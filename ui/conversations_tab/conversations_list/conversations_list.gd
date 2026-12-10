class_name ConversationsList
extends ScrollContainer


signal open_conversation(conversation_name: StringName)


var opened_conversations: PackedStringArray


@onready var conversation_labels_container: VBoxContainer = %ConversationLabelsContainer


func _ready() -> void:
	ConversationsTab.conversations_tab._conversation_updated.connect(_on_conversation_updated)


func remove_conversation(conversation_name: StringName) -> void:
	opened_conversations.erase(conversation_name)
	for child:ConversationLabel in conversation_labels_container.get_children():
		if child.conversation_name == conversation_name:
			child.queue_free()


func _on_conversation_updated(conversation_name: StringName) -> void:
	if conversation_name in opened_conversations:
		return
	else:
		opened_conversations.append(conversation_name)
		var new_conv: ConversationLabel = ConversationLabel.SCENE.instantiate()
		new_conv.open_conversation.connect(open_conversation.emit)
		new_conv.conversation_name = conversation_name
		conversation_labels_container.add_child(new_conv)
