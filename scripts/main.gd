extends Node3D

const PlayerController = preload("res://scripts/player_controller.gd")
const WorldBuilder = preload("res://scripts/world_builder.gd")
const GameHUD = preload("res://scripts/game_hud.gd")

var player: CharacterBody3D
var world: Node3D
var hud: CanvasLayer
var mission_director: Node
var started := false
var completed := false
var signal_accelerator: Object


func _ready() -> void:
    mission_director = get_node("MissionDirector")
    _configure_environment()

    world = WorldBuilder.new()
    world.name = "ArcadiaStation"
    add_child(world)

    player = PlayerController.new()
    player.name = "Explorer"
    player.position = Vector3(0.0, 0.12, 16.0)
    add_child(player)
    player.interact_requested.connect(_on_interact_requested)
    player.scan_requested.connect(_on_scan_requested)

    hud = GameHUD.new()
    add_child(hud)
    hud.set_progress(0, 3)
    hud.set_intro(true)

    player.set_game_active(false)

    if ClassDB.class_exists("SignalField"):
        signal_accelerator = ClassDB.instantiate("SignalField")


func _process(_delta: float) -> void:
    if started and not completed:
        hud.set_prompt(player.get_target_prompt())


func _unhandled_input(event: InputEvent) -> void:
    if not started and event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
            started = true
            hud.set_intro(false)
            hud.show_message("SIGNAL ACQUIRED  //  EXPEDITION STARTED")
            player.set_game_active(true)


func _on_interact_requested(target: Object) -> void:
    if completed or target == null:
        return

    var relay_id := int(target.get("relay_id"))
    var progress := int(mission_director.call("RegisterRelay", relay_id))

    if progress < 0:
        var next_id := int(mission_director.call("GetNextRelayId"))
        hud.show_message("POWER ROUTE LOCKED  //  NEXT RELAY: " + str(next_id).pad_zeros(2))
        return

    target.call("activate")
    hud.set_progress(progress, 3)
    hud.show_message("RELAY " + str(relay_id).pad_zeros(2) + "  //  GRID SYNCHRONIZED")

    if bool(mission_director.call("IsComplete")):
        completed = true
        hud.set_prompt("")
        hud.show_complete()
        player.set_game_active(false)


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
    hud.show_message("SCAN PULSE  //  " + str(visible_count) + " SIGNALS MAPPED")


func _configure_environment() -> void:
    var world_environment := WorldEnvironment.new()
    var environment := Environment.new()
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.012, 0.035, 0.085)
    sky_material.sky_horizon_color = Color(0.075, 0.17, 0.25)
    sky_material.ground_bottom_color = Color(0.006, 0.012, 0.025)
    sky_material.ground_horizon_color = Color(0.035, 0.075, 0.11)
    sky.sky_material = sky_material

    environment.background_mode = Environment.BG_SKY
    environment.sky = sky
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    environment.ambient_light_energy = 0.7
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.glow_enabled = true
    environment.glow_intensity = 0.65
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.12, 0.23, 0.31)
    environment.fog_density = 0.0018
    world_environment.environment = environment
    add_child(world_environment)

    var key_light := DirectionalLight3D.new()
    key_light.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
    key_light.light_color = Color(0.63, 0.79, 1.0)
    key_light.light_energy = 1.15
    key_light.shadow_enabled = true
    add_child(key_light)
