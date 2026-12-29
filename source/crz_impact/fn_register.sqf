params ["_v"];
if (isNull _v || {_v getVariable ["CRZ_registered",false]}) exitWith {};
if !(_v isKindOf "LandVehicle" || {_v isKindOf "Air"} || {_v isKindOf "Ship"} || {_v isKindOf "Submarine"}) exitWith {};
if (_v in CRZ_active) exitWith {_v setVariable ["CRZ_registered",true]};
_v setVariable ["CRZ_registered",true];
_v addEventHandler ["EpeContactStart",{_this call CRZ_fnc_contact}];
CRZ_active pushBack _v;
