"""펫 색상 시트: assets/pets/<species>/stage<N>.png의 털색만 바꿔 stage<N>_<색>.png로 저장한다
(PRD 3.8, docs/ART_PROMPTS.md 11장). 외곽선·눈·볼터치·귀 속·땀방울·투명도는 그대로.

바꾸는 방식
- range: 털 hue 범위 안 픽셀을 원본 진한털~밝은털 사이 위치(채도로 판단)로 새 진한털~밝은털에
  옮기고 밝기 비율을 유지한다 (고양이·강아지·햄스터). 고양이·강아지는 털 hue 아래쪽의 진하고 채도 높은 픽셀(줄무늬·그늘)도 같이 바꾼다.
- gray: 채도 낮고 밝은 흰 털을 밝기 위치로 새 색에 옮긴다 (토끼).
- hue: 털(깃털) hue 범위 픽셀의 색조를 새 색으로 바꾸고 원본 대비 채도·밝기 비율을 유지한다 (펭귄·여우·병아리·곰).
  새 색이 어두우면 그늘이 외곽선과 섞이지 않게 밝기 비율을 0.7제곱으로 덜 어둡게 한다.

모션 시트 stage<N>_moves.png·소품 자세 시트 stage<N>_poses.png가 있으면 stage<N>_moves_<색>.png·stage<N>_poses_<색>.png도 같이 만든다.
새 색상을 더하면 lib/features/pet/domain/pet_skins.dart와 이 표의 id(variant)를 맞춘다.
사용: python tool/art/pet_skins.py assets/pets [미리보기 png] [계열...]   (계열을 빼면 모두)
"""
import colorsys
import os
import sys

from PIL import Image

SRC = {
    'cat': dict(mode='range', hue=(21, 48), stripe=True, main='#fca45a', light='#fdd9b9'),
    'dog': dict(mode='range', hue=(18, 40), stripe=True, main='#fbb379', light='#fcdebc'),
    'rabbit': dict(mode='gray', main='#d8bac2', light='#fce9e5'),
    'hamster': dict(mode='range', hue=(20, 40), main='#faac52', light='#fddab0'),
    'penguin': dict(mode='hue', hue=(215, 300), main='#8780b6'),
    'fox': dict(mode='hue', hue=(8, 28), main='#f1753f'),
    'chick': dict(mode='hue', hue=(36, 56), main='#fdd158'),
    'bear': dict(mode='hue', hue=(8, 27), main='#c86f43'),
    # 도치: 갈색 가시만. 밝은 볼터치·빨간 사과는 vmax·smax로 뺀다.
    'hedgehog': dict(mode='hue', hue=(2, 19), main='#b26953', vmin=0.35, vmax=0.85, smax=0.7),
}
# (variant, 새 진한털, 새 밝은털). hue 방식은 새 색 하나.
SKINS = {
    'cat': [('gray', '#9c9aa8', '#ecebf0'), ('black', '#57515e', '#8f8899'), ('cream', '#f0c98c', '#fff3e0')],
    'dog': [('white', '#e6ddd2', '#fffcf7'), ('choco', '#8f5d45', '#d8b296'), ('black', '#544b4b', '#a99c92')],
    'rabbit': [('gray', '#9d99a8', '#d6d3dd'), ('brown', '#b98a66', '#ecd2b8'), ('black', '#57515e', '#857d8c')],
    'hamster': [('gray', '#aaa4b0', '#efebf1'), ('choco', '#a26b4c', '#e6c7ab'), ('white', '#ebe2d8', '#fffbf5')],
    'penguin': [('black', '#5a5c70', None), ('sky', '#7cc1ea', None), ('pink', '#f2a5bf', None)],
    'fox': [('white', '#ece6e0', None), ('silver', '#a7abb8', None), ('choco', '#9a5f44', None)],
    'chick': [('white', '#f4efe6', None), ('brown', '#c08a5a', None), ('gray', '#b3adb5', None)],
    'bear': [('black', '#4f4650', None), ('white', '#ece6df', None), ('honey', '#e8a94a', None)],
    'hedgehog': [('white', '#e8e1da', None), ('choco', '#7a4a36', None), ('gray', '#9d98a3', None)],
}


def hx(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))


def hsv(c):
    return colorsys.rgb_to_hsv(*c)


def recolor(im, species, dmain, dlight):
    s = SRC[species]
    px = im.load()
    w, h = im.size
    sm = hsv(hx(s['main']))
    sl = hsv(hx(s['light'])) if 'light' in s else None
    dm = hx(dmain)
    dl = hx(dlight) if dlight else None
    tm = hsv(dm)
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            H, S, V = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            hd = H * 360
            if s['mode'] == 'gray':
                if not (S < 0.2 and V > 0.55):
                    continue
                t = max(0, min(1.15, (V - sm[2]) / (sl[2] - sm[2])))
                c = [dm[i] + (dl[i] - dm[i]) * t for i in range(3)]
            elif s['mode'] == 'range':
                fur = s['hue'][0] <= hd <= s['hue'][1] and S > 0.12
                # 진한 줄무늬·그늘 (볼터치·귀 속은 채도가 낮아 빠진다)
                stripe = s.get('stripe') and 8 <= hd < s['hue'][0] and S > 0.6
                if not ((fur or stripe) and V > 0.42):
                    continue
                t = max(0, min(1, (S - sl[1]) / (sm[1] - sl[1])))  # 0=밝은털 1=진한털
                base = [dl[i] + (dm[i] - dl[i]) * t for i in range(3)]
                vref = sl[2] + (sm[2] - sl[2]) * t
                k = V / vref
                c = [base[i] * k for i in range(3)]
            else:
                if not (s['hue'][0] <= hd <= s['hue'][1] and S > 0.12):
                    continue
                if V > s.get('vmax', 1) or S > s.get('smax', 1) or V < s.get('vmin', 0):
                    continue
                k = V / sm[2]
                ns = min(1, tm[1] * S / sm[1])
                nv = min(1, tm[2] * (k if tm[2] > 0.6 else k ** 0.7))
                c = colorsys.hsv_to_rgb(tm[0], ns, nv)
            px[x, y] = tuple(max(0, min(255, round(v * 255))) for v in c) + (a,)
    return im


def main():
    dst = sys.argv[1]
    preview = sys.argv[2] if len(sys.argv) > 2 else None
    species = sys.argv[3:] or list(SKINS)
    rows = []
    for sp in species:
        for st in (1, 2, 3):
            base = Image.open(f'{dst}/{sp}/stage{st}.png').convert('RGBA')
            row = [base]
            for variant, m, l in SKINS[sp]:
                out = recolor(base.copy(), sp, m, l)
                out.save(f'{dst}/{sp}/stage{st}_{variant}.png', optimize=True)
                row.append(out)
            rows.append(row)
            # 행동 패턴 모션 시트(pet_moves.py 결과)가 있으면 같은 색으로 stage<N>_moves_<색>.png
            # 모션 시트·소품 자세 시트(pet_poses.py 결과)가 있으면 같은 색으로 stage<N>_<종류>_<색>.png
            for kind in ('moves', 'poses'):
                extra = f'{dst}/{sp}/stage{st}_{kind}.png'
                if os.path.exists(extra):
                    mv = Image.open(extra).convert('RGBA')
                    for variant, m, l in SKINS[sp]:
                        recolor(mv.copy(), sp, m, l).save(f'{dst}/{sp}/stage{st}_{kind}_{variant}.png', optimize=True)
            print(sp, st, ', '.join(v for v, _, _ in SKINS[sp]))
    if preview:
        cells = [0, 2, 4, 6]  # 기본·기쁨·걷기·우울
        cw, gap = 128, 16
        W = len(cells) * cw * 4 + gap * 3 + 20
        canvas = Image.new('RGBA', (W, len(rows) * cw + 20), (255, 247, 236, 255))
        for ri, row in enumerate(rows):
            for vi, v in enumerate(row):
                for ci, c in enumerate(cells):
                    cell = v.crop((c * 64, 0, c * 64 + 64, 64)).resize((cw, cw), Image.NEAREST)
                    canvas.alpha_composite(cell, (10 + vi * (len(cells) * cw + gap) + ci * cw, 10 + ri * cw))
        canvas.save(preview)


if __name__ == '__main__':
    main()
