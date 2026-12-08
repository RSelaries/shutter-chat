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


#var conversation_name: String
#var conversation_icon: Texture2D
var group: Dictionary

## The dialogue resource
var dialogue_resource: DialogueResource
## Temporary game states
var temporary_game_states: Array = []
## A dictionary to store any ephemeral variables
var locals: Dictionary = {}
## The current line
var dialogue_line: DialogueLine: set = _set_dialogue_line

var _previous_dialogue_line: DialogueLine = null
#var _next_dialogue_line: DialogueLine
var _scrolling: bool = false
var _swipping: bool = false
var _swipping_value: float = 0.0
var _swipping_velocity: float


@onready var quit_conversation_btn: TextureButton = %QuitConversationBtn
@onready var conversation_name_label: Label = %ConversationName
@onready var no_response: ResponseScene = %NoResponse
@onready var responses_menu: DialogueResponsesMenu = %ResponsesMenu
@onready var messages_container: VBoxContainer = %MessagesContainer
@onready var scroll_container: AutoScrollContainer = %ScrollContainer
@onready var scroll_to_bottom_btn: Button = %ScrollToBottomBtn
@onready var shadow_top: TextureRect = %ShadowTop
@onready var shadow_bottom: TextureRect = %ShadowBottom
@onready var writing_hint: HBoxContainer = %WritingHint
@onready var wrinting_pfp: TextureRect = %WrintingPfp


func _ready() -> void:
	# Signals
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
	shadow_top.visible = scroll_container.scroll_vertical != 0
	shadow_bottom.visible = not scroll_container._stick_to_bottom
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
	temporary_game_states = [self, Conversations.conversations_tab]
	dialogue_resource = res
	dialogue_line = await dialogue_resource.get_next_dialogue_line(cue, temporary_game_states)


## Go to the next line
func next(next_id: String) -> void:
	_previous_dialogue_line = dialogue_line
	dialogue_line = await dialogue_resource.get_next_dialogue_line(next_id, temporary_game_states)


## Apply any changes to the balloon given a new [DialogueLine].
func apply_dialogue_line() -> void:
	# Update responses
	no_response.show()
	responses_menu.responses = dialogue_line.responses
	
	# Wait before showing line
	if dialogue_line.character != "player":
		# Show writing hint
		if dialogue_line.text != "":
			writing_hint.show()
			wrinting_pfp.texture = Characters.get_character_pfp(dialogue_line.character)
		
		# Wait
		await get_tree().create_timer(dialogue_line.text.length() * WAIT_TIME_PER_CARACTER).timeout
		
		# Hide writing prompt
		writing_hint.hide()
	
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
		if not is_visible_in_tree():
			var notif_text: String = dialogue_line.text
			if notif_text.length() >= 144:
				notif_text = notif_text.substr(0, 143) + "..."
			var notif: Notification.Notif = Notification.Notif.create(group.name, dialogue_line.text, group.icon)
			notif.destroy_signal = visibility_changed
			group.unread += 1
			NotificationManager.show_notification(notif, open_conversation.emit)
	
	# Conversation updated
	updated.emit()
	
	# Go to next line
	if dialogue_line.responses.size() > 0:
		no_response.hide()
		responses_menu.focus_first_item()
	else:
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
			NotificationManager.show_notification(notification_obj, open_conversation.emit)


func _on_response_selected(response: DialogueResponse) -> void:
	next(response.next_id)


func _set_dialogue_line(line: DialogueLine) -> void:
	dialogue_line = line
	if is_instance_valid(line):
		apply_dialogue_line()
