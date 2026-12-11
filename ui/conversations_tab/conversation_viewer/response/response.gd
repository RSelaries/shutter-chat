class_name ResponseScene
extends HBoxContainer


const RESPONSE_NORMAL = preload("uid://b47o2cj5avy5q")
const RESPONSE_ACTION = preload("uid://biu3innq4dhnw")


@export var is_placeholder: bool = false

var response: DialogueResponse
var disabled: bool = false

@onready var response_content: RichTextLabel = $ResponseContent
@onready var icon: TextureButton = $Icon


func _ready() -> void:
	if is_placeholder:
		response_content.add_theme_color_override(&"default_color", Color("#777"))
		response_content.text = "Votre réponse..."
	elif response:
		response_content.text = response.text
		response_content.add_theme_stylebox_override(&"normal", RESPONSE_NORMAL)
		if response.has_tag("action") or response.has_tag("quit"):
			response_content.add_theme_stylebox_override(&"normal", RESPONSE_ACTION)
			icon.texture_normal = Icons.icons_list.action
		if response.get_tag_value("icon") != "":
			icon.texture_normal = Icons.icons_list[response.get_tag_value("icon")]
	
	if disabled: hide()
