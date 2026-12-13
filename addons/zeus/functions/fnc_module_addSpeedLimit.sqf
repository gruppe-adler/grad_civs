#include "..\script_component.hpp"

params [
    ["_clickPos", [0, 0, 0], [[]]]
];

private _position = [_clickPos#0, _clickPos#1, 0];

[
    "Add Speed Limit",
    [
        ["SLIDER:RADIUS", "Radius (m)", [25, 1000, 150, 0, _position]],
        ["SLIDER", "Speed limit (km/h)", [10, 130, 30, 0]]
    ],
    {
        params ["_values", "_position"];
        _values params ["_radius", "_speedLimit"];

        GVAR(speedLimitCounter) = (missionNamespace getVariable [QGVAR(speedLimitCounter), 0]) + 1;
        private _id = format ["%1_%2_%3", QGVAR(speedLimit), clientOwner, GVAR(speedLimitCounter)];

        [QEGVAR(cars,customSpeedLimitAdded), [_id, _position, round _radius, round _speedLimit], _id] call CBA_fnc_globalEventJIP;
    },
    {},
    _position
] call zen_dialog_fnc_create;
