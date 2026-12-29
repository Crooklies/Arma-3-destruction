params ["_v","_other","","","_force",["_reaction",[]],["_world",[]]];
if (!local _v || {!alive _v} || {time < (_v getVariable ["CRZ_until",-1])}) exitWith {};
if (!isDamageAllowed _v || {_v getVariable ["CRZ_ignore",false]} || {!isNull (attachedTo _v)} || {!isNull (isVehicleCargo _v)}) exitWith {};
private _sample = _v getVariable ["CRZ_sample",[]];
if (_sample isEqualTo [] || {time - (_sample select 0) > 0.24}) exitWith {};
private _arm = [0,0,0];
if (count _world == 3) then {
    private _lever = _world vectorDiff (_v modelToWorldWorld (getCenterOfMass _v));
    if (vectorMagnitude _lever <= ((sizeOf (typeOf _v)) max 3)) then {_arm = _lever};
};
if (count _world == 3) then {_world = _v vectorWorldToModel (_world vectorDiff (getPosWorld _v))};
private _pending = _v getVariable ["CRZ_pending",[]];
if !(_pending isEqualTo []) then {
    if (abs _force > (_pending select 2)) then {
        _pending set [2,abs _force];
        _pending set [3,_reaction];
        _pending set [4,_world];
        _pending set [6,_arm];
        _v setVariable ["CRZ_pending",_pending];
    };
} else {
    _v setVariable ["CRZ_pending",[time,_sample select 1,abs _force,_reaction,_world,_sample select 2,_arm]];
};
