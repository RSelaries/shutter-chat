class_name ResponseScene
extends HBoxContainer


@export var is_placeholder: bool = false
@export var text: String

@onready var response_content: RichTextLabel = $ResponseContent


func _ready() -> void:
	response_content.add_theme_color_override(&"default_color", Color("#777") if is_placeholder else Color.WHITE)
	response_content.text = text
