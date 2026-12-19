import json,re,sys,math
sys.path.insert(0,'/home/user/gungame/Game/tools');sys.path.insert(0,'/home/user/gungame/Game/tools/layout_tool')
from groups import groups
from blocky import box
G='/home/user/gungame/Game/data/alley_map.gd'
src=open(G).read()
H=json.load(open('/tmp/hulls_new.json'))
g=groups(H)
names=re.findall(r'^\t# (\S+)',src[src.index('const WALLS'):src.index('const HEIGHTS')],re.M)
assert list(g)==names[:len(g)],'order'
px=lambda x,y:((x+30)*32,(30-y)*32)
walls=[(k,box([px(x,y) for o in v for x,y in o['hull']])) for k,v in g.items()]
poles=[o for o in H['objs'] if o['name'].startswith('Lamp') and o['name'].split('.')[0].endswith('_Pole')]
for o in sorted(poles,key=lambda o:o['name']): walls.append((o['name'],box([px(x,y) for x,y in o['hull']])))
# heights
hb=src[src.index('const HEIGHTS'):];hb=hb[hb.index('[')+1:hb.index(']')]
heights=[float(x) for x in re.findall(r'[\d.]+',hb)][:len(g)]+[round(o['h'],2) for o in sorted(poles,key=lambda o:o['name'])]
# spawns (same rule as walls.py)
def segd(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1];t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy or 1)));return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy)
def inside(p,P):
    c=False
    for i in range(len(P)):
        (x1,y1),(x2,y2)=P[i],P[(i+1)%len(P)]
        if (y1>p[1])!=(y2>p[1]) and p[0]<(x2-x1)*(p[1]-y1)/(y2-y1)+x1: c=not c
    return c
def clear(p):
    b=1e9
    for k,P in walls:
        if inside(p,P): return 0
        for i in range(len(P)): b=min(b,segd(p,P[i],P[(i+1)%len(P)]))
    return b
cands=[(x,y) for x in range(160,1761,40) for y in range(160,1761,40) if clear((x,y))>=90]
sp=[min(cands,key=lambda p:math.hypot(p[0]-960,p[1]-960))]
while len(sp)<11: sp.append(max(cands,key=lambda p:min(math.hypot(p[0]-q[0],p[1]-q[1]) for q in sp)))
# cars
cj={c['name']:c for c in json.load(open('/tmp/cars.json'))}
lay={m['name']:m for m in json.load(open('/tmp/work/layout_fixed.json'))['moves']}
cars=[]
for m in re.finditer(r'\{"name": "([^"]+)", "broken_at": Vector2\(([-\d.]+), ([-\d.]+)\), "wall": (\d+).*\}',src):
    n=m.group(1);c=cj[n];l=lay.get(n,{'dx':0,'dy':0})
    cars.append('\t{"name": "%s", "broken_at": Vector2(%.1f, %.1f), "wall": %s, "dir": Vector2(%.3f, %.3f), "lights": [%s]},'%(n,float(m.group(2))+l['dx'],float(m.group(3))+l['dy'],m.group(4),c['dir'][0]/math.hypot(*c['dir']),c['dir'][1]/math.hypot(*c['dir']),', '.join('Vector2(%.1f, %.1f)'%tuple(p) for p in c['lights'])))
L=src[:src.index('const WALLS')]+'const WALLS := [\n'
for k,P in walls: L+='\t# %s\n\t[%s],\n'%(k,', '.join('Vector2(%.1f, %.1f)'%p for p in P))
L+=']\n\n# Height of each wall in metres (from the .blend), for the 2.5D shadows.\nconst HEIGHTS := [\n'
for i in range(0,len(heights),10): L+='\t'+', '.join('%.2f'%h for h in heights[i:i+10])+',\n'
L+=']\n\n\n# Spawn points: open spots at least 90 px from any wall, spread across the map.\nconst SPAWNS := [\n'+''.join('\tVector2(%d, %d),\n'%p for p in sp)+']\n'
tail=src[src.index('# Parked cars'):src.index('const CARS')]
L+='\n'+tail+'const CARS := [\n'+'\n'.join(cars)+'\n]\n'
open(G,'w').write(L)
print(len(walls),'walls',len(heights),'heights',len(sp),'spawns',len(cars),'cars')
