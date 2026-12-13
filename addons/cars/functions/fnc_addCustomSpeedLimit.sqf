#include "..\script_component.hpp"

params [
    ["_id", "", [""]],
    ["_position", [0, 0, 0], [[]]],
    ["_radius", 100, [0]],
    ["_speedLimit", 30, [0]]
];

ISNILS(GVAR(customSpeedLimits),[]);

private _location = createLocation ["Invisible", _position, _radius, _radius];
_location setVariable [QGVAR(speedLimitId), _id];

GVAR(customSpeedLimits) pushBack [_location, _speedLimit];
