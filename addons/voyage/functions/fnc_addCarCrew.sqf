#include "..\script_component.hpp"

#define HOME_SEARCH_RADIUS 200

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
private _lateralOffset = 0 max (_width - 2); // TODO: refactor to use real vehicle's boundingBox to put veh not too far out on the curb
private _roadSidePos = (getPos _segment) vectorAdd ((vectorNormalized ((getPos _segment) vectorCrossProduct [0, 0, -1])) vectorMultiply _lateralOffset);

[
    _roadSidePos,
    _dir,
    "voyage",
    _house,
    _spawnPositionRoad get "civClasses",
    _spawnPositionRoad get "vehicleClasses"
] call EFUNC(cars,spawnCarAndCrew)
