"""Reference arithmetic checks only. Does not execute SQF."""
from math import sqrt
def impact(before,after,normal):
    diff=[a-b for a,b in zip(before,after)]
    norm=sqrt(sum(a*a for a in normal))
    dv=abs(sum(a*b for a,b in zip(diff,normal)))/norm if norm>.01 else sqrt(sum(x*x for x in diff))
    return min(1,(max(dv-3,0)/16)**2)
def change(old,energy,gain,ratio,cap):
    new=min(cap,old+energy*gain*(1-.65*ratio))
    return new if new>old+.003 else old
zero=(0,0,0)
nose=(0,1,0)
full=impact((0,20,0),zero,nose)
assert full==1
assert impact((0,2,0),zero,nose)==0
assert impact((0,30,0),(2,29,0),(1,0,0))==0
assert impact((0,0,-11),zero,(0,0,3))==.25
assert impact(zero,(0,-11,0),zero)==.25
assert change(.95,1,.26,0,.82)==.95
assert change(0,full,1.45,0,1)==1
assert change(0,.25,3.6,0,1)>change(0,.25,1.45,0,1)
assert change(0,.25,1.45,.8,1)<change(0,.25,1.45,.1,1)
assert change(change(0,.25,1.45,0,1),.25,1.45,0,1)==.725
print('10 reference checks passed')
from pathlib import Path
import re
src=Path('source/crz_impact')
profile=(src/'fn_profile.sqf').read_text()
rules=re.findall(r'\["(\w+)","(\w+)",([0-9.]+)\]',profile)
assert len(rules)==12
def targets(zone,wear,available):
    return [name for face,name,threshold in rules if face==zone and wear>=float(threshold) and available.get(name)=='user']
car=dict.fromkeys(['hideLeftDoor','hideRightDoor','hideRearDoor','hideBullbar','hideSeats'],'user')
assert targets('Left',.69,car)==['hideLeftDoor']
assert targets('Right',.67,car)==[]
assert targets('Rear',.8,car)==['hideRearDoor']
assert targets('Front',.6,car)==['hideBullbar']
assert targets('Left',1,{'hideLeftDoor':'hit'})==[]
assert targets('Front',.2,{'CRZ_CrushFront':'user'})==['CRZ_CrushFront']
assert targets('Front',1,{})==[]
code='\n'.join(f.read_text() for f in src.glob('*.sqf'))
assert not any(s in code for s in ('CRZ_kit','createSimpleObject','CRZ_fnc_panels','attachTo ['))
print('7 mapping scenarios passed. No plate creation or kit code.')
