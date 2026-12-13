#include "..\script_component.hpp"

params ["", "_objects"];

private _stoppeds = (_objects call FUNC(selectGradCivs)) select {
    _x call EFUNC(activities,isStopped)
};

_stoppeds isNotEqualTo []
