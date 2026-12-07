"""펫 원본(1536x1024, 3x2, 투명) → 앱 시트(384x64, 1x6).

순서: 칸 나누기 → 칸마다 큰 덩어리만 남기기(효과선 제거) → 6칸 공통 영역으로 자르기
→ 정사각형 맞춤(아래 기준) → 64x64 면적 평균 축소 → 투명도 이진화.
사용: python tool/art/pet_sheets.py <원본 폴더> assets/pets <미리보기 png> <계열...>
예: python tool/art/pet_sheets.py "D:/Project/01. 기획용/todopet_이미지/픽셀아트" assets/pets pv.png hamster penguin
그다음 pet_sad.py로 우울 칸(7번째)을 붙인다.
"""
import os
import sys
from collections import deque

import numpy as np
from PIL import Image

SRC, DST, PREVIEW = sys.argv[1:4]
SPECIES = sys.argv[4:]
CELL = 64
ALPHA_ON = 40  # 이 값 이상을 그림으로 본다


def components(mask):
    """4방향 연결 덩어리 목록 [(넓이, ys, xs)]."""
    h, w = mask.shape
    seen = np.zeros_like(mask, dtype=bool)
    out = []
    for y0, x0 in zip(*np.nonzero(mask)):
        if seen[y0, x0]:
            continue
        q = deque([(y0, x0)])
        seen[y0, x0] = True
        ys, xs = [], []
        while q:
            y, x = q.popleft()
            ys.append(y)
            xs.append(x)
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
        out.append((len(ys), np.array(ys), np.array(xs)))
    return sorted(out, key=lambda c: -c[0])


def clean_cell(cell):
    """가장 큰 덩어리와 그 테두리 상자 안에 완전히 들어가는 덩어리(땀방울 등)만 남긴다."""
    a = np.array(cell)
    mask = a[:, :, 3] >= ALPHA_ON
    comps = components(mask)
    _, ys, xs = comps[0]
    y0, y1, x0, x1 = ys.min(), ys.max(), xs.min(), xs.max()
    keep = np.zeros_like(mask)
    removed = 0
    for area, cy, cx in comps:
        inside = cy.min() >= y0 and cy.max() <= y1 and cx.min() >= x0 and cx.max() <= x1
        # 상자 아래쪽 20%에 있는 작은 조각은 바닥 효과선 잔여물로 본다(땀방울은 머리 쪽)
        low_bit = area < 400 and cy.mean() > y0 + (y1 - y0) * 0.8
        if area == comps[0][0] or (inside and not low_bit):
            keep[cy, cx] = True
        else:
            removed += area
    # 그림 둘레의 옅은 가장자리도 같이 남도록 1px 넓힌다
    grown = keep.copy()
    grown[1:, :] |= keep[:-1, :]
    grown[:-1, :] |= keep[1:, :]
    grown[:, 1:] |= keep[:, :-1]
    grown[:, :-1] |= keep[:, 1:]
    a[~grown] = 0
    return Image.fromarray(a), removed


def make(species, stage):
    path = os.path.join(SRC, f'{species}_stage{stage}.png')
    im = Image.open(path).convert('RGBA')
    w, h = im.size
    cw, ch = w // 3, h // 2
    cells, notes = [], []
    for i in range(6):
        r, c = divmod(i, 3)
        cell, removed = clean_cell(im.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch)))
        cells.append(cell)
        if removed:
            notes.append(f'칸{i + 1} 잔여물 {removed}px 제거')
    # 칸마다 발(그림 아래 끝)을 같은 높이로 맞춘다. 생성 그림은 윗줄·아랫줄 기준선이 달라서
    # 그대로 두면 아랫줄 칸(배고픔·걷기)에서 펫이 떠 보인다. 가로 위치는 그대로 둔다.
    def bbox(c):
        return c.getchannel('A').point(lambda v: 255 if v >= ALPHA_ON else 0).getbbox()

    foot = max(bbox(c)[3] for c in cells)
    moved = []
    for c in cells:
        dy = foot - bbox(c)[3]
        m = Image.new('RGBA', c.size, (0, 0, 0, 0))
        m.paste(c, (0, dy))
        moved.append(m)
    cells = moved
    # 6칸 공통 영역 (가로 위치 관계 유지)
    boxes = [bbox(c) for c in cells]
    x0 = min(b[0] for b in boxes)
    y0 = min(b[1] for b in boxes)
    x1 = max(b[2] for b in boxes)
    y1 = max(b[3] for b in boxes)
    side = max(x1 - x0, y1 - y0)
    side = int(side * 1.03) + 1  # 축소 뒤 외곽선이 칸 끝에 닿지 않게 약간 여유
    cx = (x0 + x1) // 2
    # 아래 기준: 발이 칸 바닥 근처에 오게
    bottom = y1 + 3  # 발이 칸 바닥에 닿게(앱이 그림자 위에 발을 올린다)
    crop = (cx - side // 2, bottom - side, cx - side // 2 + side, bottom)
    sheet = Image.new('RGBA', (CELL * 6, CELL), (0, 0, 0, 0))
    for i, cell in enumerate(cells):
        sq = cell.crop(crop)  # 범위 밖은 투명으로 채워진다
        small = sq.convert('RGBa').resize((CELL, CELL), Image.BOX).convert('RGBA')
        a = np.array(small)
        a[:, :, 3] = np.where(a[:, :, 3] >= 128, 255, 0)
        a[a[:, :, 3] == 0] = 0
        sheet.paste(Image.fromarray(a), (i * CELL, 0))
    out_dir = os.path.join(DST, species)
    os.makedirs(out_dir, exist_ok=True)
    sheet.save(os.path.join(out_dir, f'stage{stage}.png'), optimize=True)
    return sheet, f'{species} {stage}: 자르기 {side}px → 64px' + (' / ' + ', '.join(notes) if notes else '')


rows = []
for sp in SPECIES:
    for st in (1, 2, 3):
        sheet, msg = make(sp, st)
        print(msg)
        rows.append(sheet)

# 미리보기: 밝은 바탕에 4배 확대
pv = Image.new('RGBA', (CELL * 6, CELL * len(rows)), (238, 232, 222, 255))
for i, s in enumerate(rows):
    pv.alpha_composite(s, (0, i * CELL))
pv.resize((pv.width * 4, pv.height * 4), Image.NEAREST).save(PREVIEW)
