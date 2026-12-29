"""소품 자세 원본(<계열>_stage<N>_poses.png, 1536x1024, 3x2, 투명, docs/ART_PROMPTS.md 24장)
→ assets/pets/<계열>/stage<N>_poses.png (384x64, 1x6: 킁킁 | 앞발 밀기 | 올라앉기 | 빼꼼 | 올려다보기 | 물장구).

pet_sheet12.py 다음에 돌린다(기본 시트 stage<N>.png 크기에 맞춤).
- 덩어리 찾기·작은 조각 버리기는 pet_sheet12.py와 같다(칸 경계를 넘는 귀도 잘리지 않음).
- 배율: 원본 칸 그림 넓이의 중앙값이 기본 시트 1~4칸(서 있는 칸) 그림 넓이의 중앙값과 같아지게
  (자세가 달라도 몸 크기가 같게). 64px를 넘는 칸만 그 칸을 더 줄인다.
- 발은 칸 바닥(기본 시트와 같은 여백), 가로 가운데는 기본 칸 그림 가운데.
색상 시트는 그다음 pet_skins.py가 같이 만든다.
사용: python tool/art/pet_poses.py <원본 폴더> assets/pets <미리보기 png> <계열...>
"""
import os
import sys

import numpy as np
from PIL import Image

import pet_sheet12 as base12

CELL = 64
POSES = 6


def opaque_box(im):
    return im.getchannel('A').point(lambda v: 255 if v >= 128 else 0).getbbox()


def make(src, dst, sp, st):
    sheet = Image.open(os.path.join(dst, sp, f'stage{st}.png')).convert('RGBA')
    stand = [sheet.crop((i * CELL, 0, (i + 1) * CELL, CELL)) for i in range(4)]
    base_area = np.median([(np.array(c)[:, :, 3] >= 128).sum() for c in stand])
    nb = opaque_box(stand[0])
    cx = (nb[0] + nb[2]) / 2
    pad = CELL - max(opaque_box(c)[3] for c in stand)
    base12.COLS, base12.ROWS = 3, 2
    cells = base12.split(os.path.join(src, f'{sp}_stage{st}_poses.png'))
    areas = [(img[:, :, 3] >= base12.ALPHA_ON).sum() for img, *_ in cells]
    k = (base_area / np.median(areas)) ** 0.5
    out = Image.new('RGBA', (CELL * POSES, CELL), (0, 0, 0, 0))
    notes = [n for *_, n in cells if n]
    for i, (img, box, _, _) in enumerate(cells):
        w, h = box[2] - box[0], box[3] - box[1]
        kk = min(k, (CELL - 2) / w, (CELL - 1 - pad) / h)
        if kk < k * 0.999:
            notes.append(f'칸{i + 1} {kk / k:.0%}')
        small = base12.shrink(img, box, kk)
        x = min(max(round(cx - small.width / 2), 1), CELL - 1 - small.width)
        canvas = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
        canvas.alpha_composite(small, (x, CELL - pad - small.height))
        out.paste(base12.binarize(canvas), (i * CELL, 0))
    out.save(os.path.join(dst, sp, f'stage{st}_poses.png'), optimize=True)
    print(f'{sp} {st}: 배율 {k:.3f}' + (' / ' + ', '.join(notes) if notes else ''))
    return sheet, out


def main():
    src, dst, pv = sys.argv[1:4]
    rows = [make(src, dst, sp, st) for sp in sys.argv[4:] for st in (1, 2, 3)]
    gap = 4
    W = CELL * 4 + gap + CELL * POSES
    canvas = Image.new('RGBA', (W, CELL * len(rows)), (238, 232, 222, 255))
    for r, (sheet, poses) in enumerate(rows):
        canvas.alpha_composite(sheet.crop((0, 0, CELL * 4, CELL)), (0, r * CELL))
        canvas.alpha_composite(poses, (CELL * 4 + gap, r * CELL))
    canvas.resize((W * 2, canvas.height * 2), Image.NEAREST).save(pv)


if __name__ == '__main__':
    main()
