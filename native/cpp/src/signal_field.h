#pragma once

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/core/class_db.hpp>

namespace godot {

class SignalField : public RefCounted {
    GDCLASS(SignalField, RefCounted)

protected:
    static void _bind_methods();

public:
    double CalculateStrength(double distance, double source_power) const;
};

}
