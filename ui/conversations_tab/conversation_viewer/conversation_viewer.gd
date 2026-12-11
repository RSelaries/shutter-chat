class_name ConversationViewer
extends PanelContainer


# Delete the conversation
@warning_ignore("unused_signal") signal quit_group
# Quit viewing the conversation
signal quit_conversation
signal open_conversation
signal updated


const SCENE = preload("uid://174fg64s685b")
const SWIPPING_DEADZONE = 80
const WAIT_TIME_PER_CARACTER = 0.05
const MESSAGE_WAIT_TIME = 0.5


var group: Dictionary

## The dialogue resource
var dialogue_resource: DialogueResource
## Temporary game states
var temporary_game_states: Array = []
## A dictionary to store any ephemeral variables
var locals: Dictionary = {}
## The current line
var dialogue_line: DialogueLine: set = _set_dialogue_line
## Additionnal options
var options: Dictionary[String, Variant] = {}

var _previous_dialogue_line: DialogueLine = null
var _scrolling: bool = false
var _swipping: bool = false
var _swipping_value: float = 0.0
var _swipping_velocity: float
var _auto_advance: bool = false
var _on_open: String = ""
var _dialogue_on_open: bool = false
var _in_conversation: bool = false


@onready var quit_conversation_btn: TextureButton = %QuitConversationBtn
@onready var conversation_name_label: Label = %ConversationName
@onready var no_response: ResponseScene = %NoResponse
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu
@onready var messages_container: VBoxContainer = %MessagesContainer
@onready var scroll_container: AutoScrollContainer = %ScrollContainer
@onready var scroll_to_bottom_btn: Button = %ScrollToBottomBtn
@onready var writing_hint: HBoxContainer = %WritingHint
@onready var wrinting_pfp: TextureRect = %WrintingPfp


func _ready() -> void:
	# Options
	if options.has("auto_advance"):
		_auto_advance = options.get("auto_advance")
	if options.has("on_open"):
		_dialogue_on_open = true
		_on_open = options.get("on_open")
	
	# Signals
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	GameStates.game_states_changed.connect(_on_game_states_changed)
	visibility_changed.connect(_on_visivility_changed)
	responses_menu.response_selected.connect(_on_response_selected)
	quit_conversation_btn.pressed.connect(quit_conversation.emit)
	scroll_container.request_scroll_to_bottom.connect(scroll_to_bottom_btn.show)
	scroll_container.reached_bottom.connect(scroll_to_bottom_btn.hide)
	scroll_to_bottom_btn.pressed.connect(scroll_container.scroll_to_bottom)
	scroll_container.scroll_ended.connect(func(): _scrolling = false)
	scroll_container.scroll_started.connect(func(): _scrolling = true)
	
	# Conversation name
	conversation_name_label.text = group.name
	
	scroll_to_bottom_btn.hide()
	writing_hint.hide()


func _exit_tree() -> void:
	AppTab.find_tab(group.name)


func _process(delta: float) -> void:
	if _swipping:
		offset_transform_position.x = _swipping_value
	else:
		offset_transform_position.x = move_toward(offset_transform_position.x, 0.0, App.SWIPPING_SPEED * delta)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and not _scrolling:
		_swipping_value += event.relative.x
		_swipping_velocity = event.velocity.x
		if _swipping_value >= SWIPPING_DEADZONE and not _swipping:
			_swipping_value = 0
			_swipping = true
			scroll_container.swipping = true
	if event is InputEventScreenTouch and event.is_released():
		_swipping = false
		scroll_container.swipping = false
		if (abs(offset_transform_position.x) >= size.x / 2.0
		or (abs(offset_transform_position.x) >= size.x / 4.0 and abs(_swipping_velocity) > App.SWIPPING_SPEED)):
			quit_conversation.emit()


func start(res: DialogueResource, cue: String = "") -> void:
	_in_conversation = true
	temporary_game_states = [self, ConversationsTab.conversations_tab, Characters.new()]
	dialogue_resource = res
	dialogue_line = await dialogue_resource.get_next_dialogue_line(cue, temporary_game_states)


## Go to the next line
func next(next_id: String) -> void:
	_previous_dialogue_line = dialogue_line
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	# Hide responses
	responses_menu.responses = []
	no_response.show()
	
	# Wait before showing line
	if dialogue_line.character != "player" and not _auto_advance:
		# Show writing hint
		if dialogue_line.text != "":
			writing_hint.show()
			wrinting_pfp.texture = Characters.get_character_pfp(dialogue_line.character)
		
		# Wait
		await get_tree().create_timer(dialogue_line.text.length() * WAIT_TIME_PER_CARACTER).timeout
		
		# Hide writing prompt
		writing_hint.hide()
	
	# Update responses
	responses_menu.responses = dialogue_line.responses
	
	# Create new message
	if dialogue_line.character and dialogue_line.text:
		var new_message: Message = Message.SCENE.instantiate()
		new_message.character_id = dialogue_line.character
		new_message.message_content = dialogue_line.text
		# Is follow up message ?
		if _previous_dialogue_line:
			if _previous_dialogue_line.character == dialogue_line.character:
				new_message.follow_up_message = true
		# Add message
		messages_container.add_child(new_message)
		
		# Add to log
		group.log.append({"text": dialogue_line.text, "character": dialogue_line.character})
		
		# Send notification if message not visible
		if not is_visible_in_tree() and not _auto_advance:
			var notif_text: String = dialogue_line.text
			if notif_text.length() >= 144:
				notif_text = notif_text.substr(0, 143) + "..."
			var notif: Notification.Notif = Notification.Notif.create(group.name, dialogue_line.text, group.icon)
			notif.destroy_signal = visibility_changed
			group.unread += 1
			NotificationManager.show_notification(notif, 2.0, open_conversation.emit)
	
	# Conversation updated
	updated.emit()
	
	# Go to next line
	if dialogue_line.responses.size() > 0:
		no_response.hide()
		responses_menu.focus_first_item()
		return
	elif not _auto_advance:
		if dialogue_line.time in ["auto", ""]:
			await get_tree().create_timer(MESSAGE_WAIT_TIME).timeout
		else:
			var time: float = dialogue_line.time.to_float()
			await get_tree().create_timer(time).timeout
	
	next(dialogue_line.next_id)


func add_status(status: String, notif: bool = true) -> void:
	_previous_dialogue_line = null
	var status_node := RichTextLabel.new()
	status_node.theme_type_variation = &"StatusLabel"
	status_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_node.text = status
	status_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_node.fit_content = true
	messages_container.add_child(status_node)
	group.log.append({"text": status, "type": "status"})
	if notif:
		if not is_visible_in_tree():
			var notif_text: String = status
			if notif_text.length() >= 144:
				notif_text = notif_text.substr(0, 143) + "..."
			var notification_obj: Notification.Notif = Notification.Notif.create(group.name, status, group.icon)
			notification_obj.destroy_signal = visibility_changed
			group.unread += 1
			NotificationManager.show_notification(notification_obj, 2.0, open_conversation.emit)


func _on_visivility_changed() -> void:
	if not is_node_ready(): return
	if _in_conversation: return
	if not _dialogue_on_open: return
	if not is_visible_in_tree(): return
	
	start(dialogue_resource, _on_open)


func _on_game_states_changed() -> void:
	if not responses_menu.responses.is_empty():
		dialogue_line.refresh()
		responses_menu.responses = dialogue_line.responses


func _on_response_selected(response: DialogueResponse) -> void:
	responses_menu.responses = []
	no_response.show()
	next(response.next_id)


func _set_dialogue_line(line: DialogueLine) -> void:
	dialogue_line = line
	if is_instance_valid(line):
		apply_dialogue_line()


func _on_dialogue_ended(res: DialogueResource) -> void:
	if res != dialogue_resource: return
	_auto_advance = false
	_in_conversation = false
