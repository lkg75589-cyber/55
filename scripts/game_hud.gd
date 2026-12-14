extends CanvasLayer

var progress_label: Label
var prompt_label: Label
var message_label: Label
var intro_overlay: ColorRect
var intro_center: CenterContainer
var message_timer: Timer


func _ready() -> void:
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(root)

    var title_label := Label.new()
    title_label.text = "ARCADIA  //  ORBITAL EXPEDITION"
    title_label.position = Vector2(30.0, 24.0)
    title_label.add_theme_font_size_override("font_size", 19)
    title_label.add_theme_color_override("font_color", Color(0.64, 0.84, 0.96))
    root.add_child(title_label)

    progress_label = Label.new()
    progress_label.position = Vector2(30.0, 58.0)
    progress_label.add_theme_font_size_override("font_size", 16)
    progress_label.add_theme_color_override("font_color", Color(0.72, 0.93, 1.0))
    root.add_child(progress_label)

    var center_mark := Label.new()
    center_mark.text = "＋"
    center_mark.set_anchors_preset(Control.PRESET_CENTER)
    center_mark.position = Vector2(-13.0, -20.0)
    center_mark.size = Vector2(26.0, 40.0)
    center_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    center_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    center_mark.add_theme_font_size_override("font_size", 24)
    center_mark.add_theme_color_override("font_color", Color(0.78, 0.95, 1.0))
    root.add_child(center_mark)

    prompt_label = Label.new()
    prompt_label.anchor_left = 0.0
    prompt_label.anchor_right = 1.0
    prompt_label.anchor_top = 1.0
    prompt_label.anchor_bottom = 1.0
    prompt_label.offset_top = -104.0
    prompt_label.offset_bottom = -64.0
    prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    prompt_label.add_theme_font_size_override("font_size", 18)
    prompt_label.add_theme_color_override("font_color", Color(0.72, 0.95, 1.0))
    root.add_child(prompt_label)

    message_label = Label.new()
    message_label.anchor_left = 1.0
    message_label.anchor_right = 1.0
    message_label.anchor_top = 1.0
    message_label.anchor_bottom = 1.0
    message_label.offset_left = -500.0
    message_label.offset_right = -28.0
    message_label.offset_top = -54.0
    message_label.offset_bottom = -22.0
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    message_label.add_theme_font_size_override("font_size", 15)
    message_label.add_theme_color_override("font_color", Color(0.52, 0.81, 0.91))
    root.add_child(message_label)

    message_timer = Timer.new()
    message_timer.one_shot = true
    message_timer.wait_time = 3.2
    message_timer.timeout.connect(_clear_message)
    add_child(message_timer)

    intro_overlay = ColorRect.new()
    intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    intro_overlay.color = Color(0.008, 0.018, 0.034, 0.92)
    intro_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
    root.add_child(intro_overlay)

    intro_center = CenterContainer.new()
    intro_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    intro_overlay.add_child(intro_center)

    var intro_stack := VBoxContainer.new()
    intro_stack.custom_minimum_size = Vector2(620.0, 270.0)
    intro_stack.add_theme_constant_override("separation", 16)
    intro_center.add_child(intro_stack)

    var kicker := Label.new()
    kicker.text = "DEEP ORBITAL ARCHIVE  //  EXPEDITION 01"
    kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    kicker.add_theme_font_size_override("font_size", 14)
    kicker.add_theme_color_override("font_color", Color(0.28, 0.77, 0.95))
    intro_stack.add_child(kicker)

    var title := Label.new()
    title.text = "ECHOES OF ARCADIA"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 42)
    title.add_theme_color_override("font_color", Color(0.88, 0.95, 1.0))
    intro_stack.add_child(title)

    var subtitle := Label.new()
    subtitle.text = "A silent station. Three failing relays. One signal that should not exist."
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD
    subtitle.add_theme_font_size_override("font_size", 17)
    subtitle.add_theme_color_override("font_color", Color(0.58, 0.72, 0.82))
    intro_stack.add_child(subtitle)

    var controls := Label.new()
    controls.text = "W A S D  MOVE     SHIFT  SPRINT     SPACE  JUMP\nMOUSE  LOOK     F  SCAN     E  INTERACT"
    controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    controls.add_theme_font_size_override("font_size", 14)
    controls.add_theme_color_override("font_color", Color(0.64, 0.82, 0.9))
    intro_stack.add_child(controls)

    var start_label := Label.new()
    start_label.text = "PRESS ENTER TO BEGIN"
    start_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    start_label.add_theme_font_size_override("font_size", 16)
    start_label.add_theme_color_override("font_color", Color(0.3, 0.88, 0.97))
    intro_stack.add_child(start_label)


func set_progress(restored: int, total: int) -> void:
    progress_label.text = "POWER GRID     %02d / %02d ONLINE" % [restored, total]


func set_prompt(value: String) -> void:
    prompt_label.text = value


func set_intro(show: bool) -> void:
    intro_overlay.visible = show


func show_message(value: String) -> void:
    message_label.text = value
    message_timer.start()


func _clear_message() -> void:
    message_label.text = ""


func show_complete() -> void:
    intro_overlay.visible = true
    touch_controls.visible = false
    intro_overlay.color = Color(0.008, 0.035, 0.045, 0.94)
    for child in intro_center.get_children():
        child.queue_free()

    var stack := VBoxContainer.new()
    stack.custom_minimum_size = Vector2(620.0, 220.0)
    stack.add_theme_constant_override("separation", 18)
    intro_center.add_child(stack)

    var title := Label.new()
    title.text = "SIGNAL RESTORED"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 40)
    title.add_theme_color_override("font_color", Color(0.54, 1.0, 0.83))
    stack.add_child(title)

    var detail := Label.new()
    detail.text = "All three relays are online. The Arcadia archive is responding."
    detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    detail.autowrap_mode = TextServer.AUTOWRAP_WORD
    detail.add_theme_font_size_override("font_size", 18)
    detail.add_theme_color_override("font_color", Color(0.72, 0.88, 0.9))
    stack.add_child(detail)
