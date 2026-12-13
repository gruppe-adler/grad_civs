#include "..\script_component.hpp"

params ["", "_objects"];

{
    INFO_1("%1 will carry on with whatever",_x);
    [_x] call EFUNC(activities,doCarryOn);
} forEach (_objects call FUNC(selectGradCivs))
