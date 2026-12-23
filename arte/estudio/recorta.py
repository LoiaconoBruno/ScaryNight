# python3 recorta.py nombre...  → une X.k.png (color) y X.w.png (máscara) en X.png con transparencia
import sys, os, glob
import numpy as np
from PIL import Image
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'web/')
ns=sys.argv[1:] or sorted(os.path.basename(f)[:-6] for f in glob.glob(D+'*.k.png'))
for n in ns:
    k=Image.open(D+n+'.k.png').convert('RGB'); w=np.asarray(Image.open(D+n+'.w.png').convert('L')).astype(np.float32)
    a=np.clip((w/w.max()-.03)/.94,0,1); im=k.convert('RGBA'); im.putalpha(Image.fromarray((a*255).round().astype(np.uint8))); im.save(D+n+'.png')
    print(n, 'solido %.1f%%'%((a>.99).mean()*100), 'borde %.2f%%'%(((a>.02)&(a<.98)).mean()*100))
