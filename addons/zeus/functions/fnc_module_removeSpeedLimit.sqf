#include "..\script_component.hpp"

params [
    ["_clickPos", [0, 0, 0], [[]]]
];

private _speedLimits = (call FUNC(getZeusSpeedLimits)) select {_clickPos inArea (_x#0)};

if (_speedLimits isEqualTo []) exitWith {
    systemChat format ["no speed limit added by Zeus at position %1", _clickPos];
};

private _distances = _speedLimits apply {_clickPos distance2D (locationPosition (_x#0))};
private _location = (_speedLimits select (_distances find (selectMin _distances)))#0;
private _id = _location getVariable QEGVAR(cars,speedLimitId);

[_id] call CBA_fnc_removeGlobalEventJIP;
[QEGVAR(cars,customSpeedLimitRemoved), [_id]] call CBA_fnc_globalEvent;
