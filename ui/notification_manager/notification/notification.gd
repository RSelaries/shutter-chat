class_name Notification
extends PanelContainer


const SCENE = preload("uid://dwt0ux55ddend")


@onready var icon: TextureRect = %Icon
@onready var notification_title: Label = %NotificationTitle
@onready var hour: Label = %Hour
@onready var notification_content: RichTextLabel = %NotificationContent
@onready var open_notif_btn: Button = %OpenNotifBtn


var callable: Callable
var notif: Notif
var destroy_signal: Signal


func _ready() -> void:
	if destroy_signal:
		destroy_signal.connect(hide)
	if callable:
		open_notif_btn.pressed.connect(callable)
	var time := Time.get_time_dict_from_system()
	hour.text = "%s:%s" % [time.hour, time.minute]
	notification_title.text = notif.title
	notification_content.text = notif.content
	icon.texture = notif.icon
	icon.visible = icon.texture != null


class Notif extends RefCounted:
	var title: String
	var content: String
	var icon: Texture2D
	var destroy_signal: Signal
	
	
	static func create(notif_title: String, notif_content: String, notif_icon: Texture2D = null) -> Notif:
		var new_notif := Notif.new()
		new_notif.title = notif_title
		new_notif.content = notif_content
		new_notif.icon = notif_icon
		return new_notif
