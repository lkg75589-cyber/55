extends StaticBody3D

var relay_id := 0
var is_restored := false
var _indicator: MeshInstance3D
var _pulse_light: OmniLight3D
var _ring: MeshInstance3D
var _elapsed := 0.0


func _ready() -> void:
    add_to_group("relay")
    _indicator = get_node_or_null("Indicator") as MeshInstance3D
    _pulse_light = get_node_or_null("PulseLight") as OmniLight3D
    _ring = get_node_or_null("EnergyRing") as MeshInstance3D


func _process(delta: float) -> void:
    _elapsed += delta
    if _ring != null:
        _ring.rotate_y(delta * 0.9)
        _ring.rotate_z(delta * 0.18)
    if _indicator != null:
        _indicator.position.y = 2.7 + sin(_elapsed * 1.65) * 0.12
        _indicator.rotate_y(delta * 0.55)
    if _pulse_light != null and not is_restored:
        _pulse_light.light_energy = 1.1 + (sin(_elapsed * 2.1) + 1.0) * 0.35


func can_activate() -> bool:
    return not is_restored


func get_interaction_text() -> String:
    if is_restored:
        return "✓ تمت مزامنة مصفوفة الطاقة"
    return "◎ وجّه المؤشر واضغط «استخدم» لمزامنة الطاقة"


func reveal(strength: float = 0.7) -> void:
    if _indicator == null:
        return

    var material := _indicator.material_override as ShaderMaterial
    if material == null:
        return

    material.set_shader_parameter("scan_flash", clampf(strength, 0.15, 1.0))
    var tween := create_tween()
    tween.tween_method(
        func(value: float) -> void:
            material.set_shader_parameter("scan_flash", value),
        clampf(strength, 0.15, 1.0),
        0.0,
        1.4
    )


func activate() -> void:
    if is_restored:
        return

    is_restored = true
    if _indicator != null:
        var active_material := StandardMaterial3D.new()
        active_material.albedo_color = Color(0.28, 0.94, 0.76)
        active_material.metallic = 0.2
        active_material.roughness = 0.18
        active_material.emission_enabled = true
        active_material.emission = Color(0.16, 1.0, 0.72)
        active_material.emission_energy_multiplier = 3.2
        _indicator.material_override = active_material

    if _pulse_light != null:
        _pulse_light.light_color = Color(0.18, 1.0, 0.72)
        _pulse_light.light_energy = 4.0
        _pulse_light.omni_range = 16.0

    if _ring != null:
        var ring_material := StandardMaterial3D.new()
        ring_material.albedo_color = Color(0.22, 0.95, 0.75)
        ring_material.emission_enabled = true
        ring_material.emission = Color(0.1, 1.0, 0.72)
        ring_material.emission_energy_multiplier = 3.5
        _ring.material_override = ring_material
