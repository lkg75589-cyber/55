extends CanvasLayer

signal start_requested
signal movement_changed(direction: Vector2)
signal look_changed(relative: Vector2)
signal jump_pressed
signal sprint_changed(active: bool)
signal scan_pressed
signal interact_pressed

const VirtualJoystickScript = preload("res://scripts/virtual_joystick.gd")
const TouchLookAreaScript = preload("res://scripts/touch_look_area.gd")

var progress_label: Label
var objective_label: Label
var prompt_label: Label
var message_label: Label
var intro_overlay: ColorRect
var intro_center: CenterContainer
var touch_controls: Control
var message_timer: Timer
var mobile_device := false


func _ready() -> void:
    mobile_device = OS.has_feature("android") or OS.has_feature("ios") or DisplayServer.is_touchscreen_available()
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.layout_direction = Control.LAYOUT_DIRECTION_LTR
    add_child(root)
    _build_status_panel(root)
    _build_reticle(root)
    _build_prompts(root)
    _build_intro(root)
    _build_touch_controls(root)


func _build_status_panel(root: Control) -> void:
    var panel := PanelContainer.new()
    panel.anchor_left = 1.0
    panel.anchor_right = 1.0
    panel.offset_left = -352.0
    panel.offset_right = -22.0
    panel.custom_minimum_size = Vector2(330.0, 130.0)
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.012, 0.042, 0.068, 0.84), Color(0.18, 0.62, 0.78, 0.72)))
    root.add_child(panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation", 5)
    panel.add_child(stack)
    var title := Label.new()
    title.text = "أرشيف أركاديا / المحطة المدارية"
    title.text_direction = Control.TEXT_DIRECTION_RTL
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    title.add_theme_font_size_override("font_size", 15)
    title.add_theme_color_override("font_color", Color(0.55, 0.88, 1.0))
    stack.add_child(title)
    progress_label = Label.new()
    progress_label.text_direction = Control.TEXT_DIRECTION_RTL
    progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    progress_label.add_theme_font_size_override("font_size", 18)
    progress_label.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
    stack.add_child(progress_label)
    objective_label = Label.new()
    objective_label.text_direction = Control.TEXT_DIRECTION_RTL
    objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    objective_label.add_theme_font_size_override("font_size", 12)
    objective_label.add_theme_color_override("font_color", Color(0.65, 0.83, 0.91))
    stack.add_child(objective_label)
    var sub := Label.new()
    sub.text = "بعثة الإنقاذ ٠١ • القطاع المداري A-07"
    sub.text_direction = Control.TEXT_DIRECTION_RTL
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    sub.add_theme_font_size_override("font_size", 11)
    sub.add_theme_color_override("font_color", Color(0.44, 0.62, 0.72))
    stack.add_child(sub)


func _build_reticle(root: Control) -> void:
    var reticle := Control.new()
    reticle.set_anchors_preset(Control.PRESET_CENTER)
    reticle.position = Vector2(-12.0, -12.0)
    reticle.size = Vector2(24.0, 24.0)
    reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(reticle)
    var horizontal := ColorRect.new()
    horizontal.position = Vector2(2.0, 11.0)
    horizontal.size = Vector2(20.0, 2.0)
    horizontal.color = Color(0.72, 0.94, 1.0, 0.92)
    reticle.add_child(horizontal)
    var vertical := ColorRect.new()
    vertical.position = Vector2(11.0, 2.0)
    vertical.size = Vector2(2.0, 20.0)
    vertical.color = Color(0.72, 0.94, 1.0, 0.92)
    reticle.add_child(vertical)


func _build_prompts(root: Control) -> void:
    prompt_label = Label.new()
    prompt_label.anchor_left = 0.2
    prompt_label.anchor_right = 0.8
    prompt_label.anchor_top = 1.0
    prompt_label.anchor_bottom = 1.0
    prompt_label.offset_top = -122.0
    prompt_label.offset_bottom = -82.0
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.text_direction = Control.TEXT_DIRECTION_RTL
    prompt_label.add_theme_font_size_override("font_size", 17)
    prompt_label.add_theme_color_override("font_color", Color(0.72, 0.95, 1.0))
    root.add_child(prompt_label)
    message_label = Label.new()
    message_label.anchor_left = 0.32
    message_label.anchor_right = 0.97
    message_label.anchor_top = 1.0
    message_label.anchor_bottom = 1.0
    message_label.offset_top = -52.0
    message_label.offset_bottom = -20.0
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    message_label.text_direction = Control.TEXT_DIRECTION_RTL
    message_label.add_theme_font_size_override("font_size", 14)
    message_label.add_theme_color_override("font_color", Color(0.52, 0.86, 0.96))
    root.add_child(message_label)
    message_timer = Timer.new()
    message_timer.one_shot = true
    message_timer.wait_time = 3.2
    message_timer.timeout.connect(func() -> void: message_label.text = "")
    add_child(message_timer)


func _build_intro(root: Control) -> void:
    intro_overlay = ColorRect.new()
    intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    intro_overlay.color = Color(0.006, 0.016, 0.03, 0.94)
    intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    root.add_child(intro_overlay)
    intro_center = CenterContainer.new()
    intro_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    intro_overlay.add_child(intro_center)
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(720.0, 390.0)
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.012, 0.038, 0.06, 0.97), Color(0.16, 0.58, 0.78, 0.85)))
    intro_center.add_child(panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation", 18)
    panel.add_child(stack)
    var kicker := Label.new()
    kicker.text = "ملف المهمة ٠١ / منطقة أركاديا"
    kicker.text_direction = Control.TEXT_DIRECTION_RTL
    kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    kicker.add_theme_font_size_override("font_size", 14)
    kicker.add_theme_color_override("font_color", Color(0.28, 0.77, 0.95))
    stack.add_child(kicker)
    var title := Label.new()
    title.text = "أصداء أركاديا"
    title.text_direction = Control.TEXT_DIRECTION_RTL
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 43)
    title.add_theme_color_override("font_color", Color(0.9, 0.97, 1.0))
    stack.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "عام ٢١٩٤: انقطع الاتصال بمحطة أركاديا بعد نداء استغاثة تكرّر سبع عشرة مرة.\nوصلتَ ضمن فريق إنقاذ، لكن المحطة خالية وسجلّ الطاقم ممسوح.\nهناك إشارة تنبعث من الأرشيف المغلق... وكأنها تعرف أنك وصلت."
    subtitle.text_direction = Control.TEXT_DIRECTION_RTL
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size", 18)
    subtitle.add_theme_color_override("font_color", Color(0.6, 0.76, 0.86))
    stack.add_child(subtitle)
    var mission := Label.new()
    mission.text = "مهمتك: أعد تشغيل مصفوفات الطاقة الثلاث، ثم افتح الأرشيف المركزي."
    mission.text_direction = Control.TEXT_DIRECTION_RTL
    mission.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    mission.add_theme_font_size_override("font_size", 13)
    mission.add_theme_color_override("font_color", Color(0.33, 0.77, 0.87))
    stack.add_child(mission)
    var start_button := Button.new()
    start_button.text = "ابدأ الاستكشاف"
    start_button.text_direction = Control.TEXT_DIRECTION_RTL
    start_button.custom_minimum_size = Vector2(300.0, 58.0)
    start_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    start_button.add_theme_font_size_override("font_size", 17)
    start_button.add_theme_color_override("font_color", Color(0.92, 0.98, 1.0))
    start_button.add_theme_stylebox_override("normal", _panel_style(Color(0.035, 0.28, 0.39, 0.96), Color(0.2, 0.8, 0.98, 0.95)))
    start_button.add_theme_stylebox_override("hover", _panel_style(Color(0.05, 0.38, 0.5, 0.98), Color(0.45, 0.91, 1.0, 1.0)))
    start_button.pressed.connect(func() -> void: start_requested.emit())
    stack.add_child(start_button)
    var controls := Label.new()
    controls.text = "العصا اليسرى للحركة • اسحب يمين الشاشة للنظر • استخدم للتفاعل"
    controls.text_direction = Control.TEXT_DIRECTION_RTL
    controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    controls.add_theme_font_size_override("font_size", 11)
    controls.add_theme_color_override("font_color", Color(0.38, 0.56, 0.66))
    stack.add_child(controls)


func _build_touch_controls(root: Control) -> void:
    touch_controls = Control.new()
    touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    touch_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
    touch_controls.visible = false
    root.add_child(touch_controls)
    var look_area := TouchLookAreaScript.new()
    look_area.anchor_left = 0.43
    look_area.anchor_right = 1.0
    look_area.anchor_top = 0.08
    look_area.anchor_bottom = 0.76
    look_area.look_delta.connect(func(value: Vector2) -> void: look_changed.emit(value))
    touch_controls.add_child(look_area)
    var joystick := VirtualJoystickScript.new()
    joystick.anchor_left = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_right = 0.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 28.0
    joystick.offset_top = -198.0
    joystick.offset_right = 198.0
    joystick.offset_bottom = -28.0
    joystick.direction_changed.connect(func(value: Vector2) -> void: movement_changed.emit(value))
    touch_controls.add_child(joystick)
    _add_touch_button(touch_controls, "قفز ↑", -126.0, -205.0, 92.0, 78.0, func() -> void: jump_pressed.emit())
    _add_touch_button(touch_controls, "مسح ⌖", -228.0, -112.0, 92.0, 72.0, func() -> void: scan_pressed.emit())
    _add_touch_button(touch_controls, "استخدم ◎", -126.0, -112.0, 92.0, 72.0, func() -> void: interact_pressed.emit())
    var sprint := _add_touch_button(touch_controls, "ركض ⚡", -228.0, -205.0, 92.0, 78.0, Callable())
    sprint.button_down.connect(func() -> void: sprint_changed.emit(true))
    sprint.button_up.connect(func() -> void: sprint_changed.emit(false))


func _add_touch_button(parent: Control, caption: String, offset_left: float, offset_top: float, width: float, height: float, action: Callable) -> Button:
    var button := Button.new()
    button.text = caption
    button.anchor_left = 1.0
    button.anchor_right = 1.0
    button.anchor_top = 1.0
    button.anchor_bottom = 1.0
    button.offset_left = offset_left
    button.offset_right = offset_left + width
    button.offset_top = offset_top
    button.offset_bottom = offset_top + height
    button.text_direction = Control.TEXT_DIRECTION_RTL
    button.add_theme_font_size_override("font_size", 13)
    button.add_theme_color_override("font_color", Color(0.9, 0.97, 1.0))
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.02, 0.12, 0.18, 0.78), Color(0.2, 0.7, 0.86, 0.8)))
    button.add_theme_stylebox_override("pressed", _panel_style(Color(0.04, 0.32, 0.42, 0.94), Color(0.5, 0.92, 1.0, 1.0)))
    if action.is_valid():
        button.pressed.connect(action)
    parent.add_child(button)
    return button


func _panel_style(fill: Color, border_color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border_color
    style.set_border_width_all(1)
    style.set_corner_radius_all(12)
    style.content_margin_left = 18.0
    style.content_margin_right = 18.0
    style.content_margin_top = 12.0
    style.content_margin_bottom = 12.0
    return style


func set_progress(restored: int, total: int) -> void:
    progress_label.text = "⚡ الطاقة   %02d / %02d" % [restored, total]


func set_prompt(value: String) -> void:
    prompt_label.text = value


func set_objective(value: String) -> void:
    objective_label.text = value


func set_intro(show: bool) -> void:
    intro_overlay.visible = show
    touch_controls.visible = mobile_device and not show


func show_message(value: String) -> void:
    message_label.text = value
    message_timer.start()


func show_complete() -> void:
    intro_overlay.visible = true
    touch_controls.visible = false
    for child in intro_center.get_children():
        child.queue_free()
    var panel := PanelContainer.new()
    panel.custom_minimum_size = Vector2(640.0, 250.0)
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.008, 0.045, 0.05, 0.98), Color(0.25, 0.9, 0.72, 0.9)))
    intro_center.add_child(panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation", 20)
    panel.add_child(stack)
    var title := Label.new()
    title.text = "تمت استعادة الإشارة"
    title.text_direction = Control.TEXT_DIRECTION_RTL
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 38)
    title.add_theme_color_override("font_color", Color(0.54, 1.0, 0.83))
    stack.add_child(title)
    var detail := Label.new()
    detail.text = "تم تشغيل مصفوفات الطاقة الثلاث.\nالأرشيف المركزي يستجيب الآن... لكن مصدر الإشارة ما زال مجهولاً."
    detail.text_direction = Control.TEXT_DIRECTION_RTL
    detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.add_theme_font_size_override("font_size", 18)
    detail.add_theme_color_override("font_color", Color(0.72, 0.88, 0.9))
    stack.add_child(detail)
