// Local read-only inspection. Never spawn a vehicle or run its init scripts.
hint "Scanning public vehicle classes. Look for [CRZ scan] in the local RPT.";
private _classes = "getNumber (_x >> 'scope') == 2" configClasses (configFile >> "CfgVehicles");
private _total = 0;
private _matched = 0;
private _crush = 0;
diag_log "[CRZ scan] BEGIN";
{
    private _cfg = _x;
    private _name = configName _cfg;
    if (_name isKindOf "LandVehicle" || {_name isKindOf "Air"} || {_name isKindOf "Ship"} || {_name isKindOf "Submarine"}) then {
        _total = _total + 1;
        private _mapped = [_cfg] call CRZ_fnc_profile;
        if (count _mapped > 0) then {_matched = _matched + 1};
        if ((_mapped findIf {(_x select 2) == 0}) >= 0) then {_crush = _crush + 1};
        private _hit = [];
        private _other = [];
        private _sources = _cfg >> "AnimationSources";
        if (isClass _sources) then {
            {
                private _kind = toLower (getText (_x >> "source"));
                private _key = configName _x;
                if (_kind == "hit") then {_hit pushBackUnique (getText (_x >> "hitpoint"))};
                if (_kind == "user" && {(["hide","dent","crush","deform","break","detach"] findIf {(toLower _key) find _x >= 0}) >= 0}) then {
                    _other pushBack _key;
                };
            } forEach (configProperties [_sources,"isClass _x",true]);
        };
        diag_log format ["[CRZ scan] %1 matched=%2 hitLinks=%3 candidates=%4",_name,_mapped apply {_x select 1},_hit,_other];
    };
    if ((_forEachIndex mod 40) == 0) then {uiSleep 0.01};
} forEach _classes;
private _summary = format ["%1 vehicle classes, %2 with matches, %3 with CRZ crush sources",_total,_matched,_crush];
diag_log ("[CRZ scan] END " + _summary);
hint (_summary + "\nSee [CRZ scan] in the local RPT for details.");
CRZ_scanning = false;
