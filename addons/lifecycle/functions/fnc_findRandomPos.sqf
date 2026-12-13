#include "..\script_component.hpp"

params [
    ["_center", [0, 0, 0]],
    ["_radii", [0,15]],
    ["_angles", [0,360]],
    ["_vehicleType", "B_Soldier_F"],
    ["_findWaterPos",false],
    ["_findRoadPos",false]
];

private _pos = [];

_radii params ["_minRad", "_maxRad"];
_angles params ["_minAngle", "_maxAngle"];

if (_center isEqualType objNull) then {_center = getPos _center};

for [{private _i=0}, {_i<25}, {_i=_i+1}] do {
    private _searchDist = (random (_maxRad - _minRad)) + _minRad;
    private _searchAngle = (random (_maxAngle - _minAngle)) + _minAngle;
    private _searchPos = _center getPos [_searchDist, _searchAngle];

    if (_findRoadPos) then {
        _nearRoads = _searchPos nearRoads 50;
        _searchPos = if (_nearRoads isNotEqualTo []) then {getPos (_nearRoads select 0)} else {[]};
    };

    _pos = if (_vehicleType != "" && {_searchPos isNotEqualTo []}) then {_searchPos findEmptyPosition [0,10,_vehicleType]} else {_searchPos};
    if (count _pos > 0 && {(surfaceIsWater _pos) isEqualTo _findWaterPos}) exitWith {};
};

_pos // return position or empty array
