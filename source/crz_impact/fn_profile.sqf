// Only user-controlled sources with a known direction and phase convention.
params ["_cfg"];
private _sources = _cfg >> "AnimationSources";
private _matches = [];
{
    _x params ["_face","_source","_threshold"];
    if (toLower (getText (_sources >> _source >> "source")) == "user") then {
        _matches pushBack _x;
    };
} forEach [
    ["Left","hideLeftDoor",0.68],["Right","hideRightDoor",0.68],
    ["Rear","hideRearDoor",0.76],["Front","hideBullbar",0.52],
    ["Front","hideFrontBumper",0.44],["Rear","hideRearBumper",0.44],
    ["Front","CRZ_CrushFront",0],["Rear","CRZ_CrushRear",0],
    ["Left","CRZ_CrushLeft",0],["Right","CRZ_CrushRight",0],
    ["Floor","CRZ_CrushFloor",0],["Roof","CRZ_CrushRoof",0]
];
_matches
