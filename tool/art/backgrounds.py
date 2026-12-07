"""배경 원본(1024x1536) → 앱 배경 256x512.

화면 폭에 맞춰(좌우 자르지 않고) 그리면 길쭉한 휴대폰에서는 아래가 모자라므로,
바닥 무늬가 되풀이되는 간격(세로 주기)을 찾아 아래쪽을 그 간격으로 이어 붙인다.
위쪽 1536px(원래 그림)은 그대로다.
바닥 무늬 주기가 짧아 이어 붙이면 번져 보이는 배경(구름 위 방)은 --mirror로 바닥 아래쪽을
위아래로 뒤집어 이어 붙인다.
사용: python tool/art/backgrounds.py <원본 폴더> assets/backgrounds <미리보기 png> <이름...> [--mirror 이름,...]
예: python tool/art/backgrounds.py <원본> assets/backgrounds pv.png bg_sakura bg_beach bg_cloud --mirror bg_cloud
"""
import os
import sys

import numpy as np
from PIL import Image

args = sys.argv[1:]
MIRROR = set()
if '--mirror' in args:
    i = args.index('--mirror')
    MIRROR = set(args[i + 1].split(','))
    del args[i:i + 2]
SRC, DST, PV = args[:3]
NAMES = args[3:]
OUT_W, OUT_H = 256, 512
SCALE = 1024 // OUT_W  # 4


def period(arr):
    """바닥(아래쪽 절반) 가운데 열들의 행 밝기로 세로 주기(px)를 찾는다."""
    h, w, _ = arr.shape
    rows = arr[h // 2:, w // 4: w * 3 // 4].mean(axis=(1, 2))
    rows = rows - rows.mean()
    best, best_lag = -1e9, 64
    for lag in range(24, len(rows) // 2):
        a, b = rows[:-lag], rows[lag:]
        score = (a * b).mean() / (a.std() * b.std() + 1e-6)
        if score > best:
            best, best_lag = score, lag
    # 축소 배율의 배수로 맞춰 이음매가 픽셀 경계에 오게 한다
    return max(SCALE, round(best_lag / SCALE) * SCALE), best


previews = []
for name in NAMES:
    im = Image.open(os.path.join(SRC, name + '.png')).convert('RGB')
    arr = np.array(im)
    h = arr.shape[0]
    need = OUT_H * SCALE - h
    if name in MIRROR:
        # 바닥 아래쪽 need줄을 뒤집어 붙인다(이음매에서 무늬가 거울처럼 이어진다)
        p, score = need, 0.0
        ext = np.concatenate([arr, arr[h - need:h][::-1]], axis=0)
    else:
        p, score = period(arr)
        block = arr[h - p:h]
        reps = -(-need // p)
        ext = np.concatenate([arr] + [block] * reps, axis=0)[: OUT_H * SCALE]
    out = Image.fromarray(ext).resize((OUT_W, OUT_H), Image.BOX)
    out.save(os.path.join(DST, name + '.png'), optimize=True)
    previews.append(out)
    print(name, '주기', p, 'px', '상관', round(float(score), 2))

pv = Image.new('RGB', ((OUT_W + 10) * len(previews), OUT_H), 'black')
for i, b in enumerate(previews):
    pv.paste(b, (i * (OUT_W + 10), 0))
pv.save(PV)
