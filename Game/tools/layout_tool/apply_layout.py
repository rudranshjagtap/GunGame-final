# Apply a layout from the layout tool (layout.json) to an arena .blend.
# blender -b file.blend -P apply_layout.py -- layout.json data.json out.blend
# (or python with bpy). Every top-level object of a group moves with it:
# meshes, caps, stripes, lights, the wrecked twin of a car and its headlight beams.
import bpy, sys, json, re, math
from mathutils import Matrix, Vector
a = sys.argv[sys.argv.index('--')+1:]
src, lay, data, dst = a if len(a) == 4 else (None, *a)
if src: bpy.ops.wm.open_mainfile(filepath=src)
moves = json.load(open(lay)); moves = moves['moves'] if isinstance(moves, dict) else moves
centres = {o['name']: o['c'] for o in json.load(open(data))['obs']}
S = 32.0  # world px per Blender unit, map centre at 0,0

def split(n):
    m = re.match(r'^(.*?)(\.\d+)?$', n); return m.group(1), m.group(2) or ''

def members(group):
    stem, suf = split(group)
    out = []
    for o in bpy.data.objects:
        if o.parent is not None or o.type == 'CAMERA': continue
        n = o.name
        for tail in ('_Broken', '_Beam'):
            if n.endswith(tail): n = n[:-len(tail)]
        s, f = split(n)
        if f == suf and (s == stem or s.startswith(stem + '_')):
            out.append(o)
    return out

done = 0
for m in moves:
    c = centres[m['name']]
    cb = Vector(((c[0]/S) - 30, 30 - (c[1]/S), 0))
    d = Vector((m.get('dx', 0)/S, -m.get('dy', 0)/S, 0))
    T = Matrix.Translation(cb + d) @ Matrix.Rotation(math.radians(-m.get('rot', 0)), 4, 'Z') @ Matrix.Translation(-cb)
    objs = members(m['name'])
    for o in objs: o.matrix_world = T @ o.matrix_world
    print(m['name'], '->', [o.name for o in objs]); done += 1
bpy.ops.wm.save_as_mainfile(filepath=dst)
print('moved', done, 'groups')
