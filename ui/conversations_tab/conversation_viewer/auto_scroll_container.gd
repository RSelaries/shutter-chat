class_name AutoScrollContainer
extends ScrollContainer

## Emitted when content is added whil not at the bottom.
## [br]Used to display 'Scroll to bottom' button.
signal request_scroll_to_bottom
## Emitted when bottom is reached. Hide scroll to bottom button.
signal reached_bottom

@export var bottom_threshold: float = 8.0
@export var smooth_scroll: bool = false
@export var smooth_duration: float = 0.2
@onready var shadow_top: TextureRect = %ShadowTop
@onready var shadow_bottom: TextureRect = %ShadowBottom

var swipping: bool = false
var _stick_to_bottom: bool = true
var _scrolling_programmatically: bool = false
var _last_scroll_value: int


func _ready() -> void:
	get_child(0).resized.connect(_on_content_resized)
	get_v_scroll_bar().value_changed.connect(_on_scroll_value_changed)
	# Détecte aussi les changements de page (taille visible) du scrollbar
	get_v_scroll_bar().changed.connect(_on_scrollbar_changed)


func _process(_delta: float) -> void:
	shadow_top.visible = scroll_vertical != 0
	shadow_bottom.visible = not _stick_to_bottom
	if swipping:
		scroll_vertical = _last_scroll_value
	else:
		_last_scroll_value = scroll_vertical


func is_at_bottom() -> bool:
	var bar := get_v_scroll_bar()
	return bar.value >= bar.max_value - bar.page - bottom_threshold


func scroll_to_bottom() -> void:
	_stick_to_bottom = true
	_apply_scroll_to_bottom()
	reached_bottom.emit()


func _on_content_resized() -> void:
	if _stick_to_bottom:
		_apply_scroll_to_bottom.call_deferred()
	else:
		request_scroll_to_bottom.emit()


func _on_scrollbar_changed() -> void:
	if _stick_to_bottom and not _scrolling_programmatically:
		_apply_scroll_to_bottom.call_deferred()


func _on_scroll_value_changed(_value: float) -> void:
	if _scrolling_programmatically:
		return
	var at_bottom := is_at_bottom()
	if at_bottom and not _stick_to_bottom:
		_stick_to_bottom = true
		reached_bottom.emit()
	elif not at_bottom:
		_stick_to_bottom = false


func _apply_scroll_to_bottom() -> void:
	await get_tree().process_frame
	var bar := get_v_scroll_bar()
	var target := bar.max_value - bar.page
	
	
	_scrolling_programmatically = true
	if smooth_scroll:
		var tween := create_tween()
		tween.tween_property(self, "scroll_vertical", int(target), smooth_duration)
		tween.finished.connect(func(): _scrolling_programmatically = false)
	else:
		scroll_vertical = int(target)
		_scrolling_programmatically = false
