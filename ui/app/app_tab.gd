class_name AppTab
extends RefCounted


static var tabs: Array[AppTab]


var name: StringName
var node: Node

var _children: Array[AppTab]
var _parent: AppTab


static func find_tab(tab_name: StringName) -> AppTab:
	for tab in tabs:
		if tab.name == tab_name:
			return tab
	return null


func _init(tab_name: StringName, children: Array[AppTab] = []) -> void:
	name = tab_name
	_children = children
	tabs.append(self)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		tabs.remove_at(tabs.find(self))


func open() -> void:
	pass


func has_parent() -> bool:
	return is_instance_valid(_parent)


func get_parent() -> AppTab:
	return _parent


func get_child(index: int) -> AppTab:
	return _children[index]


func add_child(child: AppTab) -> void:
	_children = _children + [child]


func _set_children(value: Array[AppTab]) -> void:
	_children = value
	for child in _children:
		child._parent = self
