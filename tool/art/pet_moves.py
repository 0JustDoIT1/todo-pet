"""행동 패턴 모션 칸 원본(<species>_stage<N>_moves.png, 1536x1024, 2x2, 투명)
→ 앱 시트 assets/pets/<species>/stage<N>_moves.png (256x64, 1x4: 잠 | 기지개 | 점프 | 고유 칸).
docs/ART_PROMPTS.md 12장.

크기는 그 펫 기본 시트(pet_sheets.py 결과)에 맞춘다. 시트마다 배율 하나를 정해 4칸에 똑같이 쓴다.
- 1단계(엎드린 찐빵): 잠 칸 너비 = 기본 칸 너비
- 2·3단계: 점프 칸 높이 = 기쁨 칸 높이 (펭귄은 점프가 앉은 자세라 기지개 칸 높이 = 기쁨 칸 높이)
누운 자세처럼 그 배율로 64px를 넘는 칸만 칸 안에 들어가게 더 줄인다.
발은 칸 바닥, 가로 가운데는 기본 칸 그림 가운데에 맞춘다(넘치면 칸 안으로 민다).
색상 시트는 그다음 pet_skins.py가 같이 만든다.
사용: python tool/art/pet_moves.py <원본 폴더> assets/pets <미리보기 png> <계열...>
"""
import os
import sys

import numpy as np
from PIL import Image

SRC, DST, PV = sys.argv[1:4]
SPECIES = sys.argv[4:]
CELL = 64
SLEEP, STRETCH, JUMP, SPECIAL = range(4)


def bbox(im, on=40):
    return im.getchannel('A').point(lambda v: 255 if v >= on else 0).getbbox()


def make(sp, st):
    base = Image.open(os.path.join(DST, sp, f'stage{st}.png')).convert('RGBA')
    neu = bbox(base.crop((0, 0, CELL, CELL)), 128)
    hap = bbox(base.crop((CELL * 2, 0, CELL * 3, CELL)), 128)
    src = Image.open(os.path.join(SRC, f'{sp}_stage{st}_moves.png')).convert('RGBA')
    cw, ch = src.width // 2, src.height // 2
    cells = []
    for i in range(4):
        r, c = divmod(i, 2)
        cell = src.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
        cells.append(cell.crop(bbox(cell)))
    if st == 1:
        k = (neu[2] - neu[0]) / cells[SLEEP].width
    elif sp == 'penguin':
        k = (hap[3] - hap[1]) / cells[STRETCH].height
    else:
        k = (hap[3] - hap[1]) / cells[JUMP].height
    cx = (neu[0] + neu[2]) / 2
    sheet = Image.new('RGBA', (CELL * 4, CELL), (0, 0, 0, 0))
    notes = []
    for i, cell in enumerate(cells):
        kk = min(k, (CELL - 2) / cell.width, (CELL - 1) / cell.height)
        if kk < k:
            notes.append(f'칸{i + 1} {kk / k:.0%}')
        w, h = max(1, round(cell.width * kk)), max(1, round(cell.height * kk))
        small = cell.convert('RGBa').resize((w, h), Image.BOX).convert('RGBA')
        x = min(max(round(cx - w / 2), 1), CELL - 1 - w)
        out = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
        out.alpha_composite(small, (x, CELL - h))
        a = np.array(out)
        a[:, :, 3] = np.where(a[:, :, 3] >= 128, 255, 0)
        a[a[:, :, 3] == 0] = 0
        sheet.paste(Image.fromarray(a), (i * CELL, 0))
    sheet.save(os.path.join(DST, sp, f'stage{st}_moves.png'), optimize=True)
    print(sp, st, f'배율 {k:.3f}' + (' / 더 줄임 ' + ', '.join(notes) if notes else ''))
    # 미리보기 줄: 기본 칸 | 기쁨 칸 | 모션 4칸
    row = Image.new('RGBA', (CELL * 6, CELL), (0, 0, 0, 0))
    row.paste(base.crop((0, 0, CELL, CELL)), (0, 0))
    row.paste(base.crop((CELL * 2, 0, CELL * 3, CELL)), (CELL, 0))
    row.paste(sheet, (CELL * 2, 0))
    return row


rows = [make(sp, st) for sp in SPECIES for st in (1, 2, 3)]
pv = Image.new('RGBA', (CELL * 6, CELL * len(rows)), (238, 232, 222, 255))
for i, r in enumerate(rows):
    pv.alpha_composite(r, (0, i * CELL))
pv.resize((pv.width * 3, pv.height * 3), Image.NEAREST).save(PV)
