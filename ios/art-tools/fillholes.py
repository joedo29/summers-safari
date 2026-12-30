# fillholes.py name:seed ...  redoes a cutout and fills holes that don't reach the outside (pale ears on white)
import sys,os,subprocess
import numpy as np
from PIL import Image,ImageDraw,ImageChops,ImageFilter
I=os.path.expanduser('~/Claude/summers-safari/ios/'); F=os.path.expanduser('~/.cache/cartoon/full/')
for p in sys.argv[1:]:
    n,s=p.split(':'); src=f'{F}{n}_{s}.png'
    subprocess.run(['swift',I+'art-tools/cutout.swift',src,'/tmp/cut.png'],check=True,env={**os.environ,'DEVELOPER_DIR':'/Applications/Xcode.app/Contents/Developer'})
    c=Image.open('/tmp/cut.png').convert('RGBA'); o=Image.open(src).convert('RGB')
    # the tool crops, so find where the crop came from
    C=np.asarray(c).astype(int); O=np.asarray(o).astype(int); ys,xs=np.where(C[...,3]>250); k=np.random.default_rng(1).choice(len(ys),400,replace=False); ys,xs=ys[k],xs[k]
    e,dx,dy=min((np.abs(O[ys+dy,xs+dx]-C[ys,xs,:3]).mean(),dx,dy) for dx in range(o.width-c.width+1) for dy in range(o.height-c.height+1)); assert e<4,e
    o=o.crop((dx,dy,dx+c.width,dy+c.height))
    a=c.getchannel('A'); b=Image.new('L',(c.width+2,c.height+2),0); b.paste(a.point(lambda v:255 if v>128 else 0),(1,1))
    ImageDraw.floodfill(b,(0,0),128); hole=b.crop((1,1,c.width+1,c.height+1)).point(lambda v:255 if v!=128 else 0)
    a2=ImageChops.lighter(a,hole); print(n,sum(1 for x,y in zip(a.get_flattened_data(),a2.get_flattened_data()) if y-x>60),'pixels filled')
    r=o.convert('RGBA'); r.paste(c,(0,0),a); r.putalpha(a2)
    # keep the tool's own cleaned colors at the edge
    near=ImageChops.subtract(hole,a.point(lambda v:255 if v>128 else 0)).filter(ImageFilter.MedianFilter(3)).filter(ImageFilter.MaxFilter(13)); a2=ImageChops.lighter(a2,ImageChops.darker(near,hole))
    edge=Image.composite(c,r,a.point(lambda v:255 if v>0 else 0)); edge.paste(o,(0,0),near); edge.putalpha(a2)
    i=edge.crop(a2.getbbox()); k=420/max(i.size); i.resize((round(i.width*k),round(i.height*k)),Image.LANCZOS).save(f'{I}Cutouts/{n}.webp',quality=88,method=6)
