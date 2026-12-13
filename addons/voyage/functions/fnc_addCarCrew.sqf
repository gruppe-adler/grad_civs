#include "..\script_component.hpp"

#define HOME_SEARCH_RADIUS 200
#define CURB_MARGIN 0.3

params [
    ["_allPlayers", [], [[]]],
    ["_forcePosition", [], [[]]]
];

private _vehicleSpawnDistances = [GVAR(spawnDistancesInVehicles)] call EFUNC(common,parseCsv);
private _vehicleSpawnDistanceMin = selectMin _vehicleSpawnDistances;
private _vehicleSpawnDistanceMax = selectMax _vehicleSpawnDistances;

if (_forcePosition isNotEqualTo []) exitWith {
    private _house = [_forcePosition, HOME_SEARCH_RADIUS, true] call EFUNC(lifecycle,findUnclaimedHouse);
    [_forcePosition, 0, "voyage", _house] call EFUNC(cars,spawnCarAndCrew);
};

private _spawnPositionRoad = [
    _allPlayers,
    _vehicleSpawnDistanceMin,
    _vehicleSpawnDistanceMax
] call FUNC(findSpawnRoadSegment);

if (_spawnPositionRoad isEqualTo false) exitWith {
    INFO("could not find spawn position for car at this time");
    grpNull
};

private _segment = _spawnPositionRoad get "road";
private _house = [getPos _segment, HOME_SEARCH_RADIUS, true] call EFUNC(lifecycle,findUnclaimedHouse);
(getRoadInfo _segment) params ["", "_width", "", "", "", "", "_begPos", "_endPos"];

private _dir = _begPos getDir _endPos;
private _roadPos = getPos _segment;

private _group = [
    _roadPos,
    _dir,
    "voyage",
    _house,
    _spawnPositionRoad get "civClasses",
    _spawnPositionRoad get "vehicleClasses"
] call EFUNC(cars,spawnCarAndCrew);

if (isNull _group) exitWith {_group};

private _vehicle = _group call EFUNC(cars,getGroupVehicle);
(boundingBoxReal _vehicle) params ["_bboxMin", "_bboxMax"];
private _lateralOffset = 0 max ((_width - ((_bboxMax#0) - (_bboxMin#0))) / 2 - CURB_MARGIN);
_vehicle setPos (_roadPos getPos [_lateralOffset, _dir + 90]);

private _roadCentreASL = (AGLToASL _roadPos) vectorAdd [0, 0, 1];
private _ignored = [_vehicle] + crew _vehicle + attachedObjects _vehicle;
private _isBlocked = [
    [_bboxMin#0, _bboxMin#1],
    [_bboxMin#0, _bboxMax#1],
    [_bboxMax#0, _bboxMin#1],
    [_bboxMax#0, _bboxMax#1]
] findIf {
    private _corner = _vehicle modelToWorldWorld [_x#0, _x#1, 0];
    (lineIntersectsSurfaces [_roadCentreASL, _corner, _vehicle, objNull, true, -1, "GEOM", "NONE"]) findIf {
        private _object = _x#2;
        !(isNull _object) && {!(_object in _ignored)}
    } != -1
} != -1;

if (_isBlocked) then {
    _vehicle setPos _roadPos;
};

_group
