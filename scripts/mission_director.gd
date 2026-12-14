extends Node

var _route: Array[int] = [1, 3, 2]
var _restored: Dictionary = {}


func _ready() -> void:
    var route_text := FileAccess.get_file_as_string("res://data/mission_route.json")
    if route_text.is_empty():
        return

    var parsed = JSON.parse_string(route_text)
    if not parsed is Dictionary:
        push_warning("Mission route file is invalid; using the built-in route.")
        return

    var sequence = parsed.get("sequence", [])
    if not sequence is Array:
        return

    var parsed_route: Array[int] = []
    for item in sequence:
        if item is int and item > 0 and not parsed_route.has(item):
            parsed_route.append(item)

    if not parsed_route.is_empty():
        _route = parsed_route


func register_relay(relay_id: int) -> int:
    if _restored.has(relay_id):
        return _restored.size()

    if get_next_relay_id() != relay_id:
        return -1

    _restored[relay_id] = true
    return _restored.size()


func get_next_relay_id() -> int:
    for relay_id in _route:
        if not _restored.has(relay_id):
            return relay_id
    return -1


func get_restored_count() -> int:
    return _restored.size()


func is_complete() -> bool:
    return _restored.size() == _route.size()
