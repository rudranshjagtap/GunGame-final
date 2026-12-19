import json,math
D=json.load(open('/home/user/gungame/Game/tools/layout_tool/data.json'))
L=json.load(open('layout.json'))['moves']
mv={m['name']:m for m in L}
ob=[]
for o in D['obs']:
    m=mv.get(o['name'],{'dx':0,'dy':0,'rot':0})
    ob.append(dict(n=o['name'],box=o['box'],c0=o['c'],x=o['c'][0]+m['dx'],y=o['c'][1]+m['dy'],r=m['rot'],moved=o['name'] in mv,adj=[0,0]))
def poly(o):
    a=math.radians(o['r']);c,s=math.cos(a),math.sin(a)
    return [(x*c-y*s+o['x'],x*s+y*c+o['y']) for x,y in o['box']]
def area(o):
    P=o['box'];return abs(sum(P[i][0]*P[i-1][1]-P[i-1][0]*P[i][1] for i in range(4)))/2
def sat(A,B):
    best=None
    for P in (A,B):
        for i in range(len(P)):
            ex,ey=P[(i+1)%len(P)][0]-P[i][0],P[(i+1)%len(P)][1]-P[i][1];l=math.hypot(ex,ey);nx,ny=-ey/l,ex/l
            pa=[x*nx+y*ny for x,y in A];pb=[x*nx+y*ny for x,y in B]
            o1=max(pa)-min(pb);o2=max(pb)-min(pa)
            if o1<=0 or o2<=0: return None
            d,sg=(o1,1) if o1<o2 else (o2,-1)
            if best is None or d<best[0]: best=(d,nx*sg,ny*sg)
    return best  # move B by +d*n to separate
def segd(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1];t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/(dx*dx+dy*dy or 1)))
    return math.hypot(p[0]-a[0]-t*dx,p[1]-a[1]-t*dy)
def pd(A,B): return min(segd(p,Q[i],Q[(i+1)%len(Q)]) for P,Q in((A,B),(B,A)) for p in P for i in range(len(Q)))
def report(tag):
    P=[poly(o) for o in ob];ov=[];gp=0
    for i in range(len(P)):
        for j in range(i+1,len(P)):
            if sat(P[i],P[j]): ov.append((ob[i]['n'],ob[j]['n']))
            elif pd(P[i],P[j])<46: gp+=1
    oob=[o['n'] for o,p in zip(ob,P) if any(x<0 or y<0 or x>1920 or y>1920 for x,y in p)]
    print(tag,'overlaps',ov,'gaps',gp,'out',oob);return ov,oob
report('before')
for it in range(200):
    P=[poly(o) for o in ob];changed=False
    for i in range(len(ob)):
        for j in range(i+1,len(ob)):
            s=sat(P[i],P[j])
            if not s: continue
            d,nx,ny=s;d+=6
            a,b=ob[i],ob[j]
            # move the one Rudra moved (or the smaller); never the untouched big one
            if a['moved'] and not b['moved']: k,sg=a,-1
            elif b['moved'] and not a['moved']: k,sg=b,1
            elif not a['moved'] and not b['moved']: continue
            else: k,sg=(a,-1) if area(a)<area(b) else (b,1)
            k['x']+=sg*nx*d;k['y']+=sg*ny*d;k['adj'][0]+=sg*nx*d;k['adj'][1]+=sg*ny*d;changed=True
            P=[poly(o) for o in ob]
    # keep inside the arena
    for o,p in zip(ob,P):
        xs=[x for x,y in p];ys=[y for x,y in p]
        for lo,hi,ax in((min(xs),max(xs),'x'),(min(ys),max(ys),'y')):
            sh=(4-lo) if lo<4 else (1916-hi) if hi>1916 else 0
            if sh: o[ax]+=sh;o['adj'][0 if ax=='x' else 1]+=sh;changed=True
    if not changed: break
print('iters',it)
report('after')
for o in ob:
    if abs(o['adj'][0])+abs(o['adj'][1])>0.1: print('nudged',o['n'],[round(v) for v in o['adj']])
out=[{'name':o['n'],'dx':round(o['x']-o['c0'][0],1),'dy':round(o['y']-o['c0'][1],1),'rot':o['r']} for o in ob if o['moved'] or abs(o['adj'][0])+abs(o['adj'][1])>0.1]
json.dump({'moves':out},open('layout_fixed.json','w'),indent=1)
