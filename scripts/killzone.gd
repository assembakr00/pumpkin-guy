extends Area2D

const DEATH_MESSAGES: Array[String] = ["Rough luck", "Wasted", "GG", "Seriously!!"]
const RESTART_DELAY: float = 1.5
const DEATH_COUNT_KEY: StringName = &"player_death_count"

var is_restarting: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if is_restarting or not body.is_in_group(&"player"):
		return

	is_restarting = true
	var message := _get_next_death_message()
	await _show_message(message)
	get_tree().reload_current_scene()


func _get_next_death_message() -> String:
	var scene_tree_root := get_tree().root
	var death_count := int(scene_tree_root.get_meta(DEATH_COUNT_KEY, 0))
	scene_tree_root.set_meta(DEATH_COUNT_KEY, death_count + 1)
	return DEATH_MESSAGES[death_count % DEATH_MESSAGES.size()]


func _show_message(message: String) -> void:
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
	label.text = message
	label.add_theme_font_size_override("font_size", 32)
	panel.add_child(label)

	await get_tree().create_timer(RESTART_DELAY).timeout
