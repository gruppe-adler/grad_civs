#include "..\script_component.hpp"

params [
    ["_allPlayers", []],
    ["_forcePosition", [], [[]]]
];

private _maxInitialGroupSize = GVAR(initialGroupSize);
private _groupSize = (floor random _maxInitialGroupSize) + 1;

private _footSpawnDistances = [GVAR(spawnDistancesOnFoot)] call EFUNC(common,parseCsv);
private _footSpawnDistanceMin = selectMin _footSpawnDistances;
private _footSpawnDistanceMax = selectMax _footSpawnDistances;

if (_forcePosition isNotEqualTo []) exitWith {
    [_forcePosition, _groupSize, objNull, "patrol", []] call EFUNC(lifecycle,spawnCivilianGroup);
};

private _spawnPosition = [
    _allPlayers,
    _footSpawnDistanceMin,
    _footSpawnDistanceMax,
    "house"
] call EFUNC(lifecycle,findSpawnPosition);

if (_spawnPosition isEqualTo false) exitWith {
    LOG("could not find house for patrol");
    grpNull
};

#ifdef DEBUG_MODE_FULL
    assert(!isNull(_spawnPosition get "house"));
    assert([] isNotEqualTo (_spawnPosition get "civClasses"));
#endif

private _house = _spawnPosition get "house";
[selectRandom (_house buildingPos -1), _groupSize, _house, "patrol", _spawnPosition get "civClasses"] call EFUNC(lifecycle,spawnCivilianGroup);
