class_name App
extends Control


const SWIPPING_SPEED = 2000.0


static var root = AppTab.new(&"root", [
	AppTab.new(&"map"),
	AppTab.new(&"conversations"),
	AppTab.new(&"photo"),
	AppTab.new(&"settings"),
])

@onready var tabs_container: AppTabsContainer = %TabsContainer
@onready var tab_bar: AppTabBar = %TabBar


func _ready() -> void:
	tab_bar.tab_selected.connect(tabs_container.change_tab)
	tabs_container.tab_swiped.connect(tab_bar.select_tab.bind(false))
	root.node = self
	
	Conversations.start_conv(Conversations.START_CONVERSATION, "start")


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			Input.set_custom_mouse_cursor(preload("uid://b1agxco4syy36"), Input.CURSOR_ARROW, Vector2(12, 6))
		else:
			Input.set_custom_mouse_cursor(preload("uid://bvy1o4djmhwak"), Input.CURSOR_ARROW, Vector2(12, 6))
