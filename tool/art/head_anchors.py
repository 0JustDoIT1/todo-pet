"""펫 시트 칸마다 머리 위·목 자리를 찾아 Dart 표로 만든다 (Phase 5-4에 액세서리용으로 만들었고,
2026-12-23 액세서리를 뺀 뒤로는 감정 아이콘 머리 위치에만 쓴다).

assets/pets/<계열>/stage<N>.png(1×8)와 stage<N>_moves.png(1×4)의 칸(64×64)마다
- 머리: 귀·볏 같은 가는 부분을 빼고 머리가 넓어지기 시작하는 줄(머리 윗면)과 그 가운데, 머리 폭
- 목: 머리 아래 끝(윗면 + 머리 폭 × 0.8)과 그 줄의 가운데, 폭(머리 폭을 넘지 않게)
을 찾는다. 자는 칸(모션 시트 0번)은 목 액세서리를 숨긴다(폭 0).
손으로 고칠 칸은 아래 OVERRIDES에 적는다.

사용: python tool/art/head_anchors.py assets lib/features/pet/domain/head_anchors.dart <미리보기.png>
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

ASSETS, OUT, PV = sys.argv[1:4]
SPECIES = ['cat', 'dog', 'rabbit', 'hamster', 'penguin', 'fox', 'chick', 'bear', 'hedgehog']

# 머리 폭 배율: 고슴도치는 가시까지 머리로 잡혀서 모자가 얼굴을 덮으므로 줄인다.
HEAD_SCALE = {'hedgehog': 0.7}

# (계열, 단계, 'base'|'moves', 칸) → {'hx','hy','hw','nx','ny','nw'} 중 고칠 값
OVERRIDES = {}


def runs(row):
    """한 줄에서 이어진 불투명 구간들 [(시작, 끝)]."""
    out, start = [], None
    for x, v in enumerate(row):
        if v and start is None:
            start = x
        if not v and start is not None:
            out.append((start, x))
            start = None
    if start is not None:
        out.append((start, len(row)))
    return out


def longest(row):
    r = runs(row)
    return max(r, key=lambda t: t[1] - t[0]) if r else None


def anchors(mask):
    ys, xs = np.nonzero(mask)
    if len(ys) == 0:
        return (32, 16, 0, 32, 40, 0)
    y0, y1 = ys.min(), ys.max() + 1
    h = y1 - y0
    head_end = y0 + int(h * 0.6)
    widths = {}
    for y in range(y0, y1):
        r = longest(mask[y])
        widths[y] = (r[1] - r[0], r) if r else (0, None)
    head_max = max(widths[y][0] for y in range(y0, max(head_end, y0 + 1)))
    # 머리 윗면: 가장 긴 구간이 머리 최대 폭의 70% 이상이 되는 첫 줄 (귀·볏은 좁아서 건너뜀)
    top = next(y for y in range(y0, y1) if widths[y][0] >= head_max * 0.7)
    tr = widths[top][1]
    hx = (tr[0] + tr[1]) / 2
    # 머리 폭: 윗면부터 몸 높이 20%까지에서 가장 넓은 줄 (아래로 더 내려가면 몸·팔이 섞인다)
    band = range(top, min(y1, top + max(4, int(h * 0.2))))
    hw = max(widths[y][0] for y in band)
    # 목: 머리 아래 끝. 둥근 머리는 높이가 폭의 약 0.8배라서 윗면 + 폭 × 0.8 (몸 70%를 넘지 않게)
    neck = min(top + round(hw * 0.85), y0 + int(h * 0.7), y1 - 1)
    nr = widths[neck][1] or (int(hx) - hw // 2, int(hx) + hw // 2)
    nw = min(nr[1] - nr[0], hw)
    nx = (nr[0] + nr[1]) / 2 if nr[1] - nr[0] <= hw else hx
    return (round(hx), int(top), int(hw), round(nx), int(neck), int(nw))


table = {}
for sp in SPECIES:
    for st in (1, 2, 3):
        for kind, n in (('base', 8), ('moves', 4)):
            path = os.path.join(ASSETS, 'pets', sp, f'stage{st}{"" if kind == "base" else "_moves"}.png')
            sheet = np.array(Image.open(path).convert('RGBA'))[:, :, 3] >= 128
            cells = []
            for i in range(n):
                hx, hy, hw, nx, ny, nw = anchors(sheet[:, i * 64:(i + 1) * 64])
                if kind == 'moves' and i == 0:
                    nw = 0  # 자는 칸은 목 액세서리를 숨긴다
                k = HEAD_SCALE.get(sp, 1)
                v = dict(hx=hx, hy=hy, hw=round(hw * k), nx=nx, ny=ny, nw=round(nw * k))
                v.update(OVERRIDES.get((sp, st, kind, i), {}))
                cells.append(v)
            table[(sp, st, kind)] = cells

lines = [
    '// tool/art/head_anchors.py가 만든 파일. 직접 고치지 말고 스크립트의 OVERRIDES를 고친다.',
    '',
    '/// 펫 시트 칸(64×64) 안의 머리 자리. 감정 아이콘을 그 칸 그림의 머리 위에 띄울 때 쓴다',
    '/// (2026-12-23 액세서리를 빼고 남은 쓰임, 목 자리는 쓰지 않음).',
    '/// 머리: 머리 윗면 가운데(hx, hy)와 머리 폭 hw. 목: 목 가운데(nx, ny)와 폭 nw(0이면 숨김).',
    'class HeadAnchor {',
    '  const HeadAnchor(this.hx, this.hy, this.hw, this.nx, this.ny, this.nw);',
    '',
    '  final int hx, hy, hw, nx, ny, nw;',
    '}',
    '',
    '/// [계열]["<단계>"] → 기본 시트 8칸 + 모션 시트 4칸 순서.',
    'const headAnchors = <String, Map<int, List<HeadAnchor>>>{',
]
for sp in SPECIES:
    lines.append(f"  '{sp}': {{")
    for st in (1, 2, 3):
        lines.append(f'    {st}: [')
        for v in table[(sp, st, 'base')] + table[(sp, st, 'moves')]:
            lines.append(f"      HeadAnchor({v['hx']}, {v['hy']}, {v['hw']}, {v['nx']}, {v['ny']}, {v['nw']}),")
        lines.append('    ],')
    lines.append('  },')
lines.append('};')
with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
    f.write('\n'.join(lines) + '\n')

# 미리보기: 계열·단계마다 한 줄(12칸), 머리 자리 빨강 선, 목 자리 파랑 선 (3배)
S = 3
img = Image.new('RGBA', (12 * 64 * S, len(SPECIES) * 3 * 64 * S), (238, 232, 222, 255))
d = ImageDraw.Draw(img)
row = 0
for sp in SPECIES:
    for st in (1, 2, 3):
        base = Image.open(os.path.join(ASSETS, 'pets', sp, f'stage{st}.png')).convert('RGBA')
        mv = Image.open(os.path.join(ASSETS, 'pets', sp, f'stage{st}_moves.png')).convert('RGBA')
        strip = Image.new('RGBA', (12 * 64, 64))
        strip.alpha_composite(base, (0, 0))
        strip.alpha_composite(mv, (8 * 64, 0))
        img.alpha_composite(strip.resize((12 * 64 * S, 64 * S), Image.NEAREST), (0, row * 64 * S))
        for i, v in enumerate(table[(sp, st, 'base')] + table[(sp, st, 'moves')]):
            ox, oy = i * 64 * S, row * 64 * S
            d.line([(ox + (v['hx'] - v['hw'] / 2) * S, oy + v['hy'] * S), (ox + (v['hx'] + v['hw'] / 2) * S, oy + v['hy'] * S)], fill=(230, 30, 30, 255), width=3)
            if v['nw']:
                d.line([(ox + (v['nx'] - v['nw'] / 2) * S, oy + v['ny'] * S), (ox + (v['nx'] + v['nw'] / 2) * S, oy + v['ny'] * S)], fill=(30, 90, 230, 255), width=3)
        row += 1
img.save(PV)
print('ok')
