#include "..\script_component.hpp"

#define AIM_PRECISION_MIN 0.95
#define EDGE_FADE 0.25
#define PROXIMITY_FULL 5
#define PROXIMITY_NONE 25

params [
    ["_pointer", objNull],
    ["_pointee", objNull]
];

if ([_pointer, vehicle _pointee, primaryWeapon _pointer] call FUNC(getAimPrecision) < AIM_PRECISION_MIN) exitWith {0};

/*

assumptions:

* you ("pointer") must be aiming at the person pointed at ("pointee"), see getAimPrecision
* to be perceiving you pointing at him, the pointee must be looking or facing roughly towards you,
  plus a bit lateral perception, unless you are close enough to be noticed anyway
* lateral perception of being pointed at and threatened depends on your _relative_ speed! example:
    * if you're standing still, s/o pointing at you from beside you (90° angle) is definitely causing you to raise your hands
    * if you're driving at 150km/h, you dont even notice someone at a 60° angle, because you're focused on the road
*/

private _toPointer = (eyePos _pointee) vectorFromTo (eyePos _pointer);
private _angleDiff = selectMin [
    acos ((eyeDirection _pointee) vectorCos _toPointer),
    acos ((vectorDir _pointee) vectorCos _toPointer)
];

// speedDiff is the _relative_ speed.
// So if pointer and pointee are running into the same direction, it will be close to 0,
// while moving in opposite directions will double the value
// NOTE: speedDiff value is in m/s !
private _speedDiff = (velocity _pointer) vectorDistance (velocity _pointee);
private _distance = _pointer distance _pointee;

private _fieldOfView = linearConversion [0, 50, _speedDiff, 90, 15, true];
private _facing = linearConversion [_fieldOfView * (1 - EDGE_FADE), _fieldOfView * (1 + EDGE_FADE), _angleDiff, 1, 0, true];
private _proximity = linearConversion [PROXIMITY_FULL, PROXIMITY_NONE, _distance, 1, 0, true];

private _minPerceptionDistance = linearConversion [5, 50, _speedDiff, 0, 50, true]; /* = if speed diff is larger than 5m/s, the min perception distance increases from 0m to 50m at a speed of 50m/s*/
private _maxPerceptionDistance = linearConversion [5, 50, _speedDiff, 50, 300, true];
private _inRange = linearConversion [_maxPerceptionDistance * (1 - EDGE_FADE), _maxPerceptionDistance * (1 + EDGE_FADE), _distance, 1, 0, true];
if (_minPerceptionDistance > 0) then {
    _inRange = _inRange * linearConversion [_minPerceptionDistance * (1 - EDGE_FADE), _minPerceptionDistance * (1 + EDGE_FADE), _distance, 0, 1, true];
};

(_facing max _proximity) * _inRange
