#include "..\script_component.hpp"

params ["", "_handle"];

if (hasInterface && (!isGameFocused || isGamePaused)) exitWith {};
if (call GVAR(EXITON)) exitWith {
    INFO_1("shutting down because %1 returned true",QGVAR(EXITON));
    [_handle] call CBA_fnc_removePerFrameHandler
};
if (diag_fps < GVAR(minServerFps)) exitWith {
    LOG_2("Server fps %1 is below minimum of %2 - skipping spawn",diag_fps,GVAR(minServerFps));
};

if ((entities "HeadlessClient_F") isNotEqualTo [] && CBA_missionTime < 10) exitWith {}; // wait a few seconds for HCs to connect

private _hcs = (entities "HeadlessClient_F") arrayIntersect allPlayers;
if (_hcs isNotEqualTo []) then {
    private _civCounts = createHashMap;
    {
        private _owner = owner _x;
        _civCounts set [_owner, (_civCounts getOrDefault [_owner, 0]) + 1];
    } forEach ([] call FUNC(getGlobalCivs));
    private _candidates = _hcs apply {[_civCounts getOrDefault [owner _x, 0], random 1, _x]};
    _candidates sort true;
    [QGVAR(globalSpawn), [], (_candidates select 0) select 2] call CBA_fnc_targetEvent;
} else {
    [QGVAR(globalSpawn), []] call CBA_fnc_serverEvent;
};
