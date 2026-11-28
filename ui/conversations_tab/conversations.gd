class_name Conversations
extends Tab


const START_CONVERSATION = &"start_conversation"
const CREATION_GROUPE = &"creation_groupe"


## Emitted when a conversation changed.
static var conversation_updated: Signal
## A reference to the [b]Conversations[/b] node.
static var conversations_tab: Conversations
## A dictionnary of the current state of all conversations
static var conversations_states: Dictionary[StringName, Dictionary]
## A dictionnary of all groups
static var groups = {
	"ami_1": {
		"name": "Ami 1",
		"icon": Characters.JOHN_PORK_PFP,
		"unread": 0, "log": [], "node": null
	},
	"groupe_rixe": {
		"name": ', '.join([Characters.AMI_1.display_name, Characters.ENNEMI_1.display_name]),
		"icon": Characters.DEFAULT_PFP,
		"unread": 0, "log": [], "node": null,
	},
}
## A dictionnary of all conversations [DialogueResource]s.
static var conversations: Dictionary[StringName, Dictionary] = {
	START_CONVERSATION: {
		"group": groups.ami_1,
		"resource": preload("uid://bkr51cajdsf6r"),
	},
	CREATION_GROUPE: {
		"group": groups.groupe_rixe,
		"resource": preload("uid://dlp1kx7q38we"),
	},
}
static var conversation_panel: TabContainer
static var conversations_list: ConversationsList


# Emitted when a conversation changed.
signal _conversation_updated(conversation_name: StringName)


#@onready var conversation_panel: TabContainer = %ConversationPanel
#@onready var conversations_list: ConversationsList = %ConversationsList


static func start_conv(conversation_name: StringName, cue: String) -> void:
	# If the conversation viewer was not created yet
	if not conversations[conversation_name].group.get("node"):
		var new_conv: ConversationViewer = ConversationViewer.SCENE.instantiate()
		new_conv.group = conversations[conversation_name].group
		# connect previous button
		new_conv.quit_conversation.connect(conversation_panel.hide)
		new_conv.open_conversation.connect(func():
				App.root.node.tabs_container.change_tab(AppTab.find_tab(&"conversations"))
				App.root.node.tab_bar.select_tab(AppTab.find_tab(&"conversations"), false)
				conversations_tab._open_conversation(conversation_name))
		new_conv.updated.connect(conversation_updated.emit.bind(conversation_name))
		conversations_tab.conversation_panel.add_child(new_conv)
		conversations[conversation_name].group.node = new_conv
	var conv_node: ConversationViewer = conversations[conversation_name].group.node
	conv_node.start(conversations[conversation_name].resource, cue)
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


func _open_conversation(conversation_name: StringName) -> void:
	conversation_panel.show()
	conversations[conversation_name].group.unread = 0
	conversation_updated.emit(conversation_name)
	conversations[conversation_name].group.node.show()


func _tab_unfocused() -> void:
	conversation_panel.hide()


func _tab_reloaded() -> void:
	conversation_panel.hide()
