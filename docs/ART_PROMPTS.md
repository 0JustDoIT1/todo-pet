# 그림 프롬프트 (PRD 3.5)

개발할 때 AI 이미지 생성으로 그림을 만들기 위한 프롬프트와 규칙. 앱은 실행 중에 AI를 호출하지 않는다. 출처 기록은 [ASSETS.md](../ASSETS.md).

스타일은 **2D 픽셀아트(도트)**다. 화면 UI(카드·버튼·색)는 부드러운 파스텔 테마로 따로 만든다(`lib/core/ui/app_theme.dart`). `[x]`는 이미 앱에 들어간 그림, `[ ]`는 아직 만들 그림.

펫은 **동물을 참고한 오리지널 가상 캐릭터**다(PRD v0.9). 1단계는 정체를 알기 어려운 동글이, 2단계는 귀·꼬리가 살짝, 3단계에서 동물 모습이 드러난다. 예전 정면 동물 펫 그림(v0.8까지)은 이 문서의 펫 9장으로 모두 교체한다. 예전 프롬프트는 git 기록에 있다.

## 0. 만드는 방법 (사용자)

1. **한 대화창에서 순서대로** 만든다. 첫 그림은 고양이 계열 1단계(`cat_stage1`)로 한다. 같은 대화에서 만들어야 그림체가 맞는다.
2. 아래 프롬프트의 ``` 안쪽만 **그대로** 붙여넣는다. 프롬프트 하나에 그림 하나.
3. **펫 1단계는 참고 이미지 없이** 프롬프트만으로 새 캐릭터를 만든다. **2단계는 새로 만든 1단계를, 3단계는 2단계를 참고 이미지로 함께 올린다.** 같은 캐릭터가 자란 모습으로 나오게 하기 위해서다.
4. 계열끼리 그림체가 흔들리면(예: 강아지 1단계가 고양이 1단계와 화풍이 다름) 새로 만든 `cat_stage1`을 참고 이미지로 올리고 프롬프트 맨 앞에 `Match only the art style of the reference image, not the character. Draw a completely different character.`를 붙인다.
5. 크기: 배경은 **세로 1024×1536**, 나머지는 **정사각형 1024×1024**. 받은 PNG를 줄이거나 자르지 않고 저장한다.
6. 배경이 흰색·체크무늬로 나오면 "make the background transparent"로 다시 요청한다(배경 그림 4장은 채움이라 제외).
7. 파일 이름은 각 항목의 `원본 파일 이름`으로 하고, 한 폴더에 모아 경로를 알려 준다. 마음에 안 드는 그림은 다시 생성해도 되고, `The creature:`·`Item:`·`Room:` 뒤 생김새 문장은 바꿔도 된다.

Claude가 하는 일: 투명 배경 정리 → 칸 나누기·재배치(펫 3×2 → 1×6, 감정 아이콘 4×2 → 1×8) → 같은 기준선·크기로 맞춤 → nearest-neighbor로 규격 크기 축소 → `assets/`에 넣기 → 앱에 연결 → `ASSETS.md` 기록.

## 1. 규칙

- **저장 위치와 최종 규격 (Claude가 맞춤)**

  | 종류 | 앱 안 위치 | 최종 크기 | 배경 |
  | --- | --- | --- | --- |
  | 펫 시트 | `assets/pets/<species>/stage<N>.png` | 384×64 (1행 × 6칸, 칸 64×64) | 투명 |
  | 감정 아이콘 | `assets/emotes/emotes.png` | 256×32 (1행 × 8칸, 칸 32×32) | 투명 |
  | 먹이 | `assets/food/<등급>.png`(2단계), `<등급>_s1.png`·`<등급>_s3.png` | 32×32 | 투명 |
  | 배경 | `assets/backgrounds/<id>.png` | 256×384 (세로 2:3) | 채움 |
  | 소품 | `assets/props/<id>.png` | 64×64 | 투명 |
  | 프리즈 | `assets/items/freeze.png` | 32×32 | 투명 |
  | 앱 아이콘 | `assets/icon/app_icon.png` | 1024×1024 | 채움 |

- **펫 칸 순서**: 생성은 3×2(윗줄 기본·눈 감음·기쁨, 아랫줄 배고픔·걷기1·걷기2), 앱 시트는 `기본 | 눈 감음 | 기쁨 | 배고픔 | 걷기1 | 걷기2`.
- **펫 자세**: 모든 칸이 몸을 아주 살짝 오른쪽으로 돌린 자세. 왼쪽으로 갈 때는 앱이 좌우 반전한다. 팔다리는 짧은 뭉툭발 정도, 무늬(줄무늬·점박이) 없음.
- **표정 칸 선택 (앱)**: 배고픔 30 이하 → 배고픔 칸, 기분 70 이상 → 기쁨 칸, 그 외 → 기본 칸(눈 감음과 교대). 걸을 때는 걷기 두 칸을 번갈아. 탭하면 기쁨 칸 + 점프.
- **감정 아이콘 칸 순서**: `하트 | 음표 | 밥그릇 | Zzz | ! | ? | 반짝임 | 큰 하트` (생성은 4×2).
- **그림자 없음**: 바닥 그림자는 앱에서 그린다.
- **오리지널 캐릭터**: 기존 게임·애니메이션(다마고치, 디지몬, 포켓몬 등) 캐릭터를 닮지 않게 한다. 프롬프트에 이미 들어 있다.
- **먹이 모양**: 모든 계열에게 주는 먹이라 특정 동물을 떠올리게 하는 모양(뼈다귀, 생선, 당근 등)은 쓰지 않는다.
- **배경**: 넓은 방을 약간 위에서 내려다본 모습. 위쪽 약 30%는 벽, 아래쪽 약 70%는 펫이 돌아다니고 소품을 놓는 바닥. 바닥에 가구·물건을 그리지 않는다.
- **앱 표시**: Flutter에서 `FilterQuality.none`으로 그린다(픽셀이 흐려지지 않게).

## 2. 펫 9장 (계열 3 × 단계 3)

**그림체 기준**: 지금 앱에 들어 있는 정면 펫 그림처럼 동글동글한 몸, 큰 눈, 분홍 볼, 굵은 외곽선의 귀여운 느낌. 느낌만 참고하고 그 캐릭터를 따라 그리지 않는다(프롬프트에 말로만 설명한다). 넓은 방을 아장아장 돌아다니는 작은 펫이라 팔다리는 짧은 뭉툭발 정도로만 그리고, **줄무늬·점박이 같은 무늬는 넣지 않는다**(단색 + 얼굴·배 색 정도). 1단계 동글이도 계열마다 무늬 대신 모양으로 특색을 준다.

**참고 이미지**: 1단계는 올리지 않는다. 2단계는 새로 만든 같은 계열 1단계를, 3단계는 2단계를 올린다.

| 계열 (id) | 색 | 1단계 특색 | 2단계 | 3단계 |
| --- | --- | --- | --- | --- |
| 고양이 (cat) | 살구 단색 + 크림 얼굴 | 정수리에 뾰족한 털 한 가닥 | 작고 둥근 세모 귀·짧은 꼬리 | 고양이 같은 생물, 금색 방울 |
| 강아지 (dog) | 크림 단색 + 연갈색 귀 | 살짝 넓적한 콩 모양, 동그란 갈색 코 | 짧게 처진 연갈색 귀 | 강아지 같은 생물, 빨간 스카프 |
| 토끼 (rabbit) | 흰 단색 + 분홍 볼·귀 안쪽 | 살짝 길쭉한 찹쌀떡 모양, 등에 작은 솜뭉치 | 짧고 둥근 귀 | 긴 귀 토끼 같은 생물, 귀에 꽃 |

### [ ] 고양이 계열 1단계 — 원본 파일 이름 `cat_stage1.png` (가장 먼저, 참고 이미지 없이)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy, small sweat drop), 5) hopping: squashed low, 6) hopping: stretched tall in the air.
The creature: a small round blob, soft apricot-orange with a cream face, one tiny pointed tuft of fur on top of its head. No ears and no tail yet, so you cannot tell what animal it will become.
```

### [ ] 고양이 계열 2단계 — 원본 파일 이름 `cat_stage2.png` (고양이 1단계 그림을 참고 이미지로)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy ears, small sweat drop), 5) waddling: body tilted left, one tiny foot lifted, 6) waddling: body tilted right, other tiny foot lifted.
The creature: the same creature as the reference image, a little bigger. Two small rounded triangle ears and a short tail have appeared, still mostly round. Same apricot-orange and cream colors, same face.
```

### [ ] 고양이 계열 3단계 — 원본 파일 이름 `cat_stage3.png` (고양이 2단계 그림을 참고 이미지로)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy ears, small sweat drop), 5) waddling: body tilted left, one tiny foot lifted, 6) waddling: body tilted right, other tiny foot lifted.
The creature: the same creature as the reference image, now grown into a chibi cat-like creature: pointed ears, a short fluffy tail, a small golden bell on its neck. Same solid apricot-orange body with cream face and belly, same face.
```

### [ ] 강아지 계열 1단계 — 원본 파일 이름 `dog_stage1.png` (참고 이미지 없이)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy, small sweat drop), 5) hopping: squashed low, 6) hopping: stretched tall in the air.
The creature: a small blob shaped like a slightly wide bean, soft cream color, with a round brown nose. No ears and no tail yet, so you cannot tell what animal it will become.
```

### [ ] 강아지 계열 2단계 — 원본 파일 이름 `dog_stage2.png` (강아지 1단계 그림을 참고 이미지로)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy ears, small sweat drop), 5) waddling: body tilted left, one tiny foot lifted, 6) waddling: body tilted right, other tiny foot lifted.
The creature: the same creature as the reference image, a little bigger. Short floppy light-brown ears and a tiny tail have appeared, still mostly round. Same cream body and brown nose, same face.
```

### [ ] 강아지 계열 3단계 — 원본 파일 이름 `dog_stage3.png` (강아지 2단계 그림을 참고 이미지로)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy ears, small sweat drop), 5) waddling: body tilted left, one tiny foot lifted, 6) waddling: body tilted right, other tiny foot lifted.
The creature: the same creature as the reference image, now grown into a chibi puppy-like creature: longer floppy light-brown ears, a wagging tail, a small red scarf. Same solid cream body and brown nose, same face.
```

### [ ] 토끼 계열 1단계 — 원본 파일 이름 `rabbit_stage1.png` (참고 이미지 없이)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy, small sweat drop), 5) hopping: squashed low, 6) hopping: stretched tall in the air.
The creature: a small fluffy blob shaped like a slightly tall rice cake (mochi), soft white, with a tiny fluffy puff on its back. No ears yet, so you cannot tell what animal it will become.
```

### [ ] 토끼 계열 2단계 — 원본 파일 이름 `rabbit_stage2.png` (토끼 1단계 그림을 참고 이미지로)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy ears, small sweat drop), 5) waddling: body tilted left, one tiny foot lifted, 6) waddling: body tilted right, other tiny foot lifted.
The creature: the same creature as the reference image, a little bigger. Two short rounded ears with pink insides have appeared, the fluffy puff became a round tail, still mostly round. Same white body, same face.
```

### [ ] 토끼 계열 3단계 — 원본 파일 이름 `rabbit_stage3.png` (토끼 2단계 그림을 참고 이미지로)
```
Original virtual pet creature, a brand-new character design in a cute chibi pixel art style: round soft body, big shiny eyes, rosy cheeks, thick dark outline, very simple shapes.
Tiny nub feet that are barely visible, no detailed arms or legs. Solid colors only: no stripes, no spots, no patterns.
16-bit style, limited palette, readable at 64x64 pixels. Not resembling any existing game, anime or franchise character. Fully transparent background, no ground shadow, no thought bubbles, no text, no logos, no watermark.
Square image with a 3x2 grid of 6 equal cells, no grid lines. The same creature in every cell, full body, turned very slightly to the right, same position and same size in every cell.
Top row: 1) neutral idle, 2) eyes closed (blink), 3) happy (smiling, eyes curved). Bottom row: 4) hungry (droopy ears, small sweat drop), 5) hopping: crouched low, 6) hopping: stretched in the air.
The creature: the same creature as the reference image, now grown into a chibi bunny-like creature: long upright ears with pink insides, a round fluffy tail, a small flower on one ear. Same solid white body, same face.
```

**격자가 잘 안 나올 때**: `The creature:` 줄은 그대로 두고, 6칸 대신 한 칸씩 6번 생성해도 된다. 그때는 칸을 설명하는 줄들을 `Single creature, centered, square image, pose: <neutral idle / eyes closed / happy / hungry / walking A / walking B>.`로 바꾸고, 원본 파일 이름 뒤에 `_1`~`_6`을 붙인다(예: `cat_stage1_1.png`).

## 3. 감정 아이콘 1장

### [ ] 감정 아이콘 — 원본 파일 이름 `emotes.png`
```
Pixel art emote icon set for a virtual pet game, 16-bit style, clean dark outline, limited bright palette, readable at 32x32 pixels each.
Fully transparent background, no text, no letters, no logos, no watermark. Square image with a 4x2 grid of 8 equal cells, no grid lines, each icon centered in its cell at the same size.
Top row: 1) a red heart, 2) a music note, 3) a small food bowl, 4) "Zzz" sleep symbol drawn as three small Z shapes.
Bottom row: 5) an exclamation mark, 6) a question mark, 7) a sparkle star, 8) two overlapping big pink hearts.
```

## 4. 먹이 9장 (3등급 × 단계 3)

등급별 가격·효과는 같고 메뉴만 단계마다 다르다(PRD 3.3). 2단계 메뉴는 지금 앱에 있는 그림을 그대로 쓴다. 저장 위치: 2단계는 `assets/food/<등급>.png`, 1·3단계는 `assets/food/<등급>_s1.png`·`<등급>_s3.png`.

| 등급 | 1단계 | 2단계 | 3단계 |
| --- | --- | --- | --- |
| 기본 (basic) | 젖병 | 기본 사료 | 고급 사료 |
| 간식 (snack) | 과일 퓨레 | 하트 쿠키 | 마카롱 |
| 특별 (special) | 말랑 푸딩 | 딸기 케이크 | 특별 정식 |

### 1단계 메뉴 (아기 음식)

### [ ] 젖병 — 원본 파일 이름 `food_basic_s1.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a small baby milk bottle with a pink nipple cap and white milk inside, cute and round.
```

### [ ] 과일 퓨레 — 원본 파일 이름 `food_snack_s1.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a small round baby bowl of smooth peach-colored fruit puree with a tiny spoon.
```

### [ ] 말랑 푸딩 — 원본 파일 이름 `food_special_s1.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a wobbly custard pudding with caramel on top and a little cherry, on a small plate with a sparkle.
```

### 2단계 메뉴 (지금 그림)

### [x] 기본 사료 — 원본 파일 이름 `food_basic.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a small round pet bowl filled with colorful round food pellets (light brown, green and orange), a generic pet food that suits any small animal.
```

### [x] 간식 — 원본 파일 이름 `food_snack.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a heart-shaped cookie with pink icing, a generic treat that suits any small animal (not a bone, not a fish).
```

### [x] 특별식 — 원본 파일 이름 `food_special.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a festive plate with a small strawberry cake and a little star sparkle.
```

### 3단계 메뉴 (고급)

### [ ] 고급 사료 — 원본 파일 이름 `food_basic_s3.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a shiny golden pet bowl filled with colorful premium food pellets and a small green leaf garnish, a generic pet food that suits any small animal.
```

### [ ] 마카롱 — 원본 파일 이름 `food_snack_s3.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: two pastel macarons stacked (pink and mint), a generic treat that suits any small animal.
```

### [ ] 특별 정식 — 원본 파일 이름 `food_special_s3.png`
```
Pixel art food item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a fancy round tray with a small rice ball, a cute omelet with a ketchup heart, and a few colorful vegetables, no seasonal decorations.
```

## 5. 배경 4장 (기본 방 + 상점 배경 3종)

홈 화면을 가득 채우는 넓은 방이다. 펫은 작게(약 80~112dp) 바닥을 돌아다닌다. 앱은 위아래 UI(포인트·상태 카드·버튼)를 그 위에 얹는다. 그림이 생기기 전에는 기본 방을 코드로 그린다(`lib/features/home/ui/room_background.dart`).

### [ ] 기본 방 — 원본 파일 이름 `bg_default.png` (처음부터 장착, 판매 안 함)
```
Pixel art game background, 16-bit style, soft pastel palette, clean outlines, cozy and friendly mood. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: soft peach wall with a large arched window showing a blue sky with fluffy clouds, warm light-pink wooden floor boards.
```

### [ ] 민트 방 — 원본 파일 이름 `bg_mint.png`
```
Pixel art game background, 16-bit style, soft pastel palette, clean outlines, cozy and friendly mood. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: pastel mint wallpaper with tiny white polka dots, a round window with white curtains, light natural wood floor.
```

### [ ] 별밤 방 — 원본 파일 이름 `bg_night.png`
```
Pixel art game background, 16-bit style, soft pastel palette, clean outlines, cozy and friendly mood. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: soft dusty-blue wall with a big window showing a starry night sky and a crescent moon, a string of small warm lights along the top, lavender wooden floor.
```

### [ ] 정원 — 원본 파일 이름 `bg_garden.png`
```
Pixel art game background, 16-bit style, soft pastel palette, clean outlines, cozy and friendly mood. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), readable when shrunk to 256x384 pixels. A spacious empty garden for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The sky, a white picket fence and flower bushes fill the upper 30%, the wide lawn fills the lower 70%. A clear line where the fence meets the lawn.
Keep the lawn completely empty and plain so small pets can walk around: no furniture, no objects, no characters, no animals.
Garden: pastel blue sky with fluffy clouds, a white picket fence with small pink and yellow flowers, soft light-green lawn.
```

## 6. 소품 4장

홈 방 바닥 위에 사용자가 놓는다. 펫과 같은 도트 크기(칸 64×64)로 그린다. 배경과 같은 각도(약간 위에서 내려다봄).

### [ ] 방석 — 원본 파일 이름 `prop_cushion.png`
```
Pixel art game item, 16-bit style, clean dark outline, limited palette, soft shading, single object centered, square image,
readable at 64x64 pixels, seen from slightly above at a three-quarter angle, fully transparent background, no ground shadow, no text, no logos, no watermark.
Item: a round fluffy pink pet bed cushion with a cream scalloped rim, big enough for a small pet to sit on.
```

### [ ] 화분 — 원본 파일 이름 `prop_plant.png`
```
Pixel art game item, 16-bit style, clean dark outline, limited palette, soft shading, single object centered, square image,
readable at 64x64 pixels, seen from slightly above at a three-quarter angle, fully transparent background, no ground shadow, no text, no logos, no watermark.
Item: a leafy green houseplant in a cream pot with pink stripes.
```

### [ ] 장난감 공 — 원본 파일 이름 `prop_ball.png`
```
Pixel art game item, 16-bit style, clean dark outline, limited palette, soft shading, single object centered, square image,
readable at 64x64 pixels, seen from slightly above at a three-quarter angle, fully transparent background, no ground shadow, no text, no logos, no watermark.
Item: a soft round toy ball with pastel rainbow stripes and a small star pattern, about half the size of the image.
```

### [ ] 스탠드 조명 — 원본 파일 이름 `prop_lamp.png`
```
Pixel art game item, 16-bit style, clean dark outline, limited palette, soft shading, single object centered, square image,
readable at 64x64 pixels, seen from slightly above at a three-quarter angle, fully transparent background, no ground shadow, no text, no logos, no watermark.
Item: a small floor lamp with a cream round lampshade and a light-wood stand, glowing softly.
```

## 7. 프리즈 아이콘 1장

### [ ] 프리즈 — 원본 파일 이름 `item_freeze.png`
```
Pixel art item icon, 16-bit style, clean dark outline, limited palette, single item centered, square image,
readable at 32x32 pixels, fully transparent background, no text, no logos, no watermark.
Item: a light-blue ice crystal shaped like a small shield with a white snowflake in the middle and a tiny sparkle.
```

## 8. 앱 아이콘 1장

지금 아이콘(정면 아기 고양이)을 그대로 쓴다. 새 캐릭터로 바꾸고 싶으면 고양이 계열 1단계 그림을 참고 이미지로 올려 아래 프롬프트로 만든다(선택).

### [x] 앱 아이콘 — 원본 파일 이름 `app_icon.png`
```
App icon, 1024x1024, square, pixel art 16-bit style, clean dark outline, limited palette.
The creature from the reference image, only its head and front paws, peeking up from behind a large white checkmark.
Solid warm orange background filling the whole square (not transparent), the character centered and filling about 60% of the icon,
simple and readable at small sizes, no text, no letters, no logos, no watermark, no rounded corners.
```
