"""먹이·소품·프리즈·감정 아이콘 원본 → 앱 규격 (docs/ART_PROMPTS.md 1장).

아이콘: 그림 영역 자르기 → 정사각형 맞춤(가운데) → 면적 평균 축소 → 투명도 이진화.
감정 아이콘: 4x2 칸마다 위와 같이 32x32 → 1x8 시트.
배경은 backgrounds.py.
사용: python tool/art/icons.py <원본 폴더> assets <미리보기 폴더>
"""
import os
import sys

import numpy as np
from PIL import Image

SRC, DST, PV = sys.argv[1:4]


def fit_icon(im, size, margin=0.04):
    im = im.convert('RGBA')
    a = np.array(im)[:, :, 3]
    ys, xs = np.nonzero(a >= 40)
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    side = int(max(x1 - x0, y1 - y0) * (1 + margin * 2))
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    sq = im.crop((cx - side // 2, cy - side // 2, cx - side // 2 + side, cy - side // 2 + side))
    small = sq.convert('RGBa').resize((size, size), Image.BOX).convert('RGBA')
    arr = np.array(small)
    arr[:, :, 3] = np.where(arr[:, :, 3] >= 128, 255, 0)
    arr[arr[:, :, 3] == 0] = 0
    return Image.fromarray(arr)


def save(img, rel):
    path = os.path.join(DST, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)
    return img


def src(name):
    return Image.open(os.path.join(SRC, name + '.png'))


icons = []
for grade in ('basic', 'snack', 'special'):
    icons.append(save(fit_icon(src(f'food_{grade}'), 32), f'food/{grade}.png'))
    icons.append(save(fit_icon(src(f'food_{grade}_s1'), 32), f'food/{grade}_s1.png'))
    icons.append(save(fit_icon(src(f'food_{grade}_s3'), 32), f'food/{grade}_s3.png'))
# 프리즈는 2026-12-18 판매 중단으로 더 만들지 않는다
props = [save(fit_icon(src(p), 64), f'props/{p}.png')
         for p in ('prop_cushion', 'prop_plant', 'prop_ball', 'prop_lamp',
                   'prop_tent', 'prop_aquarium', 'prop_musicbox',
                   # 테마 소품 (Phase 4, ART_PROMPTS 13장)
                   'prop_coffee_sack', 'prop_cafe_table', 'prop_rattan_bed',
                   'prop_campfire', 'prop_log_stool', 'prop_pinecones',
                   'prop_yarn_basket', 'prop_blanket', 'prop_stove',
                   'prop_tea_table', 'prop_jar', 'prop_jegi',
                   'prop_watermelon', 'prop_swim_ring', 'prop_fan',
                   'prop_slide', 'prop_ball_pit', 'prop_blocks',
                   'prop_beanbag', 'prop_books', 'prop_record_player',
                   'prop_watering_can', 'prop_flower_basket', 'prop_garden_bench')]

# 계절·기념일 한정 소품과 교환소 한정 소품 (Phase 5-5, ART_PROMPTS 17장)
props += [save(fit_icon(src(p), 64), f'props/{p}.png')
          for p in ('prop_tulips', 'prop_picnic_mat', 'prop_bingsu', 'prop_beach_ball',
                    'prop_leaf_pile', 'prop_pumpkins', 'prop_tangerines', 'prop_snow_cushion',
                    'prop_bokjumeoni', 'prop_yut', 'prop_songpyeon', 'prop_moon_lantern',
                    'prop_xmas_tree', 'prop_gift_box',
                    'prop_star_lamp', 'prop_paw_rug', 'prop_pet_house')]

# 테마 3차 소품 (Phase 6-2, ART_PROMPTS 20장)과 일반 테마 8개 채우기 (21장)
props += [save(fit_icon(src(p), 64), f'props/{p}.png')
          for p in ('prop_bread_basket', 'prop_rolling_pin', 'prop_paper_bag', 'prop_cookie_jar',
                    'prop_bread_cushion', 'prop_bakery_stool', 'prop_cake_stand', 'prop_oven',
                    'prop_sheet_music', 'prop_tambourine', 'prop_metronome', 'prop_drum',
                    'prop_guitar_case', 'prop_piano_bench', 'prop_speaker', 'prop_piano',
                    'prop_clay_pots', 'prop_paint_cans', 'prop_wooden_top', 'prop_wood_crate',
                    'prop_easel', 'prop_work_stool', 'prop_pottery_wheel', 'prop_kiln',
                    'prop_rubber_duck', 'prop_soap_dish', 'prop_bath_salts', 'prop_bath_stool',
                    'prop_bath_mat', 'prop_towel_basket', 'prop_washbasin', 'prop_bathtub',
                    'prop_coffee_grinder', 'prop_latte_cup', 'prop_menu_board', 'prop_cafe_chair',
                    'prop_pastry_case',
                    'prop_camp_kettle', 'prop_cooler_box', 'prop_sleeping_bag', 'prop_camp_lantern',
                    'prop_firewood', 'prop_snowman_plush', 'prop_knit_cushion', 'prop_grandfather_clock',
                    'prop_rocking_chair',
                    'prop_paengi', 'prop_hanok_cushion', 'prop_hanji_lamp', 'prop_brazier',
                    'prop_folding_screen',
                    'prop_sand_bucket', 'prop_bamboo_pillow', 'prop_parasol', 'prop_hammock',
                    'prop_kiddie_pool',
                    'prop_crayon_box', 'prop_toy_car', 'prop_play_tent', 'prop_trampoline',
                    'prop_rocking_horse',
                    'prop_paper_ball', 'prop_typewriter', 'prop_reading_cushion', 'prop_globe',
                    'prop_library_ladder',
                    'prop_seed_packets', 'prop_tall_cactus', 'prop_hose_reel', 'prop_bird_bath',
                    'prop_wheelbarrow')]


def fit_tight(im, size):
    """액세서리: 그림 영역만 잘라 긴 변을 [size]로 (정사각형으로 채우지 않음, 펫 위에 겹쳐 그릴 때 아래 끝을 맞추려고)."""
    im = im.convert('RGBA')
    a = np.array(im)[:, :, 3]
    ys, xs = np.nonzero(a >= 40)
    crop = im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    s = size / max(crop.size)
    w, h = max(1, round(crop.width * s)), max(1, round(crop.height * s))
    small = crop.convert('RGBa').resize((w, h), Image.BOX).convert('RGBA')
    arr = np.array(small)
    arr[:, :, 3] = np.where(arr[:, :, 3] >= 128, 255, 0)
    arr[arr[:, :, 3] == 0] = 0
    return Image.fromarray(arr)


# 계열 발자국 (ART_PROMPTS 18장): 원본 옆 '발자국' 폴더 <계열>_paw|foot.png → assets/paws/<계열>.png (16x16, 한 색, 앱이 색을 칠함)
# 입자 (ART_PROMPTS 19장): 원본 옆 '입자' 폴더 pt_<이름>.png → assets/particles/<이름>.png (16x16)
# (액세서리 '액세서리' 폴더는 2026-12-23 앱에서 빼서 더 만들지 않는다)
ROOT = os.path.dirname(os.path.abspath(SRC))
accs = []
PAWS = os.path.join(ROOT, '발자국')
if os.path.isdir(PAWS):
    for f in sorted(os.listdir(PAWS)):
        if f.endswith('.png'):
            species = f.split('_')[0]
            accs.append(save(fit_icon(Image.open(os.path.join(PAWS, f)), 16), f'paws/{species}.png'))
# 테마 먹이 (ART_PROMPTS 23장): 원본 옆 '먹이' 폴더 food_<id>.png → assets/food/food_<id>.png (32x32)
FOODS = os.path.join(ROOT, '먹이')
if os.path.isdir(FOODS):
    for f in sorted(os.listdir(FOODS)):
        if f.startswith('food_') and f.endswith('.png'):
            icons.append(save(fit_icon(Image.open(os.path.join(FOODS, f)), 32), f'food/{f}'))
PTS = os.path.join(ROOT, '입자')
if os.path.isdir(PTS):
    for f in sorted(os.listdir(PTS)):
        if f.startswith('pt_') and f.endswith('.png'):
            accs.append(save(fit_icon(Image.open(os.path.join(PTS, f)), 16), f'particles/{f[3:]}'))

def drop_edge_bits(cell):
    """칸 경계에 닿은 조각(옆 칸에서 넘어온 그림)을 지운다."""
    from collections import deque
    a = np.array(cell.convert('RGBA'))
    mask = a[:, :, 3] >= 40
    h, w = mask.shape
    seen = np.zeros_like(mask)
    comps = []
    for y0, x0 in zip(*np.nonzero(mask)):
        if seen[y0, x0]:
            continue
        q = deque([(y0, x0)])
        seen[y0, x0] = True
        pts = []
        while q:
            y, x = q.popleft()
            pts.append((y, x))
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
        comps.append(pts)
    biggest = max(comps, key=len)
    for pts in comps:
        if pts is biggest:
            continue
        ys = [p[0] for p in pts]
        xs = [p[1] for p in pts]
        if min(xs) == 0 or max(xs) == w - 1 or min(ys) == 0 or max(ys) == h - 1:
            for y, x in pts:
                a[y, x] = 0
    return Image.fromarray(a)


# 감정 아이콘 4x2 → 1x8
em = src('emotes').convert('RGBA')
cw, ch = em.width // 4, em.height // 2
sheet = Image.new('RGBA', (32 * 8, 32), (0, 0, 0, 0))
for i in range(8):
    r, c = divmod(i, 4)
    cell = drop_edge_bits(em.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch)))
    sheet.paste(fit_icon(cell, 32, 0.06), (i * 32, 0))
save(sheet, 'emotes/emotes.png')

# 미리보기 (4배 확대, 연한 바탕)
def board(imgs, cell):
    out = Image.new('RGBA', (cell * len(imgs), cell), (238, 232, 222, 255))
    for i, im in enumerate(imgs):
        out.alpha_composite(im.convert('RGBA'), (i * cell + (cell - im.width) // 2, (cell - im.height) // 2))
    return out.resize((out.width * 4, out.height * 4), Image.NEAREST)

board(icons, 32).save(os.path.join(PV, 'pv_icons.png'))
board(props, 64).save(os.path.join(PV, 'pv_props.png'))
board([sheet], 256).save(os.path.join(PV, 'pv_emotes.png'))
if accs:
    board(accs, 16).save(os.path.join(PV, 'pv_paws_particles.png'))
print('ok')
