#include "..\script_component.hpp"

#define COLOR [0, 0.3, 1, 1]

params ["_map"];

{
    _x params ["_location", "_speedLimit"];

    private _center = locationPosition _location;
    private _radius = (size _location)#0;

    _map drawEllipse [_center, _radius, _radius, 0, COLOR, ""];
    _map drawIcon ["#(rgb,1,1,1)color(0,0,0,0)", COLOR, _center, 0, 0, 0, format ["%1 km/h", _speedLimit], 2, 0.05, "RobotoCondensed", "center"];
} forEach (call FUNC(getZeusSpeedLimits));
