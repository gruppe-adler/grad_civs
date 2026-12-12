#include "..\script_component.hpp"

// originally written by KK, modifications by Fusselwurm

if (_this isEqualType objNull) exitWith {
    (insideBuilding _this) > 0.5
};

private _pos = _this;

lineIntersectsSurfaces [
    _pos,
    _pos vectorAdd [0, 0, 50],
    objNull,
    objNull,
    true,
    1,
    "GEOM",
    "NONE"
] select 0 params ["","","","_house"];

if (isNil "_house") exitWith {false};
if (_house isKindOf "House") exitWith {true};

false
