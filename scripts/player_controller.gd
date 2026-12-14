extends CharacterBody3D

signal interact_requested(target: Object)
signal scan_requested

@export var walk_speed := 6.2
@export var sprint_speed := 9.4
@export var jump_velocity := 6.4
@export var mouse_sensitivity := 0.0018

var game_active := false
var head: Node3D
var camera: Camera3D
var interaction_ray: RayCast3D
var _jump_was_down := false


func _ready() -> void:
    floor_snap_length = 0.3
    safe_margin = 0.03

    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.85
    var collider := CollisionShape3D.new()
    collider.shape = capsule
    collider.position.y = 0.93
    add_child(collider)

    head = Node3D.new()
    head.name = "Head"
    head.position.y = 1.62
    add_child(head)

    camera = Camera3D.new()
    camera.name = "FirstPersonCamera"
    camera.current = true
    camera.fov = 78.0
    head.add_child(camera)

    interaction_ray = RayCast3D.new()
    interaction_ray.name = "InteractionRay"
    interaction_ray.target_position = Vector3(0.0, 0.0, -5.2)
    interaction_ray.collision_mask = 1
    interaction_ray.enabled = true
    camera.add_child(interaction_ray)


func set_game_active(active: bool) -> void:
    game_active = active
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if active else Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
    if not game_active:
        return

    var input_vector := Vector2.ZERO
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        input_vector.x += 1.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        input_vector.x -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        input_vector.y += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        input_vector.y -= 1.0
    input_vector = input_vector.normalized()

    var direction := global_transform.basis.x * input_vector.x
    direction += global_transform.basis.z * input_vector.y
    direction.y = 0.0
    direction = direction.normalized()

    var target_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
    velocity.x = move_toward(velocity.x, direction.x * target_speed, 24.0 * delta)
    velocity.z = move_toward(velocity.z, direction.z * target_speed, 24.0 * delta)

    if not is_on_floor():
        velocity.y -= 21.0 * delta
    elif Input.is_key_pressed(KEY_SPACE) and not _jump_was_down:
        velocity.y = jump_velocity
    _jump_was_down = Input.is_key_pressed(KEY_SPACE)

    move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
    if not game_active:
        return

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        head.rotate_x(-event.relative.y * mouse_sensitivity)
        head.rotation.x = clampf(head.rotation.x, deg_to_rad(-82.0), deg_to_rad(82.0))
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        elif event.keycode == KEY_E:
            _try_interact()
        elif event.keycode == KEY_F:
            scan_requested.emit()
    elif event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _try_interact() -> void:
    interaction_ray.force_raycast_update()
    if not interaction_ray.is_colliding():
        return

    var target := interaction_ray.get_collider()
    if target != null and target.has_method("get_interaction_text"):
        interact_requested.emit(target)


func get_target_prompt() -> String:
    interaction_ray.force_raycast_update()
    if interaction_ray.is_colliding():
        var target := interaction_ray.get_collider()
        if target != null and target.has_method("get_interaction_text"):
            return str(target.call("get_interaction_text"))
    return ""
