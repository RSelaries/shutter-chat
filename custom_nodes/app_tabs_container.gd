@tool
class_name AppTabsContainer
extends Container


signal tab_swiped(tab: AppTab)


@export var current_tab: int = 0: set = _set_current_tab


var _tabs: PackedStringArray
var swipping: bool = false
var _swipping_velocity: float
var offset: float


func _ready() -> void:
	current_tab = 2


func _process(delta: float) -> void:
	if not swipping:
		offset = move_toward(offset, 0.0, App.SWIPPING_SPEED * delta)
	
	fit_childs()
 

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.is_pressed():
			swipping = true
		else:
			swipping = false
			if (abs(offset) > size.x / 2.0
			or abs(offset) > size.x / 5.0 and abs(_swipping_velocity) > App.SWIPPING_SPEED):
				if offset > 0:
					current_tab -= 1
					offset = offset - size.x
				else:
					current_tab += 1
					offset = size.x + offset
				tab_swiped.emit(AppTab.find_tab(get_child(current_tab).get_meta(&"tab_name")))
	if event is InputEventScreenDrag:
		offset += event.relative.x
		if not is_zero_approx(event.relative.x):
			_swipping_velocity = event.velocity.x
		if current_tab == 0:
			offset = clampf(offset, -9999, 0.0)
		elif current_tab == get_child_count() - 1:
			offset = clampf(offset, 0.0, 9999)


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		fit_childs()
	elif what == NOTIFICATION_CHILD_ORDER_CHANGED:
		current_tab = clampi(current_tab, 0, get_child_count() - 1)
		_tabs.clear()
		for child in get_children():
			var tab_name: String
			if child.has_meta(&"tab_name"):
				tab_name = child.get_meta(&"tab_name")
			else:
				tab_name = child.name.to_snake_case()
				child.set_meta(&"tab_name", StringName(tab_name))
			_tabs.append(tab_name)


func fit_childs() -> void:
	for i in get_child_count():
		var c: Control = get_child(i)
		var child_pos_x := (i - current_tab) * size.x + offset
		fit_child_in_rect(c, Rect2(Vector2(child_pos_x, 0), size))


func change_tab(to: AppTab) -> void:
	offset = 0.0
	swipping = false
	for i in _tabs.size():
		if _tabs[i] == to.name:
			current_tab = i
			queue_sort()
			return
	push_error("Tab %s not found in container %s." % [to.name, self])


func _set_current_tab(value: int) -> void:
	# If changing tab to current tab, reload it
	if value == current_tab:
		if not Engine.is_editor_hint():
			if get_child(value).has_method(&"_tab_reloaded"):
				get_child(value)._tab_reloaded()
		return
	
	# Unfocusing previous tab
	if not Engine.is_editor_hint():
		if is_node_ready() and get_child(current_tab).has_method(&"_tab_unfocused"):
			get_child(current_tab)._tab_unfocused()
	
	# Srtting 'current_tab'
	current_tab = clampi(value, 0, get_child_count() - 1)
	
	# Focusing current tab
	if not Engine.is_editor_hint():
		if is_node_ready() and get_child(current_tab).has_method(&"_tab_focused"):
			get_child(current_tab)._tab_focused()
	
	if Engine.is_editor_hint(): queue_sort()
