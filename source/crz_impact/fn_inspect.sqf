private _v = vehicle player;
if (_v == player) then {_v = cursorObject};
if (isNull _v || {!(_v getVariable ["CRZ_registered",false])}) exitWith {
    hint "Crumple Zone Native 0.2\nEnter a vehicle or aim at one nearby.";
};
private _data = getAllHitPointsDamage _v;
private _names = _data param [0,[]];
private _sels = _data param [1,[]];
private _located = 0;
private _damaged = [];
{
    private _sel = _sels param [_forEachIndex,""];
    if (_sel != "" && {!((_v selectionPosition [_sel,"HitPoints","AveragePoint"]) isEqualTo [0,0,0])}) then {
        _located = _located + 1;
    };
    private _level = _v getHitIndex _forEachIndex;
    if (_level > 0.001) then {_damaged pushBack format ["%1 %2%%",_x,round (100 * _level)]};
} forEach _names;
private _available = ([configFile >> "CfgVehicles" >> (typeOf _v)] call CRZ_fnc_profile) apply {_x select 1};
private _last = _v getVariable ["CRZ_last",[]];
private _summary = "No local report";
if !(_last isEqualTo []) then {
    _summary = format ["%1 s ago, %2, %3 km/h change\nAdded damage to %4",
        round (time - (_last select 0)),_last select 2,round (3.6 * (_last select 3)),
        (_last select 4) apply {_x select 0}];
};
diag_log format ["[CRZ] %1 local=%2 points=%3 last=%4",typeOf _v,local _v,_data,_last];
hint format ["Crumple Zone Native 0.2\n%1\nOwner here: %2\n%3 of %4 direct positions\n%5\nMatched sources %7\nCurrent damage\n%6",
    typeOf _v,local _v,_located,count _names,_summary,(_damaged select [0,8]) joinString "\n",_available];
