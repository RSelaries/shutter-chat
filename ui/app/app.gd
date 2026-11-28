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
	
	await get_tree().create_timer(1.0).timeout
	Conversations.start_conv(Conversations.START_CONVERSATION, "start")
