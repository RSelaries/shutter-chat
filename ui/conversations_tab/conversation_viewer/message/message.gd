class_name Message
extends HBoxContainer


const SCENE = preload("uid://dwgt8yuc8lqev")


@onready var pfp_texture_rect: TextureRect = %PfpTexture
@onready var character_name_label: Label = %CharacterName
@onready var message_content_label: RichTextLabel = %MessageContent

var message_content: String
var character_id: String


func _ready() -> void:
	character_name_label.text = Characters.get_character_name(character_id)
	pfp_texture_rect.texture = Characters.get_character_pfp(character_id)
	message_content_label.text = message_content
