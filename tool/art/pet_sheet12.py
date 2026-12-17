"""펫 12칸 원본(<계열>_stage<N>_all.png, 1536x1024, 4x3, 투명, docs/ART_PROMPTS.md 14장)
→ 앱 시트 두 장.
- assets/pets/<계열>/stage<N>.png        512x64, 1x8: 기본 | 눈 감음 | 기쁨 | 배고픔 | 걷기1 | 걷기2 | 우울 | 먹기
- assets/pets/<계열>/stage<N>_moves.png  256x64, 1x4: 잠 | 기지개 | 점프 | 고유

원본 칸 순서(4x3): 1줄 기본·눈 감음·기쁨·배고픔 / 2줄 걷기1·걷기2·우울·먹기 / 3줄 잠·기지개·점프·고유.

순서
1. 그림 덩어리(8방향 연결)를 찾아 무게중심이 있는 칸에 넣는다. 생성 그림은 칸 경계를 몇 픽셀
   넘기도 해서 고정 격자로 자르면 잘린다.
2. 칸마다 가장 큰 덩어리 + 그 상자 안의 덩어리 + 큰 덩어리(애착 물건 등, 1,500px 이상)만 남긴다.
   작은 바깥 조각(반짝이·먼지)은 버린다.
3. 시트 하나에 배율 하나: 1~8칸(서 있는 칸)의 발을 맞춘 공통 영역이 64px에 들어가게. 9~12칸도
   같은 배율, 누운 자세처럼 넘치는 칸만 그 칸을 더 줄인다.
4. 발은 칸 바닥, 가로 위치는 공통 영역 기준(걷기 칸이 옆으로 튀지 않게), 면적 평균 축소 → 투명도 이진화.
색상 시트는 그다음 pet_skins.py로 만든다.

사용: python tool/art/pet_sheet12.py <원본 폴더> assets/pets <미리보기 png> <계열...> [--alpha 계열:단계:값,...]
배경에 옅은 얼룩(반투명)이 깔려 나온 원본은 --alpha로 그 시트만 그림으로 볼 투명도 기준을 올린다
(예: 도치 2단계 --alpha hedgehog:2:200).
예: python tool/art/pet_sheet12.py "D:/Project/01. 기획용/todopet_이미지/픽셀아트/캐릭터_A안" assets/pets pv.png cat chick
"""
import os
import sys
from collections import deque

import numpy as np
from PIL import Image

CELL = 64
ALPHA_ON = 40
KEEP_BIG = 1500  # 이 넓이 이상 덩어리는 상자 밖이어도 남긴다(털실 공·사과 등)
BASE_CELLS = 8  # 1~8칸 → 기본 시트
COLS, ROWS = 4, 3


def label(mask):
    """8방향 연결 덩어리 번호 배열과 개수."""
    h, w = mask.shape
    lab = np.zeros((h, w), np.int32)
    n = 0
    for y0, x0 in zip(*np.nonzero(mask)):
        if lab[y0, x0]:
            continue
        n += 1
        q = deque([(y0, x0)])
        lab[y0, x0] = n
        while q:
            y, x = q.popleft()
            for ny in (y - 1, y, y + 1):
                for nx in (x - 1, x, x + 1):
                    if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not lab[ny, nx]:
                        lab[ny, nx] = n
                        q.append((ny, nx))
    return lab, n


def split(path, alpha_on=ALPHA_ON):
    """칸마다 (그림 RGBA 배열 전체 크기, 상자 x0,y0,x1,y1(전체 좌표), 칸 원점, 메모)."""
    a = np.array(Image.open(path).convert('RGBA'))
    h, w = a.shape[:2]
    cw, ch = w / COLS, h / ROWS
    if alpha_on > ALPHA_ON:
        a[a[:, :, 3] < alpha_on] = 0  # 옅은 얼룩은 지운다
    lab, n = label(a[:, :, 3] >= alpha_on)
    ys, xs = np.nonzero(lab)
    ls = lab[ys, xs]
    area = np.bincount(ls, minlength=n + 1)
    sy = np.bincount(ls, ys, minlength=n + 1)
    sx = np.bincount(ls, xs, minlength=n + 1)
    owner = {}
    for i in range(1, n + 1):
        cy, cx = sy[i] / area[i], sx[i] / area[i]
        c = min(int(cy // ch), ROWS - 1) * COLS + min(int(cx // cw), COLS - 1)
        owner.setdefault(c, []).append(i)
    cells = []
    for c in range(COLS * ROWS):
        ids = sorted(owner.get(c, []), key=lambda i: -area[i])
        if not ids:
            raise SystemExit(f'{path}: {c + 1}번 칸이 비었다')
        main = lab == ids[0]
        my, mx = np.nonzero(main)
        y0, y1, x0, x1 = my.min(), my.max(), mx.min(), mx.max()
        keep = main.copy()
        dropped = 0
        for i in ids[1:]:
            m = lab == i
            cy_, cx_ = np.nonzero(m)
            inside = cy_.min() >= y0 and cy_.max() <= y1 and cx_.min() >= x0 and cx_.max() <= x1
            if inside or area[i] >= KEEP_BIG:
                keep |= m
            else:
                dropped += area[i]
        # 그림 둘레의 옅은 가장자리도 같이 남도록 1px 넓힌다
        grown = keep.copy()
        grown[1:, :] |= keep[:-1, :]
        grown[:-1, :] |= keep[1:, :]
        grown[:, 1:] |= keep[:, :-1]
        grown[:, :-1] |= keep[:, 1:]
        img = a.copy()
        img[~grown] = 0
        ky, kx = np.nonzero(keep)
        box = (kx.min(), ky.min(), kx.max() + 1, ky.max() + 1)
        origin = ((c % COLS) * cw, (c // COLS) * ch)
        cells.append((img, box, origin, f'칸{c + 1} 조각 {dropped}px 버림' if dropped else ''))
    return cells


def shrink(cell_img, box, k):
    """상자 부분을 k배로 줄인 RGBA 이미지."""
    part = Image.fromarray(cell_img).crop(box)
    w, h = max(1, round(part.width * k)), max(1, round(part.height * k))
    return part.convert('RGBa').resize((w, h), Image.BOX).convert('RGBA')


def binarize(im):
    a = np.array(im)
    a[:, :, 3] = np.where(a[:, :, 3] >= 128, 255, 0)
    a[a[:, :, 3] == 0] = 0
    return Image.fromarray(a)


def make(src, dst, sp, st, alpha_on=ALPHA_ON):
    cells = split(os.path.join(src, f'{sp}_stage{st}_all.png'), alpha_on)
    # 칸 원점 기준 좌표
    local = []
    for _, (x0, y0, x1, y1), (ox, oy), _ in cells:
        local.append((x0 - ox, y0 - oy, x1 - ox, y1 - oy))
    base = local[:BASE_CELLS]
    foot = max(b[3] for b in base)
    ux0 = min(b[0] for b in base)
    ux1 = max(b[2] for b in base)
    top = min(b[1] + (foot - b[3]) for b in base)
    side = int(max(ux1 - ux0, foot - top) * 1.03) + 1
    k = CELL / side
    cx = (ux0 + ux1) / 2
    left = cx - side / 2  # 공통 영역 왼쪽 (칸 원점 기준)
    pad = round(3 * k)  # 발과 칸 바닥 사이 (원본 3px)
    out = []
    notes = [n for *_, n in cells if n]
    for i, ((img, box, _, _), lb) in enumerate(zip(cells, local)):
        w, h = lb[2] - lb[0], lb[3] - lb[1]
        kk = min(k, (CELL - 2) / w, (CELL - 1 - pad) / h)
        if kk < k * 0.999:
            notes.append(f'칸{i + 1} {kk / k:.0%}')
        small = shrink(img, box, kk)
        mid = ((lb[0] + lb[2]) / 2 - left) * k
        x = min(max(round(mid - small.width / 2), 1), CELL - 1 - small.width)
        canvas = Image.new('RGBA', (CELL, CELL), (0, 0, 0, 0))
        canvas.alpha_composite(small, (x, CELL - pad - small.height))
        out.append(binarize(canvas))
    sheet = Image.new('RGBA', (CELL * BASE_CELLS, CELL), (0, 0, 0, 0))
    for i in range(BASE_CELLS):
        sheet.paste(out[i], (i * CELL, 0))
    moves = Image.new('RGBA', (CELL * 4, CELL), (0, 0, 0, 0))
    for i in range(4):
        moves.paste(out[BASE_CELLS + i], (i * CELL, 0))
    d = os.path.join(dst, sp)
    os.makedirs(d, exist_ok=True)
    sheet.save(os.path.join(d, f'stage{st}.png'), optimize=True)
    moves.save(os.path.join(d, f'stage{st}_moves.png'), optimize=True)
    print(f'{sp} {st}: 공통 영역 {side}px → 64px' + (' / ' + ', '.join(notes) if notes else ''))
    return out


def main():
    args = sys.argv[1:]
    alpha = {}
    if '--alpha' in args:
        i = args.index('--alpha')
        for item in args[i + 1].split(','):
            sp, st, v = item.split(':')
            alpha[(sp, int(st))] = int(v)
        del args[i:i + 2]
    src, dst, pv = args[:3]
    rows = [make(src, dst, sp, st, alpha.get((sp, st), ALPHA_ON))
            for sp in args[3:] for st in (1, 2, 3)]
    gap = 4
    W = 12 * CELL + gap
    canvas = Image.new('RGBA', (W, CELL * len(rows)), (238, 232, 222, 255))
    for r, cells in enumerate(rows):
        for i, c in enumerate(cells):
            canvas.alpha_composite(c, (i * CELL + (gap if i >= BASE_CELLS else 0), r * CELL))
    canvas.resize((W * 2, canvas.height * 2), Image.NEAREST).save(pv)


if __name__ == '__main__':
    main()
