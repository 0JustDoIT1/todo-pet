# 그림 프롬프트 (PRD 3.5)

개발할 때 AI 이미지 생성으로 그림을 만들기 위한 프롬프트와 규칙. 앱은 실행 중에 AI를 호출하지 않는다. 출처 기록은 [ASSETS.md](../ASSETS.md).

스타일은 **2D 픽셀아트(도트)**다. 화면 UI(카드·버튼·색)는 부드러운 파스텔 테마로 따로 만든다(`lib/core/ui/app_theme.dart`). `[x]`는 이미 앱에 들어간 그림, `[ ]`는 아직 만들 그림.

펫은 **동물을 바탕으로 한 오리지널 캐릭터**다. 2026-12-15부터 A안 v3(14장): 1단계 '아기'는 계열마다 탄생 표시를 지니고, 2단계 '꼬마'·3단계 '완성'은 그 동물의 자연스러운 특징과 펫마다 다른 성격·자세로 자란다. 상징 무늬는 몸에 그리지 않는다. 세 단계는 같은 캐릭터의 성장 과정으로 보여야 한다. 2·2-1·10·12장은 지금 앱에 든 그림(개편 전)의 기록이다.

**그림체 기준 (2026-12-01 확정)**: 사용자가 만든 펫 9장이 모든 그림의 기준이다. 원본은 저장소 밖 `D:\Project\01. 기획용\todopet_이미지\픽셀아트\`(`cat_stage1~3.png`·`dog_stage1~3.png`·`rabbit_stage1~3.png`, 1536×1024, 투명 배경). 굵은 진갈색 도트 외곽선, 부드러운 음영과 작은 흰 하이라이트, 따뜻하고 포근한 색, 큰 머리·작은 몸의 치비 비율, 윤기 나는 큰 갈색 눈, `w` 모양 입, 분홍 볼. 먹이·소품·배경·아이콘도 이 결에 맞춘다. 예전 프롬프트는 git 기록에 있다.

## 0. 만드는 방법 (사용자)

1. **참고 이미지 없이** 프롬프트만으로 만든다. 처음 만들어도 같은 결로 나오도록 모든 프롬프트에 같은 그림체 문장(`Style:` 줄)과 색 코드를 넣었다. 그림체 문장은 고치지 않는다.
2. 아래 프롬프트의 ``` 안쪽만 **그대로** 붙여넣는다. 프롬프트 하나에 그림 하나. 같은 대화창에서 이어서 만들면 그림체가 더 잘 맞는다.
3. 크기: 펫 시트·감정 아이콘은 **가로 1536×1024**, 배경은 **세로 1024×1536**, 나머지는 **정사각형 1024×1024**. 받은 PNG를 줄이거나 자르지 않고 저장한다.
4. 배경이 흰색·체크무늬로 나오면 "make the background genuinely transparent"로 다시 요청한다(배경 그림 4장은 채움이라 제외).
5. 받은 그림을 펫 원본 9장과 나란히 놓고 외곽선 굵기·음영·색감이 다르면 다시 생성한다.
6. 파일 이름은 각 항목의 `원본 파일 이름`으로 하고, 원본 폴더(`D:\Project\01. 기획용\todopet_이미지\픽셀아트\`)에 넣어 알려 준다. 마음에 안 드는 그림은 다시 생성해도 되고, `The character:`·`Item:`·`Room:` 뒤 생김새 문장은 바꿔도 된다.

Claude가 하는 일: 투명 배경 확인 → 효과선 등 잔여물 지우기 → 칸 나누기·재배치(펫 3×2 → 1×6 + 우울 1칸 = 1×7, 감정 아이콘 4×2 → 1×8) → 칸마다 발 높이를 맞추고 같은 크기로 맞춤 → 면적 평균으로 규격 크기 축소 → 투명도 이진화 → `assets/`에 넣기 → 앱에 연결 → `ASSETS.md` 기록.

## 1. 규칙

- **저장 위치와 최종 규격 (Claude가 맞춤)**

  | 종류 | 앱 안 위치 | 최종 크기 | 배경 |
  | --- | --- | --- | --- |
  | 펫 시트 | `assets/pets/<species>/stage<N>.png` | 448×64 (1행 × 7칸, 칸 64×64) | 투명 |
  | 감정 아이콘 | `assets/emotes/emotes.png` | 256×32 (1행 × 8칸, 칸 32×32) | 투명 |
  | 먹이 | `assets/food/<등급>.png`(2단계), `<등급>_s1.png`·`<등급>_s3.png` | 32×32 | 투명 |
  | 배경 | `assets/backgrounds/<id>.png` | 256×512 (위 384는 원래 그림, 아래는 바닥 무늬를 이어 붙임) | 채움 |
  | 소품 | `assets/props/<id>.png` | 64×64 | 투명 |
  | 소품 자세 시트 | `assets/pets/<species>/stage<N>_poses.png` | 384×64 (1행 × 6칸) | 투명 |
  | 밤 배경 | `assets/backgrounds/<id>_night.png` | 256×512 (낮 그림과 같은 배치) | 채움 |
  | 테마 먹이 | `assets/food/food_<id>.png` | 32×32 | 투명 |
  | 프리즈 (앱에서 뺌) | (없음) | 32×32 | 투명 |
  | 앱 아이콘 | `assets/icon/app_icon.png` | 1024×1024 | 채움 |
  | 시작·펫 고르기 배경 | `assets/onboarding/bg_intro_top·bottom.png`, `bg_pick_top·bottom.png` | 폭 256 위·아래 장식 띠(가운데 종이는 앱이 같은 색으로 채움) | 띠 밖 투명 |
  | 시작 장면 | `assets/onboarding/scene_intro.png` | 384×230 (그림 영역) | 투명 |
  | 첫 할일 안내 그림 | `assets/items/first_todo.png` | 64×64 | 투명 |
  | 스플래시 배경 | `assets/onboarding/bg_splash_top·bottom.png` | 폭 256 위·아래 장식 띠 | 띠 밖 투명 |
  | 스플래시 잔디 | `assets/onboarding/splash_grass.png` | 폭 384 (그림 영역) | 투명 |

- **펫 칸 순서**: 생성은 3×2(윗줄 기본·눈 감음·기쁨, 아랫줄 배고픔·움직임1·움직임2) + 우울 1장(2-1장), 앱 시트는 `기본 | 눈 감음 | 기쁨 | 배고픔 | 걷기1 | 걷기2 | 우울`.
- **펫 자세**: 얼굴은 보는 사람을 향하고 몸은 **보는 사람 기준 왼쪽으로 살짝 돈** 3/4 자세(꼬리가 오른쪽에 보임). 토끼 2·3단계의 움직임 칸은 얼굴은 정면, 몸은 왼쪽으로 깡총. 앱은 오른쪽으로 갈 때 좌우 반전한다(`pet_sprite.dart`의 `petArtFacesLeft`).
- **펫 특징**: 고양이 줄무늬와 강아지 짝짝이 귀(보는 사람 기준 왼쪽 황갈·오른쪽 진초콜릿)는 캐릭터 식별 요소라 모든 단계에 유지한다. 배고픔 칸은 모든 계열이 파란 땀방울. 방울·스카프·꽃·옷 같은 소품은 없다. 단, 14장 A안 1단계의 탄생 표시(알 껍질·잎 이불 등)는 몸의 일부로 그린다.
- **표정 칸 선택 (앱)**: 배고픔 30 이하 → 배고픔 칸(멈춰서 기다림), 기분 30 이하 → 우울 칸(느리게 조금만 걸음), 기분 70 이상 → 기쁨 칸, 그 외 → 기본 칸(눈 감음과 교대). 움직일 때는 움직임 두 칸을 번갈아. 탭하면 기쁨 칸 + 점프.
- **감정 아이콘 칸 순서**: `하트 | 음표 | 밥그릇 | Zzz | ! | ? | 반짝임 | 큰 하트` (생성은 4×2).
- **그림자·효과선 없음**: 바닥 그림자와 움직임은 앱에서 그린다. 그림에 효과선(움직임 선)·빛 번짐을 넣지 않는다.
- **오리지널 캐릭터**: 기존 게임·애니메이션(다마고치, 디지몬, 포켓몬 등) 캐릭터를 닮지 않게 한다. 프롬프트에 이미 들어 있다.
- **먹이 모양**: 모든 계열에게 주는 먹이라 특정 동물을 떠올리게 하는 모양(뼈다귀, 생선, 당근 등)은 쓰지 않는다. 먹이에 눈·입·표정을 그리지 않는다(캐릭터처럼 보이지 않게).
- **배경**: 넓은 방을 약간 위에서 내려다본 모습. 위쪽 약 30%는 벽, 아래쪽 약 70%는 펫이 돌아다니고 소품을 놓는 바닥. 바닥에 가구·물건을 그리지 않는다.
- **앱 표시**: Flutter에서 `FilterQuality.none`으로 그린다(픽셀이 흐려지지 않게).

## 2. 펫 9장 (계열 3 × 단계 3) — 모두 앱에 들어감

> 2026-12-15: 14장 A안 그림이 들어오면 바뀐다. 아래는 지금 앱에 든 그림의 기록.

9장은 앱에 들어가 있다. 아래 프롬프트는 원본의 생김새와 색을 글로 옮긴 것으로, 참고 이미지 없이 다시 만들 때 쓴다. 색 코드는 원본에서 뽑은 값이다.

**성장 흐름**: 1단계는 엎드린 찐빵 모양의 아기 동물(머리와 몸이 거의 한 덩어리, 뭉툭발만 보임). 2단계는 단순 확대가 아니라 앉은 자세로 귀·몸통·앞발·꼬리가 자란 중간 모습. 3단계는 그 동물의 특징이 완성된 모습. 세 단계의 얼굴·눈·볼·털색·외곽선은 이어진다.

| 계열 (id) | 1단계 | 2단계 | 3단계 |
| --- | --- | --- | --- |
| 고양이 (cat) | 살구 주황 찐빵, 작은 둥근 세모 귀(크림 속), 이마 줄무늬 1개, 수염, 꼬리 끝만 | 앉은 아기 고양이, 세모 귀, 이마 줄무늬 2~3개, 크림 가슴털, 줄무늬 말린 꼬리 | 큰 뾰족 귀(분홍 속·크림 귀털), 머리·등·다리 줄무늬, 볼 털, 풍성한 크림 가슴털, 고리 무늬 긴 꼬리 |
| 강아지 (dog) | 캐러멜 찐빵, 짧게 처진 짝짝이 귀, 정수리 곱슬 털, 꼬리 끝만 | 앉은 아기 강아지, 크림 가슴, 중간 길이 짝짝이 귀, 짧게 말린 꼬리 | 더 크고 진한 음영, 볼 아래까지 처진 짝짝이 귀, 풍성한 크림 가슴, 말린 꼬리 |
| 토끼 (rabbit) | 흰 솜뭉치, 짧고 둥근 귀(분홍 속), 정수리 곱슬 털, 솜꼬리 | 앉은 아기 토끼, 중간 길이로 선 귀, 털은 절제(살짝 보송), 솜꼬리 | 길게 선 귀, 보송한 가슴털·볼 털, 자란 몸통·앞발, 솜꼬리 |

**원본 칸 내용** (다시 만들 때 이와 같게 나와야 한다)

| 원본 | 배고픔 칸 | 움직임 두 칸 |
| --- | --- | --- |
| 고양이 1·2·3 | 귀 처짐 + 파란 땀방울 | 앞발을 번갈아 듦 |
| 강아지 1 | 파란 땀방울 | 통통 튐(눈 웃음) |
| 강아지 2 | 파란 땀방울 | 앞발을 번갈아 듦(눈 웃음) |
| 강아지 3 | 파란 땀방울 | 앞발을 번갈아 듦(기본 얼굴) |
| 토끼 1 | 귀 처짐 + 파란 땀방울 | 통통 튐(`> <` 웃음, 눈 웃음) |
| 토끼 2·3 | 귀 처짐 + 파란 땀방울 | 왼쪽으로 깡총(얼굴은 정면): 웅크림 → 뛰어오름 |

### [x] 고양이 계열 1단계 — 원본 파일 이름 `cat_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) one front paw lifted a little, 6) the other front paw lifted a little.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby kitten shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and just the tip of a tiny tail. Warm apricot-orange fur (#fdab58), cream face, muzzle and belly (#fde1c4), one short darker orange stripe on the forehead, two small rounded triangle ears with cream insides, short dark whisker lines on both cheeks. No separate chest, no large pointed ears, no long tail, no collar or bell.
```

### [x] 고양이 계열 2단계 — 원본 파일 이름 `cat_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down to the sides, a small blue sweat drop on the head, 5) one front paw raised forward as if stepping, 6) the other front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi kitten sitting upright, a little taller than a round baby, big round head and small body. Warm apricot-orange fur (#fdab58), two or three short darker orange stripes on the forehead, triangle ears with cream insides, cream muzzle (#fde1c4), a fluffy cream chest tuft, cream paws, short dark whisker lines, a curled tail with a few darker orange bands. No pink inner ears, no stripes on the body or legs, no collar or bell.
```

### [x] 고양이 계열 3단계 — 원본 파일 이름 `cat_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down to the sides, a small blue sweat drop on the head, 5) one front paw raised forward as if stepping, 6) the other front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi kitten sitting upright, still cute and round-faced. Large pointed ears with pink insides and cream ear tufts, fur tufts on the cheeks, warm apricot-orange fur (#fdab58) with clear darker orange tabby stripes on the head, back and legs, a big fluffy cream chest ruff (#fde1c4), cream muzzle and paws, short dark whisker lines, a long curved tail with darker orange rings. No collar or bell.
```

### [x] 강아지 계열 1단계 — 원본 파일 이름 `dog_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, a small blue sweat drop, 5) bouncing: squashed slightly lower, happy eyes curved shut, 6) bouncing: lifted slightly up, happy eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby puppy shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and just the tip of a tiny tail. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), small dark nose, small eyebrow dots, a curly tuft of fur on top of the head, two short floppy ears: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). No separate chest, no long ears, no scarf.
```

### [x] 강아지 계열 2단계 — 원본 파일 이름 `dog_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, a small blue sweat drop, 5) one front paw raised, happy eyes curved shut, mouth open, 6) the other front paw stepping forward, happy eyes curved shut, mouth open.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi puppy sitting upright, a little taller than a round baby, big round head and small body. Warm caramel-tan fur (#efaa79), cream muzzle (#fcd3b5), a small cream chest tuft, cream paws, small dark nose, a curly tuft of fur on the forehead, medium floppy ears reaching the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a short curled tail. No scarf.
```

### [x] 강아지 계열 3단계 — 원본 파일 이름 `dog_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, a small blue sweat drop, 5) one front paw raised, 6) the other front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi puppy with a clearly seated body, still cute and round-faced. Warm caramel-tan fur (#efaa79) with deeper brown shading on the body and haunches, cream muzzle (#fcd3b5), a fuller fluffy cream chest, cream paws, small dark nose, small eyebrow dots, a curly tuft of fur on the forehead, long floppy ears hanging down past the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail. No scarf, no white coat.
```

### [x] 토끼 계열 1단계 — 원본 파일 이름 `rabbit_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flopped down to the sides, a small blue sweat drop on the head, 5) bouncing: squashed low, eyes squeezed shut like > <, laughing, 6) bouncing: lifted up, happy eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby bunny shaped like a fluffy cotton ball, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2) and a softly tufted outline, a small curly tuft on top of the head, two short rounded ears with pink insides. No long ears, no shaggy chest.
```

### [x] 토끼 계열 2단계 — 원본 파일 이름 `rabbit_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Cells 1-4: face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flopped down to the sides, a small blue sweat drop on the head, 5) hopping toward the viewer's left, face still toward the viewer: crouched low with front paws on the ground, 6) hopping toward the viewer's left, face still toward the viewer: stretched out mid-leap with front paws forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi bunny sitting upright, round head and plump oval body. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2) and only a few tiny tufts, a small curly tuft on top of the head, medium-length upright ears with pink insides, short visible front paws, a round puff tail. No shaggy collar or layered chest fur.
```

### [x] 토끼 계열 3단계 — 원본 파일 이름 `rabbit_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Cells 1-4: face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, long ears flopped down to the sides, a small blue sweat drop on the head, 5) hopping toward the viewer's left, face still toward the viewer: crouched low with front paws on the ground, 6) hopping toward the viewer's left, face still toward the viewer: stretched out mid-leap with front paws forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi bunny sitting upright, still cute with a round face, not sleek or realistic. Long tall upright ears with broad pink insides, a small curly tuft on top of the head, fluffy fur on the chest and cheeks, soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2), visible front paws, a round puff tail. No flower or clothing.
```

**격자가 잘 안 나올 때**: `Style:`·`The character:` 줄은 그대로 두고, 6칸 대신 한 칸씩 6번 생성해도 된다. 그때는 `Landscape image ...` 줄과 칸을 설명하는 줄을 `Square image 1024x1024, a single character centered, pose: <칸 설명 하나>.`로 바꾸고, 원본 파일 이름 뒤에 `_1`~`_6`을 붙인다(예: `cat_stage1_1.png`).

## 2-1. 펫 우울 칸 9장 (계열 3 × 단계 3)

> 2026-12-15: 14장 A안 그림이 들어오면 바뀐다. 아래는 지금 앱에 든 그림의 기록.

기분이 30 이하일 때(배고프지 않을 때) 멈춰 있는 동안 보여주는 표정이다. 시트의 7번째 칸으로 붙인다(앱 시트 448×64). 2026-12-01 9장을 만들어 앱에 넣었다.

- 한 장에 한 칸만 그린다. 배고픔 칸(걱정 눈썹·`o` 입·땀방울)과 헷갈리지 않게 **땀방울·눈물 없이** 처진 눈·내려간 입·처진 귀로 우울함을 보여준다.
- 자세는 그 펫의 기본 칸과 같다(몸을 보는 사람 기준 왼쪽으로 살짝 돌림). Claude가 기본 칸과 같은 키·발 높이로 맞춘다.
- 원본 파일 이름: `<species>_stage<N>_sad.png`, 원본 폴더에 넣는다.

### [x] 고양이 계열 1단계 우울 — 원본 파일 이름 `cat_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby kitten shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and just the tip of a tiny tail. Warm apricot-orange fur (#fdab58), cream face, muzzle and belly (#fde1c4), one short darker orange stripe on the forehead, two small rounded triangle ears with cream insides, short dark whisker lines on both cheeks. No separate chest, no large pointed ears, no long tail, no collar or bell.
```

### [x] 고양이 계열 2단계 우울 — 원본 파일 이름 `cat_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi kitten sitting upright, a little taller than a round baby, big round head and small body. Warm apricot-orange fur (#fdab58), two or three short darker orange stripes on the forehead, triangle ears with cream insides, cream muzzle (#fde1c4), a fluffy cream chest tuft, cream paws, short dark whisker lines, a curled tail with a few darker orange bands. No pink inner ears, no stripes on the body or legs, no collar or bell.
```

### [x] 고양이 계열 3단계 우울 — 원본 파일 이름 `cat_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi kitten sitting upright, still cute and round-faced. Large pointed ears with pink insides and cream ear tufts, fur tufts on the cheeks, warm apricot-orange fur (#fdab58) with clear darker orange tabby stripes on the head, back and legs, a big fluffy cream chest ruff (#fde1c4), cream muzzle and paws, short dark whisker lines, a long curved tail with darker orange rings. No collar or bell.
```

### [x] 강아지 계열 1단계 우울 — 원본 파일 이름 `dog_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby puppy shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and just the tip of a tiny tail. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), small dark nose, small eyebrow dots, a curly tuft of fur on top of the head, two short floppy ears: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). No separate chest, no long ears, no scarf.
```

### [x] 강아지 계열 2단계 우울 — 원본 파일 이름 `dog_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi puppy sitting upright, a little taller than a round baby, big round head and small body. Warm caramel-tan fur (#efaa79), cream muzzle (#fcd3b5), a small cream chest tuft, cream paws, small dark nose, a curly tuft of fur on the forehead, medium floppy ears reaching the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a short curled tail. No scarf.
```

### [x] 강아지 계열 3단계 우울 — 원본 파일 이름 `dog_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi puppy with a clearly seated body, still cute and round-faced. Warm caramel-tan fur (#efaa79) with deeper brown shading on the body and haunches, cream muzzle (#fcd3b5), a fuller fluffy cream chest, cream paws, small dark nose, small eyebrow dots, a curly tuft of fur on the forehead, long floppy ears hanging down past the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail. No scarf, no white coat.
```

### [x] 토끼 계열 1단계 우울 — 원본 파일 이름 `rabbit_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby bunny shaped like a fluffy cotton ball, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2) and a softly tufted outline, a small curly tuft on top of the head, two short rounded ears with pink insides. No long ears, no shaggy chest.
```

### [x] 토끼 계열 2단계 우울 — 원본 파일 이름 `rabbit_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi bunny sitting upright, round head and plump oval body. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2) and only a few tiny tufts, a small curly tuft on top of the head, medium-length upright ears with pink insides, short visible front paws, a round puff tail. No shaggy collar or layered chest fur.
```

### [x] 토끼 계열 3단계 우울 — 원본 파일 이름 `rabbit_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi bunny sitting upright, still cute with a round face, not sleek or realistic. Long tall upright ears with broad pink insides, a small curly tuft on top of the head, fluffy fur on the chest and cheeks, soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2), visible front paws, a round puff tail. No flower or clothing.
```

## 3. 감정 아이콘 1장

### [x] 감정 아이콘 — 원본 파일 이름 `emotes.png`
```
Cute kawaii pixel art emote icon set for a virtual pet game: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Readable at 32x32 pixels each.
Genuinely transparent alpha background. No glow, no vignette, no text, no letters, no logos, no watermark. Landscape image 1536x1024 with a 4x2 grid of 8 equal cells, no grid lines, each icon centered in its cell at the same size.
Top row: 1) a red heart, 2) a music note, 3) a small food bowl, 4) "Zzz" sleep symbol drawn as three small Z shapes.
Bottom row: 5) an exclamation mark, 6) a question mark, 7) a sparkle star, 8) two overlapping big pink hearts.
```

## 4. 먹이 9장 (3등급 × 단계 3)

등급별 가격·효과는 같고 메뉴만 단계마다 다르다(PRD 3.3). 저장 위치: 2단계는 `assets/food/<등급>.png`, 1·3단계는 `assets/food/<등급>_s1.png`·`<등급>_s3.png`. 9장 모두 2026-12-01 새 그림체로 만들어 앱에 넣었다. 먹이는 사물이라 눈·입·볼 같은 얼굴을 그리지 않는다(프롬프트에 금지 문장이 있다).

| 등급 | 1단계 | 2단계 | 3단계 |
| --- | --- | --- | --- |
| 기본 (basic) | 젖병 | 기본 사료 | 고급 사료 |
| 간식 (snack) | 과일 퓨레 | 하트 쿠키 | 마카롱 |
| 특별 (special) | 말랑 푸딩 | 딸기 케이크 | 특별 정식 |

### 1단계 메뉴 (아기 음식)

### [x] 젖병 — 원본 파일 이름 `food_basic_s1.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a small round baby milk bottle with a pink nipple cap and white milk inside.
```

### [x] 과일 퓨레 — 원본 파일 이름 `food_snack_s1.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a small round baby bowl of smooth peach-colored fruit puree with a tiny spoon.
```

### [x] 말랑 푸딩 — 원본 파일 이름 `food_special_s1.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a wobbly custard pudding with caramel on top and a little cherry, on a small plate with a sparkle.
```

### 2단계 메뉴

### [x] 기본 사료 — 원본 파일 이름 `food_basic.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a small round pet bowl filled with colorful round food pellets (light brown, green and orange), a generic pet food that suits any small animal.
```

### [x] 하트 쿠키 — 원본 파일 이름 `food_snack.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a heart-shaped cookie with pink icing, a generic treat that suits any small animal (not a bone, not a fish).
```

### [x] 딸기 케이크 — 원본 파일 이름 `food_special.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a festive plate with a small strawberry cake and a little star sparkle.
```

### 3단계 메뉴 (고급)

### [x] 고급 사료 — 원본 파일 이름 `food_basic_s3.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a shiny golden pet bowl filled with colorful premium food pellets and a small green leaf garnish, a generic pet food that suits any small animal.
```

### [x] 마카롱 — 원본 파일 이름 `food_snack_s3.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: two pastel macarons stacked (pink and mint), a generic treat that suits any small animal.
```

### [x] 특별 정식 — 원본 파일 이름 `food_special_s3.png`
```
Cute kawaii pixel art food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
An inanimate food object only: no face, no eyes, no mouth, no blush, no expression, not a character.
Item: a fancy round tray with a small rice ball, an omelet with a ketchup heart, and a few colorful vegetables, no seasonal decorations.
```

## 5. 배경 4장 (기본 방 + 상점 배경 3종)

홈 화면을 가득 채우는 넓은 방이다. 펫은 작게(약 80~112dp) 바닥을 돌아다닌다. 앱은 위아래 UI(포인트·상태 카드·버튼)를 그 위에 얹는다. 앱은 맨 위 줄 아래부터 화면 폭에 맞춰 그린다(좌우를 자르지 않음). 길쭉한 화면에서 모자란 아래쪽은 Claude가 바닥 무늬를 되풀이해 이어 붙인다(`lib/features/home/ui/room_background.dart`). 펫이 눈에 띄도록 배경은 펫보다 외곽선을 얇게, 색을 연하게 한다.

### [x] 기본 방 — 원본 파일 이름 `bg_default.png` (처음부터 장착, 판매 안 함)
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: soft peach wall with a large arched window showing a blue sky with fluffy clouds, warm light-pink wooden floor boards.
```

### [x] 민트 방 — 원본 파일 이름 `bg_mint.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: pastel mint wallpaper with tiny white polka dots, a round window with white curtains, light natural wood floor.
```

### [x] 별밤 방 — 원본 파일 이름 `bg_night.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: soft dusty-blue wall with a big window showing a starry night sky and a crescent moon, a string of small warm lights along the top, lavender wooden floor.
```

### [x] 정원 — 원본 파일 이름 `bg_garden.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty garden for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The sky, a white picket fence and flower bushes fill the upper 30%, the wide lawn fills the lower 70%. A clear line where the fence meets the lawn.
Keep the lawn completely empty and plain so small pets can walk around: no furniture, no objects, no characters, no animals.
Garden: pastel blue sky with fluffy clouds, a white picket fence with small pink and yellow flowers, soft light-green lawn.
```

## 6. 소품 4장

홈 방 바닥 위에 사용자가 놓는다. 펫과 같은 도트 크기(칸 64×64)·외곽선으로 그린다. 배경과 같은 각도(약간 위에서 내려다봄).

### [x] 방석 — 원본 파일 이름 `prop_cushion.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round fluffy pink pet bed cushion with a cream scalloped rim, big enough for a small pet to sit on.
```

### [x] 화분 — 원본 파일 이름 `prop_plant.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a leafy green houseplant in a cream pot with pink stripes.
```

### [x] 장난감 공 — 원본 파일 이름 `prop_ball.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a soft round toy ball with pastel rainbow stripes and a small star pattern, about half the size of the image.
```

### [x] 스탠드 조명 — 원본 파일 이름 `prop_lamp.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small floor lamp with a cream round lampshade and a light-wood stand, its bulb drawn bright but with no glow effect around it.
```

## 7. 프리즈 아이콘 1장 (2026-12-18 프리즈 판매 중단으로 앱에서 뺌)

### [x] 프리즈 — 원본 파일 이름 `item_freeze.png`
```
Cute kawaii pixel art item icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, rounded chunky shapes. Single item centered, square image 1024x1024, readable at 32x32 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no logos, no watermark.
Item: a light-blue ice crystal shaped like a small shield with a white snowflake in the middle and a tiny sparkle.
```

## 8. 앱 아이콘 1장

2026-12-01 새 그림체(고양이 계열 1단계 모습)로 바꿨다. Android 적응형 아이콘 배경색은 그림 테두리 색(`values/ic_launcher_background.xml`)과 맞춘다.

### [x] 앱 아이콘 — 원본 파일 이름 `app_icon.png`
```
App icon, square image 1024x1024, cute kawaii pixel art: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors.
An original baby kitten character, only its head and front paws, peeking up happily from behind a large white checkmark: a round bun-shaped head, warm apricot-orange fur (#fdab58), cream face and muzzle (#fde1c4), one short darker orange stripe on the forehead, small rounded triangle ears with cream insides, big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, pink blush, short dark whisker lines.
Solid warm cream-orange background filling the whole square (not transparent, no vignette), the character centered and filling about 60% of the icon,
simple and readable at small sizes, no text, no letters, no logos, no watermark, no rounded corners.
```

## 9. 시작·펫 고르기·스플래시 그림 4장

시작 화면과 펫 고르기 화면을 꾸미는 도트 그림이다(2026-12-02 사용자 디자인 예시 기준, 장식도 도트). 화면은 이렇게 만든다.

- **스플래시 (앱을 켤 때)**: 먼저 Android 기본 스플래시(크림색 바탕만, 아이콘 자리는 비움, 설정만)가 뜨고, 이어서 앱 안에서 약 2초 동안 스플래시 배경(9-5)·잔디(9-6) 위에 펫 3마리와 '투두펫' 글자를 보여준 뒤 시작 화면이나 홈으로 겹쳐 바뀐다.
- **시작 화면**: 배경(9-1) 위에 '투두펫' 글자, 시작 장면(9-2), 그 위에 펫 3마리(앱이 펫 시트의 기쁨 칸으로 그림), 소개 문구, 시작하기 버튼.
- **펫 고르기**: 배경(9-3) 위에 제목, 펫 카드 3장, 이름 칸, 시작하기 버튼.
- **글자와 펫은 그림에 넣지 않는다.** 글자는 앱이 Jua 글꼴로 쓰고(AI 그림 속 글자는 깨지기 쉬움), 펫은 앱이 펫 시트로 그린다(그림 속 펫은 시트와 모습이 달라짐).
- 배경 2장은 **가운데를 비워 둔다**(글자·카드·버튼 자리). 장식은 가장자리에만.

### [x] 9-1 시작 화면 배경 — 원본 파일 이름 `bg_onboarding_intro.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm. No text, no letters, no numbers, no logos, no watermark, no characters, no animals.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels.
A soft warm cream paper background (#fff8ef) with a very subtle paper texture.
Decorations only near the edges: in the top-left corner a soft peach round blob with a small leafy green sprig; at the bottom-left a soft peach cloud shape; at the bottom-right a gentle light-green hill with a small two-leaf sprout.
Keep the middle 70% of the image completely plain cream so text and buttons can sit on top.
```

### [x] 9-2 시작 장면 — 원본 파일 이름 `scene_intro.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm. No text, no letters, no numbers, no logos, no watermark, no characters, no animals.
Landscape image 1536x1024, genuinely transparent alpha background around the scene. No glow, no ground shadow outside the scene.
A small cozy garden island seen from slightly above: a soft oval patch of light-green grass with a few tiny white daisies.
On the grass: a small cream wooden pet house with a pink roof and a pink paw emblem at the back right, a stack of two books (green and peach) at the left, a pink pet food bowl with brown kibble at the front center-left, a green ball of yarn at the front right, and two small leafy plants behind the grass.
Keep the center of the grass flat and empty for three small pets standing in a row (they are drawn separately).
```

### [x] 9-3 펫 고르기 배경 — 원본 파일 이름 `bg_onboarding_pick.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm. No text, no letters, no numbers, no logos, no watermark, no characters, no animals.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels.
A soft warm cream paper background (#fff8ef) with a very subtle paper texture.
Decorations only near the edges: in the top-left corner a small triangle of pink gingham fabric; in the top-right corner a soft olive-green blob with a small white paw print; at the bottom-left a stack of two books (green and peach) with a ribbon bookmark; at the bottom-right a cozy cream mug with a pink paw print on a pink gingham doily, next to a small leafy plant.
Keep the middle 65% of the image completely plain cream so the title, pet cards and button can sit on top.
```

### [x] 9-4 첫 할일 안내 그림 — 원본 파일 이름 `item_first_todo.png` (선택: 홈 "아직 등록한 할 일이 없어요" 칸의 아이콘)
```
Cute kawaii pixel art: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels.
Genuinely transparent alpha background. No glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Item: a small spiral notepad with a pink gingham tape on top, three checkbox lines with the first box ticked in pink (no words, only short lines), and a pink pencil leaning on the right side, with two tiny sparkles.
```

### 스플래시 (2026-12-02 디자인 예시 기준)

앱을 켤 때 1초쯤 보이는 화면이다. 펫 3마리가 잔디 위에 모여 앉고(강아지가 가운데 뒤, 고양이 왼쪽, 토끼 오른쪽), 아래에 큰 '투두펫' 글자와 발바닥, 분홍 밑줄, "할 일도, 우리 펫도 함께 자라요" 문구. **펫·글자는 앱이 그린다**(펫은 2단계 앉은 모습의 기쁨 칸). 디자인 예시의 스카프·목걸이·리본은 펫 소품 금지 규칙에 따라 넣지 않는다. 그림은 아래 2장만 만든다.

### [x] 9-5 스플래시 배경 — 원본 파일 이름 `bg_splash.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm. No text, no letters, no numbers, no logos, no watermark, no characters, no animals.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels.
A soft warm cream paper background (#fff8ef) with a very subtle paper texture.
Decorations only in the four corners: top-left a large soft peach rounded blob; top-right a thin green leafy sprig with three small coral-red berries; bottom-left a thin green leafy sprig with one coral flower; bottom-right a large soft peach rounded blob with three tiny olive accent lines above it.
Keep the middle 75% of the image completely plain cream so the pets, title and text can sit on top.
```

### [x] 9-6 스플래시 잔디 — 원본 파일 이름 `splash_grass.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm. No text, no letters, no numbers, no logos, no watermark, no characters, no animals.
Landscape image 1536x1024, genuinely transparent alpha background around the grass. No glow, no ground shadow outside the grass.
A soft wide rounded patch of light-green grass seen from slightly above, with a few short grass tufts and four small white daisies with yellow centers around the edges.
Keep the middle of the grass flat and empty for three small pets sitting close together (they are drawn separately). No pet house, no props.
```

## 10. Phase 3-2 그림 (2026-12-07)

F19 새 펫(햄스터·펭귄)과 F20 희귀·에픽 아이템에 쓰는 그림 18장이다. 만드는 방법·규격은 0·1장과 같다(펫 시트 1536×1024 → 앱 448×64, 우울 칸 1024×1024 → 시트 7번째 칸).

- **단계는 3단계까지 (PRD v0.14)**: 4·5단계 그림은 만들지 않는다. 3단계가 마지막 모습이고, 애정도 300·500은 그림 없는 단짝 보상이다.
- **색상은 그리지 않는다**: 펫 색상(F18)은 Claude가 완성된 시트의 털색만 스크립트로 바꿔 만든다(외곽선·눈·볼·귀 속은 그대로). 그래서 새 펫도 기본색 한 벌만 만든다.
- **새 펫 (사용자 결정)**: 햄스터 '햄찌'(꿀색 등 + 크림 배, 볼주머니, 작은 둥근 귀), 펭귄 '펭이'(페리윙클(보라 섞인 파랑) 등 + 크림빛 흰 배, 노란 부리·발, 머리 위 깃털). 상점에서만 입양한다. 걷기 칸은 햄스터 종종걸음(앞발 번갈아), 펭귄 뒤뚱걸음(좌우로 기울며 발 들기). 펭귄은 입 대신 부리 밑에 작은 `w` 웃음선, 우울·배고픔 때 귀 대신 머리 깃털이 처진다. 털색 코드는 원본에서 뽑은 값이 아니라 정한 값이다.
- **희귀·에픽 (사용자 결정)**: 희귀 배경 벚꽃 방·바닷가 테라스, 에픽 배경 구름 위 방, 희귀 소품 작은 텐트·어항·오르골. 등급이 높을수록 그림을 조금 더 꾸미지만 그림체·외곽선 굵기는 같다. 빛 번짐은 넣지 않는다.

### 10-1. 새 펫 시트 6장 (햄스터·펭귄 × 1~3단계)

> 2026-12-15: 14장 A안 그림이 들어오면 바뀐다. 아래는 지금 앱에 든 그림의 기록.

성장 흐름은 기존 계열과 같다: 1단계 엎드린 찐빵 모양 아기, 2단계 앉은(펭귄은 선) 아기, 3단계 특징이 완성된 모습.


### [x] 햄스터 1단계 — 원본 파일 이름 `hamster_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) scurrying: one tiny front paw stepping forward, 6) scurrying: the other tiny front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby hamster shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub, short tiny ears. No seeds, no food, no crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 햄스터 2단계 — 원본 파일 이름 `hamster_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) scurrying: one tiny front paw stepping forward, 6) scurrying: the other tiny front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi baby hamster sitting upright, a little taller than a round baby, big round head and small round body, tiny front paws held together in front of the chest. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub. No seeds, no food. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 햄스터 3단계 — 원본 파일 이름 `hamster_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) scurrying: one tiny front paw stepping forward, 6) scurrying: the other tiny front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi hamster sitting upright, still cute and round-faced, chubby body. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub, extra-puffy cheek pouches, fluffy cream chest fur and small fur tufts on the cheeks, slightly larger round ears. No seeds, no food. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭귄 1단계 — 원본 파일 이름 `penguin_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" beak, head tuft drooping, a small blue sweat drop on the head, 5) waddling: body tilted to the viewer's left, one foot lifted, flippers held out, 6) waddling: body tilted to the viewer's right, the other foot lifted, flippers held out.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby penguin chick shaped like a soft round bun, wider than tall, head and body almost one shape, covered in soft fluffy periwinkle-blue down (#8a8fd0) with a white face, tiny stub flippers and tiny yellow feet, a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, a little fluffy tuft on top of the head. No fish, no crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭귄 2단계 — 원본 파일 이름 `penguin_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" beak, head tuft drooping, a small blue sweat drop on the head, 5) waddling: body tilted to the viewer's left, one foot lifted, flippers held out, 6) waddling: body tilted to the viewer's right, the other foot lifted, flippers held out.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi baby penguin standing upright, a little taller than a round baby, big round head and small round body, fluffy down still on the head. Soft periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet, a tiny tail, short little flippers, a small fluffy tuft on top of the head. No fish. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭귄 3단계 — 원본 파일 이름 `penguin_stage3.png` (2026-12-07 다시 만들기: 첫 생성은 기본·걷기 칸이 윙크·날개 든 자세)
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" beak, head tuft drooping, a small blue sweat drop on the head, 5) waddling: body tilted to the viewer's left, one foot lifted, flippers held out, 6) waddling: body tilted to the viewer's right, the other foot lifted, flippers held out. In cells 1, 4, 5 and 6 both eyes are fully open (no winking). In cells 1-4 both flippers hang down at the sides (no waving); only in cells 5 and 6 are the flippers held slightly out for balance.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still cute and round-faced, smooth feathers with a soft fluffy white chest. Soft periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet, a tiny tail, longer flippers, a tuft of three small feathers on top of the head. No fish. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### 10-2. 새 펫 우울 칸 6장

> 2026-12-15: 14장 A안 그림이 들어오면 바뀐다. 아래는 지금 앱에 든 그림의 기록.

### [x] 햄스터 1단계 우울 — 원본 파일 이름 `hamster_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby hamster shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub, short tiny ears. No seeds, no food, no crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 햄스터 2단계 우울 — 원본 파일 이름 `hamster_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi baby hamster sitting upright, a little taller than a round baby, big round head and small round body, tiny front paws held together in front of the chest. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub. No seeds, no food. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 햄스터 3단계 우울 — 원본 파일 이름 `hamster_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi hamster sitting upright, still cute and round-faced, chubby body. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub, extra-puffy cheek pouches, fluffy cream chest fur and small fur tufts on the cheeks, slightly larger round ears. No seeds, no food. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭귄 1단계 우울 — 원본 파일 이름 `penguin_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, standing still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned beak, head tuft drooping, flippers hanging down, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a baby penguin chick shaped like a soft round bun, wider than tall, head and body almost one shape, covered in soft fluffy periwinkle-blue down (#8a8fd0) with a white face, tiny stub flippers and tiny yellow feet, a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, a little fluffy tuft on top of the head. No fish, no crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭귄 2단계 우울 — 원본 파일 이름 `penguin_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, standing still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned beak, head tuft drooping, flippers hanging down, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi baby penguin standing upright, a little taller than a round baby, big round head and small round body, fluffy down still on the head. Soft periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet, a tiny tail, short little flippers, a small fluffy tuft on top of the head. No fish. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭귄 3단계 우울 — 원본 파일 이름 `penguin_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, standing still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned beak, head tuft drooping, flippers hanging down, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still cute and round-faced, smooth feathers with a soft fluffy white chest. Soft periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet, a tiny tail, longer flippers, a tuft of three small feathers on top of the head. No fish. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### 10-3. 희귀·에픽 배경 3장

5장 배경과 같은 구도다. 바닥은 비워 둔다.


### [x] 벚꽃 방 (희귀) — 상점 id `bg_sakura` — 원본 파일 이름 `bg_sakura.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: soft pink wall with a large window showing cherry blossom trees in full bloom under a pale blue sky, a few small pink petals drawn on the wall near the window, warm light wooden floor boards.
```

### [x] 바닷가 테라스 (희귀) — 상점 id `bg_beach` — 원본 파일 이름 `bg_beach.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: pale sandy-cream wall with a wide open window showing a turquoise sea, a soft sandy shore and a bright sky with fluffy clouds, light-blue and white striped short curtains, pale weathered wooden deck floor.
```

### [x] 구름 위 방 (에픽) — 상점 id `bg_cloud` — 원본 파일 이름 `bg_cloud.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a dreamy room floating above the clouds: pastel lavender-pink wall with small golden star patterns, a big round window showing a pastel rainbow and a distant castle silhouette standing on fluffy clouds, a soft cloud-white floor with a faint pale-blue swirl pattern. Slightly more ornate than an ordinary room, but no glow effects.
```

### 10-4. 희귀 소품 3장

6장 소품과 같은 크기·각도다. 펫이 옆에 서서 행동한다(텐트 쉬기, 어항 구경, 오르골 음표 + 콩콩).


### [x] 작은 텐트 (희귀) — 상점 id `prop_tent` — 원본 파일 이름 `prop_tent.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small cozy pet teepee tent of cream canvas with a pink triangle pattern along the bottom, light wooden poles crossing at the top, the front flaps tied open showing a dark inside, big enough for a small pet.
```

### [x] 어항 (희귀) — 상점 id `prop_aquarium` — 원본 파일 이름 `prop_aquarium.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round glass fish bowl on a little light-wood stand, light-blue water with a few bubbles, green water plants and two tiny simple orange fish with no faces.
```

### [x] 오르골 (희귀) — 상점 id `prop_musicbox` — 원본 파일 이름 `prop_musicbox.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small cream and pink wooden music box with its lid open, a tiny golden comb and cylinder inside, a little golden star on the open lid, a small winding key on the side. No music notes drawn.
```

## 11. 펫 색상 (그리지 않음, 2026-12-07)

펫 색상(PRD 3.8)은 그림을 새로 생성하지 않고, Claude가 완성된 기본색 시트(`assets/pets/<species>/stage<N>.png`)의 털색만 Pillow 스크립트(`tool/art/pet_skins.py`)로 바꿔 `stage<N>_<색>.png`로 저장한다. 외곽선·눈·볼터치·귀 속·땀방울은 그대로라 같은 펫으로 보인다. 무늬가 따로 있는 색(삼색이·흑백 얼룩 등)은 이 방식으로 만들 수 없어 쓰지 않는다.

| 계열 | 원본 진한털 → 밝은털 | 색상 (id) | 바꿀 진한털 → 밝은털 |
| --- | --- | --- | --- |
| 고양이 | `#fca449` → `#fcddbb` (털 hue 21~48°, 줄무늬는 hue 8~21°·채도 0.6 초과) | 회색 줄무늬 `cat_gray` / 까망 `cat_black` / 크림 `cat_cream` | `#9c9aa8`→`#ecebf0` / `#57515e`→`#8f8899` / `#f0c98c`→`#fff3e0` |
| 강아지 | `#e99d68` → `#fbd0b1` (털 hue 18~40°, 진초콜릿 귀는 그대로) | 흰둥이 `dog_white` / 초코 `dog_choco` / 까망 `dog_black` | `#e6ddd2`→`#fffcf7` / `#8f5d45`→`#d8b296` / `#544b4b`→`#a99c92` |
| 토끼 | `#dbc9d2` → `#fdf5f3` (채도 0.2 미만·밝기 0.55 초과) | 회색 `rabbit_gray` / 갈색 `rabbit_brown` / 까망 `rabbit_black` | `#9d99a8`→`#d6d3dd` / `#b98a66`→`#ecd2b8` / `#57515e`→`#857d8c` |

| 햄스터 | `#fcb974` → `#fdddc1` (털 hue 20~40°, 볼터치·귀 속·외곽선은 그대로, 크림 배도 새 밝은털로) | 회색 `hamster_gray` / 초코 `hamster_choco` / 하양 `hamster_white` | `#aaa4b0`→`#efebf1` / `#a26b4c`→`#e6c7ab` / `#ebe2d8`→`#fffbf5` |
| 펭귄 | 등 `#8a8fd0` (hue 215~300°·채도 0.12 초과, 크림 배·노란 부리·발은 그대로) | 까망 `penguin_black` / 하늘 `penguin_sky` / 분홍 `penguin_pink` | 등 색조를 `#5a5c70` / `#7cc1ea` / `#f2a5bf`로 바꾸고 원본 대비 채도·밝기 비율 유지(까망은 그늘이 외곽선과 섞이지 않게 밝기 비율을 0.7제곱으로 덜 어둡게) |

햄스터·펭귄 색상은 2026-12-07에 만들었다.

## 12. 행동 패턴 모션 칸 (Phase 4, 2026-12-09 적용)

> 2026-12-15: 14장 A안 그림이 들어오면 바뀐다. 아래는 지금 앱에 든 그림의 기록.

PRD 3.18 행동 패턴의 모션은 그림 칸을 늘이고·기울이고·튀기는 코드 동작(`lib/features/pet/domain/behavior_rules.dart`)에, 자세가 바뀌는 순간에는 아래 15장(펫 5 × 단계 3)으로 만든 모션 시트 칸을 쓴다(2026-12-09 적용, 보정은 `tool/art/pet_moves.py`). 모션 시트가 없는 계열은 `petMoveArtSpecies`(`lib/features/pet/ui/pet_sprite.dart`)에서 빼면 기본 칸(잠·기지개는 눈 감음, 점프·고유 칸은 기쁨)으로 대신한다.

- **시트 하나에 4칸**: 생성은 2×2(1536×1024), 앱 시트는 `assets/pets/<species>/stage<N>_moves.png` 256×64(1행 × 4칸, 칸 64×64), 칸 순서 `잠 | 기지개 | 점프 | 고유 칸`. 크기·발 높이는 그 펫 기본 시트에 맞춘다(시트마다 배율 하나: 1단계는 잠 칸 너비 = 기본 칸 너비, 2·3단계는 점프 칸 높이 = 기쁨 칸 높이, 펭이는 기지개 칸 높이 = 기쁨 칸 높이. 64px를 넘는 누운 칸만 더 줄임).
- **색상은 그리지 않는다**: 색상 시트는 11장처럼 스크립트로 털색만 바꿔 `stage<N>_moves_<색>.png`로 만든다.
- **원본 파일 이름**: `<species>_stage<N>_moves.png`, 원본 폴더에 넣는다.
- **Zzz·효과선 없음**: Zzz·하트 같은 아이콘은 앱이 감정 아이콘으로 띄운다.

| 칸 | 자세 | 쓰는 모션 |
| --- | --- | --- |
| 잠 | 동그랗게 웅크려 누워 눈 감음 | 웅크려 자기(모든 펫), 꾸벅꾸벅·선 채로 졸기의 마지막 순간 |
| 기지개 | 앞발을 앞으로 쭉 뻗고 엉덩이를 듦(펭이는 발끝으로 서서 날개를 위로) | 기지개, 일어날 때 |
| 점프 | 공중에서 앞발(날개)을 들고 활짝 웃음 | 높이뛰기·높이뛰기 세 번·공중제비·빙글·날개 파닥 높이뛰기·콩콩의 공중 순간 |
| 고유 칸 | 냥이 그루밍(앞발 핥기) / 멍이 배 보이기(누워서 발을 위로) / 토리 두 발로 서서 코 씰룩 / 햄찌 볼 빵빵 / 펭이 배 미끄럼(엎드림) | 그루밍 / 배 보이기(멍이 배부름) / 코 씰룩(토리만, 햄찌 코 씰룩은 기본 칸) / 볼 부풀리기 / 배 미끄럼. 펭이 날개 파닥은 기지개 칸과 기쁨 칸을 번갈아 씀 |

1단계는 엎드린 찐빵 모양이라 기지개·점프도 작은 몸으로 그린다(앞발이 살짝 보이는 정도).

### [x] 냥이(고양이 계열) 1단계 모션 — 고유 칸 그루밍 — 원본 파일 이름 `cat_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a baby kitten shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and just the tip of a tiny tail. Warm apricot-orange fur (#fdab58), cream face, muzzle and belly (#fde1c4), one short darker orange stripe on the forehead, two small rounded triangle ears with cream insides, short dark whisker lines on both cheeks. No separate chest, no large pointed ears, no long tail, no collar or bell.
```

### [x] 냥이(고양이 계열) 2단계 모션 — 고유 칸 그루밍 — 원본 파일 이름 `cat_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi kitten sitting upright, a little taller than a round baby, big round head and small body. Warm apricot-orange fur (#fdab58), two or three short darker orange stripes on the forehead, triangle ears with cream insides, cream muzzle (#fde1c4), a fluffy cream chest tuft, cream paws, short dark whisker lines, a curled tail with a few darker orange bands. No pink inner ears, no stripes on the body or legs, no collar or bell.
```

### [x] 냥이(고양이 계열) 3단계 모션 — 고유 칸 그루밍 — 원본 파일 이름 `cat_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi kitten sitting upright, still cute and round-faced. Large pointed ears with pink insides and cream ear tufts, fur tufts on the cheeks, warm apricot-orange fur (#fdab58) with clear darker orange tabby stripes on the head, back and legs, a big fluffy cream chest ruff (#fde1c4), cream muzzle and paws, short dark whisker lines, a long curved tail with darker orange rings. No collar or bell.
```

### [x] 멍이(강아지 계열) 1단계 모션 — 고유 칸 배 보이기 — 원본 파일 이름 `dog_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) rolling over: lying on its back with the belly up and all four paws in the air, happy face with eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a baby puppy shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and just the tip of a tiny tail. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), small dark nose, small eyebrow dots, a curly tuft of fur on top of the head, two short floppy ears: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). No separate chest, no long ears, no scarf.
```

### [x] 멍이(강아지 계열) 2단계 모션 — 고유 칸 배 보이기 — 원본 파일 이름 `dog_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) rolling over: lying on its back with the belly up and all four paws in the air, happy face with eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi puppy sitting upright, a little taller than a round baby, big round head and small body. Warm caramel-tan fur (#efaa79), cream muzzle (#fcd3b5), a small cream chest tuft, cream paws, small dark nose, a curly tuft of fur on the forehead, medium floppy ears reaching the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a short curled tail. No scarf.
```

### [x] 멍이(강아지 계열) 3단계 모션 — 고유 칸 배 보이기 — 원본 파일 이름 `dog_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) rolling over: lying on its back with the belly up and all four paws in the air, happy face with eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi puppy with a clearly seated body, still cute and round-faced. Warm caramel-tan fur (#efaa79) with deeper brown shading on the body and haunches, cream muzzle (#fcd3b5), a fuller fluffy cream chest, cream paws, small dark nose, small eyebrow dots, a curly tuft of fur on the forehead, long floppy ears hanging down past the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail. No scarf, no white coat.
```

### [x] 토리(토끼 계열) 1단계 모션 — 고유 칸 두 발로 서서 코 씰룩 — 원본 파일 이름 `rabbit_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) standing up on its hind legs, ears straight up, front paws tucked to the chest, curious face with a tiny twitching nose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a baby bunny shaped like a fluffy cotton ball, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2) and a softly tufted outline, a small curly tuft on top of the head, two short rounded ears with pink insides. No long ears, no shaggy chest.
```

### [x] 토리(토끼 계열) 2단계 모션 — 고유 칸 두 발로 서서 코 씰룩 — 원본 파일 이름 `rabbit_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) standing up on its hind legs, ears straight up, front paws tucked to the chest, curious face with a tiny twitching nose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi bunny sitting upright, round head and plump oval body. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2) and only a few tiny tufts, a small curly tuft on top of the head, medium-length upright ears with pink insides, short visible front paws, a round puff tail. No shaggy collar or layered chest fur.
```

### [x] 토리(토끼 계열) 3단계 모션 — 고유 칸 두 발로 서서 코 씰룩 — 원본 파일 이름 `rabbit_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) standing up on its hind legs, ears straight up, front paws tucked to the chest, curious face with a tiny twitching nose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi bunny sitting upright, still cute with a round face, not sleek or realistic. Long tall upright ears with broad pink insides, a small curly tuft on top of the head, fluffy fur on the chest and cheeks, soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2), visible front paws, a round puff tail. No flower or clothing.
```

### [x] 햄찌(햄스터 계열) 1단계 모션 — 고유 칸 볼 빵빵 — 원본 파일 이름 `hamster_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) cheeks puffed up very big and round like stuffed cheek pouches, eyes curved happily.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a baby hamster shaped like a soft round bun, wider than tall, head and body almost one shape, lying low with only tiny stub paws showing. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub, short tiny ears. No seeds, no food, no crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 햄찌(햄스터 계열) 2단계 모션 — 고유 칸 볼 빵빵 — 원본 파일 이름 `hamster_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) cheeks puffed up very big and round like stuffed cheek pouches, eyes curved happily.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi baby hamster sitting upright, a little taller than a round baby, big round head and small round body, tiny front paws held together in front of the chest. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub. No seeds, no food. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 햄찌(햄스터 계열) 3단계 모션 — 고유 칸 볼 빵빵 — 원본 파일 이름 `hamster_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) cheeks puffed up very big and round like stuffed cheek pouches, eyes curved happily.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffier chibi hamster sitting upright, still cute and round-faced, chubby body. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), small round ears with pink insides, round puffy cheek pouches, tiny pink paws, a tiny tail nub, extra-puffy cheek pouches, fluffy cream chest fur and small fur tufts on the cheeks, slightly larger round ears. No seeds, no food. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭이(펭귄 계열) 1단계 모션 — 고유 칸 배 미끄럼 — 원본 파일 이름 `penguin_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing tall on tiptoes with both flippers raised high above the head, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air with both flippers spread wide, eyes curved shut, beak open smiling, 4) belly sliding: lying flat on its belly facing left, flippers stretched back along the body, happy face.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a baby penguin chick shaped like a soft round bun, wider than tall, head and body almost one shape, covered in soft fluffy periwinkle-blue down (#8a8fd0) with a white face, tiny stub flippers and tiny yellow feet, a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, a little fluffy tuft on top of the head. No fish, no crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭이(펭귄 계열) 2단계 모션 — 고유 칸 배 미끄럼 — 원본 파일 이름 `penguin_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing tall on tiptoes with both flippers raised high above the head, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air with both flippers spread wide, eyes curved shut, beak open smiling, 4) belly sliding: lying flat on its belly facing left, flippers stretched back along the body, happy face.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a small chibi baby penguin standing upright, a little taller than a round baby, big round head and small round body, fluffy down still on the head. Soft periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet, a tiny tail, short little flippers, a small fluffy tuft on top of the head. No fish. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

### [x] 펭이(펭귄 계열) 3단계 모션 — 고유 칸 배 미끄럼 — 원본 파일 이름 `penguin_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original character, not resembling any existing game, anime or franchise character.
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing tall on tiptoes with both flippers raised high above the head, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air with both flippers spread wide, eyes curved shut, beak open smiling, 4) belly sliding: lying flat on its belly facing left, flippers stretched back along the body, happy face.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still cute and round-faced, smooth feathers with a soft fluffy white chest. Soft periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet, a tiny tail, longer flippers, a tuft of three small feathers on top of the head. No fish. No crown, no ribbon, no collar, no bell, no scarf, no flower, no jewelry, no clothing.
```

## 13. 테마 배경·소품 (Phase 4, 2026-12-13)

테마 4개(카페·캠핑·겨울 오두막·한옥), 테마마다 배경 1장 + 소품 3장, 모두 16장이다(2026-12-13 모두 적용). 현실에 있는 장소·물건만 쓴다(우주·구름 위 같은 환상 컨셉 없음). 만드는 방법·규격은 0·1장, 구도는 5장(배경)·6장(소품)과 같다. 배경은 세로 1024×1536, 소품은 정사각형 1024×1024. 괄호 안은 펫이 그 소품에서 하는 행동(PRD 3.15)이다.

### 13-1. 카페

### [x] 카페 창가 (일반) — 상점 id `bg_cafe` — 원본 파일 이름 `bg_cafe.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: warm red-brick wall with a big wide window showing a calm small-town street with trees and a cream awning edge at the top, a simple wooden wall shelf holding a few plain cups and a small plant, warm honey-brown wooden floor boards.
```

### [x] 원두 자루 (일반, 냄새 맡기) — 상점 id `prop_coffee_sack` — 원본 파일 이름 `prop_coffee_sack.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small plump burlap coffee bean sack tied at the top with twine, a few brown coffee beans spilling at its foot, plain fabric with no print.
```

### [x] 카페 테이블 (일반, 옆에서 쉬기, 2026-12-29 '원목 테이블과 머그'에서 줄임) — 상점 id `prop_cafe_table` — 원본 파일 이름 `prop_cafe_table.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a tiny round light-wood cafe table on one leg with a cream mug of coffee and a small plate with a slice of pastry on top.
```

### [x] 라탄 침대 (희귀, 쉬기, 2026-12-29 '라탄 바구니 쿠션'에서 줄임) — 상점 id `prop_rattan_bed` — 원본 파일 이름 `prop_rattan_bed.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round woven rattan basket pet bed with a soft beige cushion inside, low rim, big enough for a small pet to curl up in.
```


### 13-2. 캠핑 (지금 있는 작은 텐트도 이 테마)

### [x] 숲속 캠핑장 (희귀) — 상점 id `bg_camp` — 원본 파일 이름 `bg_camp.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty outdoor spot for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The background scenery fills the upper 30%, the wide ground fills the lower 70%. A clear line where the scenery meets the ground.
Keep the ground completely empty and plain so small pets can walk around: no furniture, no objects, no characters, no animals.
Scene: a row of tall pine trees and soft green hills under a pastel evening-blue sky with a few fluffy clouds, a short wooden fence post line between the trees and the ground, soft light-green grass ground with tiny pale flowers.
```

### [x] 모닥불 (희귀, 옆에서 쉬기) — 상점 id `prop_campfire` — 원본 파일 이름 `prop_campfire.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small campfire of a few crossed wooden logs inside a ring of round grey stones, with orange and yellow flames drawn in solid pixel shapes (no glow, no smoke).
```

### [x] 통나무 의자 (일반, 쉬기) — 상점 id `prop_log_stool` — 원본 파일 이름 `prop_log_stool.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a short round tree-stump stool with visible tree rings on the flat top and light bark on the sides, low enough for a small pet to sit on.
```

### [x] 솔방울 더미 (일반, 냄새 맡기) — 상점 id `prop_pinecones` — 원본 파일 이름 `prop_pinecones.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small pile of four brown pinecones with a couple of green pine needles, sitting together on the ground.
```


### 13-3. 겨울 오두막

### [x] 겨울 오두막 (일반) — 상점 id `bg_cabin` — 원본 파일 이름 `bg_cabin.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: warm honey-colored log cabin wall, a square window with a wooden frame showing gently falling snow and snowy pine trees outside, a stone fireplace with a small warm fire built into the wall on one side, a short knitted garland along the top, warm dark-wood floor boards.
```

### [x] 털실 바구니 (일반, 콩콩) — 상점 id `prop_yarn_basket` — 원본 파일 이름 `prop_yarn_basket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small woven basket holding three round balls of yarn in pastel pink, cream and mint, one loose yarn end hanging over the rim.
```

### [x] 체크 담요 (일반, 쉬기) — 상점 id `prop_blanket` — 원본 파일 이름 `prop_blanket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a soft folded red-and-cream checked wool blanket lying flat on the floor, slightly rumpled, big enough for a small pet to lie on.
```

### [x] 무쇠 난로 (희귀, 옆에서 쉬기) — 상점 id `prop_stove` — 원본 파일 이름 `prop_stove.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round black cast-iron wood stove on short legs with a little window showing an orange fire drawn in solid pixel shapes, a short pipe going up and a tiny kettle on top (no glow, no smoke).
```


### 13-4. 한옥

### [x] 한옥 방 (희귀) — 상점 id `bg_hanok` — 원본 파일 이름 `bg_hanok.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a traditional Korean hanok room: cream hanji paper sliding doors with a dark-wood lattice grid on the back wall, a small window opening showing a stone wall and a persimmon tree with orange fruit outside, warm golden-brown polished wooden maru floor with long boards.
```

### [x] 찻상과 다기 (희귀, 옆에서 쉬기) — 상점 id `prop_tea_table` — 원본 파일 이름 `prop_tea_table.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small low dark-wood Korean tea table with a celadon-green teapot and two small cups on top.
```

### [x] 항아리 (일반, 냄새 맡기) — 상점 id `prop_jar` — 원본 파일 이름 `prop_jar.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round brown traditional Korean earthenware jar (onggi) with a lid, glossy dark-brown glaze and a soft highlight.
```

### [x] 제기 (일반, 콩콩) — 상점 id `prop_jegi` — 원본 파일 이름 `prop_jegi.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a Korean jegi shuttlecock toy: a small round coin-like base wrapped in paper with colorful paper strips (red, yellow, blue) fanning upward.
```

## 14. 펫 9종 그림 개편 — A안 v4 (2026-12-16)

모든 펫(지금 앱의 5종 + 새 4종)을 이 장의 프롬프트로 다시 만든다. 그림이 들어오면 2·2-1·10-1·10-2·12장 그림(지금 앱에 든 것)을 바꾼다. 한 종에 단계마다 12칸 한 장씩 3장, 모두 27장. 만드는 방법은 0·1장과 같다. 색상은 그리지 않는다(11장처럼 스크립트).

삐약·냥이 시험(v1 → v3), 27장 1차 결과와 사용자 의견으로 정한 규칙 (2026-12-15~16):
- **얼굴은 계열마다 다르게**: 삐약·펭이는 점 눈 + 부리만(입선·코 없음), 냥이 `ω` 입·코 점, 토리 작은 타원 코 + 작은 입(`x` 모양 아님), 여울 갸름한 눈처럼 그 동물에 맞는 이목구비만 그린다. 모든 펫에 같은 얼굴을 넣지 않는다.
- **상징을 대놓고 그리지 않는다**: 달·해·별 같은 무늬를 몸에 넣지 않는다. 1단계 탄생 표시(털실 공·귀 이불·접힌 귀와 클로버·해바라기 씨·회색빛 솜털·꼬리 이불·알 껍질·꿀단지·등의 사과)만 남기고, 2·3단계는 그 동물의 자연스러운 특징(삐약 볏, 펭이 머리 깃털 등)과 자세로만 표현한다. 성향을 보여 주려고 불필요한 것을 덧붙이지 않는다.
- **애착 물건은 단계를 넘어 이어진다**: 물건이 있는 펫(냥이 털실 공·토리 네잎클로버·햄찌 해바라기 씨·곰곰 꿀단지·도치 사과)은 1단계에서 늘 지니고, 2·3단계에서는 기쁨·잠·고유 칸(3·9·12번)에만 같은 모양으로 작게 나온다. 다른 칸은 손이 비어 있어 걷기·액세서리와 겹치지 않는다. 그 동물이 좋아할 만한 것만 고르고, 머리에 쓰는 물건은 두지 않는다. 멍이·펭이·여울·삐약은 물건 없이 몸의 특징(귀·솜털·꼬리·알 껍질)으로 간다.
- **세 단계가 같은 펫으로 보이게**: 단계마다 크기·비율·자세만 자라고 털색·귀 모양·머리 털 같은 생김새는 그대로 둔다(예: 멍이는 세 단계 모두 곱슬 머리 털 + 길게 처진 귀, 귀를 세우지 않음).
- **몸 부위 수 고정**: 모든 칸에 귀·눈·다리(새는 날개·발)·꼬리 수를 정해 적어, 귀나 손발이 더 생기거나 없어지지 않게 한다. 그래도 생긴 칸은 그 칸만 다시 만들지 말고 시트를 다시 돌린다.
- **고슴도치 가시는 단순하게**: 등 전체를 둥근 모자 모양 한 덩어리로 그리고 테두리만 짧고 둥근 톱니 7~9개, 안쪽 선은 몇 줄만. 밝은 점·털 느낌은 넣지 않는다.
- **펫마다 성격이 보이는 자세**: 기본·눈 감음·기쁨 칸에 그 펫다운 자세를 넣고, 단계가 오르며 성격도 자란다(아래 표). 다른 펫을 고르는 맛이 나게 한다.
- **원본 파일 이름은 지금 앱 그림과 같다.** `D:\Project\01. 기획용\todopet_이미지\픽셀아트\캐릭터_A안\`에 넣는다.
- **만드는 순서**: 한 종씩 1 → 2 → 3단계를 같은 대화창에서 이어 만든다. 그림체가 어긋나면 그 단계 시트를 참고 이미지로 붙이고 "same character, same style"을 덧붙인다.

| 펫 (id) | 1단계 (탄생 표시 · 성격) | 2단계 성격 | 3단계 성격 | 애착 물건 (2·3단계) | 모션 고유 칸 |
| --- | --- | --- | --- | --- | --- |
| 냥이 (`cat`) | 털실 공을 감고 웅크림 · 졸린 응석받이 | 덮치기 직전 말썽꾸러기 | 우아하고 새침 | 라벤더 털실 공 | 그루밍 |
| 멍이 (`dog`) | 몸을 감싼 귀 이불 · 품에 안기는 아기 | 뭐든 신나는 꼬마 | 듬직한 친구 | 없음 (몸의 특징으로) | 배 보이기 |
| 토리 (`rabbit`) | 리본처럼 접힌 귀 + 네잎클로버 · 겁 많은 아기 | 수줍지만 몰래 깡총 | 다정하고 몽글 | 네잎클로버 | 두 발로 서서 코 씰룩 |
| 햄찌 (`hamster`) | 품에 안은 해바라기 씨 · 꼼지락 아기 | 먹보 꼬마 | 느긋한 먹보 | 해바라기 씨 | 볼 빵빵 |
| 펭이 (`penguin`) | 회색빛 솜털 공 · 비틀비틀 아기 | 진지하지만 서툰 꼬마 | 점잖은 신사 | 없음 (몸의 특징으로) | 배 미끄럼 |
| 여울 (`fox`) | 꼬리 이불 · 호기심 아기 | 꾀돌이 꼬마 | 영리하고 장난스러움 | 없음 (몸의 특징으로) | 덮치기 |
| 삐약 (`chick`) | 반쯤 깨진 알 · 호기심 많은 아기 | 가슴 쭉 시끄러운 꼬마 | 뽐내는 아침 새 | 없음 (몸의 특징으로) | 콕콕 쪼기 |
| 곰곰 (`bear`) | 꿀단지를 안음 · 졸린 아기 | 어설픈 느긋함 | 느긋하고 마음 넓음 | 꿀단지 | 발 잡고 흔들흔들 |
| 도치 (`hedgehog`) | 등에 올린 작은 사과 · 작고 겁 많음 | 부끄럼쟁이 | 수줍지만 다정 | 작은 빨간 사과 | 부끄러워 몸 반쯤 말기 |

**한 장에 12칸 (4×3, 1536×1024)**: 앱이 쓰는 11칸(펫 시트 7 + 모션 4) + 먹기 1칸을 한 번에 만든다. 칸이 작아져 그림이 뭉개지거나 칸이 겹치면, 같은 프롬프트를 다시 돌리거나 `docs` 기록의 예전 방식(시트·우울·모션 따로)으로 나눈다. 앱에 넣을 때 스크립트가 칸을 잘라 지금 규격(`stage<N>.png` 1×7, `stage<N>_moves.png` 1×4)으로 만든다. 먹기 칸은 먹이를 줄 때 쓴다.

| 줄 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- |
| 1 | 기본 | 눈 감음 | 기쁨 | 배고픔 |
| 2 | 걷기 1 | 걷기 2 | 우울 | 먹기 |
| 3 | 잠 | 기지개 | 점프 | 고유 동작 |

- **v5 (2026-12-17)**: 27장 2차 결과를 보고 멍이 곱슬 머리 털 없음(매끈한 둥근 머리), 토리 코·입은 떨어진 점 코 + `ω` 입(어느 칸에서도 x 모양 아님), 도치 2·3단계는 실루엣부터 다르게(2단계 길쭉한 몸 + 솟은 가시, 3단계 풍성한 가시 + 뒷발로 서기)·사과는 3·9·12칸에만. 삐약 3단계 볏은 그대로.

### 14-1. 고양이 '냥이' (`cat`)

### [x] 냥이 1단계 12칸 (고유 칸 그루밍) — 원본 파일 이름 `cat_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: curled up loafing with paws tucked under, blinking slowly, 2) eyes closed: dozing with its chin resting on the yarn ball, 3) happy: rolled onto its side batting the yarn ball with one little paw, eyes curved shut, 4) hungry: worried look, ears flattened down, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: lying flat beside the yarn ball, ears drooping, eyes half-closed looking down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) grooming: sitting and licking one raised front paw, eyes closed contentedly. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn kitten shaped like a soft round bun, wider than tall, with tiny stub paws and the tip of a tiny tail. Warm apricot-orange fur (#fdab58), cream face and belly (#fde1c4), two small rounded triangle ears, one short darker orange stripe on the forehead. Birth mark: it is curled around its keepsake, a small soft lavender (#b9acef) yarn ball with one loose strand, about half its body size. Face: big glossy round eyes, a tiny pink nose dot and a small "ω" mouth, two short whisker marks on each cheek, soft pink blush. Personality: sleepy and snuggly. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 냥이 2단계 12칸 (고유 칸 그루밍) — 원본 파일 이름 `cat_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: crouched low with its bottom up and tail twitching, ready to pounce, 2) eyes closed: sitting with a smug little smile, 3) happy: standing on its hind legs batting the yarn ball with both front paws, 4) hungry: worried look, ears flattened down, a small blue sweat drop on the head. Row 2: 5) bouncy prowl with one front paw lifted, 6) bouncy prowl with the other front paw lifted, 7) sad and gloomy: sitting hunched, ears down, tail limp on the floor, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a playful little kitten, big round head, oversized triangle ears with cream insides. Warm apricot-orange fur (#fdab58), two or three soft darker orange stripes on the forehead, cream muzzle and chest (#fde1c4), a thin curly orange tail. Face: big glossy round eyes with a mischievous look, a tiny pink nose dot, a small "ω" mouth, short whisker marks, soft pink blush. Personality: a curious troublemaker, always ready to pounce. Keepsake: a small soft lavender (#b9acef) yarn ball with one loose strand. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 냥이 3단계 12칸 (고유 칸 그루밍) — 원본 파일 이름 `cat_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting elegantly with its tail wrapped neatly around its front paws, chin slightly raised, 2) eyes closed: content, tail tip curling, 3) happy: rubbing its cheek to the side, eyes shut, tail straight up, 4) hungry: worried look, ears flattened down, a small blue sweat drop on the head. Row 2: 5) walking gracefully with one front paw forward and tail up, 6) stepping with the other front paw, 7) sad and gloomy: sitting turned a little away, ears flattened, tail wrapped tightly, eyes looking down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi cat, still round-faced and cute. Large pointed ears with cream ear tufts, warm apricot-orange fur (#fdab58) with soft darker orange tabby stripes on the head, back and tail, a fluffy cream chest (#fde1c4), cream paws, a long fluffy striped tail. Face: half-lidded calm glossy eyes, a tiny pink nose dot, a small "ω" mouth, short whisker marks, soft pink blush. Personality: elegant and a little aloof, but secretly affectionate. Keepsake: a small soft lavender (#b9acef) yarn ball with one loose strand. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### 14-2. 강아지 '멍이' (`dog`)

### [x] 멍이 1단계 12칸 (고유 칸 배 보이기) — 원본 파일 이름 `dog_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting wrapped in its ears, head tilted, looking up adoringly, 2) eyes closed: snuggled deep into its own ears, 3) happy: wiggling happily, tail tip wagging out from under the ears, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: curled small inside its ears, eyes looking up sadly, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) belly up: lying on its back with all four paws up in the air, happy open smile. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn puppy shaped like a soft round bun. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), a smooth rounded head with no tuft, no curls and no hair sticking up. The smooth round head and the two long floppy ears (left light tan, right chocolate brown) are its look in every stage. Birth mark: its two big floppy ears wrap down around its round body like a little blanket so only the face and tiny stub paws peek out: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). Face: big glossy round eyes, a small dark round nose, a small open smiling mouth, small eyebrow dots, soft pink blush. Personality: cuddly and clingy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 멍이 2단계 12칸 (고유 칸 배 보이기) — 원본 파일 이름 `dog_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: play bow: front low, bottom up, tail high, tongue out, 2) eyes closed: panting happily with eyes squeezed shut, 3) happy: jumping up with all four paws off the ground, ears flying, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) excited trot with one front paw kicked high, 6) excited trot with the other paw high, 7) sad and gloomy: lying flat with its chin on the floor, ears spread out, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) belly up: lying on its back with all four paws up in the air, happy open smile.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little puppy with a big head, a round body and a short curled tail. Warm caramel-tan fur (#efaa79), cream muzzle and chest (#fcd3b5), the same smooth rounded head as the baby with no tuft or curls. The same long floppy ears as the baby, both hanging down (never pointed or standing up): the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744); they flap when it moves. Face: big sparkling glossy eyes, a small dark round nose, an open grin with a little pink tongue poking out, small eyebrow dots, soft pink blush. Personality: over-excited and bouncy, happy about everything. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 멍이 3단계 12칸 (고유 칸 배 보이기) — 원본 파일 이름 `dog_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting up straight like a good dog, one front paw raised to shake hands, 2) eyes closed: content, tongue peeking, leaning slightly forward, 3) happy: tongue out in a huge smile, tail up, front paws bouncing, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) trotting happily with one front paw forward, tail wagging up, 6) trotting with the other front paw, 7) sad and gloomy: sitting with head low and ears drooping, tail down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) belly up: lying on its back with all four paws up in the air, happy open smile.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi dog, still round-faced and cute. Warm caramel-tan fur (#efaa79), a fluffy cream chest, muzzle and paws (#fcd3b5), the same smooth rounded head with no tuft or curls, the same long floppy ears hanging past the cheeks (never pointed): viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail. Same breed look as the baby and child stages, only bigger and fluffier. Face: warm glossy round eyes, a small dark round nose, a gentle open smile, small eyebrow dots, soft pink blush. Personality: loyal, warm and eager to help. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### 14-3. 토끼 '토리' (`rabbit`)

### [x] 토리 1단계 12칸 (고유 칸 두 발로 서서 코 씰룩) — 원본 파일 이름 `rabbit_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: hugging the clover close, peeking up shyly, 2) eyes closed: nose twitching, eyes closed, holding the clover, 3) happy: bouncing in place, clover held up, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: hugging the clover tightly, ears flat, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) standing up tall on the hind legs, front paws tucked, nose twitching, ears perked. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bunny shaped like a fluffy cotton ball, with tiny stub paws and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2). Birth mark: its short ears are still folded back over its head like a soft little bow with pink insides, and it hugs a single small four-leaf clover leaf (#8fd08a) to its chest. Face: round glossy eyes, a tiny pink rounded nose like a small dot, and a separate small soft "ω" mouth drawn just below it with a clear gap between them; the nose and mouth never touch or cross and never form an x or cross shape, in every cell including the worried, sad and eating faces (there use a small soft curved mouth), soft pink blush. Personality: timid and sweet. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 토리 2단계 12칸 (고유 칸 두 발로 서서 코 씰룩) — 원본 파일 이름 `rabbit_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: hiding the lower half of its face behind both front paws, peeking out, 2) eyes closed: ears relaxed, little smile, 3) happy: binky: a happy twisting jump in the air, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) crouching to hop toward the viewer's left, 6) hopping up toward the viewer's left, 7) sad and gloomy: sitting small with both ears drooping over its face, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) standing up tall on the hind legs, front paws tucked, nose twitching, ears perked.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a little bunny with a big head and a big round fluffy cotton tail. Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), little front paws. One ear standing up, the other ear still folded over, pink insides. Face: round glossy eyes with a shy look, a tiny pink rounded nose like a small dot, and a separate small soft "ω" mouth drawn just below it with a clear gap between them; the nose and mouth never touch or cross and never form an x or cross shape, in every cell including the worried, sad and eating faces (there use a small soft curved mouth), soft pink blush. Personality: shy but secretly bouncy. Keepsake: a single small four-leaf clover (#8fd08a) on a short stem. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 토리 3단계 12칸 (고유 칸 두 발로 서서 코 씰룩) — 원본 파일 이름 `rabbit_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing on its hind legs with front paws together at its chest, 2) eyes closed: sitting with ears lowered softly behind its head, peaceful, 3) happy: doing a graceful hop, ears swinging, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) crouching to hop toward the viewer's left, 6) hopping up toward the viewer's left, 7) sad and gloomy: sitting with long ears drooping down its back, paws together, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) standing up tall on the hind legs, front paws tucked, nose twitching, ears perked.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi bunny, still round-faced and cute. Long soft upright ears with broad pink insides, soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), fluffy chest and cheeks, visible front paws, a round cotton tail. Face: gentle round glossy eyes, a tiny pink rounded nose like a small dot, and a separate small soft "ω" mouth drawn just below it with a clear gap between them; the nose and mouth never touch or cross and never form an x or cross shape, in every cell including the worried, sad and eating faces (there use a small soft curved mouth), soft pink blush. Personality: gentle and dreamy. Keepsake: a single small four-leaf clover (#8fd08a) on a short stem. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### 14-4. 햄스터 '햄찌' (`hamster`)

### [x] 햄찌 1단계 12칸 (고유 칸 볼 빵빵) — 원본 파일 이름 `hamster_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting up hugging the seed, peeking over it, 2) eyes closed: curled up around the seed, 3) happy: stretching up on tiptoes holding the seed high, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: curled small, hugging the seed tightly, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) cheeks puffed up hugely round, eyes squeezed shut happily, tiny paws on the cheeks. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hamster shaped like a tiny plump grain of rice, with tiny pink stub paws. Honey-gold fur (#f4b55f) on the head and back, cream face and belly (#fde8c8), tiny round ears with pink insides. Birth mark: it hugs its keepsake, a whole sunflower seed almost as big as itself, dark gray (#5b5560) with cream stripes (#efe6d6), held in both tiny paws against its belly (not worn on the head). Face: small shiny black bead eyes, a tiny pink nose, a tiny "ω" mouth, soft pink blush. Personality: tiny and fidgety. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 햄찌 2단계 12칸 (고유 칸 볼 빵빵) — 원본 파일 이름 `hamster_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: both paws pressed to its stuffed cheeks, 2) eyes closed: cheeks puffed, chewing with eyes shut, 3) happy: bouncing with cheeks puffed and paws up, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) scurrying with one tiny paw forward, 6) scurrying with the other paw, 7) sad and gloomy: cheeks deflated, paws hanging, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) cheeks puffed up hugely round, eyes squeezed shut happily, tiny paws on the cheeks.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a chubby little hamster with hugely stuffed round cheek pouches. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), round ears with pink insides, tiny pink paws. Face: small shiny black bead eyes, a tiny pink nose, two tiny front teeth showing in a grin, soft pink blush. Personality: a hungry little foodie. Keepsake: a single sunflower seed, dark gray (#5b5560) with cream stripes (#efe6d6). In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 햄찌 3단계 12칸 (고유 칸 볼 빵빵) — 원본 파일 이름 `hamster_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting back with both paws resting on its round belly, 2) eyes closed: dozing happily, belly up a little, 3) happy: both tiny arms thrown up in joy, cheeks round, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) waddling forward on tiny feet, 6) waddling with the other foot, 7) sad and gloomy: slumped sitting, cheeks flat, belly sagging, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) cheeks puffed up hugely round, eyes squeezed shut happily, tiny paws on the cheeks.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy, very chubby chibi hamster, round as a ball. Honey-gold fur (#f4b55f), cream face, cheeks and belly (#fde8c8), round ears with pink insides, extra-puffy cheek pouches, tiny pink paws, a tiny tail nub. Face: small shiny black bead eyes, a tiny pink nose, a tiny "ω" mouth, soft pink blush. Personality: a relaxed, happy glutton. Keepsake: a single sunflower seed, dark gray (#5b5560) with cream stripes (#efe6d6). In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### 14-5. 펭귄 '펭이' (`penguin`)

### [x] 펭이 1단계 12칸 (고유 칸 배 미끄럼) — 원본 파일 이름 `penguin_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing wobbly, flippers out for balance, 2) eyes closed: dozing while standing, leaning to one side, 3) happy: flapping its stubby flippers, 4) hungry: worried look, head feathers drooping, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: sitting in a small fluffy heap, flippers down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: standing on tiptoes with both flippers raised high above the head, eyes closed happily, 11) jumping for joy: in mid-air, flippers raised, eyes squeezed shut happily, 12) belly sliding: lying flat on its belly with flippers stretched back, happy face. The birth mark stays on in every cell.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn penguin chick, a round ball of thick fluffy baby down. Birth mark: the fluffy down is soft pale gray-periwinkle (#b4b8e6) all over like a winter puffball, with a white face, tiny stub flippers and tiny yellow feet (#f7c35a). Face: small shiny black bead eyes and a tiny yellow beak only (no mouth line, no nose), soft pink blush. Personality: wobbly and dozy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 펭이 2단계 12칸 (고유 칸 배 미끄럼) — 원본 파일 이름 `penguin_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing stiffly at attention, flippers straight down, very serious, 2) eyes closed: standing still, nodding off seriously, 3) happy: flapping both flippers hard, a tiny hop, 4) hungry: worried look, head feathers drooping, a small blue sweat drop on the head. Row 2: 5) clumsy waddle leaning to one side, flippers out, 6) waddle leaning to the other side, 7) sad and gloomy: standing with head bowed and flippers limp, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: standing on tiptoes with both flippers raised high above the head, eyes closed happily, 11) jumping for joy: in mid-air, flippers raised, eyes squeezed shut happily, 12) belly sliding: lying flat on its belly with flippers stretched back, happy face.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a young penguin standing, smooth periwinkle-blue feathers (#8a8fd0) with a few leftover tufts of pale fluffy down, a creamy white face and belly (#f8e8e2), stubby flippers, small yellow feet (#f7c35a). Face: small shiny black bead eyes with a serious look and a tiny yellow beak only (no mouth line, no nose), soft pink blush. Personality: very serious and earnest, but clumsy. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 펭이 3단계 12칸 (고유 칸 배 미끄럼) — 원본 파일 이름 `penguin_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing tall, one flipper raised in a polite salute, 2) eyes closed: standing calmly with flippers folded at its belly, 3) happy: leaning back with flippers spread wide, beak open, 4) hungry: worried look, head feathers drooping, a small blue sweat drop on the head. Row 2: 5) neat waddle leaning to one side, 6) neat waddle leaning to the other side, 7) sad and gloomy: standing with head low, flippers hanging, belly slumped, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: standing on tiptoes with both flippers raised high above the head, eyes closed happily, 11) jumping for joy: in mid-air, flippers raised, eyes squeezed shut happily, 12) belly sliding: lying flat on its belly with flippers stretched back, happy face.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still round and cute, smooth periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and soft round belly (#f8e8e2), small yellow feet (#f7c35a), a small tuft of three feathers on top of the head. Face: shiny black bead eyes with a white highlight and a small yellow beak only (no mouth line, no nose), soft pink blush. Personality: dignified and polite. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### 14-6. 여우 '여울' (`fox`)

### [x] 여울 1단계 12칸 (고유 칸 덮치기) — 원본 파일 이름 `fox_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: peeking out from its tail blanket with a little smile, 2) eyes closed: snoozing inside its tail, 3) happy: tail blanket slipping off as it wiggles happily, 4) hungry: worried look, ears flattened down, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: hidden deep inside its tail, only sad eyes peeking out, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) pouncing: diving down head-first in a playful arc with both front paws tucked together and the tail up, eyes bright and smiling. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn fox kit. Birth mark: it is curled up so its own huge fluffy tail (bigger than its body, white tip) wraps all the way around it like a blanket, only the face, two small pointed ears with dark brown tips (#5a2e1c) and tiny stub paws peeking out. Warm rusty red-orange fur (#e8743b), creamy white muzzle and cheeks (#fdeee0). Face: glossy round eyes, a small black nose, a small sly smile, soft pink blush. Personality: curious and cozy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 여울 2단계 12칸 (고유 칸 덮치기) — 원본 파일 이름 `fox_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: crouched, peeking with a sly grin, tail swishing, 2) eyes closed: eyes closed with a smug grin, 3) happy: spinning in a circle chasing its own tail, 4) hungry: worried look, ears flattened down, a small blue sweat drop on the head. Row 2: 5) sneaky tiptoe trot with one paw lifted, 6) sneaky tiptoe trot with the other paw, 7) sad and gloomy: sitting with ears flat, tail dragging on the floor, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) pouncing: diving down head-first in a playful arc with both front paws tucked together and the tail up, eyes bright and smiling.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a little fox kit with a big head, extra-big pointed ears with dark brown tips (#5a2e1c). Warm rusty red-orange fur (#e8743b), creamy white muzzle, cheeks and chest (#fdeee0), short dark brown socks on the front paws, one big fluffy tail with a white tip. Face: sly almond-shaped glossy eyes, a small black nose, a mischievous grin, soft pink blush. Personality: a sly little trickster. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 여울 3단계 12칸 (고유 칸 덮치기) — 원본 파일 이름 `fox_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting with the big tail wrapped in front, head tilted with a knowing smile, 2) eyes closed: one eye closed in a playful wink, 3) happy: pounce-ready stance, bottom up, tail high, grinning, 4) hungry: worried look, ears flattened down, a small blue sweat drop on the head. Row 2: 5) light trot with one front paw forward, tail flowing, 6) light trot with the other front paw, 7) sad and gloomy: sitting with the tail hugged to its chest, ears low, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) pouncing: diving down head-first in a playful arc with both front paws tucked together and the tail up, eyes bright and smiling.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi fox, still round-faced and cute. Large pointed ears with dark brown backs and tips (#5a2e1c), a soft white cheek ruff and fluffy white chest (#fdeee0), warm rusty red-orange fur (#e8743b), dark brown socks, a very big bushy tail with a white tip. Face: sly almond-shaped glossy eyes with long lashes, a small black nose, a knowing little smile, soft pink blush. Personality: clever, charming and playful. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### 14-7. 병아리 '삐약' (`chick`)

### [x] 삐약 1단계 12칸 (고유 칸 콕콕 쪼기) — 원본 파일 이름 `chick_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing tall in its shell with tiny wings out, head tilted curiously, 2) eyes closed: dozing with the shell cap slipping forward, 3) happy: beak open in a cheerful chirp, both tiny wings flapping up, 4) hungry: worried look, head tufts drooping, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: sunk low into its shell, cap pulled down, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: standing on tiptoes with both little wings stretched up high, eyes closed happily, 11) jumping for joy: in mid-air, wings spread, eyes squeezed shut happily, beak open, 12) pecking: leaning forward with the beak tapping the ground, little tail up. The birth mark stays on in every cell.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn chick still half inside its egg. Birth mark: the bottom half of a white eggshell (#fbf6ec) with a zigzag cracked edge worn like round little pants, and a small zigzag piece of the top shell sitting on its head like a tiny cap. Fluffy lemon-yellow down (#ffd95a), tiny stub wings poking out of the shell, tiny orange feet (#f59a3c) peeking out at the bottom. Face: two small shiny black bead eyes and a small orange beak only (no mouth line, no nose, no teeth), soft pink blush. Personality: bright, curious and a little clumsy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 삐약 2단계 12칸 (고유 칸 콕콕 쪼기) — 원본 파일 이름 `chick_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: chest puffed out proudly, wings at its sides, feet planted wide, 2) eyes closed: standing on one foot, dozing, 3) happy: beak wide open chirping loudly, wings spread wide, little jump, 4) hungry: worried look, head tufts drooping, a small blue sweat drop on the head. Row 2: 5) hopping forward with both little wings flapping open, 6) landing with one foot forward, wings tucked, 7) sad and gloomy: standing with wings drooping, head tufts flat, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: standing on tiptoes with both little wings stretched up high, eyes closed happily, 11) jumping for joy: in mid-air, wings spread, eyes squeezed shut happily, beak open, 12) pecking: leaning forward with the beak tapping the ground, little tail up.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious round chick with messy fluffy lemon-yellow down (#ffd95a) sticking up in tufts, a creamy belly (#fff2b8), little wings, sturdy orange feet (#f59a3c). Only a small zigzag ring of white eggshell (#fbf6ec) is left around its bottom. Face: two shiny black bead eyes and a small orange beak only (no mouth line, no nose, no teeth), soft pink blush. Personality: noisy and energetic, always puffing its chest out. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 삐약 3단계 12칸 (고유 칸 콕콕 쪼기) — 원본 파일 이름 `chick_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing proudly with chest out and both wings on its hips, 2) eyes closed: chin up, enjoying the sun, 3) happy: wings raised high, beak open in a big cheerful call, 4) hungry: worried look, head tufts drooping, a small blue sweat drop on the head. Row 2: 5) strutting forward with one foot, wings slightly open, 6) strutting with the other foot, 7) sad and gloomy: standing with wings hanging, comb drooping, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: standing on tiptoes with both little wings stretched up high, eyes closed happily, 11) jumping for joy: in mid-air, wings spread, eyes squeezed shut happily, beak open, 12) pecking: leaning forward with the beak tapping the ground, little tail up.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a plump young bird standing upright, smooth lemon-yellow feathers (#ffd95a) with a fluffy cream chest (#fff2b8), rounded wings, a perky little fan of tail feathers, orange feet (#f59a3c), a small soft orange-red comb (#f2706b) on top of the head. Face: two shiny black bead eyes with a white highlight and a small orange beak only (no mouth line, no nose, no teeth), soft pink blush. Personality: proud, sunny morning bird. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### 14-8. 곰 '곰곰' (`bear`)

### [x] 곰곰 1단계 12칸 (고유 칸 발 잡고 흔들흔들) — 원본 파일 이름 `bear_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: lying with its chin resting on the honey pot, blinking slowly, 2) eyes closed: fast asleep curled around the honey pot, 3) happy: rolling onto its back holding the honey pot up, licking its lips, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: curled around the honey pot, peeking into it sadly, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) sitting on its bottom holding its own hind feet with its front paws, rocking happily, eyes curved shut. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bear cub shaped like a tiny soft bean-shaped bun, with tiny stub paws. Soft chestnut-brown fur (#a8683c), small round ears with cream insides. Birth mark: it hugs its keepsake, a small round honey pot (warm clay brown #c98a4b) about as big as its head, with a little golden honey drip (#f6c445) over the rim, and a dab of honey on its muzzle. No label, no letters on the pot. Face: small round black eyes, a cream muzzle with a dark brown nose, a tiny smile, soft pink blush. Personality: sleepy and calm. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 곰곰 2단계 12칸 (고유 칸 발 잡고 흔들흔들) — 원본 파일 이름 `bear_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting on its bottom with legs stuck out, scratching its head, 2) eyes closed: nodding off while sitting, 3) happy: clapping its paws together, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) plodding forward clumsily on one foot, 6) plodding on the other foot, 7) sad and gloomy: sitting slumped forward, paws limp, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) sitting on its bottom holding its own hind feet with its front paws, rocking happily, eyes curved shut.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a chubby bear cub with an oversized round head, soft chestnut-brown fur (#a8683c), round ears with cream insides, soft paws, a round cream belly patch (#f3d9b1). Face: small round black eyes, a cream muzzle with a big dark brown nose, an easygoing grin, soft pink blush. Personality: easygoing and a little clumsy. Keepsake: a small round honey pot, warm clay brown (#c98a4b) with a golden honey drip (#f6c445), no label or letters. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 곰곰 3단계 12칸 (고유 칸 발 잡고 흔들흔들) — 원본 파일 이름 `bear_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: lounging back on its bottom, one paw resting on its round belly, 2) eyes closed: snoozing upright, head tilted, 3) happy: waving one big paw with a wide smile, 4) hungry: worried look, ears drooping, a small blue sweat drop on the head. Row 2: 5) lumbering forward with one big paw, 6) lumbering with the other paw, 7) sad and gloomy: sitting hunched, head low, belly slumped, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) sitting on its bottom holding its own hind feet with its front paws, rocking happily, eyes curved shut.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, big chubby chibi bear, still round-faced and cute, fluffy cheek tufts, soft chestnut-brown fur (#a8683c), round ears with cream insides, a big round cream belly patch (#f3d9b1), big soft paws with cream pads, a tiny round tail. Face: small round sleepy-looking black eyes, a cream muzzle with a big dark brown nose, a relaxed smile, soft pink blush. Personality: laid-back and big-hearted. Keepsake: a small round honey pot, warm clay brown (#c98a4b) with a golden honey drip (#f6c445), no label or letters. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): held in the paws, hugged, or lying right beside it. In every other cell the paws are empty and it is not drawn. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### 14-9. 고슴도치 '도치' (`hedgehog`)

### [x] 도치 1단계 12칸 (고유 칸 부끄러워 몸 반쯤 말기) — 원본 파일 이름 `hedgehog_stage1_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: sitting shyly, glancing up at the apple on its back, 2) eyes closed: dozing with the apple still balanced on its back, 3) happy: hopping up with tiny paws raised, the apple wobbling on its back, 4) hungry: worried look, spines flattened down, a small blue sweat drop on the head. Row 2: 5) wobbly baby hop, squished down a little, 6) small hop up off the ground, 7) sad and gloomy: sitting small and hunched, the apple slipped beside it, eyes down, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) shy half curl: curled halfway into a ball, peeking out with blushing cheeks and shy eyes. The birth mark stays on in every cell.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hedgehog shaped like a small round bun, with a soft cream face (#fbe6cf), tiny round ears, and tiny stub feet. Its back is a smooth soft pale-brown hood (#c9a787) with only a gently wavy edge, no spikes yet. Birth mark: its keepsake, a tiny shiny red apple (#e8604c) with one green leaf, sits balanced on top of its back. Face: small shiny black eyes, a tiny black button nose, a tiny mouth, soft pink blush. Personality: tiny and timid. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 도치 2단계 12칸 (고유 칸 부끄러워 몸 반쯤 말기) — 원본 파일 이름 `hedgehog_stage2_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing on all four short legs, oval body, spines up, peeking up shyly, 2) eyes closed: sitting with eyes closed and spines relaxed, 3) happy: hopping up with a small brave smile, paws up, 4) hungry: worried look, spines flattened down, a small blue sweat drop on the head. Row 2: 5) pattering forward with one tiny foot, 6) pattering with the other foot, 7) sad and gloomy: curled tightly into a ball, one sad eye peeking, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) shy half curl: curled halfway into a ball, peeking out with blushing cheeks and shy eyes.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a little hedgehog, clearly bigger and longer than the baby: its body is now an oval, longer than tall, with short legs visible under it (the baby was a small round bun with legs hidden). A soft cream face and belly (#fbe6cf), round ears, tiny pink paws. Its back is one simple rounded warm brown spine coat (#9c7356), outlined by a zigzag edge of about 7 short rounded points standing up (the baby had a smooth hood with no points), with only 2 or 3 simple spine lines inside. Its silhouette must look clearly different from the baby: an oval with a zigzag back, not a round bun. No light dots, no speckles, not hairy, not sharp. Face: small shiny black eyes with a shy look, a tiny black button nose, a tiny mouth, deep pink blush. Personality: very shy, easily startled. Keepsake: a tiny shiny red apple (#e8604c) with one green leaf. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): on its back, held in the paws, or lying right beside it. In the other nine cells (1, 2, 4, 5, 6, 7, 8, 10, 11) there is NO apple at all, not on the back and not nearby. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 도치 3단계 12칸 (고유 칸 부끄러워 몸 반쯤 말기) — 원본 파일 이름 `hedgehog_stage3_all.png`
```
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 4 columns and 3 rows of 12 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) neutral: standing up on its hind legs, front paws together at its chest, shy smile, 2) eyes closed: standing upright, eyes closed with a soft blushing smile, 3) happy: standing upright and doing a small happy twirl, paws raised, 4) hungry: worried look, spines flattened down, a small blue sweat drop on the head. Row 2: 5) pattering forward with one tiny foot, 6) pattering with the other foot, 7) sad and gloomy: sitting curled forward, spines flat, paws over its face, eyebrows slanted sadly, no tears, 8) eating: happily munching with cheeks full, eyes curved shut (no food or bowl drawn). Row 3: 9) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 10) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily, 11) jumping for joy: in mid-air, front paws raised, eyes squeezed shut happily, 12) shy half curl: curled halfway into a ball, peeking out with blushing cheeks and shy eyes.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, plump chibi hedgehog, clearly larger than the child, still round-faced and cute, a soft cream face and belly (#fbe6cf), round ears, tiny pink paws. Its back is one big, full, puffed-up warm brown spine coat (#9c7356) that frames the head from behind like a round mane, outlined by a zigzag edge of about 11 short rounded points, with only a few simple spine lines inside. It often stands upright on its hind legs (cells 1, 2 and 3), so its silhouette is taller and clearly different from the child's low oval body. No light dots, no speckles, not hairy, not sharp; it reads clearly as a hedgehog by the zigzag outline alone. Face: small shiny black eyes with a gentle look, a tiny black button nose, a tiny smile, deep pink blush. Personality: shy but warm-hearted. Keepsake: a tiny shiny red apple (#e8604c) with one green leaf. In this sheet it appears ONLY in cells 3 (happy), 9 (sleeping) and 12 (special move): on its back, held in the paws, or lying right beside it. In the other nine cells (1, 2, 4, 5, 6, 7, 8, 10, 11) there is NO apple at all, not on the back and not nearby. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

## 15. 테마 배경·소품 2차 (Phase 4, 2026-12-13)

테마 4개(피서·놀이방·서재·온실), 테마마다 배경 1장 + 소품 3장, 모두 16장이다. 13장과 같은 규칙(현실에 있는 장소·물건만, 바닥은 비워 둠)이다. 배경 바닥은 결이 한 점으로 모이지 않게(바닥 판자는 가로로) 그리면 긴 화면에서 이어 붙이기 좋다. 괄호 안은 펫 행동(PRD 3.15).

### 15-1. 피서

### [x] 계곡 평상 (희귀) — 상점 id `bg_valley` — 원본 파일 이름 `bg_valley.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty outdoor spot for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The background scenery fills the upper 30%, the wide ground fills the lower 70%. A clear line where the scenery meets the ground.
Keep the ground completely empty and plain so small pets can walk around: no furniture, no objects, no characters, no animals.
Scene: a cool summer valley: a clear shallow stream with smooth round rocks and green maple trees in the background under a bright sky, a wide wooden Korean pyeongsang platform deck as the ground with long horizontal boards, a few small green leaves near the edge.
```

### [x] 수박 반통 (일반, 냄새 맡기) — 상점 id `prop_watermelon` — 원본 파일 이름 `prop_watermelon.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: half of a round watermelon lying cut side up, bright red flesh with black seeds and a striped green rind.
```

### [x] 물놀이 튜브 (일반, 콩콩) — 상점 id `prop_swim_ring` — 원본 파일 이름 `prop_swim_ring.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round inflatable swim ring with pastel pink and white stripes, lying flat on the ground.
```

### [x] 선풍기 (희귀, 옆에서 쉬기) — 상점 id `prop_fan` — 원본 파일 이름 `prop_fan.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small retro electric floor fan with a mint-green round cage and soft cream base, its blades drawn still (no motion lines).
```


### 15-2. 놀이방

### [x] 놀이방 (일반) — 상점 id `bg_playroom` — 원본 파일 이름 `bg_playroom.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: pastel butter-yellow wall with soft white cloud and star shapes painted on it, a round window with a rainbow-striped curtain, a soft floor of pastel puzzle foam mats in mint, pink, yellow and blue squares laid in a simple straight grid.
```

### [x] 미끄럼틀 (희귀, 콩콩) — 상점 id `prop_slide` — 원본 파일 이름 `prop_slide.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small pastel plastic toddler slide with a short mint ladder and a pink slide, rounded edges.
```

### [x] 볼풀 (일반, 쉬기) — 상점 id `prop_ball_pit` — 원본 파일 이름 `prop_ball_pit.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round inflatable ball pit with a soft blue rim, filled with little pastel balls in pink, yellow, mint and white, big enough for a small pet to sit in.
```

### [x] 블록 더미 (일반, 냄새 맡기) — 상점 id `prop_blocks` — 원본 파일 이름 `prop_blocks.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small stack of chunky wooden toy blocks in pastel red, yellow, blue and green, plain with no letters or numbers.
```


### 15-3. 서재

### [x] 서재 (일반) — 상점 id `bg_study` — 원본 파일 이름 `bg_study.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: warm deep-green wall with a tall wooden bookshelf full of colorful book spines (no letters), a window with soft afternoon light and a small framed landscape painting, warm walnut wooden floor with long horizontal boards.
```

### [x] 빈백 소파 (일반, 쉬기) — 상점 id `prop_beanbag` — 원본 파일 이름 `prop_beanbag.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a soft round mustard-yellow bean bag chair, slightly squished in the middle, big enough for a small pet to curl up on.
```

### [x] 책 더미 (일반, 냄새 맡기) — 상점 id `prop_books` — 원본 파일 이름 `prop_books.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small stack of four hardcover books in muted red, green, blue and cream, slightly uneven, plain covers with no letters.
```

### [x] 축음기 (희귀, 옆에서 쉬기, 2026-12-29 '레코드 플레이어'에서 줄임) — 상점 id `prop_record_player` — 원본 파일 이름 `prop_record_player.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small vintage record player in a wooden case with an open lid, a black vinyl record and a little silver arm, on short legs.
```


### 15-4. 온실

### [x] 유리 온실 (희귀) — 상점 id `bg_greenhouse` — 원본 파일 이름 `bg_greenhouse.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a sunny glass greenhouse: white-framed glass panes on the back wall showing a soft blue sky, hanging pots with trailing green plants and shelves of small potted plants along the wall, a warm terracotta tile floor laid in a simple straight grid.
```

### [x] 물뿌리개 (일반, 콩콩) — 상점 id `prop_watering_can` — 원본 파일 이름 `prop_watering_can.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small vintage metal watering can in soft sage green with a long spout and a round handle.
```

### [x] 꽃 바구니 (일반, 냄새 맡기) — 상점 id `prop_flower_basket` — 원본 파일 이름 `prop_flower_basket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small woven basket full of fresh flowers in pink, yellow and white with green leaves.
```

### [x] 나무 벤치 (희귀, 쉬기) — 상점 id `prop_garden_bench` — 원본 파일 이름 `prop_garden_bench.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small low wooden garden bench with slatted seat and back in warm light wood, big enough for a small pet to sit on.
```


## 16. 펫 액세서리 (Phase 5-4, PRD 3.27)

> 2026-12-23 앱에서 뺌: 동작 칸마다 머리 모양·각도가 달라 어떤 그림을 얹어도 어색해서 걸음 자국·주변 반짝임·생각 풍선·전용 자리로 바꿈(19장). 아래 그림은 원본 폴더에만 남긴다. 17장의 계절 한정 액세서리도 같다.


펫 그림 위에 앱이 겹쳐 그리는 액세서리 12개다(포인트 8개, 발자국 교환 4개). 펫 그림에는 넣지 않는다. 안경처럼 얼굴 위에 놓이는 것은 계열마다 얼굴(부리 등)·칸마다 눈 위치가 달라 넣지 않고, **머리 위(모자·리본·관)**와 **목(목도리·넥타이·목걸이)** 두 자리만 쓴다.


- 규격: 정사각형 1024×1024, 투명 배경, 액세서리 하나만(머리·캐릭터 없이). 앱 규격 32×32(먹이 아이콘과 같은 방식으로 줄임, `tool/art/icons.py`).
- 각도: 펫과 같은 3/4 자세(보는 사람 기준 왼쪽으로 살짝 돌림). 펫이 오른쪽으로 걸을 때는 앱이 펫과 함께 좌우 반전한다.
- 머리 자리: 그림 아래 끝이 머리에 닿는 부분(둥근 머리 윗면처럼 살짝 둥글게). 크기는 작은 둥근 머리 폭 정도.
- 목 자리: 앞쪽 반만 보이는 낮고 넓은 띠(가로가 세로의 약 3배). 뒤쪽·목 안쪽은 그리지 않는다.
- 앱이 칸마다 머리 위·목 위치 표(스크립트로 만듦)에 맞춰 크기·위치를 정한다. 누운 칸(잠·배 보이기 등)에서는 목 액세서리를 숨길 수 있다.
- 하나씩 만든다(12장). 펫 시트와 같은 대화창에서 만들 필요는 없지만, 같은 그림체 문장(`Cute kawaii pixel art game accessory:` 줄)은 고치지 않는다.
- 가격·이름은 초기값(PRD 3.27·결정 기록에 확정할 때 함께 정함). 파일은 원본 폴더 `액세서리\`에 넣는다.


### [x] 딸기 꼭지 모자 (머리, 포인트 150P) — id `acc_strawberry_cap` — 원본 파일 이름 `acc_strawberry_cap.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a tiny cap made of a green strawberry calyx: five short rounded green leaves spreading out flat with a little green stem standing up in the middle.
```

### [x] 분홍 리본 (머리, 포인트 150P) — id `acc_pink_ribbon` — 원본 파일 이름 `acc_pink_ribbon.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a soft pastel pink satin bow ribbon with two rounded loops and two short tails, a small knot in the middle, tilted a little to one side.
```

### [x] 데이지 화관 (머리, 포인트 200P) — id `acc_daisy_crown` — 원본 파일 이름 `acc_daisy_crown.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small ring-shaped flower crown of five white daisies with yellow centers and a few tiny green leaves, seen from the front so it looks like a gentle arc of flowers.
```

### [x] 방울 니트 비니 (머리, 포인트 250P) — id `acc_knit_beanie` — 원본 파일 이름 `acc_knit_beanie.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small cozy knitted beanie in warm mustard yellow with a folded cream ribbed brim and a big fluffy cream pom-pom on top, simple knit texture lines.
```

### [x] 밀짚모자 (머리, 포인트 300P) — id `acc_straw_hat` — 원본 파일 이름 `acc_straw_hat.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small round straw sun hat with a wide gently drooping brim and a soft red ribbon band around the crown, simple woven straw texture.
```

### [x] 빨간 목도리 (목, 포인트 200P) — id `acc_red_scarf` — 원본 파일 이름 `acc_red_scarf.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would be worn around the neck of a small round cute pet seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets): a short gently curved front band, only the front half that would be visible, no back part, no neck inside it, wide and low (about three times wider than tall).
Accessory: a cozy knitted red scarf wrapped once, with one short fringed end hanging down at the front, simple knit stripes in a slightly darker red.
```

### [x] 나비넥타이 (목, 포인트 200P) — id `acc_bow_tie` — 원본 파일 이름 `acc_bow_tie.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would be worn around the neck of a small round cute pet seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets): a short gently curved front band, only the front half that would be visible, no back part, no neck inside it, wide and low (about three times wider than tall).
Accessory: a small navy blue bow tie with tiny white polka dots and a thin navy band, just the front bow and a little of the band on each side.
```

### [x] 작은 금관 (머리, 포인트 400P) — id `acc_gold_crown` — 원본 파일 이름 `acc_gold_crown.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a tiny shiny gold crown with five rounded points, each tipped with a small round bead, a small pink gem in the middle front, soft gold highlights.
```

### [x] 별 고깔 모자 (머리, 교환소 발자국 25개) — id `acc_star_hat` — 원본 파일 이름 `acc_star_hat.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small soft pointed party-style cone hat in deep periwinkle blue with tiny cream stars, the tip drooping a little to one side with a small cream pom-pom.
```

### [x] 하트 목걸이 (목, 교환소 발자국 15개) — id `acc_heart_locket` — 원본 파일 이름 `acc_heart_locket.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would be worn around the neck of a small round cute pet seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets): a short gently curved front band, only the front half that would be visible, no back part, no neck inside it, wide and low (about three times wider than tall).
Accessory: a thin delicate gold chain with a small rounded gold heart locket hanging in the middle front, a tiny pink highlight on the heart.
```

### [x] 도토리 모자 (머리, 교환소 발자국 10개) — id `acc_acorn_cap` — 원본 파일 이름 `acc_acorn_cap.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a tiny acorn cap used as a hat: a rounded brown scaly cup shape upside down with a short curly stem on top, warm chestnut browns.
```

### [x] 꽃잎 깃 (목, 교환소 발자국 20개) — id `acc_petal_collar` — 원본 파일 이름 `acc_petal_collar.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would be worn around the neck of a small round cute pet seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets): a short gently curved front band, only the front half that would be visible, no back part, no neck inside it, wide and low (about three times wider than tall).
Accessory: a small round collar made of overlapping soft pastel petals in pink, peach and cream, like a gentle flower ruff, only the front half.
```

## 17. 계절·기념일 한정 (Phase 5-5, PRD 3.28)

기간마다 소품 2개 + 액세서리 1개, 7기간 21장과 교환소 한정 소품 3장, 모두 24장이다. 소품은 13·15장, 액세서리는 16장과 같은 규칙·그림체 문장이다(소품 64×64, 액세서리 32×32, 투명 배경, 물건 하나만). 괄호 안은 소품의 펫 행동(PRD 3.15: 쉬기·냄새 맡기·콩콩·옆에서 쉬기)이나 액세서리 자리(머리·목).

- 현실에 있는 물건만, 글자·숫자·로고 없이. 기념일 물건은 한국 명절 느낌(복주머니·윷·송편·조바위 등)으로, 무섭거나 종교 상징이 강한 것은 넣지 않는다.
- 가격은 초기값(구현 승인 때 확정): 한정 소품 120~200P, 한정 액세서리 250P, 교환소 소품 20~30발자국. 기간은 결정 기록에 정한다(설날·추석은 음력이라 앱 안 날짜 표).
- 파일은 소품은 원본 폴더 `소품\`, 액세서리는 `액세서리\`에 넣는다.

### 17-1. 봄 (3~5월)

### [x] 튤립 화분 (냄새 맡기, 150P) — 상점 id `prop_tulips` — 원본 파일 이름 `prop_tulips.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small round terracotta pot with three tulips in soft pink, yellow and red, green leaves.
```

### [x] 피크닉 매트 (쉬기, 180P) — 상점 id `prop_picnic_mat` — 원본 파일 이름 `prop_picnic_mat.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small square picnic blanket with a soft pink and white gingham check pattern, lying flat with one corner slightly folded, a tiny wicker basket on one corner.
```

### [x] 벚꽃 머리핀 (머리, 250P) — id `acc_sakura_pin` — 원본 파일 이름 `acc_sakura_pin.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small cluster of three pale pink cherry blossoms with five rounded petals each and two tiny green leaves, like a hair clip tilted a little to one side.
```

### 17-2. 여름 (6~8월)

### [x] 팥빙수 (냄새 맡기, 150P) — 상점 id `prop_bingsu` — 원본 파일 이름 `prop_bingsu.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a glass bowl of Korean patbingsu shaved ice: a fluffy white snowy mound topped with red beans, a few strawberry pieces and a small rice cake cube, a little spoon in it.
```

### [x] 비치볼 (콩콩, 120P) — 상점 id `prop_beach_ball` — 원본 파일 이름 `prop_beach_ball.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a round inflatable beach ball with soft pastel stripes in pink, yellow, mint and white, a tiny white highlight.
```

### [x] 하와이 꽃목걸이 (목, 250P) — id `acc_flower_lei` — 원본 파일 이름 `acc_flower_lei.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would be worn around the neck of a small round cute pet seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets): a short gently curved front band, only the front half that would be visible, no back part, no neck inside it, wide and low (about three times wider than tall).
Accessory: a bright tropical flower lei made of small round hibiscus and plumeria flowers in pink, yellow and white, only the front half.
```

### 17-3. 가을 (9~11월)

### [x] 낙엽 더미 (콩콩, 150P) — 상점 id `prop_leaf_pile` — 원본 파일 이름 `prop_leaf_pile.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small soft round pile of fallen autumn leaves in orange, red and golden yellow, a few leaves scattered at the edge.
```

### [x] 호박 바구니 (냄새 맡기, 180P) — 상점 id `prop_pumpkins` — 원본 파일 이름 `prop_pumpkins.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small woven wicker basket holding two round orange pumpkins and one small green squash, plain pumpkins with no faces.
```

### [x] 단풍 베레모 (머리, 250P) — id `acc_beret` — 원본 파일 이름 `acc_beret.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a soft round burgundy wool beret tilted a little to one side with a tiny stem on top and one small orange maple leaf pinned on the side.
```

### 17-4. 겨울 (12~2월)

### [x] 귤 바구니 (냄새 맡기, 150P) — 상점 id `prop_tangerines` — 원본 파일 이름 `prop_tangerines.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small round woven basket full of bright orange tangerines, two of them with tiny green leaves, one tangerine half peeled beside it.
```

### [x] 눈꽃 방석 (쉬기, 180P) — 상점 id `prop_snow_cushion` — 원본 파일 이름 `prop_snow_cushion.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a puffy round light blue floor cushion with a white snowflake pattern and four little tassels at the corners.
```

### [x] 털방울 머리띠 (머리, 250P) — id `acc_pompom_band` — 원본 파일 이름 `acc_pompom_band.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a thin soft cream headband with two fluffy white pom-poms on top, like a cozy winter hair band, seen as a gentle arc.
```

### 17-5. 설날 (설 앞뒤 기간)

### [x] 복주머니 (냄새 맡기, 150P) — 상점 id `prop_bokjumeoni` — 원본 파일 이름 `prop_bokjumeoni.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a round Korean bokjumeoni lucky pouch made of red silk with gold embroidered round patterns, tied at the top with a colorful knotted string, no letters.
```

### [x] 윷놀이 (콩콩, 180P) — 상점 id `prop_yut` — 원본 파일 이름 `prop_yut.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: four short round wooden Korean yut sticks lying on a small round red cloth mat, flat side up on some sticks and round side up on others, no letters.
```

### [x] 조바위 (머리, 250P) — id `acc_jobawi` — 원본 파일 이름 `acc_jobawi.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small Korean traditional jobawi winter cap: a soft rounded black silk cap open at the top with pink and red trim, small colorful tassels and a tiny jade ornament at the front.
```

### 17-6. 추석 (추석 앞뒤 기간)

### [x] 송편 접시 (냄새 맡기, 150P) — 상점 id `prop_songpyeon` — 원본 파일 이름 `prop_songpyeon.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small round wooden plate with half-moon shaped Korean songpyeon rice cakes in white, pink, green and yellow on a few pine needles.
```

### [x] 보름달 등 (옆에서 쉬기, 200P) — 상점 id `prop_moon_lantern` — 원본 파일 이름 `prop_moon_lantern.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small round paper lantern shaped like a full moon, glowing soft warm yellow, hanging from a short curved wooden stand, no face.
```

### [x] 색동 옷고름 (목, 250P) — id `acc_otgoreum` — 원본 파일 이름 `acc_otgoreum.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would be worn around the neck of a small round cute pet seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets): a short gently curved front band, only the front half that would be visible, no back part, no neck inside it, wide and low (about three times wider than tall).
Accessory: a small Korean hanbok otgoreum bow: a soft collar band with a long ribbon tied in a single loop at the front and two hanging ribbon ends, saekdong rainbow stripes in red, yellow, green, blue and pink.
```

### 17-7. 크리스마스 (12월 1~25일)

### [x] 작은 트리 (옆에서 쉬기, 200P) — 상점 id `prop_xmas_tree` — 원본 파일 이름 `prop_xmas_tree.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small round potted fir tree decorated with a few round baubles in red, gold and white, a tiny star on top, a little warm string light, no letters.
```

### [x] 선물 상자 (콩콩, 150P) — 상점 id `prop_gift_box` — 원본 파일 이름 `prop_gift_box.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a square gift box wrapped in soft red paper with white polka dots and a big green ribbon bow on top.
```

### [x] 산타 모자 (머리, 250P) — id `acc_santa_hat` — 원본 파일 이름 `acc_santa_hat.png`
```
Cute kawaii pixel art game accessory: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy pastel colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable when shrunk to 32x32 pixels.
Genuinely transparent alpha background. Only the accessory itself: no head, no character, no animal, no mannequin, no hands, no glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
It is drawn exactly as it would sit on top of a small round cute pet head seen from a three-quarter angle turned slightly to the viewer's left (same angle as the pets), so the bottom edge of the accessory is the part that rests on the head, gently curved like the top of a round head. The accessory is about as wide as a small round head, never wider than twice that.
Accessory: a small red Santa hat with a fluffy white brim, the tip flopping over to one side ending in a round white pom-pom.
```

### 17-8. 교환소 한정 소품 (발자국, PRD 3.25)

### [x] 별 무드등 (옆에서 쉬기, 20발자국) — 상점 id `prop_star_lamp` — 원본 파일 이름 `prop_star_lamp.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a small star-shaped night light glowing soft warm yellow, standing on a little round wooden base.
```

### [x] 발자국 러그 (쉬기, 25발자국) — 상점 id `prop_paw_rug` — 원본 파일 이름 `prop_paw_rug.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a round soft cream rug shaped like a big paw print with four small round toe pads in pale pink around it.
```

### [x] 펫 미니 하우스 (쉬기, 30발자국) — 상점 id `prop_pet_house` — 원본 파일 이름 `prop_pet_house.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no letters, no logos, no watermark.
Item: a tiny wooden pet house with a rounded doorway, a soft pink roof and a little cushion visible inside, no letters, no name plate.
```


## 18. 계열 발자국 (2026-12-23, PRD 3.13·3.25)


일기 카드 날짜 줄과 발자국 화폐 아이콘에 쓰는 계열 9종 발자국이다. 지금은 코드로 점을 찍어 그려서 딱딱하고 몇몇은 발자국처럼 안 보인다(사용자 피드백 2026-12-23). 그림이 들어오면 코드 모양 대신 쓴다.


- 규격: 정사각형 1024×1024, 투명 배경, 발자국 하나만. 앱 규격 16×16(`tool/art/icons.py`와 같은 방식으로 줄임).
- 색: 한 가지 진갈색 #4a2c1e로만(외곽선·음영 없음). 앱이 화폐는 분홍, 일기는 진갈색, 특별한 날은 진한 분홍으로 색을 바꿔 칠한다.
- 방향: 위에서 본 발자국 하나, 발가락이 위. 16×16에서도 발바닥과 발가락이 떨어져 보이게 사이를 비운다.
- 하나씩 만든다(9장). 파일은 원본 폴더 `발자국\`에 넣는다.


### [x] 냥이 발자국 (고양이) — 계열 `cat` — 원본 파일 이름 `cat_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a cat paw print: one rounded heart-shaped main pad at the bottom and four round toe beans in a gentle arc above it, no claws.
```

### [x] 멍이 발자국 (강아지) — 계열 `dog` — 원본 파일 이름 `dog_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a puppy paw print: one rounded triangular main pad at the bottom and four slightly oval toe pads above it, the two middle toes a little higher, tiny claw dots above each toe.
```

### [x] 토리 발자국 (토끼) — 계열 `rabbit` — 원본 파일 이름 `rabbit_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a bunny hind foot print: one long soft oval foot pad (taller than wide) with four small round toe pads close together at the top.
```

### [x] 햄찌 발자국 (햄스터) — 계열 `hamster` — 원본 파일 이름 `hamster_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a tiny hamster paw print: a small round palm pad with four thin short rounded fingers spread like a little star.
```

### [x] 펭이 발자국 (펭귄) — 계열 `penguin` — 원본 파일 이름 `penguin_foot.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a penguin footprint: a wide webbed triangular foot with three short rounded toes pointing up and forward, the web between them filled in.
```

### [x] 여울 발자국 (여우) — 계열 `fox` — 원본 파일 이름 `fox_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a fox paw print: a small rounded main pad at the bottom and four oval toe pads above it, the whole print narrow and slightly taller than wide.
```

### [x] 삐약 발자국 (병아리) — 계열 `chick` — 원본 파일 이름 `chick_foot.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a baby chick footprint: three thin rounded toes spreading forward from one small point like an arrow, plus one short toe pointing back, toes chunky enough to read at 16x16.
```

### [x] 곰곰 발자국 (곰) — 계열 `bear` — 원본 파일 이름 `bear_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a bear paw print: one wide rounded bean-shaped main pad and five round toe pads in an arc above it, chunky and big.
```

### [x] 도치 발자국 (고슴도치) — 계열 `hedgehog` — 원본 파일 이름 `hedgehog_paw.png`
```
Cute kawaii pixel art game icon: chunky visible pixels, crisp hard pixel edges, no anti-aliasing, rounded soft chunky shapes. Single icon centered, square image 1024x1024, readable when shrunk to 16x16 pixels.
Genuinely transparent alpha background. Only the footprint itself: no animal, no ground, no glow, no shadow, no text, no letters, no watermark.
Flat single solid color only: every pixel of the footprint is the same warm dark brown #4a2c1e, no outline of another color, no shading, no highlights, no gradient (the app recolors it).
One single footprint seen from directly above, toes pointing up, pads clearly separated by small transparent gaps so it still reads as a footprint at 16x16.
Footprint: a hedgehog footprint: a small rounded palm with five short thin fingers spread like a tiny hand.
```


## 19. 톡톡 효과·주변 반짝임 입자 (2026-12-23, 액세서리 대신)


액세서리를 빼고 펫 꾸밈을 걸음 자국(걸을 때 바닥에 남았다 사라짐, 2026-12-23 누를 때 몸 둘레로 퍼지는 '톡톡 효과'로 바꿈)·주변 반짝임(몸 바깥에 떠돎)·생각 풍선·전용 자리로 바꾼다(사용자 결정 2026-12-23). 이 장은 앞의 두 가지에 쓰는 작은 입자 그림 16개다. 생각 풍선은 코드로 그리고, 전용 자리는 가진 소품을 쓰고, 반딧불·무지개 발자국은 코드로 그린다(그림 없음).


- 규격: 정사각형 1024×1024, 투명 배경, 물건 하나만. 앱 규격 16×16(`tool/art/icons.py`). 아주 작게 보이므로 단순하게.
- 그림체: 먹이·소품과 같은 굵은 진갈색 외곽선 도트. 같은 그림체 문장(`Cute kawaii pixel art game particle icon:` 줄)은 고치지 않는다.
- 하나씩 만든다(16장). 파일은 원본 폴더 `입자\`에 넣는다. 그림이 오기 전에는 앱이 같은 모양을 코드로 간단히 그려 둔다.


### [x] 하트 (톡톡 효과·반짝임) — id `heart` — 원본 파일 이름 `pt_heart.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a small plump pastel pink heart.
```

### [x] 꽃잎 (톡톡 효과·반짝임) — id `petal` — 원본 파일 이름 `pt_petal.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single soft pink flower petal, rounded teardrop shape, slightly tilted.
```

### [x] 나뭇잎 (톡톡 효과) — id `leaf` — 원본 파일 이름 `pt_leaf.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small fresh green leaf with a center vein and a tiny stem.
```

### [x] 음표 (톡톡 효과) — id `note` — 원본 파일 이름 `pt_note.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single warm brown eighth music note with a round head and a little flag.
```

### [x] 물방울 (톡톡 효과) — id `droplet` — 원본 파일 이름 `pt_droplet.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single light sky blue water droplet, round bottom and pointed top.
```

### [x] 별 (톡톡 효과·반짝임) — id `star` — 원본 파일 이름 `pt_star.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a small chubby five-pointed star in warm butter yellow with rounded tips.
```

### [x] 반짝이 (반짝임) — id `sparkle` — 원본 파일 이름 `pt_sparkle.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a four-pointed twinkle sparkle in pale gold, like a tiny cross-shaped glint, with a tiny dot next to it.
```

### [x] 비눗방울 (반짝임) — id `bubble` — 원본 파일 이름 `pt_bubble.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single round soap bubble, very light lavender with a soft rainbow sheen edge and a white highlight, mostly see-through looking.
```

### [x] 나비 (반짝임) — id `butterfly` — 원본 파일 이름 `pt_butterfly.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a tiny pastel yellow butterfly seen from above with two rounded wings on each side, wings spread.
```

### [x] 벚꽃 (봄 톡톡 효과) — id `cherry_blossom` — 원본 파일 이름 `pt_cherry_blossom.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small cherry blossom flower with five rounded pale pink petals, each with a tiny notch, and a darker pink center.
```

### [x] 조개 (여름 톡톡 효과) — id `shell` — 원본 파일 이름 `pt_shell.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small scallop seashell in peachy cream with ridges fanning out.
```

### [x] 단풍잎 (가을 톡톡 효과) — id `maple_leaf` — 원본 파일 이름 `pt_maple_leaf.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small orange-red maple leaf with five rounded points and a tiny stem.
```

### [x] 눈송이 (겨울 톡톡 효과) — id `snowflake` — 원본 파일 이름 `pt_snowflake.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small white snowflake with six short rounded arms, light blue outline accents.
```

### [x] 엽전 (설날 톡톡 효과) — id `coin` — 원본 파일 이름 `pt_coin.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small old Korean coin (yeopjeon): round gold coin with a square hole in the middle, no writing.
```

### [x] 보름달 (추석 톡톡 효과) — id `moon` — 원본 파일 이름 `pt_moon.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small round full moon in soft warm yellow with two faint pale craters.
```

### [x] 종 (크리스마스 톡톡 효과) — id `bell` — 원본 파일 이름 `pt_bell.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small golden jingle bell with a tiny red ribbon bow on top.
```

## 20. 테마 3차 — 빵집·음악실·공방·욕실 (Phase 6-2, 2026-12-24)

PRD 3.34. 테마마다 배경 1장 + 소품 8장, 모두 36장이다. 13·15장과 같은 규칙(현실에 있는 장소·물건만, 바닥은 비워 둠, 바닥 판자는 가로로)이고 그림체 문장은 고치지 않는다. 괄호 안은 등급·펫 행동(PRD 3.32)·가격(초기값). 행동 이름: 쉬기(위에 앉아 눈 감고 쉼)·냄새 맡기·콩콩(옆에서 밀며 놂)·옆에서 쉬기·올라앉기·빼꼼 숨기(속에 들어가 머리만)·올려다보기·따뜻하게 졸기·물장구. 올라앉기·빼꼼 숨기 소품은 펫이 올라앉거나 들어갈 수 있게 윗면이 평평하거나 입구가 넓게 그린다. 파일은 원본 폴더 `배경\`·`소품\`에 넣는다.

### 20-1. 빵집

### [x] 빵집 (일반, 300P) — 상점 id `bg_bakery` — 원본 파일 이름 `bg_bakery.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a cozy little bakery: soft butter-cream wall with wooden shelves of round bread loaves and baguettes high on the wall, a small window with a red-and-white striped valance, a warm honey-colored wooden plank floor with long horizontal boards.
```

### [x] 빵 바구니 (일반, 냄새 맡기, 80P) — 상점 id `prop_bread_basket` — 원본 파일 이름 `prop_bread_basket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round woven wicker basket full of golden bread rolls and one croissant, a checkered cloth tucked inside.
```

### [x] 밀대 (일반, 콩콩, 80P) — 상점 id `prop_rolling_pin` — 원본 파일 이름 `prop_rolling_pin.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a light wooden rolling pin with two round handles lying on the ground, a little flour dust on it.
```

### [x] 큰 종이봉투 (일반, 빼꼼 숨기, 100P) — 상점 id `prop_paper_bag` — 원본 파일 이름 `prop_paper_bag.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a big open brown paper bakery bag standing upright with its top folded down once, wide open mouth, a baguette tip poking out of one corner.
```

### [x] 쿠키 단지 (일반, 냄새 맡기, 100P) — 상점 id `prop_cookie_jar` — 원본 파일 이름 `prop_cookie_jar.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round glass cookie jar with a pastel pink lid, filled with round cookies.
```

### [x] 식빵 쿠션 (일반, 쉬기, 120P) — 상점 id `prop_bread_cushion` — 원본 파일 이름 `prop_bread_cushion.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a big soft floor cushion shaped like a slice of white bread with a golden crust edge, lying flat.
```

### [x] 빵집 의자 (일반, 올라앉기, 120P, 2026-12-29 '동그란 빵집 의자'에서 줄임) — 상점 id `prop_bakery_stool` — 원본 파일 이름 `prop_bakery_stool.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a short round wooden stool with a soft cream padded flat seat and three sturdy legs.
```

### [x] 케이크 진열대 (희귀, 올려다보기, 200P) — 상점 id `prop_cake_stand` — 원본 파일 이름 `prop_cake_stand.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a tall three-tier cake stand with small pastel cakes and cupcakes on each tier, a little dome on top.
```

### [x] 화덕 오븐 (희귀, 따뜻하게 졸기, 250P) — 상점 id `prop_oven` — 원본 파일 이름 `prop_oven.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round brick bread oven with a dome top, a warm orange glow inside its arched opening, a tiny chimney.
```

### 20-2. 음악실

### [x] 음악실 (희귀, 500P) — 상점 id `bg_music` — 원본 파일 이름 `bg_music.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a small cozy music room: soft dusty-blue wall with pale square sound panels and two framed pictures of simple instruments, a tall window with cream curtains, a warm chestnut wooden plank floor with long horizontal boards.
```

### [x] 악보 더미 (일반, 냄새 맡기, 80P) — 상점 id `prop_sheet_music` — 원본 파일 이름 `prop_sheet_music.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small messy stack of cream music sheets with simple wavy lines and dots, no readable notes or letters.
```

### [x] 탬버린 (일반, 콩콩, 80P) — 상점 id `prop_tambourine` — 원본 파일 이름 `prop_tambourine.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round wooden tambourine with little golden jingles around the rim, lying on its side.
```

### [x] 메트로놈 (일반, 올려다보기, 80P) — 상점 id `prop_metronome` — 원본 파일 이름 `prop_metronome.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a wooden pyramid-shaped metronome with a small silver pendulum tilted to one side.
```

### [x] 작은 북 (일반, 콩콩, 100P) — 상점 id `prop_drum` — 원본 파일 이름 `prop_drum.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round snare drum with a red side and white top, two drumsticks crossed on top.
```

### [x] 기타 케이스 (일반, 쉬기, 120P) — 상점 id `prop_guitar_case` — 원본 파일 이름 `prop_guitar_case.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: an open soft guitar case lying flat on the ground, empty, with a plush mint-green lining like a cozy bed.
```

### [x] 피아노 의자 (일반, 올라앉기, 120P) — 상점 id `prop_piano_bench` — 원본 파일 이름 `prop_piano_bench.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small dark wooden piano bench with a soft padded flat top and four short legs.
```

### [x] 스피커 (희귀, 옆에서 쉬기, 200P) — 상점 id `prop_speaker` — 원본 파일 이름 `prop_speaker.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a cute retro wooden floor speaker with two round speaker cones and a soft fabric front.
```

### [x] 작은 피아노 (희귀, 올려다보기, 250P) — 상점 id `prop_piano` — 원본 파일 이름 `prop_piano.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small upright piano in warm cream with black and white keys and its lid closed.
```

### 20-3. 공방

### [x] 공방 (일반, 300P) — 상점 id `bg_workshop` — 원본 파일 이름 `bg_workshop.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a cozy craft workshop: light sage-green wall with a pegboard of a few hanging simple tools (small hammer, brushes, scissors) and a shelf of small clay pots, a big bright window, a light pine wood plank floor with long horizontal boards and a few faint paint specks.
```

### [x] 토기 화분들 (일반, 냄새 맡기, 80P) — 상점 id `prop_clay_pots` — 원본 파일 이름 `prop_clay_pots.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: three small unpainted terracotta clay pots of different sizes grouped together.
```

### [x] 페인트 통 (일반, 냄새 맡기, 80P) — 상점 id `prop_paint_cans` — 원본 파일 이름 `prop_paint_cans.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: two small open paint cans, one pastel pink and one sky blue, with a paintbrush resting across them.
```

### [x] 나무 팽이 (일반, 콩콩, 80P) — 상점 id `prop_wooden_top` — 원본 파일 이름 `prop_wooden_top.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round wooden spinning top with painted red and yellow rings, standing on its point, drawn still.
```

### [x] 나무 상자 (일반, 빼꼼 숨기, 100P) — 상점 id `prop_wood_crate` — 원본 파일 이름 `prop_wood_crate.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: an open-top wooden slat crate, wide and low, empty inside, sturdy and simple.
```

### [x] 이젤 (일반, 옆에서 쉬기, 100P) — 상점 id `prop_easel` — 원본 파일 이름 `prop_easel.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small wooden easel holding a blank canvas with a few soft pastel color dabs, no picture.
```

### [x] 작업 의자 (일반, 올라앉기, 120P) — 상점 id `prop_work_stool` — 원본 파일 이름 `prop_work_stool.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a sturdy square wooden workshop stool with a flat top and a footrest bar.
```

### [x] 물레 (희귀, 올려다보기, 200P) — 상점 id `prop_pottery_wheel` — 원본 파일 이름 `prop_pottery_wheel.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small potter's wheel with a round turning plate and a half-made clay vase on top, drawn still.
```

### [x] 도자기 가마 (희귀, 따뜻하게 졸기, 250P) — 상점 id `prop_kiln` — 원본 파일 이름 `prop_kiln.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round brick kiln with a little arched door showing a warm orange glow and a short chimney.
```

### 20-4. 욕실

### [x] 욕실 (희귀, 500P) — 상점 id `bg_bathroom` — 원본 파일 이름 `bg_bathroom.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a bright clean bathroom: pastel mint square tile wall with a round mirror and a towel rail holding a pink towel, a small frosted window, a soft cream-white hexagon tile floor in a simple even pattern.
```

### [x] 고무 오리 (일반, 콩콩, 80P) — 상점 id `prop_rubber_duck` — 원본 파일 이름 `prop_rubber_duck.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a classic yellow rubber bath duck toy with an orange beak, simple dot eyes, sitting on the ground.
```

### [x] 비누 받침 (일반, 냄새 맡기, 80P) — 상점 id `prop_soap_dish` — 원본 파일 이름 `prop_soap_dish.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round ceramic soap dish with a pastel pink bar of soap and a few soap bubbles on top.
```

### [x] 입욕제 병 (일반, 냄새 맡기, 80P) — 상점 id `prop_bath_salts` — 원본 파일 이름 `prop_bath_salts.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small glass jar of pastel lavender bath salts with a cork lid and a tiny ribbon.
```

### [x] 목욕 의자 (일반, 올라앉기, 100P) — 상점 id `prop_bath_stool` — 원본 파일 이름 `prop_bath_stool.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a short round plastic bath stool in pastel blue with a flat top, the kind used in a Korean bathroom.
```

### [x] 발매트 (일반, 쉬기, 100P) — 상점 id `prop_bath_mat` — 원본 파일 이름 `prop_bath_mat.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a soft fluffy round bath mat in pastel peach lying flat on the floor.
```

### [x] 수건 바구니 (일반, 빼꼼 숨기, 120P) — 상점 id `prop_towel_basket` — 원본 파일 이름 `prop_towel_basket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a wide low woven basket filled loosely with soft folded towels in mint and cream, room to snuggle inside.
```

### [x] 물 대야 (희귀, 물장구, 200P) — 상점 id `prop_washbasin` — 원본 파일 이름 `prop_washbasin.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a wide shallow round metal washbasin filled with clear water and a few bubbles floating on top.
```

### [x] 욕조 (희귀, 물장구, 250P) — 상점 id `prop_bathtub` — 원본 파일 이름 `prop_bathtub.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small white clawfoot bathtub filled with fluffy white bubble foam piled above the rim.
```

## 21. 일반 테마 소품 채우기 — 테마마다 8개 (Phase 6-2, 2026-12-24)

PRD 3.34. 카페·캠핑·겨울 오두막·한옥·피서·놀이방·서재·온실을 소품 8개로 맞춘다(지금 있는 3~4개 + 새로 39장). 20장과 같은 규칙이고, 지금 있는 소품과 함께 놓아도 같은 방처럼 보이게 그 테마의 색을 따른다. 괄호 안 표시는 20장과 같다.

### 21-1. 카페 (+5, 지금: 커피 원두 자루·카페 테이블·라탄 침대)

### [x] 핸드밀 (일반, 콩콩, 80P) — 상점 id `prop_coffee_grinder` — 원본 파일 이름 `prop_coffee_grinder.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small wooden hand coffee grinder with a brass crank handle on top.
```

### [x] 큰 라테 잔 (일반, 냄새 맡기, 80P) — 상점 id `prop_latte_cup` — 원본 파일 이름 `prop_latte_cup.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a big round cream ceramic latte cup on a saucer, light brown foam with a simple heart shape on top.
```

### [x] 입간판 (일반, 옆에서 쉬기, 100P) — 상점 id `prop_menu_board` — 원본 파일 이름 `prop_menu_board.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small wooden A-frame chalkboard sign with only a simple drawn cup and steam swirl, no letters or words.
```

### [x] 카페 의자 (일반, 올라앉기, 120P) — 상점 id `prop_cafe_chair` — 원본 파일 이름 `prop_cafe_chair.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round bistro chair with a curved wooden back and a soft cream cushion on its flat seat.
```

### [x] 디저트 진열장 (희귀, 올려다보기, 250P) — 상점 id `prop_pastry_case` — 원본 파일 이름 `prop_pastry_case.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small glass pastry display case on wooden legs with pastel cakes and tarts on two shelves inside.
```

### 21-2. 캠핑 (+4, 지금: 작은 텐트·모닥불·통나무 의자·솔방울)

### [x] 캠핑 주전자 (일반, 냄새 맡기, 80P) — 상점 id `prop_camp_kettle` — 원본 파일 이름 `prop_camp_kettle.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small dented enamel camping kettle in forest green with a curved handle.
```

### [x] 아이스박스 (일반, 올라앉기, 100P) — 상점 id `prop_cooler_box` — 원본 파일 이름 `prop_cooler_box.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a sturdy rectangular camping cooler box in sky blue and white with a flat lid and a handle.
```

### [x] 침낭 (일반, 빼꼼 숨기, 120P) — 상점 id `prop_sleeping_bag` — 원본 파일 이름 `prop_sleeping_bag.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a puffy orange camping sleeping bag lying flat on the ground, its top flap open like a cozy pocket.
```

### [x] 캠핑 랜턴 (희귀, 올려다보기, 200P) — 상점 id `prop_camp_lantern` — 원본 파일 이름 `prop_camp_lantern.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a tall retro camping lantern with a warm yellow glowing glass and a metal handle, drawn without light rays.
```

### 21-3. 겨울 오두막 (+5, 지금: 털실 바구니·체크 담요·무쇠 난로)

### [x] 장작 더미 (일반, 냄새 맡기, 80P) — 상점 id `prop_firewood` — 원본 파일 이름 `prop_firewood.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small neat stack of split firewood logs tied with a rope.
```

### [x] 눈사람 인형 (일반, 콩콩, 100P) — 상점 id `prop_snowman_plush` — 원본 파일 이름 `prop_snowman_plush.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small soft plush snowman toy with a red knitted scarf and a button nose, simple dot eyes.
```

### [x] 뜨개 방석 (일반, 쉬기, 100P) — 상점 id `prop_knit_cushion` — 원본 파일 이름 `prop_knit_cushion.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round chunky knitted floor cushion in cream and berry red stripes lying flat.
```

### [x] 괘종시계 (희귀, 올려다보기, 200P) — 상점 id `prop_grandfather_clock` — 원본 파일 이름 `prop_grandfather_clock.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a tall wooden grandfather clock with a round face without numbers and a golden pendulum.
```

### [x] 흔들의자 (희귀, 올라앉기, 250P) — 상점 id `prop_rocking_chair` — 원본 파일 이름 `prop_rocking_chair.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small wooden rocking chair with curved rockers and a soft plaid cushion on the seat.
```

### 21-4. 한옥 (+5, 지금: 다과상·장독·제기)

### [x] 전통 팽이 (일반, 콩콩, 80P) — 상점 id `prop_paengi` — 원본 파일 이름 `prop_paengi.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small Korean wooden spinning top (paengi) with colorful painted rings and a little whip beside it.
```

### [x] 꽃무늬 방석 (일반, 쉬기, 100P) — 상점 id `prop_hanok_cushion` — 원본 파일 이름 `prop_hanok_cushion.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a square Korean floor cushion (bangseok) in soft red silk with a simple flower pattern, lying flat.
```

### [x] 한지 등 (일반, 옆에서 쉬기, 120P) — 상점 id `prop_hanji_lamp` — 원본 파일 이름 `prop_hanji_lamp.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a short standing Korean paper lamp with a wooden frame and warm cream hanji paper sides.
```

### [x] 화로 (희귀, 따뜻하게 졸기, 200P) — 상점 id `prop_brazier` — 원본 파일 이름 `prop_brazier.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round Korean bronze brazier (hwaro) with glowing coals inside and a soft wisp of warmth, no flames.
```

### [x] 병풍 (희귀, 올려다보기, 250P) — 상점 id `prop_folding_screen` — 원본 파일 이름 `prop_folding_screen.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small standing Korean folding screen with four panels showing soft painted flowers and birds, no letters.
```

### 21-5. 피서 (+5, 지금: 수박 반통·물놀이 튜브·선풍기)

### [x] 모래 양동이 (일반, 콩콩, 80P) — 상점 id `prop_sand_bucket` — 원본 파일 이름 `prop_sand_bucket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small pastel yellow plastic bucket with a little red shovel leaning on it.
```

### [x] 죽부인 (일반, 쉬기, 100P) — 상점 id `prop_bamboo_pillow` — 원본 파일 이름 `prop_bamboo_pillow.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a long woven bamboo body pillow (jukbuin) lying flat on the ground, light golden color.
```

### [x] 파라솔 (일반, 옆에서 쉬기, 120P) — 상점 id `prop_parasol` — 원본 파일 이름 `prop_parasol.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small beach parasol with pink and white stripes on a short pole with a round stand.
```

### [x] 해먹 (희귀, 올라앉기, 200P) — 상점 id `prop_hammock` — 원본 파일 이름 `prop_hammock.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small cozy cloth hammock hanging low on a simple wooden stand, pastel blue fabric.
```

### [x] 물놀이 풀 (희귀, 물장구, 250P) — 상점 id `prop_kiddie_pool` — 원본 파일 이름 `prop_kiddie_pool.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round inflatable kiddie pool in mint and white stripes filled with clear blue water.
```

### 21-6. 놀이방 (+5, 지금: 미끄럼틀·볼풀·블록)

### [x] 크레용 통 (일반, 냄새 맡기, 80P) — 상점 id `prop_crayon_box` — 원본 파일 이름 `prop_crayon_box.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small open box of chunky pastel crayons standing upright.
```

### [x] 장난감 자동차 (일반, 콩콩, 80P) — 상점 id `prop_toy_car` — 원본 파일 이름 `prop_toy_car.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round pastel red toy car with big wheels, no face.
```

### [x] 놀이 텐트 (일반, 빼꼼 숨기, 120P) — 상점 id `prop_play_tent` — 원본 파일 이름 `prop_play_tent.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small triangle play tent in pastel yellow and mint with its front flaps tied open, empty inside.
```

### [x] 미니 트램펄린 (희귀, 콩콩, 200P) — 상점 id `prop_trampoline` — 원본 파일 이름 `prop_trampoline.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round kids' trampoline with a soft blue mat and a padded rainbow edge.
```

### [x] 흔들 목마 (희귀, 올라앉기, 250P) — 상점 id `prop_rocking_horse` — 원본 파일 이름 `prop_rocking_horse.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a classic wooden rocking horse with a cream body, a soft brown mane, a little red saddle and curved rockers.
```

### 21-7. 서재 (+5, 지금: 빈백 소파·책 더미·축음기)

### [x] 구긴 종이공 (일반, 콩콩, 80P) — 상점 id `prop_paper_ball` — 원본 파일 이름 `prop_paper_ball.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a single crumpled ball of cream paper lying on the ground.
```

### [x] 타자기 (일반, 냄새 맡기, 100P) — 상점 id `prop_typewriter` — 원본 파일 이름 `prop_typewriter.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small vintage typewriter in mint green with round keys and a blank sheet of paper.
```

### [x] 독서 쿠션 (일반, 쉬기, 100P) — 상점 id `prop_reading_cushion` — 원본 파일 이름 `prop_reading_cushion.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a big soft square floor cushion in deep green velvet with a tasseled corner, lying flat.
```

### [x] 지구본 (희귀, 올려다보기, 200P) — 상점 id `prop_globe` — 원본 파일 이름 `prop_globe.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small desk globe on a wooden stand with simple pastel continents, no letters.
```

### [x] 서재 사다리 (희귀, 올라앉기, 250P) — 상점 id `prop_library_ladder` — 원본 파일 이름 `prop_library_ladder.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a short wooden library step ladder with three wide flat steps and a little rail.
```

### 21-8. 온실 (+5, 지금: 물뿌리개·꽃바구니·정원 벤치)

### [x] 씨앗 봉투 (일반, 냄새 맡기, 80P, 2026-12-29 '씨앗 봉투 바구니'에서 줄임) — 상점 id `prop_seed_packets` — 원본 파일 이름 `prop_seed_packets.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small wooden tray with a few paper seed packets with simple flower pictures, no letters.
```

### [x] 큰 선인장 화분 (일반, 올려다보기, 100P) — 상점 id `prop_tall_cactus` — 원본 파일 이름 `prop_tall_cactus.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a tall round-armed green cactus with a tiny pink flower on top in a terracotta pot.
```

### [x] 호스 릴 (일반, 콩콩, 120P) — 상점 id `prop_hose_reel` — 원본 파일 이름 `prop_hose_reel.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small garden hose coiled on a mint-green reel with a little spray nozzle.
```

### [x] 새 물그릇 (희귀, 물장구, 200P) — 상점 id `prop_bird_bath` — 원본 파일 이름 `prop_bird_bath.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a low stone garden bird bath bowl on a short pedestal filled with clear water and one floating leaf.
```

### [x] 정원 수레 (희귀, 빼꼼 숨기, 250P) — 상점 id `prop_wheelbarrow` — 원본 파일 이름 `prop_wheelbarrow.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small wooden garden wheelbarrow with one wheel, its wide tray filled with soft green leaves and a few flowers.
```

## 22. 밤 배경 — 불 켜진 방 (Phase 6-2, 2026-12-24)

PRD 3.33. 배경마다 밤 그림 한 장(19장: 지금 배경 15 + 20장 4). 낮 그림과 **벽·창·바닥 선 위치가 똑같아야** 앱이 바꿔 끼워도 방이 흔들리지 않는다. 그래서 이 장만 **낮 배경 원본을 참고 이미지로 붙여** 만든다(0장 1번의 예외). 받은 그림이 낮 그림과 어긋나면 다시 생성한다. 파일 이름은 `<배경 id>_night.png`, 원본 폴더 `배경\`.

아래 공통 프롬프트의 `Night details:` 줄만 표의 문장으로 바꿔 넣는다.

```
Use the attached image as the exact layout reference. Redraw the same room at night with the same pixel art style, same camera angle, same wall, window, furniture-free floor and the same line where wall meets floor, every shape in the same place.
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette. Night time: the window shows a deep navy night sky with a few small stars, the room is softly lit by warm indoor light so it feels cozy and safe, not dark or scary. The floor stays bright enough to see small pets, completely empty: no new furniture, no objects, no characters, no animals.
Night details: <표의 문장>
```

| 체크 | 배경 id | 원본 파일 이름 | Night details |
| --- | --- | --- | --- |

| [x] | `bg_default` | `bg_default_night.png` | a small warm ceiling lamp glow, the curtains half drawn, a crescent moon in the window. |

| [x] | `bg_mint` | `bg_mint_night.png` | a soft mint-tinted lamp glow on the wall, a crescent moon in the window. |

| [x] | `bg_garden` | `bg_garden_night.png` | the garden outside under moonlight with a few fireflies as tiny yellow dots, a warm lamp glow inside. |

| [x] | `bg_night` | `bg_night_night.png` | the existing night sky becomes deeper with more stars, a warm small lamp glow near the window. |

| [x] | `bg_sakura` | `bg_sakura_night.png` | cherry blossom trees outside lit softly by moonlight, a few pale petals, warm lantern glow inside. |

| [x] | `bg_beach` | `bg_beach_night.png` | the sea outside under a full moon with a shimmering moon path, warm string lights along the top of the wall. |

| [x] | `bg_cloud` | `bg_cloud_night.png` | the clouds around the room tinted soft lavender under a big moon and many stars, a gentle warm glow on the floor. |

| [x] | `bg_cafe` | `bg_cafe_night.png` | warm pendant lamps lit above, the window shows a quiet night street with tiny warm lights. |

| [x] | `bg_camp` | `bg_camp_night.png` | the forest outside dark blue with a starry sky, warm orange campfire-like glow on the ground area, no fire drawn. |

| [x] | `bg_cabin` | `bg_cabin_night.png` | snow outside under the moon, warm golden window light and a soft orange glow on the wall. |

| [x] | `bg_hanok` | `bg_hanok_night.png` | paper doors glowing warm cream from inside, a full moon over the roof tiles outside. |

| [x] | `bg_valley` | `bg_valley_night.png` | the stream and trees under moonlight, fireflies as tiny yellow dots, the wooden platform lit by a warm hanging lantern glow. |

| [x] | `bg_playroom` | `bg_playroom_night.png` | a star-shaped night light glow on the wall, the painted clouds and stars softly glowing. |

| [x] | `bg_study` | `bg_study_night.png` | a warm green-shaded desk lamp glow on the wall, the bookshelves in soft shadow, a moon in the window. |

| [x] | `bg_greenhouse` | `bg_greenhouse_night.png` | the glass roof shows a starry night sky, tiny warm fairy lights strung along the frames. |

| [x] | `bg_bakery` | `bg_bakery_night.png` | warm golden light from the bread shelves, the window shows a quiet night street. |

| [x] | `bg_music` | `bg_music_night.png` | a soft warm spotlight glow on the wall panels, a moon in the tall window. |

| [x] | `bg_workshop` | `bg_workshop_night.png` | a warm work lamp glow on the pegboard, a moon in the big window. |

| [x] | `bg_bathroom` | `bg_bathroom_night.png` | a soft warm light around the round mirror, the frosted window deep blue. |



## 23. 테마 먹이 (Phase 6-2, 2026-12-24)

PRD 3.31. 기본을 뺀 일반 테마 12개마다 간식급 1개(40P)·특별급 1개(120P), 모두 24장. 단계와 상관없이 한 장(32×32). 1장 먹이 규칙(동물을 떠올리게 하는 모양 없음, 먹이에 얼굴 없음)을 따른다. 파일은 원본 폴더 `먹이\`.

### [x] 와플 (카페 간식급, 40P) — 먹이 id `food_waffle` — 원본 파일 이름 `food_waffle.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a square golden waffle with a pat of butter and a drizzle of honey.
```

### [x] 딸기 파르페 (카페 특별급, 120P) — 먹이 id `food_parfait` — 원본 파일 이름 `food_parfait.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a tall glass parfait with layers of cream, strawberries and cornflakes, a strawberry on top.
```

### [x] 구운 마시멜로 (캠핑 간식급, 40P) — 먹이 id `food_marshmallow` — 원본 파일 이름 `food_marshmallow.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: two toasted golden-brown marshmallows on a thin wooden stick.
```

### [x] 캠핑 스튜 (캠핑 특별급, 120P) — 먹이 id `food_camp_stew` — 원본 파일 이름 `food_camp_stew.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small black camping pot of warm vegetable stew with potato and peas, a wooden spoon.
```

### [x] 군고구마 (겨울 오두막 간식급, 40P) — 먹이 id `food_sweet_potato` — 원본 파일 이름 `food_sweet_potato.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a roasted sweet potato split open showing warm golden inside, wrapped half in paper.
```

### [x] 빵 그릇 수프 (겨울 오두막 특별급, 120P) — 먹이 id `food_cream_soup` — 원본 파일 이름 `food_cream_soup.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a round bread bowl filled with creamy pumpkin soup and a sprig of parsley.
```

### [x] 약과 (한옥 간식급, 40P) — 먹이 id `food_yakgwa` — 원본 파일 이름 `food_yakgwa.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: two flower-shaped Korean honey cookies (yakgwa) glossy brown with pine nuts on top.
```

### [x] 화전 (한옥 특별급, 120P) — 먹이 id `food_hwajeon` — 원본 파일 이름 `food_hwajeon.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small plate of three round Korean sweet rice pancakes (hwajeon) each topped with a pink edible flower.
```

### [x] 아이스캔디 (피서 간식급, 40P) — 먹이 id `food_popsicle` — 원본 파일 이름 `food_popsicle.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a pastel pink and white striped popsicle on a wooden stick.
```

### [x] 수박화채 (피서 특별급, 120P) — 먹이 id `food_hwachae` — 원본 파일 이름 `food_hwachae.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a glass bowl of Korean watermelon punch (hwachae) with watermelon balls, ice and a little mint.
```

### [x] 알록달록 젤리 (놀이방 간식급, 40P) — 먹이 id `food_jelly` — 원본 파일 이름 `food_jelly.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small pile of colorful round gummy jellies in pink, yellow and mint.
```

### [x] 컵케이크 탑 (놀이방 특별급, 120P) — 먹이 id `food_cupcake_tower` — 원본 파일 이름 `food_cupcake_tower.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small tower of three pastel cupcakes with swirled frosting and sprinkles.
```

### [x] 견과 쿠키 (서재 간식급, 40P) — 먹이 id `food_nut_cookie` — 원본 파일 이름 `food_nut_cookie.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: two round brown cookies with almond and walnut pieces.
```

### [x] 팬케이크 탑 (서재 특별급, 120P) — 먹이 id `food_pancakes` — 원본 파일 이름 `food_pancakes.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a stack of three fluffy pancakes with butter and maple syrup dripping down.
```

### [x] 산딸기 한 줌 (온실 간식급, 40P) — 먹이 id `food_berries` — 원본 파일 이름 `food_berries.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small handful of bright red raspberries and blueberries with two green leaves.
```

### [x] 과일 타르트 (온실 특별급, 120P) — 먹이 id `food_fruit_tart` — 원본 파일 이름 `food_fruit_tart.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a round fruit tart with a golden crust topped with strawberries, kiwi and blueberries.
```

### [x] 크루아상 (빵집 간식급, 40P) — 먹이 id `food_croissant` — 원본 파일 이름 `food_croissant.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: one golden flaky croissant.
```

### [x] 딸기 롤케이크 (빵집 특별급, 120P) — 먹이 id `food_roll_cake` — 원본 파일 이름 `food_roll_cake.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a thick slice of soft roll cake with a cream spiral and strawberry pieces.
```

### [x] 꿀레몬 차 (음악실 간식급, 40P) — 먹이 id `food_honey_tea` — 원본 파일 이름 `food_honey_tea.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small round glass cup of warm honey lemon tea with a lemon slice.
```

### [x] 허니 토스트 (음악실 특별급, 120P) — 먹이 id `food_honey_toast` — 원본 파일 이름 `food_honey_toast.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a thick square honey toast cube with whipped cream, a drizzle of honey and a small scoop of vanilla ice cream.
```

### [x] 주먹밥 (공방 간식급, 40P) — 먹이 id `food_rice_ball` — 원본 파일 이름 `food_rice_ball.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a triangle rice ball wrapped halfway with a strip of dark seaweed.
```

### [x] 김밥 도시락 (공방 특별급, 120P) — 먹이 id `food_kimbap_box` — 원본 파일 이름 `food_kimbap_box.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: an open bento lunch box with rolls of kimbap slices and a few small sides.
```

### [x] 바나나우유 (욕실 간식급, 40P) — 먹이 id `food_banana_milk` — 원본 파일 이름 `food_banana_milk.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: a small chubby bottle of pale yellow banana milk with a straw, no label text.
```

### [x] 달걀과 식혜 (욕실 특별급, 120P, 2026-12-29 '구운 달걀과 식혜'에서 줄임: 상점 칸에서 두 줄로 넘침) — 먹이 id `food_egg_sikhye` — 원본 파일 이름 `food_egg_sikhye.png`
```
Cute kawaii pixel art game food icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single food item centered, square image 1024x1024, readable when shrunk to 32x32 pixels, so keep it simple, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. The food has no eyes, no mouth, no face. Not shaped like an animal, a bone, a fish or a carrot. No glow, no vignette, no shadow, no text, no logos, no watermark.
Food: two brown roasted eggs and a small cup of sweet rice punch (sikhye) with rice grains floating, Korean sauna snack.
```

## 24. 소품 자세 시트 (Phase 6-2, 2026-12-24)

PRD 3.32. 펫 9종 × 단계 3 = 27장. 한 장에 6칸(3×2, 1536×1024)이고 앱에 넣을 때 스크립트가 1×6 `stage<N>_poses.png`(칸 64×64)로 자른다. 색상은 11장처럼 스크립트로 만든다.

| 칸 | 자세 | 쓰는 소품 행동 |
| --- | --- | --- |
| 1 | 킁킁 냄새 맡기 | 냄새 맡기 |
| 2 | 앞발로 밀기 | 콩콩 |
| 3 | 올라앉기 | 올라앉기 |
| 4 | 빼꼼(낮게 엎드려 머리·앞발만 내밈, 앱이 아래쪽을 소품으로 가림) | 빼꼼 숨기 |
| 5 | 올려다보기 | 올려다보기 |
| 6 | 물장구 | 물장구 |

- 14장처럼 **같은 펫의 그 단계 12칸 원본(`<id>_stage<N>_all.png`)을 참고 이미지로 붙여** 만든다. 생김새·크기·색이 그 시트와 같아야 한다.
- 칸에는 소품·물·바닥을 그리지 않는다(소품은 앱이 그 자리에 그림). 4번 칸도 몸 전체를 그린다.
- 2·3단계는 애착 물건(냥이 털실 공 등)을 그리지 않는다. 1단계는 탄생 표시(털실 공·알 껍질 등)가 몸의 일부라 모든 칸에 그대로 둔다.
- 파일은 `캐릭터_A안\`에 `<id>_stage<N>_poses.png`로 넣는다. 한 종씩 1 → 2 → 3단계를 같은 대화창에서 이어 만든다.

### [x] 냥이 1단계 소품 자세 6칸 — 원본 파일 이름 `cat_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn kitten shaped like a soft round bun, wider than tall, with tiny stub paws and the tip of a tiny tail. Warm apricot-orange fur (#fdab58), cream face and belly (#fde1c4), two small rounded triangle ears, one short darker orange stripe on the forehead. Birth mark: it is curled around its keepsake, a small soft lavender (#b9acef) yarn ball with one loose strand, about half its body size. Face: big glossy round eyes, a tiny pink nose dot and a small "ω" mouth, two short whisker marks on each cheek, soft pink blush. Personality: sleepy and snuggly. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 냥이 2단계 소품 자세 6칸 — 원본 파일 이름 `cat_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a playful little kitten, big round head, oversized triangle ears with cream insides. Warm apricot-orange fur (#fdab58), two or three soft darker orange stripes on the forehead, cream muzzle and chest (#fde1c4), a thin curly orange tail. Face: big glossy round eyes with a mischievous look, a tiny pink nose dot, a small "ω" mouth, short whisker marks, soft pink blush. Personality: a curious troublemaker, always ready to pounce. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 냥이 3단계 소품 자세 6칸 — 원본 파일 이름 `cat_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, fluffy chibi cat, still round-faced and cute. Large pointed ears with cream ear tufts, warm apricot-orange fur (#fdab58) with soft darker orange tabby stripes on the head, back and tail, a fluffy cream chest (#fde1c4), cream paws, a long fluffy striped tail. Face: half-lidded calm glossy eyes, a tiny pink nose dot, a small "ω" mouth, short whisker marks, soft pink blush. Personality: elegant and a little aloof, but secretly affectionate. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 멍이 1단계 소품 자세 6칸 — 원본 파일 이름 `dog_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn puppy shaped like a soft round bun. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), a smooth rounded head with no tuft, no curls and no hair sticking up. The smooth round head and the two long floppy ears (left light tan, right chocolate brown) are its look in every stage. Birth mark: its two big floppy ears wrap down around its round body like a little blanket so only the face and tiny stub paws peek out: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). Face: big glossy round eyes, a small dark round nose, a small open smiling mouth, small eyebrow dots, soft pink blush. Personality: cuddly and clingy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 멍이 2단계 소품 자세 6칸 — 원본 파일 이름 `dog_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a rambunctious little puppy with a big head, a round body and a short curled tail. Warm caramel-tan fur (#efaa79), cream muzzle and chest (#fcd3b5), the same smooth rounded head as the baby with no tuft or curls. The same long floppy ears as the baby, both hanging down (never pointed or standing up): the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744); they flap when it moves. Face: big sparkling glossy eyes, a small dark round nose, an open grin with a little pink tongue poking out, small eyebrow dots, soft pink blush. Personality: over-excited and bouncy, happy about everything. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 멍이 3단계 소품 자세 6칸 — 원본 파일 이름 `dog_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, fluffy chibi dog, still round-faced and cute. Warm caramel-tan fur (#efaa79), a fluffy cream chest, muzzle and paws (#fcd3b5), the same smooth rounded head with no tuft or curls, the same long floppy ears hanging past the cheeks (never pointed): viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail. Same breed look as the baby and child stages, only bigger and fluffier. Face: warm glossy round eyes, a small dark round nose, a gentle open smile, small eyebrow dots, soft pink blush. Personality: loyal, warm and eager to help. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 토리 1단계 소품 자세 6칸 — 원본 파일 이름 `rabbit_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn bunny shaped like a fluffy cotton ball, with tiny stub paws and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2). Birth mark: its short ears are still folded back over its head like a soft little bow with pink insides, and it hugs a single small four-leaf clover leaf (#8fd08a) to its chest. Face: round glossy eyes, a tiny pink rounded nose like a small dot, and a separate small soft "ω" mouth drawn just below it with a clear gap between them; the nose and mouth never touch or cross and never form an x or cross shape, in every cell including the worried, sad and eating faces (there use a small soft curved mouth), soft pink blush. Personality: timid and sweet. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 토리 2단계 소품 자세 6칸 — 원본 파일 이름 `rabbit_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a little bunny with a big head and a big round fluffy cotton tail. Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), little front paws. One ear standing up, the other ear still folded over, pink insides. Face: round glossy eyes with a shy look, a tiny pink rounded nose like a small dot, and a separate small soft "ω" mouth drawn just below it with a clear gap between them; the nose and mouth never touch or cross and never form an x or cross shape, in every cell including the worried, sad and eating faces (there use a small soft curved mouth), soft pink blush. Personality: shy but secretly bouncy. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 토리 3단계 소품 자세 6칸 — 원본 파일 이름 `rabbit_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, fluffy chibi bunny, still round-faced and cute. Long soft upright ears with broad pink insides, soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), fluffy chest and cheeks, visible front paws, a round cotton tail. Face: gentle round glossy eyes, a tiny pink rounded nose like a small dot, and a separate small soft "ω" mouth drawn just below it with a clear gap between them; the nose and mouth never touch or cross and never form an x or cross shape, in every cell including the worried, sad and eating faces (there use a small soft curved mouth), soft pink blush. Personality: gentle and dreamy. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 햄찌 1단계 소품 자세 6칸 — 원본 파일 이름 `hamster_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn hamster shaped like a tiny plump grain of rice, with tiny pink stub paws. Honey-gold fur (#f4b55f) on the head and back, cream face and belly (#fde8c8), tiny round ears with pink insides. Birth mark: it hugs its keepsake, a whole sunflower seed almost as big as itself, dark gray (#5b5560) with cream stripes (#efe6d6), held in both tiny paws against its belly (not worn on the head). Face: small shiny black bead eyes, a tiny pink nose, a tiny "ω" mouth, soft pink blush. Personality: tiny and fidgety. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 햄찌 2단계 소품 자세 6칸 — 원본 파일 이름 `hamster_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a chubby little hamster with hugely stuffed round cheek pouches. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), round ears with pink insides, tiny pink paws. Face: small shiny black bead eyes, a tiny pink nose, two tiny front teeth showing in a grin, soft pink blush. Personality: a hungry little foodie. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 햄찌 3단계 소품 자세 6칸 — 원본 파일 이름 `hamster_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, fluffy, very chubby chibi hamster, round as a ball. Honey-gold fur (#f4b55f), cream face, cheeks and belly (#fde8c8), round ears with pink insides, extra-puffy cheek pouches, tiny pink paws, a tiny tail nub. Face: small shiny black bead eyes, a tiny pink nose, a tiny "ω" mouth, soft pink blush. Personality: a relaxed, happy glutton. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 펭이 1단계 소품 자세 6칸 — 원본 파일 이름 `penguin_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the beak close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one wing to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both wings resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both wings down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn penguin chick, a round ball of thick fluffy baby down. Birth mark: the fluffy down is soft pale gray-periwinkle (#b4b8e6) all over like a winter puffball, with a white face, tiny stub flippers and tiny yellow feet (#f7c35a). Face: small shiny black bead eyes and a tiny yellow beak only (no mouth line, no nose), soft pink blush. Personality: wobbly and dozy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 펭이 2단계 소품 자세 6칸 — 원본 파일 이름 `penguin_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the beak close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one wing to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both wings resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both wings down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a young penguin standing, smooth periwinkle-blue feathers (#8a8fd0) with a few leftover tufts of pale fluffy down, a creamy white face and belly (#f8e8e2), stubby flippers, small yellow feet (#f7c35a). Face: small shiny black bead eyes with a serious look and a tiny yellow beak only (no mouth line, no nose), soft pink blush. Personality: very serious and earnest, but clumsy. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 펭이 3단계 소품 자세 6칸 — 원본 파일 이름 `penguin_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the beak close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one wing to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both wings resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both wings down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown chibi penguin standing upright, still round and cute, smooth periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a creamy white face and soft round belly (#f8e8e2), small yellow feet (#f7c35a), a small tuft of three feathers on top of the head. Face: shiny black bead eyes with a white highlight and a small yellow beak only (no mouth line, no nose), soft pink blush. Personality: dignified and polite. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 여울 1단계 소품 자세 6칸 — 원본 파일 이름 `fox_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn fox kit. Birth mark: it is curled up so its own huge fluffy tail (bigger than its body, white tip) wraps all the way around it like a blanket, only the face, two small pointed ears with dark brown tips (#5a2e1c) and tiny stub paws peeking out. Warm rusty red-orange fur (#e8743b), creamy white muzzle and cheeks (#fdeee0). Face: glossy round eyes, a small black nose, a small sly smile, soft pink blush. Personality: curious and cozy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 여울 2단계 소품 자세 6칸 — 원본 파일 이름 `fox_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a little fox kit with a big head, extra-big pointed ears with dark brown tips (#5a2e1c). Warm rusty red-orange fur (#e8743b), creamy white muzzle, cheeks and chest (#fdeee0), short dark brown socks on the front paws, one big fluffy tail with a white tip. Face: sly almond-shaped glossy eyes, a small black nose, a mischievous grin, soft pink blush. Personality: a sly little trickster. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 여울 3단계 소품 자세 6칸 — 원본 파일 이름 `fox_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, fluffy chibi fox, still round-faced and cute. Large pointed ears with dark brown backs and tips (#5a2e1c), a soft white cheek ruff and fluffy white chest (#fdeee0), warm rusty red-orange fur (#e8743b), dark brown socks, a very big bushy tail with a white tip. Face: sly almond-shaped glossy eyes with long lashes, a small black nose, a knowing little smile, soft pink blush. Personality: clever, charming and playful. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 삐약 1단계 소품 자세 6칸 — 원본 파일 이름 `chick_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the beak close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one wing to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both wings resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both wings down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn chick still half inside its egg. Birth mark: the bottom half of a white eggshell (#fbf6ec) with a zigzag cracked edge worn like round little pants, and a small zigzag piece of the top shell sitting on its head like a tiny cap. Fluffy lemon-yellow down (#ffd95a), tiny stub wings poking out of the shell, tiny orange feet (#f59a3c) peeking out at the bottom. Face: two small shiny black bead eyes and a small orange beak only (no mouth line, no nose, no teeth), soft pink blush. Personality: bright, curious and a little clumsy. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 삐약 2단계 소품 자세 6칸 — 원본 파일 이름 `chick_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the beak close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one wing to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both wings resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both wings down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a rambunctious round chick with messy fluffy lemon-yellow down (#ffd95a) sticking up in tufts, a creamy belly (#fff2b8), little wings, sturdy orange feet (#f59a3c). Only a small zigzag ring of white eggshell (#fbf6ec) is left around its bottom. Face: two shiny black bead eyes and a small orange beak only (no mouth line, no nose, no teeth), soft pink blush. Personality: noisy and energetic, always puffing its chest out. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 삐약 3단계 소품 자세 6칸 — 원본 파일 이름 `chick_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the beak close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one wing to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both wings resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both wings down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two eyes, one beak, two wings and two feet, one tail; no extra or missing wings, feet, eyes or beaks, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a plump young bird standing upright, smooth lemon-yellow feathers (#ffd95a) with a fluffy cream chest (#fff2b8), rounded wings, a perky little fan of tail feathers, orange feet (#f59a3c), a small soft orange-red comb (#f2706b) on top of the head. Face: two shiny black bead eyes with a white highlight and a small orange beak only (no mouth line, no nose, no teeth), soft pink blush. Personality: proud, sunny morning bird. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing, no snacks.
```

### [x] 곰곰 1단계 소품 자세 6칸 — 원본 파일 이름 `bear_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn bear cub shaped like a tiny soft bean-shaped bun, with tiny stub paws. Soft chestnut-brown fur (#a8683c), small round ears with cream insides. Birth mark: it hugs its keepsake, a small round honey pot (warm clay brown #c98a4b) about as big as its head, with a little golden honey drip (#f6c445) over the rim, and a dab of honey on its muzzle. No label, no letters on the pot. Face: small round black eyes, a cream muzzle with a dark brown nose, a tiny smile, soft pink blush. Personality: sleepy and calm. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 곰곰 2단계 소품 자세 6칸 — 원본 파일 이름 `bear_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a chubby bear cub with an oversized round head, soft chestnut-brown fur (#a8683c), round ears with cream insides, soft paws, a round cream belly patch (#f3d9b1). Face: small round black eyes, a cream muzzle with a big dark brown nose, an easygoing grin, soft pink blush. Personality: easygoing and a little clumsy. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 곰곰 3단계 소품 자세 6칸 — 원본 파일 이름 `bear_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, big chubby chibi bear, still round-faced and cute, fluffy cheek tufts, soft chestnut-brown fur (#a8683c), round ears with cream insides, a big round cream belly patch (#f3d9b1), big soft paws with cream pads, a tiny round tail. Face: small round sleepy-looking black eyes, a cream muzzle with a big dark brown nose, a relaxed smile, soft pink blush. Personality: laid-back and big-hearted. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 도치 1단계 소품 자세 6칸 — 원본 파일 이름 `hedgehog_stage1_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Keep its birth mark exactly as in the reference in every cell.
The character: a newborn hedgehog shaped like a small round bun, with a soft cream face (#fbe6cf), tiny round ears, and tiny stub feet. Its back is a smooth soft pale-brown hood (#c9a787) with only a gently wavy edge, no spikes yet. Birth mark: its keepsake, a tiny shiny red apple (#e8604c) with one green leaf, sits balanced on top of its back. Face: small shiny black eyes, a tiny black button nose, a tiny mouth, soft pink blush. Personality: tiny and timid. Apart from this birth mark, no symbols or markings drawn on the body (no moon, sun, star or flower marks). No collar, no bell, no scarf, no jewelry, no snacks.
```

### [x] 도치 2단계 소품 자세 6칸 — 원본 파일 이름 `hedgehog_stage2_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a little hedgehog, clearly bigger and longer than the baby: its body is now an oval, longer than tall, with short legs visible under it (the baby was a small round bun with legs hidden). A soft cream face and belly (#fbe6cf), round ears, tiny pink paws. Its back is one simple rounded warm brown spine coat (#9c7356), outlined by a zigzag edge of about 7 short rounded points standing up (the baby had a smooth hood with no points), with only 2 or 3 simple spine lines inside. Its silhouette must look clearly different from the baby: an oval with a zigzag back, not a round bun. No light dots, no speckles, not hairy, not sharp. Face: small shiny black eyes with a shy look, a tiny black button nose, a tiny mouth, deep pink blush. Personality: very shy, easily startled. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

### [x] 도치 3단계 소품 자세 6칸 — 원본 파일 이름 `hedgehog_stage3_poses.png`
```
Use the attached sprite sheet as the character reference: same character, same style, same size, same colors.
Cute pixel art virtual pet sprite sheet of an original character based on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, cute chibi proportions with a big head, smooth simplified fur or feathers. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of 6 equal full-body cells, no grid lines, generous empty space around each pose so nothing touches or crosses into another cell. Same character, same size, same colors and same ground line in every cell. Body turned slightly to the viewer's left, face toward the viewer.
Row 1: 1) sniffing: leaning forward with the head low and the nose close to the ground, curious half-closed eyes, 2) pushing: leaning forward and reaching out one front paw to push something low in front of it (nothing drawn), playful eyes, 3) perched on top: sitting upright and relaxed as if on top of a cushion or seat (no seat drawn), happy closed-eye smile. Row 2: 4) peeking: crouched very low with the chin and both front paws resting forward as if on the edge of something, ears or head up, curious round eyes, the whole body still drawn, 5) looking up: sitting and tilting the head back to look up high, small open mouth in wonder, 6) splashing: sitting low and slapping both front paws down happily as if splashing water (no water drawn), eyes squeezed shut with joy.
Correct body in every cell: exactly two ears, two eyes, one nose, two front legs and two hind legs (fewer may show when hidden behind the body), one tail; no extra or missing ears, legs, paws, eyes or tails, no duplicated or floating body parts, no second character in a cell.
Genuinely transparent alpha background. No props, no furniture, no water, no ground, no glow, no ground shadow, no motion lines, no sparkles, no hearts, no thought bubbles, no text, no logos, no watermark. Do not draw its keepsake item in these cells.
The character: a grown, plump chibi hedgehog, clearly larger than the child, still round-faced and cute, a soft cream face and belly (#fbe6cf), round ears, tiny pink paws. Its back is one big, full, puffed-up warm brown spine coat (#9c7356) that frames the head from behind like a round mane, outlined by a zigzag edge of about 11 short rounded points, with only a few simple spine lines inside. It often stands upright on its hind legs (cells 1, 2 and 3), so its silhouette is taller and clearly different from the child's low oval body. No light dots, no speckles, not hairy, not sharp; it reads clearly as a hedgehog by the zigzag outline alone. Face: small shiny black eyes with a gentle look, a tiny black button nose, a tiny smile, deep pink blush. Personality: shy but warm-hearted. Keep it small (smaller than the head) and the same design as the baby stage. No symbols or markings drawn on the body (no moon, sun, star or flower marks), nothing added just to show a theme. No collar, no bell, no scarf, no jewelry, no clothing.
```

## 25. 펫 꾸밈 추가·테마 분위기 입자 (Phase 6-2, 2026-12-24)

PRD 3.27·3.33·3.34. 19장과 같은 규격(16×16, 원본 폴더 `입자\`)이다. 새 그림은 7장: 톡톡 효과 4개용 4장 + 빵집·공방·욕실 분위기 3장(음악실은 지금 음표 입자). 주변 반짝임 3개는 지금 입자를 다시 써서 그림이 없고, 생각 풍선 3개·카드 테두리 2개는 코드로 그린다(그림 없음).

| 꾸밈 | id | 이름 | 값 (초기값) | 그림 |
| --- | --- | --- | --- | --- |
| 톡톡 효과 | `trail_clover` | 클로버 톡톡 | 150P | `pt_clover` (새) |
| 톡톡 효과 | `trail_feather` | 깃털 톡톡 | 200P | `pt_feather` (새) |
| 톡톡 효과 | `trail_candy` | 사탕 톡톡 | 200P | `pt_candy` (새) |
| 톡톡 효과 | `trail_cloud` | 구름 톡톡 | 250P | `pt_cloud` (새) |
| 주변 반짝임 | `aura_note` | 음표 바람 | 200P | `pt_note` (있음) |
| 주변 반짝임 | `aura_leaf` | 나뭇잎 바람 | 200P | `pt_leaf` (있음) |
| 주변 반짝임 | `aura_snow` | 눈송이 바람 | 250P | `pt_snowflake` (있음) |
| 생각 풍선 | `bubble_drop` | 물방울 풍선 | 발자국 10 | 코드 |
| 생각 풍선 | `bubble_lace` | 레이스 풍선 | 발자국 15 | 코드 |
| 생각 풍선 | `bubble_moon` | 달 풍선 | 발자국 20 | 코드 |
| 카드 테두리 | `frame_picnic` | 피크닉 체크 | 발자국 10 | 코드 |
| 카드 테두리 | `frame_night` | 별밤 금빛 | 발자국 20 | 코드 |
| 분위기 | 빵집 | 밀가루 가루 | | `pt_flour` (새) |
| 분위기 | 음악실 | 음표 | | `pt_note` (있음) |
| 분위기 | 공방 | 톱밥 | | `pt_sawdust` (새) |
| 분위기 | 욕실 | 거품 | | `pt_foam` (새) |

### [x] 클로버 (톡톡 효과) — id `clover` — 원본 파일 이름 `pt_clover.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small four-leaf clover in fresh green with a tiny stem.
```

### [x] 깃털 (톡톡 효과) — id `feather` — 원본 파일 이름 `pt_feather.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small soft white feather with a pale blue tip, gently curved.
```

### [x] 사탕 (톡톡 효과) — id `candy` — 원본 파일 이름 `pt_candy.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small round wrapped candy in pastel pink with twisted wrapper ends.
```

### [x] 구름 (톡톡 효과) — id `cloud` — 원본 파일 이름 `pt_cloud.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single small fluffy white cloud with a round bumpy top and flat bottom, light blue shading.
```

### [x] 밀가루 (빵집 분위기) — id `flour` — 원본 파일 이름 `pt_flour.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single tiny soft puff of white flour dust, a small round cluster of three dots.
```

### [x] 톱밥 (공방 분위기) — id `sawdust` — 원본 파일 이름 `pt_sawdust.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a single tiny curled wood shaving in light pine color.
```

### [x] 거품 (욕실 분위기) — id `foam` — 원본 파일 이름 `pt_foam.png`
```
Cute kawaii pixel art game particle icon: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with one small white highlight, warm cozy pastel colors, rounded chunky shapes. Single tiny object centered, square image 1024x1024, readable when shrunk to 16x16 pixels, so keep it very simple with few details.
Genuinely transparent alpha background. Only the object itself: no character, no ground, no glow, no vignette, no shadow, no text, no letters, no logos, no watermark.
Object: a small cluster of three white soap foam bubbles of different sizes with pale blue shading.
```
