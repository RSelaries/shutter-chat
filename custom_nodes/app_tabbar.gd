class_name AppTabBar
extends HBoxContainer


signal tab_selected(tab: AppTab)


func _ready() -> void:
	set_child_meta()
	
	for child in get_children():
		var tab_name: StringName = child.get_meta(&"tab_name")
		var tab: AppTab = AppTab.find_tab(tab_name)
		child.pressed.connect(tab_selected.emit.bind(tab))


func _notification(what: int) -> void:
	if what == NOTIFICATION_CHILD_ORDER_CHANGED:
		set_child_meta()


func select_tab(tab: AppTab, send_signal: bool = true) -> void:
	for child in get_children():
		child.set_pressed_no_signal(false)
		if child.get_meta(&"tab_name") == tab.name:
			if send_signal:
				child.button_pressed = true
			else:
				child.set_pressed_no_signal(true)


func set_child_meta() -> void:
	for child in get_children():
		var tab_name: String
		if not child.has_meta(&"tab_name"):
			tab_name = child.name.to_snake_case()
			child.set_meta(&"tab_name", tab_name)
