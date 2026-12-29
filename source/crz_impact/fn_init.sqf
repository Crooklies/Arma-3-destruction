if (!isNil "CRZ_active") exitWith {};
CRZ_active = [];
CRZ_next = -1;
CRZ_refresh = -1;
addMissionEventHandler ["EntityCreated", {[_this select 0] call CRZ_fnc_register}];
{[_x] call CRZ_fnc_register} forEach vehicles;
addMissionEventHandler ["EachFrame", {call CRZ_fnc_tick}];
diag_log "[CRZ] Crumple Zone Native 0.2 loaded";
if (hasInterface) then {
    [] spawn {
        disableSerialization;
        waitUntil {uiSleep 0.5; !isNull (findDisplay 46)};
        (findDisplay 46) displayAddEventHandler ["KeyDown",{
            params ["_display","_key","_shift","_ctrl","_alt"];
            if (_key == 67 && {_shift} && {_ctrl} && {!_alt}) then {
                if !(missionNamespace getVariable ["CRZ_scanning",false]) then {
                    CRZ_scanning = true;
                    [] spawn CRZ_fnc_audit;
                };
            };
            if (_key == 66 && {_shift} && {_ctrl} && {!_alt}) then {
                [] call CRZ_fnc_inspect;
            };
            false
        }];
    };
};
