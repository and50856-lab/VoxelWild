extends CanvasLayer
class_name GameHUD

class VirtualStick extends Control:
	signal value_changed(value: Vector2)
	var touch_index := -1
	var value := Vector2.ZERO
	var knob_radius := 29.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and touch_index == -1:
				touch_index = event.index
				_update_value(event.position)
				accept_event()
			elif not event.pressed and event.index == touch_index:
				touch_index = -1
				value = Vector2.ZERO
				value_changed.emit(value)
				queue_redraw()
				accept_event()
		elif event is InputEventScreenDrag and event.index == touch_index:
			_update_value(event.position)
			accept_event()

	func _update_value(point: Vector2) -> void:
		var center := size * 0.5
		value = ((point - center) / knob_radius / 1.35).limit_length(1.0)
		value_changed.emit(value)
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		draw_circle(center, 67.0, Color(0.04, 0.06, 0.08, 0.38))
		draw_arc(center, 67.0, 0.0, TAU, 48, Color(0.85, 0.9, 1.0, 0.65), 3.0)
		draw_circle(center + value * 42.0, 27.0, Color(0.75, 0.83, 0.92, 0.78))
		draw_arc(center + value * 42.0, 27.0, 0.0, TAU, 32, Color(1, 1, 1, 0.9), 2.0)

var player: VoxelPlayer
var info: Label
var pet_button: Button
var move_stick: VirtualStick
var look_stick: VirtualStick
var screen_size := Vector2.ZERO

func _ready() -> void:
	screen_size = get_viewport().get_visible_rect().size
	_build_ui()

func setup(p: VoxelPlayer) -> void:
	player = p

func _make_button(parent: Control, label: String, pos: Vector2, button_size: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = button_size
	b.custom_minimum_size = button_size
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _button_style(Color(0.10, 0.14, 0.19, 0.88)))
	b.add_theme_stylebox_override("pressed", _button_style(Color(0.25, 0.42, 0.56, 0.96)))
	b.add_theme_stylebox_override("hover", _button_style(Color(0.18, 0.28, 0.38, 0.94)))
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.border_color = Color(0.75, 0.84, 0.94, 0.5)
	style.content_margin_left = 5
	style.content_margin_right = 5
	return style

func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	info = Label.new()
	info.position = Vector2(16, 12)
	info.add_theme_font_size_override("font_size", 17)
	info.add_theme_color_override("font_color", Color.WHITE)
	info.text = "VoxelWild"
	root.add_child(info)

	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 26)
	cross.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	cross.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cross.position = Vector2(-7, -18)
	root.add_child(cross)

	var w := screen_size.x
	var h := screen_size.y
	move_stick = VirtualStick.new()
	move_stick.position = Vector2(18, h - 158)
	move_stick.size = Vector2(140, 140)
	move_stick.value_changed.connect(_on_move_stick)
	root.add_child(move_stick)

	look_stick = VirtualStick.new()
	look_stick.position = Vector2(w - 158, h - 158)
	look_stick.size = Vector2(140, 140)
	look_stick.value_changed.connect(_on_look_stick)
	root.add_child(look_stick)

	var jump_button := Button.new()
	jump_button.text = "Прыжок"
	jump_button.position = Vector2(22, h - 225)
	jump_button.size = Vector2(105, 46)
	jump_button.custom_minimum_size = Vector2(105, 46)
	jump_button.add_theme_font_size_override("font_size", 15)
	jump_button.add_theme_stylebox_override("normal", _button_style(Color(0.10, 0.14, 0.19, 0.88)))
	jump_button.add_theme_stylebox_override("pressed", _button_style(Color(0.25, 0.42, 0.56, 0.96)))
	jump_button.button_down.connect(func(): Input.action_press("jump"))
	jump_button.button_up.connect(func(): Input.action_release("jump"))
	root.add_child(jump_button)
	var action_x := w - 218.0
	var action_y := h - 310.0
	_make_button(root, "Сломать", Vector2(action_x, action_y), Vector2(96, 44), _break_pressed)
	_make_button(root, "Поставить", Vector2(action_x + 102, action_y), Vector2(104, 44), _place_pressed)
	_make_button(root, "Открыть", Vector2(action_x, action_y + 50), Vector2(96, 44), _interact_pressed)
	pet_button = _make_button(root, "\"питомец\"", Vector2(action_x + 102, action_y + 50), Vector2(104, 44), _pet_pressed)

	var names := ["Трава", "Земля", "Дерево", "Листва", "Камень", "Доски", "Стекло", "Факел"]
	var slot_width := 39.0
	var gap := 3.0
	var total_width := slot_width * 8.0 + gap * 7.0
	var hotbar := HBoxContainer.new()
	hotbar.position = Vector2((w - total_width) * 0.5, h - 49)
	hotbar.add_theme_constant_override("separation", int(gap))
	root.add_child(hotbar)
	for i in range(8):
		var slot := Button.new()
		slot.text = str(i + 1)
		slot.tooltip_text = names[i]
		slot.custom_minimum_size = Vector2(slot_width, 40)
		slot.add_theme_font_size_override("font_size", 15)
		slot.pressed.connect(_select.bind(i))
		hotbar.add_child(slot)

func _on_move_stick(value: Vector2) -> void:
	if is_instance_valid(player):
		player.set_move_input(Vector2(value.x, -value.y))

func _on_look_stick(value: Vector2) -> void:
	if is_instance_valid(player):
		player.set_look_input(value)

func _break_pressed() -> void:
	if is_instance_valid(player):
		player.break_target()

func _place_pressed() -> void:
	if is_instance_valid(player):
		player.place_target()

func _interact_pressed() -> void:
	if is_instance_valid(player):
		player.interact_target()

func _select(index: int) -> void:
	if is_instance_valid(player):
		player.select_block(index)

func _pet_pressed() -> void:
	if not is_instance_valid(player):
		return
	if player.petting:
		player.stop_petting()
	else:
		player.start_petting()

func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var hour := int(player.world.time_of_day * 24.0)
	info.text = "VoxelWild  •  %02d:00" % hour
	pet_button.visible = is_instance_valid(player.target_animal) or player.petting
	pet_button.disabled = not player.petting and not is_instance_valid(player.target_animal)
	pet_button.text = "Стоп" if player.petting else "\"питомец\""
