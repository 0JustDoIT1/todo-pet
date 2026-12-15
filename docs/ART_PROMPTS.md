# 그림 프롬프트 (PRD 3.5)

개발할 때 AI 이미지 생성으로 그림을 만들기 위한 프롬프트와 규칙. 앱은 실행 중에 AI를 호출하지 않는다. 출처 기록은 [ASSETS.md](../ASSETS.md).

스타일은 **2D 픽셀아트(도트)**다. 화면 UI(카드·버튼·색)는 부드러운 파스텔 테마로 따로 만든다(`lib/core/ui/app_theme.dart`). `[x]`는 이미 앱에 들어간 그림, `[ ]`는 아직 만들 그림.

펫은 **동물을 바탕으로 한 오리지널 크리처**다. 2026-12-15부터 A안(14장): 1단계 '아기'는 계열마다 탄생 표시를 지니고, 2단계 '꼬마'는 상징이 보일락 말락한 천방지축, 3단계 '완성'은 상징이 또렷한 귀여운 모습이다. 세 단계는 같은 캐릭터의 성장 과정으로 보여야 한다. 2·2-1·10·12장은 지금 앱에 든 그림(개편 전)의 기록이다.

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
  | 프리즈 | `assets/items/freeze.png` | 32×32 | 투명 |
  | 앱 아이콘 | `assets/icon/app_icon.png` | 1024×1024 | 채움 |
  | 시작·펫 고르기 배경 | `assets/onboarding/bg_intro_top·bottom.png`, `bg_pick_top·bottom.png` | 폭 256 위·아래 장식 띠(가운데 종이는 앱이 같은 색으로 채움) | 띠 밖 투명 |
  | 시작 장면 | `assets/onboarding/scene_intro.png` | 384×230 (그림 영역) | 투명 |
  | 첫 할일 안내 그림 | `assets/items/first_todo.png` | 64×64 | 투명 |
  | 스플래시 배경 | `assets/onboarding/bg_splash_top·bottom.png` | 폭 256 위·아래 장식 띠 | 띠 밖 투명 |
  | 스플래시 잔디 | `assets/onboarding/splash_grass.png` | 폭 384 (그림 영역) | 투명 |

- **펫 칸 순서**: 생성은 3×2(윗줄 기본·눈 감음·기쁨, 아랫줄 배고픔·움직임1·움직임2) + 우울 1장(2-1장), 앱 시트는 `기본 | 눈 감음 | 기쁨 | 배고픔 | 걷기1 | 걷기2 | 우울`.
- **펫 자세**: 얼굴은 보는 사람을 향하고 몸은 **보는 사람 기준 왼쪽으로 살짝 돈** 3/4 자세(꼬리가 오른쪽에 보임). 토끼 2·3단계의 움직임 칸은 얼굴은 정면, 몸은 왼쪽으로 깡총. 앱은 오른쪽으로 갈 때 좌우 반전한다(`pet_sprite.dart`의 `petArtFacesLeft`).
- **펫 특징**: 고양이 줄무늬와 강아지 짝짝이 귀(보는 사람 기준 왼쪽 황갈·오른쪽 진초콜릿)는 캐릭터 식별 요소라 모든 단계에 유지한다. 배고픔 칸은 모든 계열이 파란 땀방울. 방울·스카프·꽃·옷 같은 소품은 없다. 단, 14장 A안의 탄생 표시(알 껍질·잎 이불 등)와 상징 무늬는 몸의 일부로 그린다.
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

## 7. 프리즈 아이콘 1장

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

### [x] 원목 테이블과 머그 (일반, 옆에서 쉬기) — 상점 id `prop_cafe_table` — 원본 파일 이름 `prop_cafe_table.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a tiny round light-wood cafe table on one leg with a cream mug of coffee and a small plate with a slice of pastry on top.
```

### [x] 라탄 바구니 쿠션 (희귀, 쉬기) — 상점 id `prop_rattan_bed` — 원본 파일 이름 `prop_rattan_bed.png`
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

## 14. 펫 9종 그림 개편 — A안 상징 크리처 (2026-12-15)

모든 펫(지금 앱에 있는 5종 + 새 4종)을 이 장의 프롬프트로 다시 만든다. 그림이 들어오면 2·2-1·10-1·10-2·12장 그림(지금 앱에 든 것)을 바꾼다. 한 종에 시트 3장 + 우울 칸 3장 + 모션 3장 = 9장, 모두 81장이다. 만드는 방법·규격은 0·1장, 우울 칸은 2-1장, 모션 시트는 12장과 같다. 색상은 그리지 않는다(11장처럼 스크립트, 상징 색은 털색과 다른 색이라 그대로 남는다).

- **방향 (사용자 결정 2026-12-15)**: 동물을 바탕으로 한 오리지널 크리처. 계열마다 **상징** 하나(달·해·꽃·씨앗·얼음·노을·해돋이·숲·별)가 단계마다 자란다. 상징은 진짜 빛·불이 아니라 털 무늬·모양으로만 그린다.
- **1단계 '아기'**: 태어날 때 가진 **탄생 표시**(달 담요, 귀 이불, 접힌 귀와 클로버, 씨앗 모자, 얼음 부스러기, 꼬리 이불, 알 껍질, 잎 이불, 밤송이 요람)가 몸에 붙어 있다. 작고 동글고 웅크린 모습. 걷기 칸은 아기 콩콩.
- **2단계 '꼬마'**: 탄생 표시가 반쯤 남거나 벗겨지고 상징이 **보일락 말락** 돋는다. 머리·귀가 크고 장난스러운 천방지축 표정·자세.
- **3단계 '완성'**: 탄생 표시는 없어지고 상징이 **또렷하게** 살아난다. 그래도 둥글고 귀엽게(멋있는 쪽 아님).
- **이어지는 것**: 털색 색 코드, 얼굴·눈·볼·`w` 입, 멍이 짝짝이 귀는 세 단계 모두 같다. 펫 id·이름·시트 규격·칸 순서는 그대로.
- **원본 파일 이름은 지금 앱 그림과 같다.** 원본 폴더에 덮어쓰지 않게 `D:\Project\01. 기획용\todopet_이미지\픽셀아트\A안\`에 넣는다.
- **순서 팁**: 한 종씩, 1단계 → 2단계 → 3단계 시트를 같은 대화창에서 이어 만든 뒤 우울 3장 → 모션 3장. 처음 종은 삐약·냥이로 시험해 보고 방향을 확인한다.

| 펫 (id) | 상징 (좋아하는 시간대) | 1단계 탄생 표시 | 2단계 꼬마 | 3단계 완성 | 모션 고유 칸 |
| --- | --- | --- | --- | --- | --- |
| 냥이 (`cat`) | 달 (밤) | 초승달 모양 라벤더 담요 후드 | 꼬리 끝에 초승달 털, 이마에 희미한 초승달 | 이마 초승달 무늬, 초승달로 말린 꼬리 끝 은빛 털뭉치, 등에 작은 별 반점 | 그루밍 |
| 멍이 (`dog`) | 해 (아침) | 짝짝이 귀가 몸을 감싼 귀 이불, 정수리 해 모양 곱슬 | 한쪽 귀만 번쩍, 혀 내밀기, 목둘레 금빛 털이 돋음 | 해바라기 꽃잎 같은 금빛 목 갈기, 이마에 작은 해 무늬 | 배 보이기 |
| 토리 (`rabbit`) | 꽃 (저녁) | 리본처럼 접힌 귀, 네잎클로버를 안음 | 한쪽 귀만 펴짐, 몸만 한 솜꼬리, 정수리 꽃봉오리 | 리본처럼 늘어진 긴 귀 끝 꽃잎 분홍, 정수리 다섯 잎 꽃, 볼 꽃잎 무늬 | 두 발로 서서 코 씰룩 |
| 햄찌 (`hamster`) | 씨앗 (밤) | 해바라기 씨 껍질 모자, 쌀알 모양 | 볼 빵빵, 비뚤어진 씨앗 모자, 등에 씨앗 줄 한 개 | 등에 해바라기 씨 줄무늬, 볼주머니에 작은 별 털 | 볼 빵빵 |
| 펭이 (`penguin`) | 얼음 (아침) | 두툼한 털공, 정수리에 얼음 부스러기 | 털갈이 얼룩, 정수리 얼음 깃 하나 | 얼음 결정 깃 세 개 왕관, 날개 끝 하늘색, 배에 눈꽃 | 배 미끄럼 |
| 여울 (`fox`) | 노을 (저녁) | 몸보다 큰 꼬리를 이불처럼 감음 | 큰 귀, 꼬리 끝이 노을빛으로 물듦 | 노을빛 꼬리 두 개, 이마에 노을색 물방울 무늬 | 덮치기 |
| 삐약 (`chick`) | 해돋이 (아침) | 반쯤 깨진 알: 아래 껍질 바지 + 위 껍질 모자 | 허리에 껍질 고리(기저귀), 부스스한 솜털, 정수리 해돋이 털 | 해돋이 모양 볏, 햇살처럼 펼친 꼬리깃 세 개 | 콕콕 쪼기 |
| 곰곰 (`bear`) | 숲 (낮) | 등을 덮은 큰 잎사귀 이불, 콩알 모양 | 엉덩방아 자세, 머리 위 새싹, 가슴에 꿀방울 반점 | 가슴에 꿀색 하트, 머리·어깨에 새싹과 이끼 | 발 잡고 흔들흔들 |
| 도치 (`hedgehog`) | 별 (밤) | 반쪽 밤송이 요람, 솜털 같은 가시 | 동글동글 가시, 등에 밤송이 조각, 가시 끝 별 하나 | 별 모양으로 펼친 가시, 가시 끝 작은 별들 | 부끄러워 몸 반쯤 말기 |

### 14-1. 고양이 '냥이' (`cat`) — 상징 달

### [ ] 냥이 1단계 — 원본 파일 이름 `cat_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn kitten shaped like a soft round bun, wider than tall, head and body almost one shape, with only tiny stub paws and the tip of a tiny tail peeking out. Warm apricot-orange fur (#fdab58), cream face and belly (#fde1c4), two small rounded triangle ears, one short darker orange stripe on the forehead, short dark whisker lines. Birth mark: a soft lavender (#b9acef) blanket shaped like a crescent moon draped over its head and back like a cozy hood, the two moon tips curling down beside its cheeks. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 2단계 — 원본 파일 이름 `cat_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) bouncy rambunctious step with one front paw kicked up and a cheeky grin, 6) bouncy step with the other front paw up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a playful, mischievous little kitten sitting upright with an oversized round head, extra-big triangle ears with cream insides and a cheeky grin. Warm apricot-orange fur (#fdab58), cream muzzle and fluffy chest tuft (#fde1c4), two or three short darker orange forehead stripes, short dark whisker lines, a thin curled tail. Symbol starting: the crescent hood is gone; a small pale lavender (#b9acef) crescent-moon-shaped patch of fur shows on the tip of its tail and a faint tiny lavender crescent is just starting on its forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 3단계 — 원본 파일 이름 `cat_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) one front paw stepping forward softly, 6) the other front paw stepping forward softly.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi cat sitting upright, still round-faced and cute, not sleek. Large pointed ears with lavender-tinted inner fur tufts (#b9acef), fluffy cheek tufts, warm apricot-orange fur (#fdab58) with soft darker orange tabby stripes on the back, a big fluffy cream chest ruff (#fde1c4), cream paws, short dark whisker lines. Symbol complete: a clear pale lavender crescent-moon mark on the forehead with a tiny white highlight, and a long fluffy tail that curls into a crescent shape ending in a soft silvery-lavender (#d9d0ff) fluffy tip, a few tiny lavender star-shaped speckles on the back. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 1단계 우울 — 원본 파일 이름 `cat_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn kitten shaped like a soft round bun, wider than tall, head and body almost one shape, with only tiny stub paws and the tip of a tiny tail peeking out. Warm apricot-orange fur (#fdab58), cream face and belly (#fde1c4), two small rounded triangle ears, one short darker orange stripe on the forehead, short dark whisker lines. Birth mark: a soft lavender (#b9acef) blanket shaped like a crescent moon draped over its head and back like a cozy hood, the two moon tips curling down beside its cheeks. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 2단계 우울 — 원본 파일 이름 `cat_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a playful, mischievous little kitten sitting upright with an oversized round head, extra-big triangle ears with cream insides and a cheeky grin. Warm apricot-orange fur (#fdab58), cream muzzle and fluffy chest tuft (#fde1c4), two or three short darker orange forehead stripes, short dark whisker lines, a thin curled tail. Symbol starting: the crescent hood is gone; a small pale lavender (#b9acef) crescent-moon-shaped patch of fur shows on the tip of its tail and a faint tiny lavender crescent is just starting on its forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 3단계 우울 — 원본 파일 이름 `cat_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi cat sitting upright, still round-faced and cute, not sleek. Large pointed ears with lavender-tinted inner fur tufts (#b9acef), fluffy cheek tufts, warm apricot-orange fur (#fdab58) with soft darker orange tabby stripes on the back, a big fluffy cream chest ruff (#fde1c4), cream paws, short dark whisker lines. Symbol complete: a clear pale lavender crescent-moon mark on the forehead with a tiny white highlight, and a long fluffy tail that curls into a crescent shape ending in a soft silvery-lavender (#d9d0ff) fluffy tip, a few tiny lavender star-shaped speckles on the back. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 1단계 모션 — 고유 칸 그루밍 — 원본 파일 이름 `cat_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) grooming: sitting and licking one raised front paw, eyes closed contentedly. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn kitten shaped like a soft round bun, wider than tall, head and body almost one shape, with only tiny stub paws and the tip of a tiny tail peeking out. Warm apricot-orange fur (#fdab58), cream face and belly (#fde1c4), two small rounded triangle ears, one short darker orange stripe on the forehead, short dark whisker lines. Birth mark: a soft lavender (#b9acef) blanket shaped like a crescent moon draped over its head and back like a cozy hood, the two moon tips curling down beside its cheeks. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 2단계 모션 — 고유 칸 그루밍 — 원본 파일 이름 `cat_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a playful, mischievous little kitten sitting upright with an oversized round head, extra-big triangle ears with cream insides and a cheeky grin. Warm apricot-orange fur (#fdab58), cream muzzle and fluffy chest tuft (#fde1c4), two or three short darker orange forehead stripes, short dark whisker lines, a thin curled tail. Symbol starting: the crescent hood is gone; a small pale lavender (#b9acef) crescent-moon-shaped patch of fur shows on the tip of its tail and a faint tiny lavender crescent is just starting on its forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 냥이 3단계 모션 — 고유 칸 그루밍 — 원본 파일 이름 `cat_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) grooming: sitting and licking one raised front paw, eyes closed contentedly.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi cat sitting upright, still round-faced and cute, not sleek. Large pointed ears with lavender-tinted inner fur tufts (#b9acef), fluffy cheek tufts, warm apricot-orange fur (#fdab58) with soft darker orange tabby stripes on the back, a big fluffy cream chest ruff (#fde1c4), cream paws, short dark whisker lines. Symbol complete: a clear pale lavender crescent-moon mark on the forehead with a tiny white highlight, and a long fluffy tail that curls into a crescent shape ending in a soft silvery-lavender (#d9d0ff) fluffy tip, a few tiny lavender star-shaped speckles on the back. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-2. 강아지 '멍이' (`dog`) — 상징 해

### [ ] 멍이 1단계 — 원본 파일 이름 `dog_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn puppy shaped like a soft round bun, wider than tall, head and body almost one shape. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), small dark nose. Birth mark: its two big floppy ears wrap down around its round body like a little blanket so only the face and tiny stub paws peek out: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). A tiny golden-yellow (#ffc93c) sun-shaped curl of fur on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 2단계 — 원본 파일 이름 `dog_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) bouncy rambunctious step with one front paw kicked up and a cheeky grin, 6) bouncy step with the other front paw up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little puppy sitting with an oversized head, tongue poking out in a cheeky grin, a stubby wagging tail. Warm caramel-tan fur (#efaa79), cream muzzle and chest (#fcd3b5), small dark nose. Mismatched ears: the ear on the viewer's left light tan and sticking straight up, the ear on the viewer's right chocolate brown (#8d5744) flopped down. Symbol starting: the golden sun curl on the head is bigger and a few golden-yellow (#ffc93c) fur tips are starting to show around the neck. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 3단계 — 원본 파일 이름 `dog_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) one front paw stepping forward with a wagging tail, 6) the other front paw stepping forward with a wagging tail.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi dog sitting upright, still round-faced and cute. Warm caramel-tan fur (#efaa79), cream muzzle and paws (#fcd3b5), small dark nose, long floppy ears hanging past the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail with a golden tip. Symbol complete: a big round fluffy ruff around the neck made of golden-yellow (#ffc93c) and cream fur tufts shaped like sunflower petals, and a small round golden sun-shaped spot on the forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 1단계 우울 — 원본 파일 이름 `dog_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn puppy shaped like a soft round bun, wider than tall, head and body almost one shape. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), small dark nose. Birth mark: its two big floppy ears wrap down around its round body like a little blanket so only the face and tiny stub paws peek out: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). A tiny golden-yellow (#ffc93c) sun-shaped curl of fur on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 2단계 우울 — 원본 파일 이름 `dog_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little puppy sitting with an oversized head, tongue poking out in a cheeky grin, a stubby wagging tail. Warm caramel-tan fur (#efaa79), cream muzzle and chest (#fcd3b5), small dark nose. Mismatched ears: the ear on the viewer's left light tan and sticking straight up, the ear on the viewer's right chocolate brown (#8d5744) flopped down. Symbol starting: the golden sun curl on the head is bigger and a few golden-yellow (#ffc93c) fur tips are starting to show around the neck. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 3단계 우울 — 원본 파일 이름 `dog_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi dog sitting upright, still round-faced and cute. Warm caramel-tan fur (#efaa79), cream muzzle and paws (#fcd3b5), small dark nose, long floppy ears hanging past the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail with a golden tip. Symbol complete: a big round fluffy ruff around the neck made of golden-yellow (#ffc93c) and cream fur tufts shaped like sunflower petals, and a small round golden sun-shaped spot on the forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 1단계 모션 — 고유 칸 배 보이기 — 원본 파일 이름 `dog_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) belly up: lying on its back with all four paws up in the air, happy open smile. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn puppy shaped like a soft round bun, wider than tall, head and body almost one shape. Warm caramel-tan fur (#efaa79), cream face and muzzle (#fcd3b5), small dark nose. Birth mark: its two big floppy ears wrap down around its round body like a little blanket so only the face and tiny stub paws peek out: the ear on the viewer's left light tan, the ear on the viewer's right chocolate brown (#8d5744). A tiny golden-yellow (#ffc93c) sun-shaped curl of fur on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 2단계 모션 — 고유 칸 배 보이기 — 원본 파일 이름 `dog_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) belly up: lying on its back with all four paws up in the air, happy open smile.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little puppy sitting with an oversized head, tongue poking out in a cheeky grin, a stubby wagging tail. Warm caramel-tan fur (#efaa79), cream muzzle and chest (#fcd3b5), small dark nose. Mismatched ears: the ear on the viewer's left light tan and sticking straight up, the ear on the viewer's right chocolate brown (#8d5744) flopped down. Symbol starting: the golden sun curl on the head is bigger and a few golden-yellow (#ffc93c) fur tips are starting to show around the neck. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 멍이 3단계 모션 — 고유 칸 배 보이기 — 원본 파일 이름 `dog_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) belly up: lying on its back with all four paws up in the air, happy open smile.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi dog sitting upright, still round-faced and cute. Warm caramel-tan fur (#efaa79), cream muzzle and paws (#fcd3b5), small dark nose, long floppy ears hanging past the cheeks: viewer's left light tan, viewer's right chocolate brown (#8d5744), a curled tail with a golden tip. Symbol complete: a big round fluffy ruff around the neck made of golden-yellow (#ffc93c) and cream fur tufts shaped like sunflower petals, and a small round golden sun-shaped spot on the forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-3. 토끼 '토리' (`rabbit`) — 상징 꽃

### [ ] 토리 1단계 — 원본 파일 이름 `rabbit_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bunny shaped like a fluffy cotton ball, wider than tall, head and body almost one shape, with only tiny stub paws showing and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2). Birth mark: its short ears are still folded back over its head like a soft little bow with pink insides, and it hugs a single small four-leaf clover leaf (#8fd08a) against its chest with its tiny paws. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 2단계 — 원본 파일 이름 `rabbit_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) crouching to hop toward the viewer's left (face still to the viewer), 6) hopping up toward the viewer's left.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a bouncy, mischievous little bunny sitting upright with an oversized head and a cheeky grin. Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), visible little front paws, a huge round fluffy cotton tail almost as big as its body. One ear standing up tall, the other ear still folded over. Symbol starting: a tiny pink (#f7a8c4) flower-bud-shaped fur tuft is sprouting on top of the head; no clover anymore. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 3단계 — 원본 파일 이름 `rabbit_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) crouching to hop toward the viewer's left (face still to the viewer), 6) hopping up toward the viewer's left.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi bunny sitting upright, still round-faced and cute. Very long soft ears hanging down beside the face like ribbons, with broad pink insides and ear tips turning flower-petal pink (#f7a8c4). Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), fluffy chest and cheeks, a big round cotton tail. Symbol complete: a small five-petal pink flower-shaped fur tuft on top of the head with a light green (#8fd08a) leaf-shaped tuft beside it, and a tiny pink petal-shaped mark on each cheek. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 1단계 우울 — 원본 파일 이름 `rabbit_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bunny shaped like a fluffy cotton ball, wider than tall, head and body almost one shape, with only tiny stub paws showing and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2). Birth mark: its short ears are still folded back over its head like a soft little bow with pink insides, and it hugs a single small four-leaf clover leaf (#8fd08a) against its chest with its tiny paws. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 2단계 우울 — 원본 파일 이름 `rabbit_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a bouncy, mischievous little bunny sitting upright with an oversized head and a cheeky grin. Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), visible little front paws, a huge round fluffy cotton tail almost as big as its body. One ear standing up tall, the other ear still folded over. Symbol starting: a tiny pink (#f7a8c4) flower-bud-shaped fur tuft is sprouting on top of the head; no clover anymore. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 3단계 우울 — 원본 파일 이름 `rabbit_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi bunny sitting upright, still round-faced and cute. Very long soft ears hanging down beside the face like ribbons, with broad pink insides and ear tips turning flower-petal pink (#f7a8c4). Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), fluffy chest and cheeks, a big round cotton tail. Symbol complete: a small five-petal pink flower-shaped fur tuft on top of the head with a light green (#8fd08a) leaf-shaped tuft beside it, and a tiny pink petal-shaped mark on each cheek. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 1단계 모션 — 고유 칸 두 발로 서서 코 씰룩 — 원본 파일 이름 `rabbit_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) standing up tall on the hind legs, front paws tucked, nose twitching, ears perked. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bunny shaped like a fluffy cotton ball, wider than tall, head and body almost one shape, with only tiny stub paws showing and a round puff tail. Soft white fur (#fdf4f3) with lavender-gray lower shading (#dbc9d2). Birth mark: its short ears are still folded back over its head like a soft little bow with pink insides, and it hugs a single small four-leaf clover leaf (#8fd08a) against its chest with its tiny paws. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 2단계 모션 — 고유 칸 두 발로 서서 코 씰룩 — 원본 파일 이름 `rabbit_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) standing up tall on the hind legs, front paws tucked, nose twitching, ears perked.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a bouncy, mischievous little bunny sitting upright with an oversized head and a cheeky grin. Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), visible little front paws, a huge round fluffy cotton tail almost as big as its body. One ear standing up tall, the other ear still folded over. Symbol starting: a tiny pink (#f7a8c4) flower-bud-shaped fur tuft is sprouting on top of the head; no clover anymore. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 토리 3단계 모션 — 고유 칸 두 발로 서서 코 씰룩 — 원본 파일 이름 `rabbit_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) standing up tall on the hind legs, front paws tucked, nose twitching, ears perked.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi bunny sitting upright, still round-faced and cute. Very long soft ears hanging down beside the face like ribbons, with broad pink insides and ear tips turning flower-petal pink (#f7a8c4). Soft white fur (#fdf4f3) with lavender-gray shading (#dbc9d2), fluffy chest and cheeks, a big round cotton tail. Symbol complete: a small five-petal pink flower-shaped fur tuft on top of the head with a light green (#8fd08a) leaf-shaped tuft beside it, and a tiny pink petal-shaped mark on each cheek. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-4. 햄스터 '햄찌' (`hamster`) — 상징 씨앗

### [ ] 햄찌 1단계 — 원본 파일 이름 `hamster_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hamster shaped like a tiny plump grain of rice lying down, wider than tall, with only tiny pink stub paws showing. Honey-gold fur (#f4b55f) on the head and back, cream face and belly (#fde8c8), tiny round ears with pink insides, small puffy cheeks. Birth mark: it wears half of a big sunflower seed shell on its head like a little cap, the shell dark gray (#5b5560) with cream stripes (#efe6d6). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 2단계 — 원본 파일 이름 `hamster_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) bouncy rambunctious step with one front paw kicked up and a cheeky grin, 6) bouncy step with the other front paw up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a mischievous little hamster sitting upright with hugely stuffed round cheek pouches and a cheeky grin, a chubby body. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), round ears with pink insides, tiny pink paws. The sunflower seed shell cap (dark gray #5b5560 with cream stripes) now sits crookedly tilted on its head. Symbol starting: one thin seed-shaped dark gray stripe is starting down the middle of its back. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 3단계 — 원본 파일 이름 `hamster_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) scurrying with one tiny front paw forward, 6) scurrying with the other tiny front paw forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chubby chibi hamster sitting upright, still round-faced and cute, no seed cap anymore. Honey-gold fur (#f4b55f), cream face and belly (#fde8c8), round ears with pink insides, extra-puffy cheek pouches, tiny pink paws, fluffy cream chest. Symbol complete: a sunflower-seed-shaped pattern of dark gray (#5b5560) and cream stripes down its back, and a tiny pale-gold (#ffe27a) star-shaped fur spot on each cheek pouch. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 1단계 우울 — 원본 파일 이름 `hamster_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hamster shaped like a tiny plump grain of rice lying down, wider than tall, with only tiny pink stub paws showing. Honey-gold fur (#f4b55f) on the head and back, cream face and belly (#fde8c8), tiny round ears with pink insides, small puffy cheeks. Birth mark: it wears half of a big sunflower seed shell on its head like a little cap, the shell dark gray (#5b5560) with cream stripes (#efe6d6). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 2단계 우울 — 원본 파일 이름 `hamster_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a mischievous little hamster sitting upright with hugely stuffed round cheek pouches and a cheeky grin, a chubby body. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), round ears with pink insides, tiny pink paws. The sunflower seed shell cap (dark gray #5b5560 with cream stripes) now sits crookedly tilted on its head. Symbol starting: one thin seed-shaped dark gray stripe is starting down the middle of its back. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 3단계 우울 — 원본 파일 이름 `hamster_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chubby chibi hamster sitting upright, still round-faced and cute, no seed cap anymore. Honey-gold fur (#f4b55f), cream face and belly (#fde8c8), round ears with pink insides, extra-puffy cheek pouches, tiny pink paws, fluffy cream chest. Symbol complete: a sunflower-seed-shaped pattern of dark gray (#5b5560) and cream stripes down its back, and a tiny pale-gold (#ffe27a) star-shaped fur spot on each cheek pouch. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 1단계 모션 — 고유 칸 볼 빵빵 — 원본 파일 이름 `hamster_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) cheeks puffed up hugely round, eyes squeezed shut happily, tiny paws on the cheeks. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hamster shaped like a tiny plump grain of rice lying down, wider than tall, with only tiny pink stub paws showing. Honey-gold fur (#f4b55f) on the head and back, cream face and belly (#fde8c8), tiny round ears with pink insides, small puffy cheeks. Birth mark: it wears half of a big sunflower seed shell on its head like a little cap, the shell dark gray (#5b5560) with cream stripes (#efe6d6). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 2단계 모션 — 고유 칸 볼 빵빵 — 원본 파일 이름 `hamster_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) cheeks puffed up hugely round, eyes squeezed shut happily, tiny paws on the cheeks.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a mischievous little hamster sitting upright with hugely stuffed round cheek pouches and a cheeky grin, a chubby body. Honey-gold fur (#f4b55f) on the head and back, cream face, cheeks and belly (#fde8c8), round ears with pink insides, tiny pink paws. The sunflower seed shell cap (dark gray #5b5560 with cream stripes) now sits crookedly tilted on its head. Symbol starting: one thin seed-shaped dark gray stripe is starting down the middle of its back. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 햄찌 3단계 모션 — 고유 칸 볼 빵빵 — 원본 파일 이름 `hamster_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) cheeks puffed up hugely round, eyes squeezed shut happily, tiny paws on the cheeks.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chubby chibi hamster sitting upright, still round-faced and cute, no seed cap anymore. Honey-gold fur (#f4b55f), cream face and belly (#fde8c8), round ears with pink insides, extra-puffy cheek pouches, tiny pink paws, fluffy cream chest. Symbol complete: a sunflower-seed-shaped pattern of dark gray (#5b5560) and cream stripes down its back, and a tiny pale-gold (#ffe27a) star-shaped fur spot on each cheek pouch. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-5. 펭귄 '펭이' (`penguin`) — 상징 얼음

### [ ] 펭이 1단계 — 원본 파일 이름 `penguin_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, head feathers drooping, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn penguin chick shaped like a round winter puffball of extra-thick fluffy down, wider than tall, head and body almost one shape, tiny stub flippers and tiny yellow feet. Soft periwinkle-blue down (#8a8fd0) with a white face, a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it. Birth mark: a few tiny pale icy-blue (#a8e4f5) ice-crystal flecks caught in the fluff on top of its head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 2단계 — 원본 파일 이름 `penguin_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, head feathers drooping, a small blue sweat drop on the head, 5) clumsy waddle leaning to one side with flippers out, 6) waddle leaning to the other side.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a clumsy, playful young penguin standing with an oversized head and stubby flippers out, a cheeky grin. Patchy molting look: smooth periwinkle-blue feathers (#8a8fd0) showing through leftover tufts of fluffy pale down, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet. Symbol starting: one small pale icy-blue (#a8e4f5) ice-crystal-shaped feather sticking up on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 3단계 — 원본 파일 이름 `penguin_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, head feathers drooping, a small blue sweat drop on the head, 5) waddling and leaning to one side, flippers out a little, 6) waddling and leaning to the other side.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still round-faced and cute. Smooth periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a fluffy creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet. Symbol complete: a small crest of three pale icy-blue (#a8e4f5) ice-crystal-shaped feathers on top of the head, pale icy-blue flipper tips, and a tiny snowflake-shaped spot on the belly. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 1단계 우울 — 원본 파일 이름 `penguin_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn penguin chick shaped like a round winter puffball of extra-thick fluffy down, wider than tall, head and body almost one shape, tiny stub flippers and tiny yellow feet. Soft periwinkle-blue down (#8a8fd0) with a white face, a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it. Birth mark: a few tiny pale icy-blue (#a8e4f5) ice-crystal flecks caught in the fluff on top of its head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 2단계 우울 — 원본 파일 이름 `penguin_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a clumsy, playful young penguin standing with an oversized head and stubby flippers out, a cheeky grin. Patchy molting look: smooth periwinkle-blue feathers (#8a8fd0) showing through leftover tufts of fluffy pale down, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet. Symbol starting: one small pale icy-blue (#a8e4f5) ice-crystal-shaped feather sticking up on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 3단계 우울 — 원본 파일 이름 `penguin_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still round-faced and cute. Smooth periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a fluffy creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet. Symbol complete: a small crest of three pale icy-blue (#a8e4f5) ice-crystal-shaped feathers on top of the head, pale icy-blue flipper tips, and a tiny snowflake-shaped spot on the belly. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 1단계 모션 — 고유 칸 배 미끄럼 — 원본 파일 이름 `penguin_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing on tiptoes with both flippers raised high above the head, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, flippers raised, eyes curved shut, mouth open smiling, 4) belly sliding: lying flat on its belly with flippers stretched back, happy face. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn penguin chick shaped like a round winter puffball of extra-thick fluffy down, wider than tall, head and body almost one shape, tiny stub flippers and tiny yellow feet. Soft periwinkle-blue down (#8a8fd0) with a white face, a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it. Birth mark: a few tiny pale icy-blue (#a8e4f5) ice-crystal flecks caught in the fluff on top of its head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 2단계 모션 — 고유 칸 배 미끄럼 — 원본 파일 이름 `penguin_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing on tiptoes with both flippers raised high above the head, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, flippers raised, eyes curved shut, mouth open smiling, 4) belly sliding: lying flat on its belly with flippers stretched back, happy face.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a clumsy, playful young penguin standing with an oversized head and stubby flippers out, a cheeky grin. Patchy molting look: smooth periwinkle-blue feathers (#8a8fd0) showing through leftover tufts of fluffy pale down, a creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet. Symbol starting: one small pale icy-blue (#a8e4f5) ice-crystal-shaped feather sticking up on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 펭이 3단계 모션 — 고유 칸 배 미끄럼 — 원본 파일 이름 `penguin_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing on tiptoes with both flippers raised high above the head, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, flippers raised, eyes curved shut, mouth open smiling, 4) belly sliding: lying flat on its belly with flippers stretched back, happy face.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi penguin standing upright, still round-faced and cute. Smooth periwinkle-blue feathers (#8a8fd0) on the head, back and flippers, a fluffy creamy white face and belly (#f8e8e2), a tiny yellow beak (#f7c35a) with a small "w"-shaped smile line under it, small yellow feet. Symbol complete: a small crest of three pale icy-blue (#a8e4f5) ice-crystal-shaped feathers on top of the head, pale icy-blue flipper tips, and a tiny snowflake-shaped spot on the belly. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-6. 여우 '여울' (`fox`) — 상징 노을

### [ ] 여울 1단계 — 원본 파일 이름 `fox_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn fox kit curled up so its own huge fluffy tail (bigger than its body, white tip) wraps all the way around it like a blanket, only the face, two small pointed ears with dark brown tips (#5a2e1c) and tiny stub paws peeking out. Warm rusty red-orange fur (#e8743b), creamy white muzzle and cheeks (#fdeee0). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 2단계 — 원본 파일 이름 `fox_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) bouncy rambunctious step with one front paw kicked up and a cheeky grin, 6) bouncy step with the other front paw up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a playful, pouncy little fox kit sitting upright with an oversized head, extra-big pointed ears with dark brown tips (#5a2e1c) and a mischievous grin. Warm rusty red-orange fur (#e8743b), creamy white muzzle, cheeks and chest (#fdeee0), short dark brown socks on the front paws, one big fluffy tail. Symbol starting: the white tail tip is just starting to blush a soft sunset coral-pink (#ff9db0). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 3단계 — 원본 파일 이름 `fox_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears flattened down, a small blue sweat drop on the head, 5) trotting with one front paw stepping forward, 6) trotting with the other front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi fox sitting upright, still round-faced and cute. Large pointed ears with dark brown backs and tips (#5a2e1c) and fluffy cream insides, a soft white cheek ruff and big fluffy white chest (#fdeee0), warm rusty red-orange fur (#e8743b), dark brown socks. Symbol complete: two big bushy tails fanned out behind it, each fading from orange into sunset coral-pink (#ff9db0) and soft violet (#c79be0) at the tips, and a small sunset-coral teardrop-shaped mark on the forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 1단계 우울 — 원본 파일 이름 `fox_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn fox kit curled up so its own huge fluffy tail (bigger than its body, white tip) wraps all the way around it like a blanket, only the face, two small pointed ears with dark brown tips (#5a2e1c) and tiny stub paws peeking out. Warm rusty red-orange fur (#e8743b), creamy white muzzle and cheeks (#fdeee0). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 2단계 우울 — 원본 파일 이름 `fox_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a playful, pouncy little fox kit sitting upright with an oversized head, extra-big pointed ears with dark brown tips (#5a2e1c) and a mischievous grin. Warm rusty red-orange fur (#e8743b), creamy white muzzle, cheeks and chest (#fdeee0), short dark brown socks on the front paws, one big fluffy tail. Symbol starting: the white tail tip is just starting to blush a soft sunset coral-pink (#ff9db0). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 3단계 우울 — 원본 파일 이름 `fox_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi fox sitting upright, still round-faced and cute. Large pointed ears with dark brown backs and tips (#5a2e1c) and fluffy cream insides, a soft white cheek ruff and big fluffy white chest (#fdeee0), warm rusty red-orange fur (#e8743b), dark brown socks. Symbol complete: two big bushy tails fanned out behind it, each fading from orange into sunset coral-pink (#ff9db0) and soft violet (#c79be0) at the tips, and a small sunset-coral teardrop-shaped mark on the forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 1단계 모션 — 고유 칸 덮치기 — 원본 파일 이름 `fox_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) pouncing: diving down head-first in a playful arc with both front paws tucked together and the tail up, eyes bright and smiling. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn fox kit curled up so its own huge fluffy tail (bigger than its body, white tip) wraps all the way around it like a blanket, only the face, two small pointed ears with dark brown tips (#5a2e1c) and tiny stub paws peeking out. Warm rusty red-orange fur (#e8743b), creamy white muzzle and cheeks (#fdeee0). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 2단계 모션 — 고유 칸 덮치기 — 원본 파일 이름 `fox_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) pouncing: diving down head-first in a playful arc with both front paws tucked together and the tail up, eyes bright and smiling.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a playful, pouncy little fox kit sitting upright with an oversized head, extra-big pointed ears with dark brown tips (#5a2e1c) and a mischievous grin. Warm rusty red-orange fur (#e8743b), creamy white muzzle, cheeks and chest (#fdeee0), short dark brown socks on the front paws, one big fluffy tail. Symbol starting: the white tail tip is just starting to blush a soft sunset coral-pink (#ff9db0). Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 여울 3단계 모션 — 고유 칸 덮치기 — 원본 파일 이름 `fox_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) pouncing: diving down head-first in a playful arc with both front paws tucked together and the tail up, eyes bright and smiling.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, fluffy chibi fox sitting upright, still round-faced and cute. Large pointed ears with dark brown backs and tips (#5a2e1c) and fluffy cream insides, a soft white cheek ruff and big fluffy white chest (#fdeee0), warm rusty red-orange fur (#e8743b), dark brown socks. Symbol complete: two big bushy tails fanned out behind it, each fading from orange into sunset coral-pink (#ff9db0) and soft violet (#c79be0) at the tips, and a small sunset-coral teardrop-shaped mark on the forehead. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-7. 병아리 '삐약' (`chick`) — 상징 해돋이

### [ ] 삐약 1단계 — 원본 파일 이름 `chick_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, head tuft drooping, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn chick still half inside its egg. Birth mark: the bottom half of a white eggshell (#fbf6ec) with a zigzag cracked edge worn like round little pants, and a small zigzag piece of the top shell sitting on its head like a tiny cap. Fluffy lemon-yellow down (#ffd95a) with a creamy lighter face (#fff2b8), tiny stub wings poking out of the shell, tiny orange feet (#f59a3c) peeking out at the bottom, a tiny orange beak with a small "w"-shaped smile line under it. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 2단계 — 원본 파일 이름 `chick_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, head tuft drooping, a small blue sweat drop on the head, 5) bouncy hop with both little wings flapping open, 6) landing hop with wings tucked.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little chick standing with an oversized round head and a cheeky grin, messy fluffy lemon-yellow down (#ffd95a) sticking up in tufts, creamy belly (#fff2b8), little wings flapping, orange feet (#f59a3c), a small orange beak with a small "w"-shaped smile line under it. The top shell cap is gone; only a small zigzag-edged ring of white eggshell (#fbf6ec) is left around its hips like a diaper. Symbol starting: a tiny orange (#ff9a3c) sunrise-shaped tuft is sprouting on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 3단계 — 원본 파일 이름 `chick_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, head tuft drooping, a small blue sweat drop on the head, 5) stepping forward with one foot and wings slightly open, 6) stepping with the other foot.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi young chicken standing upright, still round-faced, plump and cute, no eggshell anymore. Soft smooth lemon-yellow feathers (#ffd95a) with a fluffy cream chest (#fff2b8), rounded wings, orange feet (#f59a3c), a small orange beak with a small "w"-shaped smile line under it. Symbol complete: a comb on top of the head shaped like a little rising sun with short rays (soft red-orange #f2706b to orange #ff9a3c), and three orange tail feathers fanned out like sun rays. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 1단계 우울 — 원본 파일 이름 `chick_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn chick still half inside its egg. Birth mark: the bottom half of a white eggshell (#fbf6ec) with a zigzag cracked edge worn like round little pants, and a small zigzag piece of the top shell sitting on its head like a tiny cap. Fluffy lemon-yellow down (#ffd95a) with a creamy lighter face (#fff2b8), tiny stub wings poking out of the shell, tiny orange feet (#f59a3c) peeking out at the bottom, a tiny orange beak with a small "w"-shaped smile line under it. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 2단계 우울 — 원본 파일 이름 `chick_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little chick standing with an oversized round head and a cheeky grin, messy fluffy lemon-yellow down (#ffd95a) sticking up in tufts, creamy belly (#fff2b8), little wings flapping, orange feet (#f59a3c), a small orange beak with a small "w"-shaped smile line under it. The top shell cap is gone; only a small zigzag-edged ring of white eggshell (#fbf6ec) is left around its hips like a diaper. Symbol starting: a tiny orange (#ff9a3c) sunrise-shaped tuft is sprouting on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 3단계 우울 — 원본 파일 이름 `chick_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi young chicken standing upright, still round-faced, plump and cute, no eggshell anymore. Soft smooth lemon-yellow feathers (#ffd95a) with a fluffy cream chest (#fff2b8), rounded wings, orange feet (#f59a3c), a small orange beak with a small "w"-shaped smile line under it. Symbol complete: a comb on top of the head shaped like a little rising sun with short rays (soft red-orange #f2706b to orange #ff9a3c), and three orange tail feathers fanned out like sun rays. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 1단계 모션 — 고유 칸 콕콕 쪼기 — 원본 파일 이름 `chick_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing on tiptoes with both little wings stretched up high, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, wings spread, eyes curved shut, beak open smiling, 4) pecking: leaning forward with the beak tapping the ground, little tail up. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn chick still half inside its egg. Birth mark: the bottom half of a white eggshell (#fbf6ec) with a zigzag cracked edge worn like round little pants, and a small zigzag piece of the top shell sitting on its head like a tiny cap. Fluffy lemon-yellow down (#ffd95a) with a creamy lighter face (#fff2b8), tiny stub wings poking out of the shell, tiny orange feet (#f59a3c) peeking out at the bottom, a tiny orange beak with a small "w"-shaped smile line under it. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 2단계 모션 — 고유 칸 콕콕 쪼기 — 원본 파일 이름 `chick_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing on tiptoes with both little wings stretched up high, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, wings spread, eyes curved shut, beak open smiling, 4) pecking: leaning forward with the beak tapping the ground, little tail up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a rambunctious little chick standing with an oversized round head and a cheeky grin, messy fluffy lemon-yellow down (#ffd95a) sticking up in tufts, creamy belly (#fff2b8), little wings flapping, orange feet (#f59a3c), a small orange beak with a small "w"-shaped smile line under it. The top shell cap is gone; only a small zigzag-edged ring of white eggshell (#fbf6ec) is left around its hips like a diaper. Symbol starting: a tiny orange (#ff9a3c) sunrise-shaped tuft is sprouting on top of the head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 삐약 3단계 모션 — 고유 칸 콕콕 쪼기 — 원본 파일 이름 `chick_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: standing on tiptoes with both little wings stretched up high, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, wings spread, eyes curved shut, beak open smiling, 4) pecking: leaning forward with the beak tapping the ground, little tail up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown chibi young chicken standing upright, still round-faced, plump and cute, no eggshell anymore. Soft smooth lemon-yellow feathers (#ffd95a) with a fluffy cream chest (#fff2b8), rounded wings, orange feet (#f59a3c), a small orange beak with a small "w"-shaped smile line under it. Symbol complete: a comb on top of the head shaped like a little rising sun with short rays (soft red-orange #f2706b to orange #ff9a3c), and three orange tail feathers fanned out like sun rays. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-8. 곰 '곰곰' (`bear`) — 상징 숲

### [ ] 곰곰 1단계 — 원본 파일 이름 `bear_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bear cub shaped like a tiny soft bean-shaped bun lying down, wider than tall, with only the face and tiny stub paws peeking out. Soft chestnut-brown fur (#a8683c), a cream muzzle (#f3d9b1) with a small dark brown nose, small round ears with cream insides. Birth mark: a big soft green leaf (#7cc576) with a light vein draped over its back like a blanket. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 2단계 — 원본 파일 이름 `bear_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) bouncy rambunctious step with one front paw kicked up and a cheeky grin, 6) bouncy step with the other front paw up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a clumsy, playful bear cub sitting on its bottom with its legs stuck out in front and a cheeky grin, an oversized round head. Soft chestnut-brown fur (#a8683c), cream muzzle (#f3d9b1), dark brown nose, round ears with cream insides, soft paws. The leaf is now just one small green leaf sprout (#7cc576) stuck on top of its head. Symbol starting: a small amber (#f2b33d) honey-drop-shaped patch is appearing on its chest. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 3단계 — 원본 파일 이름 `bear_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, ears drooping, a small blue sweat drop on the head, 5) plodding with one big front paw stepping forward, 6) plodding with the other big front paw stepping forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, big chubby chibi bear sitting upright, still round-faced and cute, fluffy cheek tufts. Soft chestnut-brown fur (#a8683c), cream muzzle (#f3d9b1), dark brown nose, round ears with cream insides, big soft paws with cream pads, a tiny round tail. Symbol complete: a large amber (#f2b33d) heart-shaped patch on its chest, and two little green leaf sprouts (#7cc576) with tiny moss tufts on the top of its head and one shoulder. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 1단계 우울 — 원본 파일 이름 `bear_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bear cub shaped like a tiny soft bean-shaped bun lying down, wider than tall, with only the face and tiny stub paws peeking out. Soft chestnut-brown fur (#a8683c), a cream muzzle (#f3d9b1) with a small dark brown nose, small round ears with cream insides. Birth mark: a big soft green leaf (#7cc576) with a light vein draped over its back like a blanket. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 2단계 우울 — 원본 파일 이름 `bear_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a clumsy, playful bear cub sitting on its bottom with its legs stuck out in front and a cheeky grin, an oversized round head. Soft chestnut-brown fur (#a8683c), cream muzzle (#f3d9b1), dark brown nose, round ears with cream insides, soft paws. The leaf is now just one small green leaf sprout (#7cc576) stuck on top of its head. Symbol starting: a small amber (#f2b33d) honey-drop-shaped patch is appearing on its chest. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 3단계 우울 — 원본 파일 이름 `bear_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, big chubby chibi bear sitting upright, still round-faced and cute, fluffy cheek tufts. Soft chestnut-brown fur (#a8683c), cream muzzle (#f3d9b1), dark brown nose, round ears with cream insides, big soft paws with cream pads, a tiny round tail. Symbol complete: a large amber (#f2b33d) heart-shaped patch on its chest, and two little green leaf sprouts (#7cc576) with tiny moss tufts on the top of its head and one shoulder. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 1단계 모션 — 고유 칸 발 잡고 흔들흔들 — 원본 파일 이름 `bear_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) sitting on its bottom holding its own hind feet with its front paws, rocking happily, eyes curved shut. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn bear cub shaped like a tiny soft bean-shaped bun lying down, wider than tall, with only the face and tiny stub paws peeking out. Soft chestnut-brown fur (#a8683c), a cream muzzle (#f3d9b1) with a small dark brown nose, small round ears with cream insides. Birth mark: a big soft green leaf (#7cc576) with a light vein draped over its back like a blanket. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 2단계 모션 — 고유 칸 발 잡고 흔들흔들 — 원본 파일 이름 `bear_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) sitting on its bottom holding its own hind feet with its front paws, rocking happily, eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a clumsy, playful bear cub sitting on its bottom with its legs stuck out in front and a cheeky grin, an oversized round head. Soft chestnut-brown fur (#a8683c), cream muzzle (#f3d9b1), dark brown nose, round ears with cream insides, soft paws. The leaf is now just one small green leaf sprout (#7cc576) stuck on top of its head. Symbol starting: a small amber (#f2b33d) honey-drop-shaped patch is appearing on its chest. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 곰곰 3단계 모션 — 고유 칸 발 잡고 흔들흔들 — 원본 파일 이름 `bear_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) sitting on its bottom holding its own hind feet with its front paws, rocking happily, eyes curved shut.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, big chubby chibi bear sitting upright, still round-faced and cute, fluffy cheek tufts. Soft chestnut-brown fur (#a8683c), cream muzzle (#f3d9b1), dark brown nose, round ears with cream insides, big soft paws with cream pads, a tiny round tail. Symbol complete: a large amber (#f2b33d) heart-shaped patch on its chest, and two little green leaf sprouts (#7cc576) with tiny moss tufts on the top of its head and one shoulder. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


### 14-9. 고슴도치 '도치' (`hedgehog`) — 상징 별

### [ ] 도치 1단계 — 원본 파일 이름 `hedgehog_stage1.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, spines flattened down, a small blue sweat drop on the head, 5) wobbly baby hop: squished down a little, 6) small happy hop up off the ground.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hedgehog sitting snugly inside half of an open chestnut burr husk used like a little round cradle. Birth mark: the husk is soft yellow-green (#b5c96a) with short soft rounded bumps, not sharp. Only the head and tiny stub feet peek out. A soft cream face (#fbe6cf), a small pink nose, tiny round ears; its own spines are still just soft fluffy pale-brown down (#c9a787) on top of its head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 2단계 — 원본 파일 이름 `hedgehog_stage2.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, spines flattened down, a small blue sweat drop on the head, 5) bouncy rambunctious step with one front paw kicked up and a cheeky grin, 6) bouncy step with the other front paw up.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a playful little hedgehog sitting upright with an oversized round head and a cheeky grin, rolling-around energy. A soft cream face and belly (#fbe6cf), a small pink nose, round ears, tiny pink paws. Short soft rounded warm brown spines (#9c7356) with cream tips (#e9d2b4) popping up on the head and back, drawn blunt and round, not sharp; one small piece of the yellow-green husk (#b5c96a) still stuck on its back. Symbol starting: one spine tip has a tiny pale-gold (#ffe27a) star-shaped dot. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 3단계 — 원본 파일 이름 `hedgehog_stage3.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 3 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) neutral, 2) eyes closed peacefully, 3) happy: eyes curved shut, mouth open smiling. Bottom row: 4) hungry: worried eyebrows, small "o" mouth, spines flattened down, a small blue sweat drop on the head, 5) pattering with one tiny front foot forward, 6) pattering with the other tiny front foot forward.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, plump chibi hedgehog sitting upright, still round-faced and cute, fluffy cheek fur, a soft cream face and belly (#fbe6cf), a small pink nose, round ears, tiny pink paws, no husk anymore. A full coat of longer soft rounded warm brown spines (#9c7356), drawn blunt and round, not sharp. Symbol complete: the spines fan out around the head and back in a gentle star shape, and several spine tips are tipped with tiny pale-gold (#ffe27a) star-shaped dots. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 1단계 우울 — 원본 파일 이름 `hedgehog_stage1_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hedgehog sitting snugly inside half of an open chestnut burr husk used like a little round cradle. Birth mark: the husk is soft yellow-green (#b5c96a) with short soft rounded bumps, not sharp. Only the head and tiny stub feet peek out. A soft cream face (#fbe6cf), a small pink nose, tiny round ears; its own spines are still just soft fluffy pale-brown down (#c9a787) on top of its head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 2단계 우울 — 원본 파일 이름 `hedgehog_stage2_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a playful little hedgehog sitting upright with an oversized round head and a cheeky grin, rolling-around energy. A soft cream face and belly (#fbe6cf), a small pink nose, round ears, tiny pink paws. Short soft rounded warm brown spines (#9c7356) with cream tips (#e9d2b4) popping up on the head and back, drawn blunt and round, not sharp; one small piece of the yellow-green husk (#b5c96a) still stuck on its back. Symbol starting: one spine tip has a tiny pale-gold (#ffe27a) star-shaped dot. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 3단계 우울 — 원본 파일 이름 `hedgehog_stage3_sad.png`
```
Cute kawaii pixel art virtual pet sprite of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Square image 1024x1024, one single full-body character centered, face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Pose: sad and gloomy, sitting still: eyes half-closed and looking down, eyebrows slanted sadly, a small downturned mouth, ears (or head tuft) drooping, body slightly slumped. No sweat drop, no tears, no rain cloud, no symbols.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no thought bubbles, no text, no logos, no watermark.
The character: a grown, plump chibi hedgehog sitting upright, still round-faced and cute, fluffy cheek fur, a soft cream face and belly (#fbe6cf), a small pink nose, round ears, tiny pink paws, no husk anymore. A full coat of longer soft rounded warm brown spines (#9c7356), drawn blunt and round, not sharp. Symbol complete: the spines fan out around the head and back in a gentle star shape, and several spine tips are tipped with tiny pale-gold (#ffe27a) star-shaped dots. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 1단계 모션 — 고유 칸 부끄러워 몸 반쯤 말기 — 원본 파일 이름 `hedgehog_stage1_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned very slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) shy half curl: curled halfway into a ball, peeking out with blushing cheeks and shy eyes. The baby birth mark stays on in every pose.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a newborn hedgehog sitting snugly inside half of an open chestnut burr husk used like a little round cradle. Birth mark: the husk is soft yellow-green (#b5c96a) with short soft rounded bumps, not sharp. Only the head and tiny stub feet peek out. A soft cream face (#fbe6cf), a small pink nose, tiny round ears; its own spines are still just soft fluffy pale-brown down (#c9a787) on top of its head. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 2단계 모션 — 고유 칸 부끄러워 몸 반쯤 말기 — 원본 파일 이름 `hedgehog_stage2_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) shy half curl: curled halfway into a ball, peeking out with blushing cheeks and shy eyes.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a playful little hedgehog sitting upright with an oversized round head and a cheeky grin, rolling-around energy. A soft cream face and belly (#fbe6cf), a small pink nose, round ears, tiny pink paws. Short soft rounded warm brown spines (#9c7356) with cream tips (#e9d2b4) popping up on the head and back, drawn blunt and round, not sharp; one small piece of the yellow-green husk (#b5c96a) still stuck on its back. Symbol starting: one spine tip has a tiny pale-gold (#ffe27a) star-shaped dot. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```

### [ ] 도치 3단계 모션 — 고유 칸 부끄러워 몸 반쯤 말기 — 원본 파일 이름 `hedgehog_stage3_moves.png`
```
Cute kawaii pixel art virtual pet sprite sheet of an original creature character based loosely on an animal, not resembling any existing game, anime or franchise character (no Pokemon, Digimon or Tamagotchi look).
Style: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle cel shading with small white highlights, warm cozy colors, big head and small body (chibi), big glossy dark-brown eyes with a large white highlight, a small "w"-shaped mouth, soft round pink blush on both cheeks. Readable when shrunk to 64x64 pixels.
Landscape image 1536x1024 with 2 columns and 2 rows of equal full-body cells, no grid lines. Same character, same size and same ground line in every cell. Face toward the viewer, body turned slightly to the viewer's left so the tail shows on the right.
Top row: 1) sleeping: curled up lying down in a soft round ball, eyes closed peacefully, 2) stretching: front paws stretched far forward on the ground, back end raised, eyes closed happily. Bottom row: 3) jumping for joy: in mid-air, front paws raised, eyes curved shut, mouth open smiling, 4) shy half curl: curled halfway into a ball, peeking out with blushing cheeks and shy eyes.
Genuinely transparent alpha background. No glow, no ground shadow, no motion lines, no sparkles, no "Zzz" letters, no hearts, no thought bubbles, no text, no logos, no watermark.
The character: a grown, plump chibi hedgehog sitting upright, still round-faced and cute, fluffy cheek fur, a soft cream face and belly (#fbe6cf), a small pink nose, round ears, tiny pink paws, no husk anymore. A full coat of longer soft rounded warm brown spines (#9c7356), drawn blunt and round, not sharp. Symbol complete: the spines fan out around the head and back in a gentle star shape, and several spine tips are tipped with tiny pale-gold (#ffe27a) star-shaped dots. Its birth mark and symbol markings are part of the character and look the same in every cell. No other accessories besides the birth mark: no collar, no bell, no scarf, no jewelry, no snacks.
```


## 15. 테마 배경·소품 2차 (Phase 4, 2026-12-13)

테마 4개(피서·놀이방·서재·온실), 테마마다 배경 1장 + 소품 3장, 모두 16장이다. 13장과 같은 규칙(현실에 있는 장소·물건만, 바닥은 비워 둠)이다. 배경 바닥은 결이 한 점으로 모이지 않게(바닥 판자는 가로로) 그리면 긴 화면에서 이어 붙이기 좋다. 괄호 안은 펫 행동(PRD 3.15).

### 15-1. 피서

### [ ] 계곡 평상 (희귀) — 상점 id `bg_valley` — 원본 파일 이름 `bg_valley.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty outdoor spot for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The background scenery fills the upper 30%, the wide ground fills the lower 70%. A clear line where the scenery meets the ground.
Keep the ground completely empty and plain so small pets can walk around: no furniture, no objects, no characters, no animals.
Scene: a cool summer valley: a clear shallow stream with smooth round rocks and green maple trees in the background under a bright sky, a wide wooden Korean pyeongsang platform deck as the ground with long horizontal boards, a few small green leaves near the edge.
```

### [ ] 수박 반통 (일반, 냄새 맡기) — 상점 id `prop_watermelon` — 원본 파일 이름 `prop_watermelon.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: half of a round watermelon lying cut side up, bright red flesh with black seeds and a striped green rind.
```

### [ ] 물놀이 튜브 (일반, 콩콩) — 상점 id `prop_swim_ring` — 원본 파일 이름 `prop_swim_ring.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a round inflatable swim ring with pastel pink and white stripes, lying flat on the ground.
```

### [ ] 선풍기 (희귀, 옆에서 쉬기) — 상점 id `prop_fan` — 원본 파일 이름 `prop_fan.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small retro electric floor fan with a mint-green round cage and soft cream base, its blades drawn still (no motion lines).
```


### 15-2. 놀이방

### [ ] 놀이방 (일반) — 상점 id `bg_playroom` — 원본 파일 이름 `bg_playroom.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: pastel butter-yellow wall with soft white cloud and star shapes painted on it, a round window with a rainbow-striped curtain, a soft floor of pastel puzzle foam mats in mint, pink, yellow and blue squares laid in a simple straight grid.
```

### [ ] 미끄럼틀 (희귀, 콩콩) — 상점 id `prop_slide` — 원본 파일 이름 `prop_slide.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small pastel plastic toddler slide with a short mint ladder and a pink slide, rounded edges.
```

### [ ] 볼풀 (일반, 쉬기) — 상점 id `prop_ball_pit` — 원본 파일 이름 `prop_ball_pit.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small round inflatable ball pit with a soft blue rim, filled with little pastel balls in pink, yellow, mint and white, big enough for a small pet to sit in.
```

### [ ] 블록 더미 (일반, 냄새 맡기) — 상점 id `prop_blocks` — 원본 파일 이름 `prop_blocks.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small stack of chunky wooden toy blocks in pastel red, yellow, blue and green, plain with no letters or numbers.
```


### 15-3. 서재

### [ ] 서재 (일반) — 상점 id `bg_study` — 원본 파일 이름 `bg_study.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: warm deep-green wall with a tall wooden bookshelf full of colorful book spines (no letters), a window with soft afternoon light and a small framed landscape painting, warm walnut wooden floor with long horizontal boards.
```

### [ ] 빈백 소파 (일반, 쉬기) — 상점 id `prop_beanbag` — 원본 파일 이름 `prop_beanbag.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a soft round mustard-yellow bean bag chair, slightly squished in the middle, big enough for a small pet to curl up on.
```

### [ ] 책 더미 (일반, 냄새 맡기) — 상점 id `prop_books` — 원본 파일 이름 `prop_books.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small stack of four hardcover books in muted red, green, blue and cream, slightly uneven, plain covers with no letters.
```

### [ ] 레코드 플레이어 (희귀, 옆에서 쉬기) — 상점 id `prop_record_player` — 원본 파일 이름 `prop_record_player.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small vintage record player in a wooden case with an open lid, a black vinyl record and a little silver arm, on short legs.
```


### 15-4. 온실

### [ ] 유리 온실 (희귀) — 상점 id `bg_greenhouse` — 원본 파일 이름 `bg_greenhouse.png`
```
Cute kawaii pixel art game background: chunky visible pixels, thin dark brown outlines (#2f1108), soft gentle shading, warm cozy pastel colors, rounded shapes, gentle and calm so small cute pets stand out on top of it. No text, no letters, no logos, no watermark.
Portrait image 1024x1536, filled edge to edge (not transparent), no vignette, readable when shrunk to 256x384 pixels. A spacious empty room for a virtual pet home screen, seen from slightly above at a three-quarter angle.
The back wall fills the upper 30%, the wide floor fills the lower 70%. A clear line where wall meets floor.
Keep the floor completely empty and plain so small pets can walk around: no furniture, no rugs, no objects, no characters, no animals.
Room: a sunny glass greenhouse: white-framed glass panes on the back wall showing a soft blue sky, hanging pots with trailing green plants and shelves of small potted plants along the wall, a warm terracotta tile floor laid in a simple straight grid.
```

### [ ] 물뿌리개 (일반, 콩콩) — 상점 id `prop_watering_can` — 원본 파일 이름 `prop_watering_can.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small vintage metal watering can in soft sage green with a long spout and a round handle.
```

### [ ] 꽃 바구니 (일반, 냄새 맡기) — 상점 id `prop_flower_basket` — 원본 파일 이름 `prop_flower_basket.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small woven basket full of fresh flowers in pink, yellow and white with green leaves.
```

### [ ] 나무 벤치 (희귀, 쉬기) — 상점 id `prop_garden_bench` — 원본 파일 이름 `prop_garden_bench.png`
```
Cute kawaii pixel art game item: chunky visible pixels, thick dark brown pixel outline (#2f1108), soft gentle shading with small white highlights, warm cozy colors, rounded chunky shapes. Single object centered, square image 1024x1024, readable at 64x64 pixels, seen from slightly above at a three-quarter angle.
Genuinely transparent alpha background. No glow, no vignette, no ground shadow, no text, no logos, no watermark.
Item: a small low wooden garden bench with slatted seat and back in warm light wood, big enough for a small pet to sit on.
```
