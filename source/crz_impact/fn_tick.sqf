if (time < CRZ_next) exitWith {};
CRZ_next = time + 0.075;
if (time >= CRZ_refresh) then {
    CRZ_refresh = time + 4;
    CRZ_active = CRZ_active select {!isNull _x};
    {[_x] call CRZ_fnc_register} forEach vehicles;
};
{
    private _v = _x;
    if (local _v && {alive _v} && {simulationEnabled _v}) then {
        private _now = velocity _v;
        private _p = _v getVariable ["CRZ_pending",[]];
        if !(_p isEqualTo []) then {
            _p params ["_start","_before","_force","_reaction","_world","_spin","_arm"];
            private _age = time - _start;
            if (_age >= 0.045) then {
                _v setVariable ["CRZ_pending",nil];
                if (_age < 0.3 && {isDamageAllowed _v} && {!(_v getVariable ["CRZ_ignore",false])}) then {
                    private _dv = _before vectorDiff _now;
                    // Arma reports positive clockwise rotation. Limit the contribution of spin.
                    private _rot = _arm vectorCrossProduct (_spin vectorDiff (angularVelocity _v));
                    private _limit = 2 + (0.75 * vectorMagnitude _dv);
                    if (vectorMagnitude _rot > _limit) then {_rot = (vectorNormalized _rot) vectorMultiply _limit};
                    _dv = _dv vectorAdd _rot;
                    private _speed = vectorMagnitude _dv;
                    if (count _reaction == 3 && {vectorMagnitude _reaction > 0.01}) then {
                        _speed = abs (_dv vectorDotProduct (vectorNormalized _reaction));
                    };
                    if (_speed > 3) then {
                        _v setVariable ["CRZ_until",time + 0.28];
                        [_v,_speed,_world,_dv] call CRZ_fnc_impact;
                    };
                };
            };
        };
        _v setVariable ["CRZ_sample",[time,_now,angularVelocity _v]];
    } else {
        if (!isNil {_v getVariable "CRZ_sample"}) then {
            _v setVariable ["CRZ_sample",nil];
            _v setVariable ["CRZ_pending",nil];
        };
    };
} forEach CRZ_active;
