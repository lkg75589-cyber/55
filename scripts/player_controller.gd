extends CharacterBody3D

signal interact_requested(target: Object)
signal scan_requested
signal footstep_requested

@export var walk_speed := 6.2
@export var sprint_speed := 9.4
@export var jump_velocity := 6.4
@export var mouse_sensitivity := 0.0018

var game_active := false
var head: Node3D
var camera: Camera3D
var interaction_ray: RayCast3D
var touch_movement := Vector2.ZERO
var touch_sprint := false
var _jump_requested := false
var _bob_time := 0.0
var _footstep_clock := 0.0
var _camera_home := Vector3.ZERO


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
    _camera_home = camera.position

    interaction_ray = RayCast3D.new()
    interaction_ray.name = "InteractionRay"
    interaction_ray.target_position = Vector3(0.0, 0.0, -5.2)
    interaction_ray.collision_mask = 1
    interaction_ray.enabled = true
    camera.add_child(interaction_ray)


func set_game_active(active: bool) -> void:
    game_active = active
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if active and not OS.has_feature("android") else Input.MOUSE_MODE_VISIBLE


func set_touch_movement(value: Vector2) -> void:
    touch_movement = value.limit_length(1.0)


func set_touch_sprint(active: bool) -> void:
    touch_sprint = active


func request_jump() -> void:
    _jump_requested = true


func request_scan() -> void:
    if game_active:
        scan_requested.emit()


func request_interact() -> void:
    if game_active:
        _try_interact()


func rotate_from_touch(relative: Vector2) -> void:
    if not game_active:
        return
    rotate_y(-relative.x * mouse_sensitivity * 1.35)
    head.rotate_x(-relative.y * mouse_sensitivity * 1.35)
    head.rotation.x = clampf(head.rotation.x, deg_to_rad(-82.0), deg_to_rad(82.0))


func _physics_process(delta: float) -> void:
    if not game_active:
        return

    var keyboard := Vector2.ZERO
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        keyboard.x += 1.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        keyboard.x -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        keyboard.y += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        keyboard.y -= 1.0

    var input_vector := (keyboard + touch_movement).limit_length(1.0)
    var direction := global_transform.basis.x * input_vector.x
    direction += global_transform.basis.z * input_vector.y
    direction.y = 0.0
    direction = direction.normalized()

    var sprinting := touch_sprint or Input.is_key_pressed(KEY_SHIFT)
    var target_speed := sprint_speed if sprinting else walk_speed
    velocity.x = move_toward(velocity.x, direction.x * target_speed, 24.0 * delta)
    velocity.z = move_toward(velocity.z, direction.z * target_speed, 24.0 * delta)

    if not is_on_floor():
        velocity.y -= 21.0 * delta
    elif _jump_requested or Input.is_key_pressed(KEY_SPACE):
        velocity.y = jump_velocity
    _jump_requested = false

    move_and_slide()
    _update_camera_motion(delta, input_vector.length(), target_speed)


func _update_camera_motion(delta: float, movement_amount: float, target_speed: float) -> void:
    if is_on_floor() and movement_amount > 0.08:
        _bob_time += delta * (target_speed * 1.55)
        var bob := sin(_bob_time) * 0.035
        camera.position.y = _camera_home.y + absf(bob)
        camera.position.x = _camera_home.x + cos(_bob_time * 0.5) * 0.018
        camera.rotation.z = lerpf(camera.rotation.z, sin(_bob_time * 0.5) * 0.012, delta * 5.0)
        _footstep_clock -= delta
        if _footstep_clock <= 0.0:
            footstep_requested.emit()
            _footstep_clock = 0.48 if target_speed > walk_speed else 0.62
    else:
        camera.position = camera.position.lerp(_camera_home, delta * 5.0)
        camera.rotation.z = lerpf(camera.rotation.z, 0.0, delta * 5.0)
        _footstep_clock = 0.0


func _unhandled_input(event: InputEvent) -> void:
    if not game_active:
        return

    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_from_touch(event.relative)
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
