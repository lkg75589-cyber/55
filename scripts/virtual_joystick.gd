extends Control

signal direction_changed(direction: Vector2)

var _pointer_id := -1
var _direction := Vector2.ZERO
var _knob_position := Vector2.ZERO
var _radius := 66.0


func _ready() -> void:
    custom_minimum_size = Vector2(170.0, 170.0)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()


func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _pointer_id == -1:
            _pointer_id = event.index
            _update_stick(event.position)
            accept_event()
        elif not event.pressed and event.index == _pointer_id:
            _release_stick()
            accept_event()
    elif event is InputEventScreenDrag and event.index == _pointer_id:
        _update_stick(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _pointer_id = -2
            _update_stick(event.position)
        else:
            _release_stick()
        accept_event()
    elif event is InputEventMouseMotion and _pointer_id == -2:
        _update_stick(event.position)
        accept_event()


func _update_stick(local_position: Vector2) -> void:
    var center := size * 0.5
    var offset := local_position - center
    _knob_position = offset.limit_length(_radius)
    _direction = Vector2(_knob_position.x / _radius, -_knob_position.y / _radius)
    if _direction.length() < 0.12:
        _direction = Vector2.ZERO
    else:
        _direction = _direction.limit_length(1.0)
    direction_changed.emit(_direction)
    queue_redraw()


func _release_stick() -> void:
    _pointer_id = -1
    _direction = Vector2.ZERO
    _knob_position = Vector2.ZERO
    direction_changed.emit(Vector2.ZERO)
    queue_redraw()


func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, _radius + 13.0, Color(0.015, 0.035, 0.06, 0.58))
    draw_arc(center, _radius + 12.0, 0.0, TAU, 64, Color(0.28, 0.72, 0.91, 0.42), 2.0, true)
    draw_circle(center, _radius, Color(0.12, 0.3, 0.42, 0.28))
    draw_circle(center + _knob_position, 39.0, Color(0.2, 0.74, 0.91, 0.78))
    draw_arc(center + _knob_position, 39.0, 0.0, TAU, 48, Color(0.74, 0.95, 1.0, 0.9), 2.0, true)
