"""배경 원본(1024x1536) → 앱 배경 256x512.

화면 폭에 맞춰(좌우 자르지 않고) 그리면 길쭉한 휴대폰에서는 아래가 모자라므로,
바닥 무늬가 되풀이되는 간격(세로 주기)을 찾아 아래쪽을 그 간격으로 이어 붙인다.
위쪽 1536px(원래 그림)은 그대로다.
바닥 무늬 주기가 짧아 이어 붙이면 번져 보이는 배경(구름 위 방)은 --mirror로 바닥 아래쪽을
위아래로 뒤집어 이어 붙인다.
마루 결이 안쪽(소실점)으로 모이는 배경(한옥 방)은 --perspective 이름:소실점x:소실점y(원본 px)로
바닥 아래쪽 띠를 소실점 기준으로 넓혀 가며 이어 붙인다. 결선이 꺾이지 않고 원근대로 곧게 이어진다.
밤 그림 <이름>_night는 같은 폴더의 낮 그림에서 찾은 간격으로 이어 붙인다(낮·밤 바닥이 같게).
사용: python tool/art/backgrounds.py <원본 폴더> assets/backgrounds <미리보기 png> <이름...> [--mirror 이름,...] [--perspective 이름:x:y,...]
예: python tool/art/backgrounds.py <원본> assets/backgrounds pv.png bg_sakura bg_beach bg_cloud --mirror bg_cloud
예: python tool/art/backgrounds.py <원본> assets/backgrounds pv.png bg_hanok --perspective bg_hanok:462:135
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
PERSPECTIVE = {}
if '--perspective' in args:
    i = args.index('--perspective')
    for item in args[i + 1].split(','):
        n, vx, vy = item.split(':')
        PERSPECTIVE[n] = (float(vx), float(vy))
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


def perspective_extend(arr, need, vx, vy, band=128):
    """바닥 아래쪽 band줄을 오르내리며(이음매 없이) 골라, 줄마다 소실점 (vx, vy) 기준으로
    가로를 넓혀 need줄을 만든다. 소실점을 지나는 직선(마루 결)은 그대로 곧게 이어진다."""
    h, w, _ = arr.shape
    xs = np.arange(w, dtype=float)
    rows = []
    for k in range(need):
        y = h + k
        m = k % (2 * band)
        r = h - 1 - (m if m < band else 2 * band - 1 - m)  # 맨 아래 줄부터 위로, 다시 아래로
        s = (y - vy) / (r - vy)
        src = np.clip(np.rint(vx + (xs - vx) / s), 0, w - 1).astype(int)
        rows.append(arr[r, src])
    return np.concatenate([arr, np.stack(rows)], axis=0)


previews = []
for name in NAMES:
    im = Image.open(os.path.join(SRC, name + '.png')).convert('RGB')
    arr = np.array(im)
    h = arr.shape[0]
    need = OUT_H * SCALE - h
    if name in PERSPECTIVE:
        p, score = need, 0.0
        ext = perspective_extend(arr, need, *PERSPECTIVE[name])
    elif name in MIRROR:
        # 바닥 아래쪽 need줄을 뒤집어 붙인다(이음매에서 무늬가 거울처럼 이어진다)
        p, score = need, 0.0
        ext = np.concatenate([arr, arr[h - need:h][::-1]], axis=0)
    else:
        # 밤 그림(<이름>_night)은 낮 그림과 같은 간격으로 이어 붙인다(19시에 바뀔 때 바닥이 튀지 않게)
        day = os.path.join(SRC, name[:-6] + '.png') if name.endswith('_night') else None
        if day and os.path.exists(day):
            p, score = period(np.array(Image.open(day).convert('RGB')))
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
