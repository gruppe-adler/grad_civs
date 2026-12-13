#include "..\script_component.hpp"

params [
    ["_id", "", [""]]
];

if (_id isEqualTo "") exitWith {};

ISNILS(GVAR(customSpeedLimits),[]);

private _index = GVAR(customSpeedLimits) findIf {((_x#0) getVariable [QGVAR(speedLimitId), ""]) isEqualTo _id};
if (_index == -1) exitWith {};

deleteLocation ((GVAR(customSpeedLimits) deleteAt _index)#0);
