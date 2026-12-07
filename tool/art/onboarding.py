"""시작·펫 고르기 그림 원본 → 앱 에셋 (docs/ART_PROMPTS.md 9장).

배경(1024x1536, 가운데는 빈 종이): 256x384로 줄인 뒤 위·아래 장식 띠를 따로 저장한다.
 앱은 종이색으로 화면을 채우고 위 띠는 위에, 아래 띠는 아래에 화면 폭에 맞춰 붙인다
 (화면 비율이 달라도 모서리 장식이 잘리지 않음). 장식이 있는 줄까지만 자른다.
장면(투명): 그림 영역으로 잘라 가로 384에 맞춰 줄이고 투명도 이진화.
첫 할일 그림: 64x64 (먹이 아이콘과 같은 방식).
사용: python tool/art/onboarding.py <원본 폴더> <assets 폴더> <미리보기 폴더>
"""
import os
import sys

import numpy as np
from PIL import Image

SRC, DST, PV = sys.argv[1:4]
os.makedirs(os.path.join(DST, 'onboarding'), exist_ok=True)


def binarize(im):
    a = np.array(im)
    a[:, :, 3] = np.where(a[:, :, 3] >= 128, 255, 0)
    a[a[:, :, 3] == 0] = 0
    return Image.fromarray(a)


def paper_color(arr):
    h, w, _ = arr.shape
    mid = arr[h // 3: h * 2 // 3, w // 4: w * 3 // 4].reshape(-1, 3)
    return tuple(int(v) for v in np.median(mid, axis=0))


report = []
for name, out in (('bg_onboarding_intro', 'bg_intro'), ('bg_onboarding_pick', 'bg_pick')):
    im = Image.open(os.path.join(SRC, name + '.png')).convert('RGB').resize((256, 384), Image.BOX)
    arr = np.array(im).astype(int)
    paper = paper_color(arr)
    # 종이색과 확연히 다른 픽셀이 있는 줄 = 장식
    diff = np.abs(arr - np.array(paper)).sum(axis=2) > 40
    rows = np.nonzero(diff.any(axis=1))[0]
    top_rows = rows[rows < 192]
    bottom_rows = rows[rows >= 192]
    top_end = int(top_rows.max()) + 2 if len(top_rows) else 0
    bottom_start = int(bottom_rows.min()) - 2 if len(bottom_rows) else 384
    # 띠 안의 종이색 부분은 투명으로 (가운데 종이와 이어지게)
    rgba = im.convert('RGBA')
    a = np.array(rgba)
    a[~diff] = (0, 0, 0, 0)
    band = Image.fromarray(a)
    band.crop((0, 0, 256, top_end)).save(os.path.join(DST, 'onboarding', out + '_top.png'), optimize=True)
    band.crop((0, bottom_start, 256, 384)).save(os.path.join(DST, 'onboarding', out + '_bottom.png'), optimize=True)
    report.append(f'{out}: 종이색 #{paper[0]:02X}{paper[1]:02X}{paper[2]:02X}, 위 띠 0~{top_end}, 아래 띠 {bottom_start}~384')

scene = Image.open(os.path.join(SRC, 'scene_intro.png')).convert('RGBA')
bb = scene.getchannel('A').point(lambda v: 255 if v >= 40 else 0).getbbox()
scene = scene.crop(bb)
h = round(scene.height * 384 / scene.width)
small = binarize(scene.convert('RGBa').resize((384, h), Image.BOX).convert('RGBA'))
small.save(os.path.join(DST, 'onboarding', 'scene_intro.png'), optimize=True)
report.append(f'scene_intro: 384x{h}')

todo = Image.open(os.path.join(SRC, 'item_first_todo.png')).convert('RGBA')
bb = todo.getchannel('A').point(lambda v: 255 if v >= 40 else 0).getbbox()
todo = todo.crop(bb)
side = int(max(todo.size) * 1.08)
sq = Image.new('RGBA', (side, side), (0, 0, 0, 0))
sq.paste(todo, ((side - todo.width) // 2, (side - todo.height) // 2))
icon = binarize(sq.convert('RGBa').resize((64, 64), Image.BOX).convert('RGBA'))
icon.save(os.path.join(DST, 'items', 'first_todo.png'), optimize=True)

pv = Image.new('RGBA', (384 + 64 + 20, max(h, 64)), (200, 230, 200, 255))
pv.alpha_composite(small, (0, 0))
pv.alpha_composite(icon, (404, 0))
pv.resize((pv.width * 3, pv.height * 3), Image.NEAREST).save(os.path.join(PV, 'pv_onb.png'))
for r in report:
    print(r)
