extends CanvasLayer
class_name GameHUD

var player: VoxelPlayer
var info: Label
var pet_button: Button
var move_origin := Vector2.ZERO
var move_touch := -1
var look_touch := -1
var look_last := Vector2.ZERO
var joy := Vector2.ZERO
var screen_size := Vector2.ZERO

func _ready() -> void:
	screen_size = get_viewport().get_visible_rect().size
	_build_ui()

func setup(p: VoxelPlayer) -> void:
	player = p

func _build_ui() -> void:
	info = Label.new()
	info.position = Vector2(18,16)
	info.add_theme_font_size_override("font_size",20)
	info.text = "VoxelWild  •  День"
	add_child(info)
	var cross := Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size",28)
	cross.position = screen_size * 0.5 - Vector2(8,18)
	add_child(cross)
	var hotbar := HBoxContainer.new()
	hotbar.position = Vector2(screen_size.x*0.5-220,screen_size.y-76)
	hotbar.add_theme_constant_override("separation",6)
	add_child(hotbar)
	var names = ["Трава","Земля","Дерево","Листва","Камень","Доски","Стекло","Факел"]
	for i in range(8):
		var b := Button.new()
		b.text = str(i+1) + "\n" + names[i]
		b.custom_minimum_size = Vector2(54,54)
		b.add_theme_font_size_override("font_size",11)
		b.pressed.connect(_select.bind(i))
		hotbar.add_child(b)
	pet_button = Button.new()
	pet_button.text = "\"питомец\""
	pet_button.position = Vector2(screen_size.x-150,screen_size.y-170)
	pet_button.custom_minimum_size = Vector2(126,58)
	pet_button.pressed.connect(_pet_pressed)
	add_child(pet_button)
	var break_b := Button.new()
	break_b.text = "Ломать"
	break_b.position = Vector2(screen_size.x-145,screen_size.y-95)
	break_b.custom_minimum_size = Vector2(115,48)
	break_b.pressed.connect(func(): if is_instance_valid(player): player.break_target())
	add_child(break_b)
	var place_b := Button.new()
	place_b.text = "Поставить"
	place_b.position = Vector2(screen_size.x-270,screen_size.y-95)
	place_b.custom_minimum_size = Vector2(115,48)
	place_b.pressed.connect(func(): if is_instance_valid(player): player.place_target())
	add_child(place_b)
	var use_b := Button.new()
	use_b.text = "Открыть"
	use_b.position = Vector2(screen_size.x-145,screen_size.y-240)
	use_b.custom_minimum_size = Vector2(115,48)
	use_b.pressed.connect(func(): if is_instance_valid(player): player.interact_target())
	add_child(use_b)
	var jump_b := Button.new()
	jump_b.text = "Прыжок"
	jump_b.position = Vector2(22,screen_size.y-100)
	jump_b.custom_minimum_size = Vector2(100,52)
	jump_b.button_down.connect(func(): Input.action_press("jump"))
	jump_b.button_up.connect(func(): Input.action_release("jump"))
	add_child(jump_b)
	var help := Label.new()
	help.text = "WASD — движение  •  мышь — обзор  •  ЛКМ/ПКМ — блоки"
	help.position = Vector2(18,screen_size.y-30)
	help.add_theme_font_size_override("font_size",13)
	add_child(help)

func _select(i: int) -> void:
	if is_instance_valid(player): player.select_block(i)

func _pet_pressed() -> void:
	if not is_instance_valid(player): return
	if player.petting: player.stop_petting()
	else: player.start_petting()

func _input(event: InputEvent) -> void:
	if not is_instance_valid(player): return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < screen_size.x*0.38 and event.position.y > screen_size.y*0.48:
				move_touch = event.index
				move_origin = event.position
			elif event.position.x > screen_size.x*0.38:
				look_touch = event.index
				look_last = event.position
		else:
			if event.index == move_touch:
				move_touch = -1
				joy = Vector2.ZERO
				player.set_move_input(Vector2.ZERO)
			if event.index == look_touch:
				look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch:
			joy = (event.position-move_origin)/65.0
			player.set_move_input(Vector2(joy.x,-joy.y).limit_length(1.0))
		elif event.index == look_touch:
			var delta = event.position-look_last
			look_last = event.position
			player.rotate_view(delta*0.004)

func _process(_delta: float) -> void:
	if not is_instance_valid(player): return
	var hour := int(player.world.time_of_day*24.0)
	info.text = "VoxelWild  •  %02d:00" % hour
	if is_instance_valid(player.target_animal):
		pet_button.visible = true
		pet_button.disabled = player.petting
	else:
		pet_button.visible = player.petting
