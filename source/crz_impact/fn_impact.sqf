// Called once on the current owner after the contact window.
params ["_v","_speed","_world","_dv"];
if (!local _v || {!alive _v} || {!isDamageAllowed _v}) exitWith {};
if (typeOf _v in (missionNamespace getVariable ["CRZ_exclude",[]])) exitWith {};
private _scale = missionNamespace getVariable ["CRZ_scale",1];
if (_scale <= 0) exitWith {};
private _resistance = 1;
if (_v isKindOf "Tank") then {_resistance = 0.32};
if (_v isKindOf "Wheeled_APC_F") then {_resistance = 0.55};
if (_v isKindOf "Ship" || {_v isKindOf "Submarine"}) then {_resistance = 0.75};
private _energy = (1 min (((_speed - 3) / 16) ^ 2)) * _resistance * (_scale min 2);
private _box = 2 boundingBoxReal _v;
_box params ["_lo","_hi"];
private _half = (_hi vectorDiff _lo) vectorMultiply 0.5;
private _centre = (_hi vectorAdd _lo) vectorMultiply 0.5;
private _point = [0,0,0];
if (count _world == 3) then {
    _point = _world;
};
if (count _world != 3 || {_point distance _centre > (vectorMagnitude _half) + 1.5}) then {
    private _dir = _v vectorWorldToModel (vectorNormalized _dv);
    private _ratio = selectMax ([0,1,2] apply {abs (_dir select _x) / (0.1 max (_half select _x))});
    _point = _centre vectorAdd (_dir vectorMultiply (1 / (0.01 max _ratio)));
};
private _offset = _point vectorDiff _centre;
private _axes = [0,1,2] apply {(_offset select _x) / (0.1 max (_half select _x))};
private _magnitudes = _axes apply {abs _x};
private _axis = _magnitudes find (selectMax _magnitudes);
private _zone = ([["Left","Right"],["Rear","Front"],["Floor","Roof"]] select _axis) select ((_axes select _axis) >= 0);
private _cfg = configFile >> "CfgVehicles" >> (typeOf _v);
private _actions = [];
private _profile = [_cfg] call CRZ_fnc_profile;
if (_energy >= 0.01) then {
    private _zones = ["Front","Right","Rear","Left","Floor","Roof"];
    private _wear = +(_v getVariable ["CRZ_nativeWear",[0,0,0,0,0,0]]);
    private _index = _zones find _zone;
    private _phase = 1 min ((_wear select _index) + _energy);
    if (_phase > (_wear select _index)) then {
        _wear set [_index,_phase];
        if (count _profile > 0) then {_v setVariable ["CRZ_nativeWear",_wear,true]};
        {
            _x params ["_face","_source","_threshold"];
            if (_face == _zone && {_phase >= _threshold}) then {
                private _target = if (_threshold == 0) then {_phase} else {1};
                if ((_v animationSourcePhase _source) < _target) then {
                    _v animateSource [_source,_target,true];
                    _actions pushBack _source;
                };
            };
        } forEach _profile;
    };
};
private _data = getAllHitPointsDamage _v;
private _names = _data param [0,[]];
private _selections = _data param [1,[]];
private _rank = [];
private _body = -1;
private _radius = 1.15 max (3.8 min (0.7 * vectorMagnitude _half));
{
    private _idx = _forEachIndex;
    private _name = toLower _x;
    private _sel = _selections param [_idx,""];
    private _label = _name + " " + (toLower _sel);
    if (_name in ["hithull","hitbody","hitchassis","hitkaroserie"]) then {
        _body = _idx;
    } else {
        private _pos = [0,0,0];
        if (_sel != "") then {_pos = _v selectionPosition [_sel,"HitPoints","AveragePoint"]};
        if (_pos isEqualTo [0,0,0]) then {
            private _key = getText (_cfg >> "HitPoints" >> _x >> "name");
            if (_key != "") then {_pos = _v selectionPosition [_key,"HitPoints","AveragePoint"]};
        };
        private _dist = _point distance _pos;
        if (!(_pos isEqualTo [0,0,0]) && {_dist < _radius} && {_name != ""}) then {
            private _gain = 0.52;
            private _cap = 0.85;
            if ((["wheel","track","pas_l","pas_p","tire","tyre","kolo"] findIf {_label find _x >= 0}) >= 0) then {
                _gain = 1.45; _cap = 1;
            };
            if ((["glass","light","svetlo","sklo","window"] findIf {_label find _x >= 0}) >= 0) then {
                _gain = 3.6; _cap = 1;
            };
            if ((["engine","motor","rotor","vrtule","avion","fuel","ammo"] findIf {_label find _x >= 0}) >= 0) then {
                _gain = if (_speed < 9) then {0} else {0.66};
                _cap = 0.88;
            };
            if (_gain > 0) then {_rank pushBack [_dist,_idx,_gain,_cap]};
        };
    };
} forEach _names;
_rank sort true;
private _budget = 1 + floor (3 * (1 min _energy));
if (count _rank > _budget) then {_rank resize _budget};
if (_body >= 0 && {_speed >= 7}) then {_rank pushBack [0,_body,0.26,0.82]};
private _changes = [];
{
    _x params ["_d","_i","_gain","_cap"];
    private _old = _v getHitIndex _i;
    private _new = _cap min (_old + _energy * _gain * (1 - 0.65 * _d / _radius));
    if (_new > _old + 0.003 && {alive _v} && {local _v}) then {
        _v setHitIndex [_i,_new,true];
        _changes pushBack [_names select _i,_old,_v getHitIndex _i];
    };
} forEach _rank;
if (isMultiplayer && {local _v} && {count _changes > 0}) then {forceHitPointsDamageSync _v};
private _report = [time,typeOf _v,_zone,_speed,_changes,_actions];
_v setVariable ["CRZ_last",_report];
if (missionNamespace getVariable ["CRZ_debug",false]) then {diag_log format ["[CRZ] %1",_report]};
if (hasInterface && {_speed > 7} && {player distance _v < 100}) then {
    [_v modelToWorld _point,_energy] call CRZ_fnc_sparks;
};
