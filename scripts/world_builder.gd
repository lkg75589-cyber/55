extends Node3D

const RelayCore = preload("res://scripts/relay_core.gd")
const ArchivePortalScript = preload("res://scripts/archive_portal.gd")
const ENERGY_SHADER = preload("res://shaders/energy_surface.gdshader")

var _metal: StandardMaterial3D
var _dark_metal: StandardMaterial3D
var _floor_material: StandardMaterial3D
var _light_material: StandardMaterial3D
var _glass_material: StandardMaterial3D
var _screen_material: StandardMaterial3D
var _warning_material: StandardMaterial3D


func _ready() -> void:
    _create_materials()
    _build_station()
    _build_relays()
    _build_planet_and_stars()


func _create_materials() -> void:
    _metal = StandardMaterial3D.new()
    _metal.albedo_color = Color(0.12, 0.19, 0.25)
    _metal.metallic = 0.84
    _metal.roughness = 0.28

    _dark_metal = StandardMaterial3D.new()
    _dark_metal.albedo_color = Color(0.018, 0.038, 0.058)
    _dark_metal.metallic = 0.76
    _dark_metal.roughness = 0.34

    _floor_material = StandardMaterial3D.new()
    _floor_material.albedo_color = Color(0.045, 0.078, 0.105)
    _floor_material.metallic = 0.78
    _floor_material.roughness = 0.42

    _light_material = StandardMaterial3D.new()
    _light_material.albedo_color = Color(0.12, 0.72, 0.94)
    _light_material.emission_enabled = true
    _light_material.emission = Color(0.025, 0.55, 0.95)
    _light_material.emission_energy_multiplier = 2.2

    _glass_material = StandardMaterial3D.new()
    _glass_material.albedo_color = Color(0.08, 0.34, 0.48, 0.24)
    _glass_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    _glass_material.metallic = 0.25
    _glass_material.roughness = 0.12
    _glass_material.emission_enabled = true
    _glass_material.emission = Color(0.015, 0.12, 0.2)
    _glass_material.emission_energy_multiplier = 0.35

    _screen_material = StandardMaterial3D.new()
    _screen_material.albedo_color = Color(0.015, 0.16, 0.22)
    _screen_material.emission_enabled = true
    _screen_material.emission = Color(0.02, 0.6, 0.92)
    _screen_material.emission_energy_multiplier = 1.8

    _warning_material = StandardMaterial3D.new()
    _warning_material.albedo_color = Color(0.85, 0.22, 0.08)
    _warning_material.emission_enabled = true
    _warning_material.emission = Color(1.0, 0.12, 0.025)
    _warning_material.emission_energy_multiplier = 1.8


func _build_station() -> void:
    _add_static_box(self, "MainDeck", Vector3(0.0, -0.38, -44.0), Vector3(68.0, 0.76, 150.0), _floor_material)
    _add_static_box(self, "LeftGuardRail", Vector3(-33.2, 0.82, -44.0), Vector3(0.42, 2.4, 150.0), _dark_metal)
    _add_static_box(self, "RightGuardRail", Vector3(33.2, 0.82, -44.0), Vector3(0.42, 2.4, 150.0), _dark_metal)

    for side in [-1.0, 1.0]:
        for index in range(14):
            var z := 20.0 - float(index) * 10.2
            _add_static_box(
                self,
                "Support_%s_%02d" % [str(int(side)), index],
                Vector3(side * 30.5, 4.0, z),
                Vector3(0.85, 8.0, 0.85),
                _metal
            )
            _add_visual_box(
                self,
                "SupportLight_%s_%02d" % [str(int(side)), index],
                Vector3(side * 30.5, 6.5, z),
                Vector3(0.14, 1.0, 0.14),
                _light_material
            )

    for index in range(30):
        var z := 22.0 - float(index) * 4.8
        _add_visual_box(
            self,
            "DeckMarker_%02d" % index,
            Vector3(0.0, 0.012, z),
            Vector3(0.08, 0.025, 1.35),
            _light_material
        )
        _add_visual_box(
            self,
            "DeckInset_%02d" % index,
            Vector3(0.0, 0.02, z - 0.9),
            Vector3(12.0, 0.025, 0.055),
            _dark_metal
        )

    for side in [-1.0, 1.0]:
        for index in range(7):
            var z := -3.0 - float(index) * 15.0
            _add_static_box(
                self,
                "ServicePillar_%s_%02d" % [str(int(side)), index],
                Vector3(side * 27.0, 2.6, z),
                Vector3(2.0, 5.2, 2.0),
                _dark_metal
            )
            _add_visual_box(
                self,
                "PillarStrip_%s_%02d" % [str(int(side)), index],
                Vector3(side * 27.0, 2.7, z - 1.02),
                Vector3(0.12, 3.0, 0.06),
                _light_material
            )

    _build_window_bays()
    _build_overhead_structure()
    _build_control_consoles()
    _build_sector_arches()
    _build_service_props()
    _build_gate()


func _build_window_bays() -> void:
    for side in [-1.0, 1.0]:
        for index in range(13):
            var z := 20.0 - float(index) * 10.5
            var pane := MeshInstance3D.new()
            var pane_mesh := BoxMesh.new()
            pane_mesh.size = Vector3(0.1, 4.5, 8.8)
            pane.mesh = pane_mesh
            pane.position = Vector3(side * 32.72, 4.6, z)
            pane.material_override = _glass_material
            add_child(pane)

            for edge in [-1.0, 1.0]:
                _add_visual_box(
                    self,
                    "WindowFrame_%s_%02d_%s" % [str(int(side)), index, str(int(edge))],
                    Vector3(side * 32.62, 4.6, z + edge * 4.55),
                    Vector3(0.48, 5.0, 0.25),
                    _metal
                )

            _add_visual_box(
                self,
                "WindowSill_%s_%02d" % [str(int(side)), index],
                Vector3(side * 32.58, 2.22, z),
                Vector3(0.55, 0.25, 9.1),
                _metal
            )
            _add_visual_box(
                self,
                "WindowHeader_%s_%02d" % [str(int(side)), index],
                Vector3(side * 32.58, 6.95, z),
                Vector3(0.55, 0.22, 9.1),
                _metal
            )


func _build_overhead_structure() -> void:
    for index in range(14):
        var z := 18.0 - float(index) * 10.8
        _add_static_box(
            self,
            "OverheadTruss_%02d" % index,
            Vector3(0.0, 9.0, z),
            Vector3(53.0, 0.55, 0.65),
            _metal
        )
        _add_visual_box(
            self,
            "OverheadLight_%02d" % index,
            Vector3(0.0, 8.62, z),
            Vector3(8.0, 0.08, 0.16),
            _light_material
        )
        var ceiling_light := OmniLight3D.new()
        ceiling_light.position = Vector3(0.0, 8.0, z)
        ceiling_light.light_color = Color(0.12, 0.58, 0.78)
        ceiling_light.light_energy = 1.15
        ceiling_light.omni_range = 15.0
        add_child(ceiling_light)

    for side in [-1.0, 1.0]:
        _add_static_box(
            self,
            "UpperSideBeam_%s" % str(int(side)),
            Vector3(side * 30.5, 8.4, -44.0),
            Vector3(0.7, 0.7, 146.0),
            _metal
        )
        _add_visual_box(
            self,
            "UpperSideLight_%s" % str(int(side)),
            Vector3(side * 30.0, 8.0, -44.0),
            Vector3(0.08, 0.08, 132.0),
            _light_material
        )


func _build_control_consoles() -> void:
    _build_console(Vector3(-12.0, 0.0, -8.0), "القيادة")
    _build_console(Vector3(12.0, 0.0, -8.0), "الاتصالات")
    _build_console(Vector3(-17.0, 0.0, -42.0), "دعم الحياة")
    _build_console(Vector3(17.0, 0.0, -42.0), "الملاحة")
    _build_console(Vector3(-16.0, 0.0, -82.0), "إدارة المخازن")
    _build_console(Vector3(16.0, 0.0, -82.0), "بوابة الأرشيف")


func _build_console(position: Vector3, label_text: String) -> void:
    var console := Node3D.new()
    console.position = position
    add_child(console)

    _add_static_box(console, "ConsoleBase", Vector3(0.0, 0.65, 0.0), Vector3(2.5, 1.3, 1.0), _dark_metal)
    _add_visual_box(console, "ConsoleDisplay", Vector3(0.0, 1.48, -0.25), Vector3(2.15, 0.72, 0.12), _screen_material)
    _add_visual_box(console, "ConsoleKeyboard", Vector3(0.0, 1.39, 0.3), Vector3(1.9, 0.08, 0.42), _metal)

    var label := Label3D.new()
    label.text = label_text
    label.position = Vector3(0.0, 2.0, -0.42)
    label.font_size = 22
    label.text_direction = TextServer.DIRECTION_RTL
    label.modulate = Color(0.5, 0.86, 1.0)
    label.outline_size = 6
    console.add_child(label)

    for index in range(3):
        _add_visual_box(
            console,
            "StatusLED_%02d" % index,
            Vector3(-0.65 + float(index) * 0.65, 1.82, -0.34),
            Vector3(0.16, 0.045, 0.035),
            _warning_material if index == 0 else _light_material
        )



func _build_sector_arches() -> void:
    for index in range(2):
        var z := -38.0 - float(index) * 42.0
        _add_static_box(self, "SectorGateLeft_%02d" % index, Vector3(-29.2, 4.1, z), Vector3(0.9, 8.2, 1.5), _metal)
        _add_static_box(self, "SectorGateRight_%02d" % index, Vector3(29.2, 4.1, z), Vector3(0.9, 8.2, 1.5), _metal)
        _add_static_box(self, "SectorGateTop_%02d" % index, Vector3(0.0, 8.0, z), Vector3(59.0, 0.6, 1.5), _metal)
        _add_visual_box(self, "SectorGateLight_%02d" % index, Vector3(0.0, 7.55, z - 0.82), Vector3(14.0, 0.12, 0.08), _light_material)
        _add_visual_box(self, "SectorGateWarning_%02d" % index, Vector3(0.0, 0.22, z), Vector3(12.0, 0.035, 1.2), _warning_material)


func _build_service_props() -> void:
    for zone in range(3):
        var center_z := -14.0 - float(zone) * 42.0
        for side in [-1.0, 1.0]:
            var crate_pos := Vector3(side * 27.0, 1.0, center_z - 10.0)
            _add_static_box(self, "ServiceCrate_%02d_%s" % [zone, str(int(side))], crate_pos, Vector3(3.0, 2.0, 3.2), _dark_metal)
            _add_visual_box(self, "CrateMark_%02d_%s" % [zone, str(int(side))], crate_pos + Vector3(0.0, 0.12, -1.62), Vector3(1.7, 0.08, 0.06), _warning_material)
            _add_visual_box(self, "CableRun_%02d_%s" % [zone, str(int(side))], Vector3(side * 31.3, 1.9, center_z), Vector3(0.16, 0.16, 25.0), _light_material)


func _build_gate() -> void:
    _add_static_box(self, "GateLeftColumn", Vector3(-5.2, 3.9, -112.0), Vector3(0.9, 7.8, 1.4), _metal)
    _add_static_box(self, "GateRightColumn", Vector3(5.2, 3.9, -112.0), Vector3(0.9, 7.8, 1.4), _metal)
    _add_static_box(self, "GateHeader", Vector3(0.0, 7.6, -112.0), Vector3(11.3, 0.9, 1.4), _metal)
    _add_visual_box(self, "GateLight", Vector3(0.0, 7.0, -111.22), Vector3(8.0, 0.13, 0.08), _light_material)
    var archive_portal := StaticBody3D.new()
    archive_portal.set_script(ArchivePortalScript)
    archive_portal.position = Vector3(0.0, 0.0, -112.85)
    add_child(archive_portal)

    var gate_light := OmniLight3D.new()
    gate_light.position = Vector3(0.0, 4.0, -110.5)
    gate_light.light_color = Color(0.1, 0.56, 1.0)
    gate_light.light_energy = 3.0
    gate_light.omni_range = 18.0
    add_child(gate_light)


func unlock_archive() -> void:
    var archive_portal := get_node_or_null("ArchivePortal")
    if archive_portal != null:
        archive_portal.call("unlock")


func _build_relays() -> void:
    var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/mission_manifest.json"))
    if not parsed is Dictionary:
        push_error("Mission manifest is missing or invalid.")
        return

    var relay_data: Array = parsed.get("relays", [])
    for item in relay_data:
        if not item is Dictionary:
            continue
        var coordinates: Array = item.get("position", [0.0, 0.0, 0.0])
        if coordinates.size() < 3:
            continue

        var relay := StaticBody3D.new()
        relay.set_script(RelayCore)
        relay.name = "Relay_%02d" % int(item.get("id", 0))
        relay.set("relay_id", int(item.get("id", 0)))
        relay.position = Vector3(float(coordinates[0]), 0.0, float(coordinates[2]))
        relay.collision_layer = 1
        relay.collision_mask = 1

        var collision_shape := CollisionShape3D.new()
        var capsule := CapsuleShape3D.new()
        capsule.radius = 1.05
        capsule.height = 3.4
        collision_shape.shape = capsule
        collision_shape.position.y = 1.7
        relay.add_child(collision_shape)

        var base := MeshInstance3D.new()
        var base_mesh := CylinderMesh.new()
        base_mesh.top_radius = 1.35
        base_mesh.bottom_radius = 1.55
        base_mesh.height = 0.5
        base.mesh = base_mesh
        base.position.y = 0.25
        base.material_override = _metal
        relay.add_child(base)

        var column := MeshInstance3D.new()
        var column_mesh := CylinderMesh.new()
        column_mesh.top_radius = 0.42
        column_mesh.bottom_radius = 0.68
        column_mesh.height = 2.15
        column.mesh = column_mesh
        column.position.y = 1.55
        column.material_override = _dark_metal
        relay.add_child(column)

        var ring := MeshInstance3D.new()
        ring.name = "EnergyRing"
        var ring_mesh := TorusMesh.new()
        ring_mesh.inner_radius = 0.72
        ring_mesh.outer_radius = 0.82
        ring_mesh.rings = 48
        ring_mesh.ring_segments = 12
        ring.mesh = ring_mesh
        ring.position.y = 1.62
        ring.rotation.x = PI / 2.0
        ring.material_override = _light_material
        relay.add_child(ring)

        var indicator := MeshInstance3D.new()
        indicator.name = "Indicator"
        var sphere := SphereMesh.new()
        sphere.radius = 0.48
        sphere.height = 0.96
        sphere.radial_segments = 24
        sphere.rings = 12
        indicator.mesh = sphere
        indicator.position.y = 2.7
        var energy_material := ShaderMaterial.new()
        energy_material.shader = ENERGY_SHADER
        energy_material.set_shader_parameter("inactive_color", Color(0.08, 0.58, 0.92, 1.0))
        indicator.material_override = energy_material
        relay.add_child(indicator)

        var pulse_light := OmniLight3D.new()
        pulse_light.name = "PulseLight"
        pulse_light.position.y = 2.7
        pulse_light.light_color = Color(0.04, 0.46, 0.88)
        pulse_light.light_energy = 1.35
        pulse_light.omni_range = 9.0
        relay.add_child(pulse_light)

        var label := Label3D.new()
        label.text = str(item.get("name", "مصفوفة الطاقة"))
        label.position = Vector3(0.0, 4.0, 0.0)
        label.font_size = 26
        label.text_direction = TextServer.DIRECTION_RTL
        label.modulate = Color(0.55, 0.84, 1.0)
        label.outline_size = 8
        relay.add_child(label)

        add_child(relay)


func _build_planet_and_stars() -> void:
    var planet := MeshInstance3D.new()
    var planet_mesh := SphereMesh.new()
    planet_mesh.radius = 43.0
    planet_mesh.height = 86.0
    planet_mesh.radial_segments = 48
    planet_mesh.rings = 24
    planet.mesh = planet_mesh
    planet.position = Vector3(3.0, 47.0, -163.0)

    var planet_material := StandardMaterial3D.new()
    planet_material.albedo_color = Color(0.025, 0.2, 0.33)
    planet_material.roughness = 0.88
    planet_material.metallic = 0.06
    planet_material.emission_enabled = true
    planet_material.emission = Color(0.009, 0.042, 0.075)
    planet_material.emission_energy_multiplier = 0.85
    planet.material_override = planet_material
    add_child(planet)

    var star_mesh := SphereMesh.new()
    star_mesh.radius = 0.095
    star_mesh.height = 0.19
    var star_material := StandardMaterial3D.new()
    star_material.albedo_color = Color(0.64, 0.83, 1.0)
    star_material.emission_enabled = true
    star_material.emission = Color(0.42, 0.66, 1.0)
    star_material.emission_energy_multiplier = 1.6

    var multi_mesh := MultiMesh.new()
    multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
    multi_mesh.mesh = star_mesh
    multi_mesh.instance_count = 220
    var rng := RandomNumberGenerator.new()
    rng.seed = 271828
    for index in range(multi_mesh.instance_count):
        var location := Vector3(
            rng.randf_range(-135.0, 135.0),
            rng.randf_range(20.0, 125.0),
            rng.randf_range(-225.0, -95.0)
        )
        var scale := rng.randf_range(0.45, 1.8)
        multi_mesh.set_instance_transform(
            index,
            Transform3D(Basis().scaled(Vector3.ONE * scale), location)
        )

    var stars := MultiMeshInstance3D.new()
    stars.multimesh = multi_mesh
    stars.material_override = star_material
    add_child(stars)


func _add_static_box(
    parent: Node3D,
    node_name: String,
    position: Vector3,
    box_size: Vector3,
    material: Material
) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.name = node_name
    body.position = position

    var mesh_instance := MeshInstance3D.new()
    var box_mesh := BoxMesh.new()
    box_mesh.size = box_size
    mesh_instance.mesh = box_mesh
    mesh_instance.material_override = material
    body.add_child(mesh_instance)

    var collision := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = box_size
    collision.shape = box_shape
    body.add_child(collision)

    parent.add_child(body)
    return body


func _add_visual_box(
    parent: Node3D,
    node_name: String,
    position: Vector3,
    box_size: Vector3,
    material: Material
) -> MeshInstance3D:
    var visual := MeshInstance3D.new()
    visual.name = node_name
    var mesh := BoxMesh.new()
    mesh.size = box_size
    visual.mesh = mesh
    visual.position = position
    visual.material_override = material
    parent.add_child(visual)
    return visual
