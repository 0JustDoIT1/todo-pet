"""앱 아이콘 원본(정사각형, 채움) → assets/icon/app_icon.png + Android·iOS 아이콘 파일.

- 기존 파일 크기를 그대로 따른다(파일마다 지금 크기로 다시 저장).
- Android 적응형 앞쪽 그림: 108 캔버스의 안전 영역(가운데 72)에 아이콘 전체, 바깥은 투명.
  배경색은 아이콘 테두리 평균색으로 맞춘다(values/ic_launcher_background.xml).
사용: python tool/art/app_icon.py <원본 png> <프로젝트 루트>
"""
import glob
import os
import sys

import numpy as np
from PIL import Image

SRC, ROOT = sys.argv[1:3]
im = Image.open(SRC).convert('RGB')
master = im.resize((1024, 1024), Image.LANCZOS)
master.save(os.path.join(ROOT, 'assets/icon/app_icon.png'), optimize=True)

# 테두리(바깥 2%) 평균색
a = np.array(master).astype(float)
b = 20
edge = np.concatenate([a[:b].reshape(-1, 3), a[-b:].reshape(-1, 3), a[:, :b].reshape(-1, 3), a[:, -b:].reshape(-1, 3)])
r, g, bl = edge.mean(axis=0).round().astype(int)
print('배경색 #%02X%02X%02X' % (r, g, bl), '테두리 표준편차', edge.std(axis=0).round(1))

res = os.path.join(ROOT, 'android/app/src/main/res')
for f in glob.glob(os.path.join(res, 'mipmap-*/ic_launcher.png')):
    s = Image.open(f).size[0]
    master.resize((s, s), Image.LANCZOS).save(f, optimize=True)
for f in glob.glob(os.path.join(res, 'mipmap-*/ic_launcher_foreground.png')):
    s = Image.open(f).size[0]
    inner = round(s * 72 / 108)
    canvas = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    canvas.paste(master.resize((inner, inner), Image.LANCZOS), ((s - inner) // 2, (s - inner) // 2))
    canvas.save(f, optimize=True)
for f in glob.glob(os.path.join(ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png')):
    s = Image.open(f).size[0]
    master.resize((s, s), Image.LANCZOS).save(f, optimize=True)

xml = os.path.join(res, 'values/ic_launcher_background.xml')
t = open(xml, encoding='utf-8').read()
import re
t = re.sub(r'#[0-9A-Fa-f]{6}', '#%02X%02X%02X' % (r, g, bl), t)
open(xml, 'w', encoding='utf-8', newline='\n').write(t)
print('ok')
