extends Node3D

const PlayerController = preload("res://scripts/player_controller.gd")
const WorldBuilder = preload("res://scripts/world_builder.gd")
const GameHUD = preload("res://scripts/game_hud.gd")
const AudioDirector = preload("res://scripts/audio_director.gd")

var player: CharacterBody3D
var world: Node3D
var hud: CanvasLayer
var audio: Node
var mission_director: Node
var started := false
var completed := false
var archive_unlocked := false
var signal_accelerator: Object


func _ready() -> void:
    mission_director = get_node("MissionDirector")
    _configure_environment()

    world = WorldBuilder.new()
    world.name = "ArcadiaStation"
    add_child(world)

    audio = AudioDirector.new()
    audio.name = "AudioDirector"
    add_child(audio)

    player = PlayerController.new()
    player.name = "Explorer"
    player.position = Vector3(0.0, 0.12, 22.0)
    add_child(player)
    player.interact_requested.connect(_on_interact_requested)
    player.scan_requested.connect(_on_scan_requested)
    player.footstep_requested.connect(audio.play_footstep)

    hud = GameHUD.new()
    add_child(hud)
    hud.set_progress(0, 3)
    hud.set_objective("الهدف: افحص مصفوفة الطاقة الغربية.")
    hud.set_intro(true)
    hud.start_requested.connect(_start_expedition)
    hud.movement_changed.connect(player.set_touch_movement)
    hud.look_changed.connect(player.rotate_from_touch)
    hud.jump_pressed.connect(player.request_jump)
    hud.sprint_changed.connect(player.set_touch_sprint)
    hud.scan_pressed.connect(player.request_scan)
    hud.interact_pressed.connect(player.request_interact)

    player.set_game_active(false)

    if ClassDB.class_exists("SignalField"):
        signal_accelerator = ClassDB.instantiate("SignalField")


func _process(_delta: float) -> void:
    if started and not completed:
        hud.set_prompt(player.get_target_prompt())


func _unhandled_input(event: InputEvent) -> void:
    if not started and event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
            _start_expedition()


func _start_expedition() -> void:
    if started:
        return
    started = true
    hud.set_intro(false)
    hud.set_objective("الهدف: اعثر على مصفوفة الطاقة الغربية.")
    hud.show_message("تم الاتصال بالمحطة. سجلّ الطاقم محذوف، وإشارة غامضة تنبعث من الأرشيف.")
    player.set_game_active(true)


func _on_interact_requested(target: Object) -> void:
    if completed or target == null:
        return

    if target.is_in_group("archive_portal"):
        if not bool(target.call("is_unlocked")):
            hud.show_message("الأرشيف مغلق. شغّل مصفوفات الطاقة الثلاث أولاً.")
            audio.play_locked()
            return
        target.call("open_archive")
        completed = true
        hud.set_prompt("")
        hud.set_objective("اكتملت المهمة.")
        hud.show_complete()
        player.set_game_active(false)
        return

    var relay_id := int(target.get("relay_id"))
    var progress := int(mission_director.call("register_relay", relay_id))

    if progress < 0:
        var next_id := int(mission_director.call("get_next_relay_id"))
        hud.show_message("المسار مقفل • فعّل المصفوفة رقم " + str(next_id).pad_zeros(2) + " أولاً")
        audio.play_locked()
        return

    target.call("activate")
    hud.set_progress(progress, 3)
    match progress:
        1:
            hud.set_objective("الهدف التالي: مصفوفة الطاقة الشرقية.")
        2:
            hud.set_objective("الهدف التالي: قلب المفاعل العميق.")
        3:
            hud.set_objective("الهدف التالي: اتجه إلى بوابة الأرشيف المركزي.")
    var clue := ""
    match relay_id:
        1:
            clue = "سجل القطاع الغربي: لم يغادر أي فرد من الطاقم عبر بوابة الإخلاء."
        2:
            clue = "سجل القطاع الشرقي: مصدر الإشارة داخل المحطة، وليس من الفضاء."
        3:
            clue = "سجل القلب العميق: الأرشيف المركزي كان يرسل النداء قبل انقطاع الطاقة."
    hud.show_message("تم تشغيل المصفوفة " + str(relay_id).pad_zeros(2) + "\n" + clue)
    audio.play_relay()

    if bool(mission_director.call("is_complete")) and not archive_unlocked:
        archive_unlocked = true
        world.call("unlock_archive")
        hud.set_objective("تم فتح الطريق. اتجه إلى بوابة الأرشيف في نهاية المحطة.")
        hud.show_message("تمت استعادة الطاقة. البوابة المركزية فُتحت، لكن الإشارة ما زالت تعمل.")


func _on_scan_requested() -> void:
    var visible_count := 0
    for relay in get_tree().get_nodes_in_group("relay"):
        var distance := player.global_position.distance_to(relay.global_position)
        if distance <= 34.0:
            var strength := clampf(1.0 - distance / 42.0, 0.2, 1.0)
            if signal_accelerator != null:
                strength = float(signal_accelerator.call("CalculateStrength", distance, 38.0))
            relay.call("reveal", strength)
            visible_count += 1
    hud.show_message("نبضة مسح: تم تحديد " + str(visible_count) + " إشارات قريبة")
    audio.play_scan()


func _configure_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.008, 0.025, 0.066)
    sky_material.sky_horizon_color = Color(0.055, 0.15, 0.23)
    sky_material.ground_bottom_color = Color(0.004, 0.009, 0.02)
    sky_material.ground_horizon_color = Color(0.025, 0.06, 0.1)
    sky.sky_material = sky_material

    environment.background_mode = Environment.BG_SKY
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_energy = 0.72
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.glow_enabled = true
    environment.glow_intensity = 0.68
    environment.glow_bloom = 0.12
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.1, 0.21, 0.3)
    environment.fog_density = 0.0017
    world_environment.environment = environment
    add_child(world_environment)

    var key_light := DirectionalLight3D.new()
    key_light.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
    key_light.light_color = Color(0.61, 0.78, 1.0)
    key_light.light_energy = 1.15
    key_light.shadow_enabled = true
    add_child(key_light)

    var fill_light := OmniLight3D.new()
    fill_light.position = Vector3(0.0, 7.0, -6.0)
    fill_light.light_color = Color(0.09, 0.42, 0.61)
    fill_light.light_energy = 1.4
    fill_light.omni_range = 34.0
    add_child(fill_light)
