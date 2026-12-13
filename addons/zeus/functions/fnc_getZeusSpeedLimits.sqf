#include "..\script_component.hpp"

(missionNamespace getVariable [QEGVAR(cars,customSpeedLimits), []]) select {
    ((_x#0) getVariable [QEGVAR(cars,speedLimitId), ""]) isNotEqualTo ""
}
