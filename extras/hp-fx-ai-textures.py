# Converts AI-generated VFX sprites (white on black) into 64x64 IA16 (intensity, alpha) textures.
import sys, numpy as np
from PIL import Image, ImageFilter
D=64
SRC=sys.argv[1]; OUT=sys.argv[2]
def load(name):
    im=Image.open(f'{SRC}/{name}.png').convert('RGB')
    a=np.asarray(im).astype(np.float32)/255
    L=a.max(axis=2)*0.5+ (a@[0.2126,0.7152,0.0722])*0.5   # keep colored glows bright
    bg=np.percentile(L,20); L=np.clip((L-bg-0.02)/(1-bg-0.02),0,1)
    return L
def frame(L, margin=0.10, keep_center=False):
    ys,xs=np.where(L>0.04)
    y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max()
    cy,cx=(y0+y1)/2,(x0+x1)/2
    half=max(y1-y0,x1-x0)/2*(1+margin*2)+2
    im=Image.fromarray((L*255).astype(np.uint8))
    box=(int(cx-half),int(cy-half),int(cx+half),int(cy+half))
    return np.asarray(im.crop(box).resize((D*4,D*4),Image.LANCZOS)).astype(np.float32)/255
def down(x): return np.asarray(Image.fromarray((np.clip(x,0,1)*255).astype(np.uint8)).resize((D,D),Image.LANCZOS)).astype(np.float32)/255
def window(a):
    y,x=np.mgrid[0:D,0:D]; u=(x+0.5)/D*2-1; v=(y+0.5)/D*2-1; d2=u*u+v*v
    return a*np.clip((1.08-d2)/0.25,0,1).clip(0,1) if False else a*np.clip(1-np.maximum(np.abs(u),np.abs(v))**8,0,1)
def ss(e0,e1,x): t=np.clip((x-e0)/(e1-e0),0,1); return t*t*(3-2*t)
out={}
def light(name, margin, core):
    L=frame(load(name),margin); a=down(L); i=down(ss(core,1.0,L))
    out[name]=(i,window(a))
light('glow',0.05,0.88)
light('star',0.06,0.62)
light('slash',0.08,0.55)
light('ring',0.08,0.6)
light('spark',0.04,0.6)
# solid shapes: alpha = coverage, intensity = shading inside
def solid(name, margin, blur=0):
    L=frame(load(name),margin)
    img=Image.fromarray((L*255).astype(np.uint8))
    if blur: img=img.filter(ImageFilter.GaussianBlur(blur))
    L=np.asarray(img).astype(np.float32)/255
    a=ss(0.04,0.22,L); i=np.clip(L/np.maximum(L.max(),1e-3),0,1)
    i=0.35+0.65*i
    out[name]=(down(i),window(down(a)))
solid('leaf',0.06)
out['dust']=None
L=frame(load('dust_balls'),0.18)
img=Image.fromarray((L*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9))
L=np.asarray(img).astype(np.float32)/255; L=L/L.max()
out['dust']=(down(0.5+0.5*ss(0.2,1,L)), window(down(ss(0.08,0.55,L))*0.9))
np.savez(OUT, **{k:np.stack(v) for k,v in out.items()})
# preview sheet with flesh-hit colors
prim=np.array([255,232,196]); env=np.array([255,38,12]); bg=np.array([28,34,40])
cols={'leaf':([170,210,90],[60,110,30]),'dust':([205,190,165],[110,95,75])}
names=['glow','spark','ring','dust','leaf','star','slash']
sheet=Image.new('RGB',(len(names)*256,256))
for k,n in enumerate(names):
    i,a=out[n]; p,e=cols.get(n,(prim,env)); p=np.array(p);e=np.array(e)
    c=e+(p-e)*i[...,None]; img=bg*(1-a[...,None])+c*a[...,None]
    sheet.paste(Image.fromarray(img.astype(np.uint8)).resize((256,256),Image.BILINEAR),(k*256,0))
sheet.save(OUT.replace('.npz','_sheet.png'))
