class_name ConversationsTab
extends Tab


## Emitted when a conversation changed.
static var conversation_updated: Signal
## A reference to the [b]Conversations[/b] node.
static var conversations_tab: ConversationsTab
## A dictionnary of the current state of all conversations
static var conversations_states: Dictionary[StringName, Dictionary]

static var conversation_panel: TabContainer
static var conversations_list: ConversationsList

# Emitted when a conversation changed.
signal _conversation_updated(conversation_name: StringName)


static func start_conv(conversation_name: StringName, cue: String, options: Dictionary[String, Variant] = {}) -> void:
	# If the conversation viewer was not created yet
	if not Conversations.conversations[conversation_name].group.get("node"):
		var new_conv: ConversationViewer = ConversationViewer.SCENE.instantiate()
		new_conv.group = Conversations.conversations[conversation_name].group
		new_conv.options = options
		# connect previous button
		new_conv.quit_conversation.connect(conversation_panel.hide)
		new_conv.quit_group.connect(func():
				conversations_list.remove_conversation(conversation_name)
				conversation_panel.hide())
		new_conv.open_conversation.connect(func():
				App.root.node.tabs_container.change_tab(AppTab.find_tab(&"conversations"))
				App.root.node.tab_bar.select_tab(AppTab.find_tab(&"conversations"), false)
				conversations_tab._open_conversation(conversation_name))
		new_conv.updated.connect(conversation_updated.emit.bind(conversation_name))
		conversations_tab.conversation_panel.add_child(new_conv)
		Conversations.conversations[conversation_name].group.node = new_conv
	
	var conv_node: ConversationViewer = Conversations.conversations[conversation_name].group.node
	conv_node.start(Conversations.conversations[conversation_name].resource, cue)
	conversation_updated.emit(conversation_name)
	conversations_list._on_conversation_updated(conversation_name)


func _init() -> void:
	conversations_tab = self
	conversation_updated = _conversation_updated


func _ready() -> void:
	conversation_panel = %ConversationPanel
	conversations_list = %ConversationsList
	AppTab.find_tab(&"conversations").node = self
	conversation_panel.hide()
	conversations_list.open_conversation.connect(_open_conversation)
	start_conv(Conversations.DARON, "info", {"auto_advance": true, "on_open": "loop"})
	start_conv(Conversations.EDUC, "info", {"auto_advance": true, "on_open": "loop"})


func _open_conversation(conversation_name: StringName) -> void:
	conversation_panel.show()
	Conversations.conversations[conversation_name].group.unread = 0
	conversation_updated.emit(conversation_name)
	Conversations.conversations[conversation_name].group.node.show()


func _tab_unfocused() -> void:
	conversation_panel.hide()


func _tab_reloaded() -> void:
	conversation_panel.hide()
