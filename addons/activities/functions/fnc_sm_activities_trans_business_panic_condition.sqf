#include "..\script_component.hpp"

if (CBA_missionTime < (_this getVariable [QGVAR(nextPanicCheck), 0])) exitWith {false};
_this setVariable [QGVAR(nextPanicCheck), CBA_missionTime + PANIC_POLL_INTERVAL];

(isNull objectParent _this) &&
    {([_this, "emotions"] call EFUNC(common,civGetState)) == "emo_panic"}
