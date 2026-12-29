CRUMPLE ZONE NATIVE 0.2  |  Arma 3 LAN research build

This separate edition has no plates or replacement models. It applies
directional component damage and can trigger existing body animations.
A door hidden by an animation disappears. It does not become loose debris.
No runtime mesh bending, generated damage geometry or physics changes.

INSTALL
Disable Crumple Zone 0.1 first. They share an addon ID. Extract the ZIP.
In Arma 3 Launcher choose Mods > Local mod and select @CrumpleZoneNative.
Use Arma 3 2.18+ and the same build on the host, players and headless
clients. For a dedicated server include the folder in its -mod list.
The addon is unsigned. A signature-enforcing server needs its admin to
sign the PBO and install the matching public key. Keep verification on.
Keep your existing Radmin setup. No Antistasi files are edited.
Start in Eden with the normal mod preset. Use a disposable mission before
testing a copy of your campaign. Other damage mods can compound damage.
Test separately from Improved Vehicle Destruction and other crash addons.

CHECK YOUR MOD SET
Ctrl + Shift + F9 scans public vehicle classes loaded by the current game.
Run once with logging enabled. The scan runs locally and spawns no vehicles.
In Eden use Open Log Folder, then open the latest .rpt and search for
[CRZ scan]. If sharing results, copy only those lines, from BEGIN to END.
One class per line. Variants are counted separately. Long lines can truncate.
  matched      Existing user controls this build can drive automatically
  hitLinks     Configured links from hitpoints to animation sources
  candidates   Names worth inspecting, including unverified matches
A match is a config clue, not proof of a rendered effect. Zero CRZ crush
matches is normal on stock vehicles. No matched sources still allows
ordinary hitpoint damage. No need to run the scan for crashes to work.
Ctrl + Shift + F8 while inside a vehicle or aiming at one shows the class,
owner, current damage and mapped sources. A local report goes to the RPT.
The last extra impact is only recorded on the machine that processed it.

TEST
Try an MB 4WD (C_Offroad_02_unarmed_F) with doors and bullbar visible.
Compare a glancing strike, a hard side hit and a straight front impact.
Look for body animations from the correct side. Repeat on a modded car.
Compare both players' views, change drivers, reconnect and check damage.
Repair, store and retrieve a test vehicle. Animations and accumulated wear
do not track repair automatically. A recreated vehicle can lose wear.
If necessary disable this build on all machines and restart. Unloading it
cannot reverse damage already saved by a mission.

HOW IT WORKS
Local owners group PhysX contact events, estimate change in velocity near
the impact point including a bounded spin contribution, and apply extra
damage to the nearest exposed hitpoints. The reaction vector approximates
the normal. Missing contacts, multiple impacts in a short window and
changes of owner can cause missed or misplaced damage. Constants are
gameplay tuning. The game still controls collisions and vehicle survival.
Spawned LandVehicle, Air, Ship and Submarine descendants are considered.
Nonstandard simulations, hidden or missing hitpoints and unusual model
origins limit coverage. Hull damage can accumulate even without animations.
Only exact user-controlled names in fn_profile.sqf are driven. Numeric
thresholds use accumulated zone wear from 0 to 1. Positive thresholds
request hide phase 1. Zero denotes a continuous custom crush control.
No guesswork on seat, turret or unknown animation controls. An author
could reuse a recognised name with different semantics. Check in Eden.
Optional mission settings on all peers, including late joiners
CRZ_scale = 0.6;          // default 1, 0 stops extra impact effects
CRZ_exclude = ["Class"];  // exact vehicle class names
CRZ_debug = true;         // local impact reports

MODEL AUTHORS
For real folds, rig the original body in editable P3D files. Use weighted
selections or authored damage stages across visible LODs. Define e.g.
CRZ_CrushFront as a user AnimationSource in CfgVehicles and connect the
model.cfg animation to that source. Map phase 0 to stock and 1 to crushed.
Use a separate authored fragment and a matching hide animation to make
a loose physical door. This requires a model-specific integration. The
vehicle's collision LOD is separate. Editing the visual does not update it.

SOURCES
https://community.bohemia.net/wiki/Arma_3:_Animations
https://community.bohemia.net/wiki/Arma_3:_createVehicle/vehicles
https://community.bohemia.net/wiki/How_to_create_destroyable_wheels
https://community.bohemia.net/wiki/Arma_3_Cars_Config_Guidelines
https://community.bohemia.net/wiki/animateSource
https://community.bohemia.net/wiki/forceHitPointsDamageSync

Python 3.9+ from this directory: python checks.py then python build.py.
Checks cover reference maths, mappings, archive contents and delimiters.
They do not compile SQF. Arma 3, mod compatibility and LAN play are untested.
