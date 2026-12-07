"""스플래시 그림 원본 → 앱 에셋 (docs/ART_PROMPTS.md 9-5·9-6). onboarding.py와 같은 방식.
사용: python tool/art/splash.py <원본 폴더> <assets 폴더>
"""
import os
import sys

import numpy as np
from PIL import Image

SRC, DST = sys.argv[1:3]
out_dir = os.path.join(DST, 'onboarding')

im = Image.open(os.path.join(SRC, 'bg_splash.png')).convert('RGB').resize((256, 384), Image.BOX)
arr = np.array(im).astype(int)
h, w, _ = arr.shape
paper = tuple(int(v) for v in np.median(arr[h // 3: h * 2 // 3, w // 4: w * 3 // 4].reshape(-1, 3), axis=0))
diff = np.abs(arr - np.array(paper)).sum(axis=2) > 40
rows = np.nonzero(diff.any(axis=1))[0]
top_end = int(rows[rows < 192].max()) + 2
bottom_start = int(rows[rows >= 192].min()) - 2
a = np.array(im.convert('RGBA'))
a[~diff] = (0, 0, 0, 0)
band = Image.fromarray(a)
band.crop((0, 0, 256, top_end)).save(os.path.join(out_dir, 'bg_splash_top.png'), optimize=True)
band.crop((0, bottom_start, 256, 384)).save(os.path.join(out_dir, 'bg_splash_bottom.png'), optimize=True)
print(f'bg_splash: paper #{paper[0]:02X}{paper[1]:02X}{paper[2]:02X}, top 0~{top_end}, bottom {bottom_start}~384')

g = Image.open(os.path.join(SRC, 'splash_grass.png')).convert('RGBA')
g = g.crop(g.getchannel('A').point(lambda v: 255 if v >= 40 else 0).getbbox())
gh = round(g.height * 384 / g.width)
small = np.array(g.convert('RGBa').resize((384, gh), Image.BOX).convert('RGBA'))
small[:, :, 3] = np.where(small[:, :, 3] >= 128, 255, 0)
small[small[:, :, 3] == 0] = 0
Image.fromarray(small).save(os.path.join(out_dir, 'splash_grass.png'), optimize=True)
print(f'splash_grass: 384x{gh}')
