extends Node2D

const CHECKPOINT_MESSAGE: String = ""
const RESTART_DELAY: float = 1.5

@onready var activation_zone: Area2D = $ActivationZone

var is_restarting: bool = false


func _ready() -> void:
	activation_zone.body_entered.connect(_on_activation_zone_body_entered)


func _on_activation_zone_body_entered(body: Node2D) -> void:
	if is_restarting or not _is_player(body):
		return

	is_restarting = true
	await _show_message()
	get_tree().reload_current_scene()


func _is_player(body: Node2D) -> bool:
	return body.is_in_group(&"player") or body.name == &"Player" or body.name == &"player"


func _show_message() -> void:
	var overlay := CanvasLayer.new()
	overlay.layer = 10
	get_tree().current_scene.add_child(overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.0, 0.0, 0.0, 0.75)
	panel_style.content_margin_left = 24.0
	panel_style.content_margin_right = 24.0
	panel_style.content_margin_top = 16.0
	panel_style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var label := Label.new()
	label.text = CHECKPOINT_MESSAGE
	label.add_theme_font_size_override("font_size", 32)
	panel.add_child(label)

	await get_tree().create_timer(RESTART_DELAY).timeout
