#include "signal_field.h"

#include <algorithm>

namespace godot {

void SignalField::_bind_methods() {
    ClassDB::bind_method(
        D_METHOD("CalculateStrength", "distance", "source_power"),
        &SignalField::CalculateStrength
    );
}

double SignalField::CalculateStrength(double distance, double source_power) const {
    const double safe_distance = std::max(distance, 0.0);
    const double safe_power = std::max(source_power, 0.0);
    return std::clamp(safe_power / (1.0 + safe_distance * 0.075), 0.0, 1.0);
}

}
