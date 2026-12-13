#include "..\script_component.hpp"

#define AWARENESS_GAIN 0.5
#define AWARENESS_DECAY 0.5
#define AWARENESS_THREATENED 1
#define AWARENESS_RELEASED 0.5

// NOTE: using cba_fnc_hashCreate over native HashMap, as it can use objects as key
ISNILS(GVAR(gunpointees),[ARR_2([],0)] call cba_fnc_hashCreate);
ISNILS(GVAR(threatenedCivs),[]);

private _playerUnit = call CBA_fnc_currentUnit;

private _updateAwareness = {
    params ["_civ", "_score"];

    private _awareness = [GVAR(gunpointees), _civ] call CBA_fnc_hashGet;
    _awareness = 0 max (1 min (_awareness + _score * AWARENESS_GAIN - (1 - _score) * AWARENESS_DECAY));

    private _isThreatened = _civ in GVAR(threatenedCivs);
    if (!_isThreatened && {_awareness >= AWARENESS_THREATENED}) then {
        GVAR(threatenedCivs) pushBack _civ;
        [QGVAR(pointed_at_inc), [_civ, _playerUnit], [_civ]] call CBA_fnc_targetEvent;
        [QGVAR(pointing), _civ] call CBA_fnc_localEvent;
    };
    if (_isThreatened && {_awareness < AWARENESS_RELEASED}) then {
        GVAR(threatenedCivs) deleteAt (GVAR(threatenedCivs) find _civ);
        [QGVAR(pointed_at_dec), [_civ], [_civ]] call CBA_fnc_targetEvent;
        [QGVAR(depointing), _civ] call CBA_fnc_localEvent;
    };

    if (_awareness > 0) then {
        [GVAR(gunpointees), _civ, _awareness] call CBA_fnc_hashSet;
    } else {
        [GVAR(gunpointees), _civ] call CBA_fnc_hashRem;
    };
};

// NOTE: we need to use animationState, as !weaponLowered does *not* mean "weaponRaised"
private _weaponRaisedOnFoot = (alive _playerUnit) &&
    {!weaponLowered _playerUnit} &&
    {isNull objectParent _playerUnit} &&
    {"sras" in (animationState _playerUnit)};

private _pointees = [GVAR(gunpointees)] call CBA_fnc_hashKeys;
{
    [GVAR(gunpointees), _x] call CBA_fnc_hashRem;
} forEach (_pointees select {!alive _x});
_pointees = _pointees select {alive _x};
GVAR(threatenedCivs) = GVAR(threatenedCivs) select {alive _x};

if (!_weaponRaisedOnFoot) exitWith {
    {
        [_x, 0] call _updateAwareness;
    } forEach _pointees;
};

private _target = cursorTarget;

// also , do *not* depoint ppl that belong to the car that im' pointing at, (if i'm pointing at a car)
// under the assumption that those were mounted before (else they wouldnt be in the pointee group!) this will work out fine :)
private _unitsFromCar = [];
if (_target isKindOf "Car") then {
    _unitsFromCar = units (_target getVariable ["grad_civs_owner", grpNull]);
};

{
    private _score = if (_x in _unitsFromCar) then {
        1
    } else {
        [_playerUnit, _x] call FUNC(checkWeaponOnCivilianPerception)
    };
    [_x, _score] call _updateAwareness;
} forEach _pointees;

if ((_target isKindOf "Car") || {_target isKindOf "Man"}) then {
    private _score = [_playerUnit, _target] call FUNC(checkWeaponOnCivilianPerception);
    if (_score > 0) then {
        {
            [_x, _score] call _updateAwareness;
        } forEach (((crew _target) - _pointees) select {(side _x) == civilian && {alive _x}});
    };
};
