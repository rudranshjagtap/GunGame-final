# Shared: map Blender top-level objects to wall groups (same rules as walls.py)
import re, json
from collections import defaultdict
SKIPTOK={'Ring0','Ring1','Fire','Lid','Cap','Stripe','Plank','RubbleGrp'}
def key(n):
    m=re.match(r'^(.*?)(\.\d+)?$',n);stem,suf=m.group(1),m.group(2) or ''
    toks=stem.split('_')
    while toks and (toks[-1] in SKIPTOK or (toks[0]=='Bags' and toks[-1].isdigit() and len(toks)>2)): toks.pop()
    return '_'.join(toks)+suf
def groups(hulls):
    g=defaultdict(list)
    for o in hulls['objs']:
        n=o['name']
        if n.startswith('Lamp') or n.startswith('Rubble'): continue
        if o['h']<0.4: continue
        g[key(n)].append(o)
    return dict(sorted(g.items()))
