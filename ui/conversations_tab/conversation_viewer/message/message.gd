class_name Message
extends MarginContainer


const SCENE = preload("uid://dwgt8yuc8lqev")


@onready var pfp_texture_rect: TextureRect = %PfpTexture
@onready var character_name_label: Label = %CharacterName
@onready var message_content_label: RichTextLabel = %MessageContent

var message_content: String
var character_id: String
var follow_up_message: bool = false


func _ready() -> void:
	message_content_label.text = message_content
	if follow_up_message:
		character_name_label.hide()
		pfp_texture_rect.texture = null
		add_theme_constant_override(&"margin_top", 0)
	else:
		character_name_label.text = Characters.get_character_name(character_id)
		pfp_texture_rect.texture = Characters.get_character_pfp(character_id)
