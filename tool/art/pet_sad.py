"""우울 칸 원본(<species>_stage<N>_sad.png) → 펫 시트 7번째 칸 (docs/ART_PROMPTS.md 2-1장).

앱 시트(6칸 384x64, pet_sheets.py 결과)의 기본 칸과 같은 크기로 보이도록
그림 넓이(가로x세로)를 기본 칸에 맞추고, 발을 칸 바닥에, 가로 가운데를 기본 칸에 맞춘다.
시트가 이미 7칸이면 7번째 칸만 바꾼다.
사용: python tool/art/pet_sad.py <원본 폴더> assets/pets <미리보기 png> <계열...>
"""
import math
import os
import sys

import numpy as np
from PIL import Image

SRC, DST, PV = sys.argv[1:4]
SPECIES = sys.argv[4:]
CELL = 64


def bbox(im, on=40):
    return im.getchannel('A').point(lambda v: 255 if v >= on else 0).getbbox()


rows = []
for sp in SPECIES:
    for st in (1, 2, 3):
        path = os.path.join(DST, sp, f'stage{st}.png')
        sheet = Image.open(path).convert('RGBA')
        base = sheet.crop((0, 0, CELL * 6, CELL))
        neu = base.crop((0, 0, CELL, CELL))
        nx0, ny0, nx1, ny1 = bbox(neu, 128)
        sad = Image.open(os.path.join(SRC, f'{sp}_stage{st}_sad.png')).convert('RGBA')
        sad = sad.crop(bbox(sad))
        k = math.sqrt((nx1 - nx0) * (ny1 - ny0) / (sad.width * sad.height))
        w, h = max(1, round(sad.width * k)), max(1, round(sad.height * k))
        small = sad.convert('RGBa').resize((w, h), Image.BOX).convert('RGBA')
        cell = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
        cx = (nx0 + nx1) // 2
        x = min(max(cx - w // 2, 0), CELL - w) if w <= CELL else (CELL - w) // 2
        cell.alpha_composite(small, (x, CELL - h)) if w <= CELL and h <= CELL else cell.paste(small, (x, CELL - h), small)
        a = np.array(cell)
        a[:, :, 3] = np.where(a[:, :, 3] >= 128, 255, 0)
        a[a[:, :, 3] == 0] = 0
        out = Image.new('RGBA', (CELL * 7, CELL), (0, 0, 0, 0))
        out.paste(base, (0, 0))
        out.paste(Image.fromarray(a), (CELL * 6, 0))
        out.save(path, optimize=True)
        rows.append(out)
        print(sp, st, f'배율 {k:.3f}, 크기 {w}x{h}')

pv = Image.new('RGBA', (CELL * 7, CELL * len(rows)), (238, 232, 222, 255))
for i, r in enumerate(rows):
    pv.alpha_composite(r, (0, i * CELL))
pv.resize((pv.width * 3, pv.height * 3), Image.NEAREST).save(PV)
