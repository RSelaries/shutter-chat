# NotificationsManager
extends CanvasLayer


@onready var notif_container: MarginContainer = %NotifContainer


func _ready() -> void:
	await get_tree().create_timer(0.5).timeout


func show_notification(notif: Notification.Notif, duration: float = 2.0, callable: Callable = Callable()) -> void:
	var new_notif: Notification = Notification.SCENE.instantiate()
	new_notif.notif = notif
	new_notif.destroy_signal = notif.destroy_signal
	if callable: new_notif.callable = callable
	notif_container.add_child(new_notif)
	
	new_notif.offset_transform_enabled = true
	new_notif.offset_transform_visual_only = false
	new_notif.hide()
	await get_tree().process_frame
	
	var notif_size := new_notif.size.y
	var notif_cont_margin := notif_container.get_theme_constant(&"margin_top")
	new_notif.offset_transform_position.y -= notif_size + notif_cont_margin
	new_notif.show()
	var tween := create_tween()
	tween.tween_property(new_notif, ^"offset_transform_position:y", 0, 0.7)
	await get_tree().create_timer(duration).timeout
	
	new_notif.queue_free()
