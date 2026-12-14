extends StaticBody3D

var unlocked := false
var opened := false
var _door_visual: MeshInstance3D
var _door_collision: CollisionShape3D


func _ready() -> void:
    add_to_group("archive_portal")
    name = "ArchivePortal"
    collision_layer = 1
    collision_mask = 1

    var door_mesh := BoxMesh.new()
    door_mesh.size = Vector3(8.6, 6.6, 0.22)
    _door_visual = MeshInstance3D.new()
    _door_visual.name = "DoorVisual"
    _door_visual.mesh = door_mesh
    _door_visual.position = Vector3(0.0, 3.6, 0.0)

    var door_material := StandardMaterial3D.new()
    door_material.albedo_color = Color(0.018, 0.12, 0.19, 0.92)
    door_material.metallic = 0.62
    door_material.roughness = 0.24
    door_material.emission_enabled = true
    door_material.emission = Color(0.015, 0.19, 0.3)
    door_material.emission_energy_multiplier = 0.7
    _door_visual.material_override = door_material
    add_child(_door_visual)

    _door_collision = CollisionShape3D.new()
    var door_shape := BoxShape3D.new()
    door_shape.size = Vector3(8.6, 6.6, 0.3)
    _door_collision.shape = door_shape
    _door_collision.position = Vector3(0.0, 3.6, 0.0)
    add_child(_door_collision)

    var status_label := Label3D.new()
    status_label.name = "ArchiveLabel"
    status_label.text = "الأرشيف المركزي"
    status_label.text_direction = TextServer.DIRECTION_RTL
    status_label.font_size = 30
    status_label.position = Vector3(0.0, 7.4, -0.12)
    status_label.modulate = Color(0.54, 0.88, 1.0)
    status_label.outline_size = 8
    add_child(status_label)


func get_interaction_text() -> String:
    if opened:
        return "تم فتح الأرشيف المركزي"
    if unlocked:
        return "◎ اضغط «استخدم» لفتح الأرشيف المركزي"
    return "🔒 الأرشيف مغلق • شغّل مصفوفات الطاقة الثلاث"


func unlock() -> void:
    unlocked = true
    var material := _door_visual.material_override as StandardMaterial3D
    if material != null:
        material.emission = Color(0.04, 0.65, 0.95)
        material.emission_energy_multiplier = 2.8


func is_unlocked() -> bool:
    return unlocked


func open_archive() -> bool:
    if not unlocked or opened:
        return false

    opened = true
    _door_collision.set_deferred("disabled", true)
    var tween := create_tween()
    tween.set_trans(Tween.TRANS_QUAD)
    tween.set_ease(Tween.EASE_OUT)
    tween.tween_property(_door_visual, "position:y", 10.8, 1.45)
    return true
