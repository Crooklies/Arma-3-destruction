// Short-lived, local-only flecks. No simulated debris or network objects.
params ["_point","_energy"];
for "_i" from 1 to (4 + floor (12 * _energy)) do {
    drop [["\A3\data_f\ParticleEffects\Universal\Universal",16,13,2,0],"","Billboard",1,
        0.12 + random 0.26,_point,[random 8 - 4,random 8 - 4,1 + random 4],
        0,2,1,0.1,[0.055,0.015],[[1,0.78,0.25,-3],[1,0.22,0,0]],[1],0,0,"","",objNull];
};
