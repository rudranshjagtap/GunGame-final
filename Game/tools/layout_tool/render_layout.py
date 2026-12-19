# Renders for the layout tool: bg.png (everything except movable obstacles)
# and props.png (movable obstacles only, transparent). Top-down, 1920 px.
import bpy, sys, json
sys.path.insert(0,'/tmp/work'); from groups import groups
which=sys.argv[sys.argv.index('--')+1]
bpy.ops.wm.open_mainfile(filepath='/home/user/gungame/Design/Alley Arena/alley_arena_cars.blend')
sc=bpy.context.scene; r=sc.render
r.resolution_percentage=40; r.image_settings.file_format='PNG'; r.image_settings.color_mode='RGBA'
g=groups(json.load(open('/tmp/hulls_cars.json')))
from groups import key
mov=set(o.name for o in sc.objects if o.parent is None and key(o.name) in g and not o.name.startswith(('Lamp','Rubble')))
def tree(o):
    yield o
    for c in o.children: yield from tree(c)
vl=bpy.context.view_layer
def lc(name, layer=vl.layer_collection):
    if layer.name==name: return layer
    for c in layer.children:
        x=lc(name,c)
        if x: return x
lc('Car_Headlights').exclude=True
lc('Cars_Broken').exclude=True
for o in sc.objects:
    if o.parent is not None or o.type=='LIGHT' or o.type=='CAMERA': continue
    if o.name.endswith('_Broken'): continue
    hide = (o.name in mov) if which=='bg' else (o.name not in mov)
    if hide:
        for d in tree(o): d.hide_render=True
if which=='props':
    r.film_transparent=True
    for n in ('Arena_Ground','Arena_Lines'): lc(n).holdout=True
r.filepath='/tmp/work/%s.png'%which
bpy.ops.render.render(write_still=True)
