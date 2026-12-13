#include "..\script_component.hpp"

#define CIRCLE_SEGMENTS 32
#define DRAW_HEIGHT 0.5
#define COLOR [0, 0.3, 1, 1]

if (isNull curatorCamera) exitWith {};

{
    _x params ["_location", "_speedLimit"];

    private _center = locationPosition _location;
    private _radius = (size _location)#0;

    for "_i" from 0 to (CIRCLE_SEGMENTS - 1) do {
        private _from = _center getPos [_radius, _i * 360 / CIRCLE_SEGMENTS];
        private _to = _center getPos [_radius, (_i + 1) * 360 / CIRCLE_SEGMENTS];
        drawLine3D [[_from#0, _from#1, DRAW_HEIGHT], [_to#0, _to#1, DRAW_HEIGHT], COLOR];
    };

    drawIcon3D ["", COLOR, [_center#0, _center#1, DRAW_HEIGHT], 0, 0, 0, format ["%1 km/h", _speedLimit], 2, 0.04];
} forEach (call FUNC(getZeusSpeedLimits));
