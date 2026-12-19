import json,sys,os
sys.path.insert(0,'/tmp/work');sys.path.insert(0,'/home/user/gungame/Game/tools')
from groups import groups
from blocky import box, hull
from PIL import Image,ImageDraw,ImageFilter
T='/tmp/tool';os.makedirs(T+'/sprites',exist_ok=True)
g=groups(json.load(open('/tmp/hulls_cars.json')))
props=Image.open('props.png').convert('RGBA');assert props.size==(1920,1920),props.size
Image.open('bg.png').convert('RGB').save(T+'/bg.jpg',quality=86)
obs=[]
for i,(k,v) in enumerate(g.items()):
    pts=[((x+30)*32,(30-y)*32) for o in v for x,y in o['hull']]
    h=hull(pts);b=box(pts)
    cxp=sum(p[0] for p in b)/4;cyp=sum(p[1] for p in b)/4
    m=Image.new('L',props.size,0);ImageDraw.Draw(m).polygon(h,fill=255)
    m=m.filter(ImageFilter.MaxFilter(13))
    bb=m.getbbox()
    a=props.crop(bb);mm=m.crop(bb)
    al=Image.composite(a.getchannel('A'),Image.new('L',a.size,0),mm);a.putalpha(al)
    a.save(f'{T}/sprites/{i}.png',optimize=True)
    obs.append({'name':k,'c':[round(cxp,1),round(cyp,1)],'box':[[round(x-cxp,1),round(y-cyp,1)] for x,y in b],'off':[round(bb[0]-cxp,1),round(bb[1]-cyp,1)]})
# portal zones: middle 1/3 of each edge, 110 px deep
z=[[640,0,640,110],[640,1810,640,110],[0,640,110,640],[1810,640,110,640]]
json.dump({'obs':obs,'zones':z},open(T+'/data.json','w'))
print(len(obs))
