# 에셋 출처·라이선스 (PRD 3.5)

앱에 들어가는 그림·소리 파일의 출처를 적는다. 생성 프롬프트와 규격은 [docs/ART_PROMPTS.md](docs/ART_PROMPTS.md).

| 파일 | 출처 (생성 도구·생성일) | 보정 내용 | 라이선스 |
| --- | --- | --- | --- |
| `assets/pets/<계열>/stage1~3.png`, `stage1~3_moves.png` (펫 그림 A안 9종 27장, 2026-12-17) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 `캐릭터_A안/<계열>_stage<N>_all.png`(1536×1024, 4×3 12칸, 투명, 프롬프트 `docs/ART_PROMPTS.md` 14장) | `tool/art/pet_sheet12.py`: 그림 덩어리를 무게중심이 있는 칸에 넣음(칸 경계를 넘은 그림도 잘리지 않게) → 칸마다 큰 덩어리·애착 물건만 남김(작은 조각 버림) → 시트마다 배율 하나(1~8칸의 발을 맞춘 공통 영역이 64px, 넘치는 모션 칸만 더 줄임) → 발을 칸 바닥에 → 면적 평균 축소 → 투명도 이진화 → 기본 시트 512×64(기본·눈 감음·기쁨·배고픔·걷기 2·우울·먹기)와 모션 시트 256×64(잠·기지개·점프·고유). 도치 2단계 원본은 배경에 옅은 얼룩이 깔려 있어 투명도 200 미만을 지우고 자름(`--alpha hedgehog:2:200`). 방향은 원본 그대로(왼쪽). 예전 그림(2026-11~12, 3×2·우울·2×2 원본)을 대신함 | 생성 도구 이용약관에 따름(출시 전 상업 이용 조건 확인, PRD 9장) |
| `assets/pets/<계열>/stage1~3_<색>.png`, `stage1~3_moves_<색>.png` (색상 9계열 × 3색 × 3단계 × 2장 = 162장, 2026-12-17) | 위 기본색 시트에서 만듦(새로 생성하지 않음) | Pillow 스크립트 `tool/art/pet_skins.py`로 털색만 바꿈: 냥이·멍이·햄찌는 털 hue 범위(냥이·멍이는 채도 높은 줄무늬·짝짝이 귀도)를 원본 진한털·밝은털 사이 위치로 새 색에 옮기고 밝기 비율 유지, 토리는 채도 낮고 밝은 흰 털, 펭이·여울·삐약·곰곰·도치는 털(도치는 가시) hue 범위의 색조만 바꾸고 채도·밝기 비율 유지. 외곽선·눈·볼터치·귀 속·부리·볏·애착 물건(털실 공·네잎클로버·해바라기 씨·꿀단지·사과)·투명도는 그대로. 색 코드는 스크립트 `SKINS` 표 | 같음 |
| `assets/food/basic·snack·special.png`, 같은 이름 `_s1`·`_s3` (9장) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 `food_<등급>.png`·`_s1`·`_s3`(1254×1254, 투명) | 그림 영역 자르기 → 정사각형 맞춤(여백 4%) → 32×32 축소(면적 평균) → 투명도 이진화 | 같음 |
| `assets/emotes/emotes.png` | 같음, 원본 `emotes.png`(1536×1024, 4×2) | 칸 분리 → 옆 칸에서 넘어온 조각 제거 → 칸마다 위와 같이 32×32 → 256×32 시트(1×8) | 같음 |
| `assets/props/prop_cushion·plant·ball·lamp.png` | 같음, 원본 같은 이름(1254×1254, 투명) | 먹이와 같은 방식으로 64×64 | 같음 |
| `assets/props/prop_tent·aquarium·musicbox.png` (희귀, 2026-12-07) | 같음, 원본 같은 이름(투명) | 먹이와 같은 방식으로 64×64 | 같음 |
| `assets/props/prop_coffee_sack·cafe_table·rattan_bed·campfire·log_stool·pinecones·yarn_basket·blanket·stove·tea_table·jar·jegi.png` (테마 소품 12장, 2026-12-13) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 같은 이름(1024×1024, 투명, 프롬프트 `docs/ART_PROMPTS.md` 13장) | 먹이와 같은 방식으로 64×64 (`tool/art/icons.py`) | 같음 |
| `assets/props/prop_watermelon·swim_ring·fan·slide·ball_pit·blocks·beanbag·books·record_player·watering_can·flower_basket·garden_bench.png` (테마 2차 소품 12장, 2026-12-17) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 같은 이름(1024×1024, 투명, 프롬프트 `docs/ART_PROMPTS.md` 15장) | 먹이와 같은 방식으로 64×64 (`tool/art/icons.py`) | 같음 |
| `assets/props/prop_tulips·picnic_mat·bingsu·beach_ball·leaf_pile·pumpkins·tangerines·snow_cushion·bokjumeoni·yut·songpyeon·moon_lantern·xmas_tree·gift_box.png` (계절·기념일 한정 소품 14장) + `prop_star_lamp·paw_rug·pet_house.png` (교환소 한정 소품 3장), 2026-12-18 | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 같은 이름(1024×1024, 투명, 프롬프트 `docs/ART_PROMPTS.md` 17장) | 먹이와 같은 방식으로 64×64 (`tool/art/icons.py`) | 같음 |
| `assets/paws/<계열>.png` (계열 발자국 9장, 2026-12-23) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 폴더 `발자국\` `<계열>_paw·foot.png`(1024×1024, 투명, 진갈색 한 색, 프롬프트 `docs/ART_PROMPTS.md` 18장) | 그림 영역 자르기 → 정사각형 → 16×16 면적 평균 축소 → 투명도 이진화 (`tool/art/icons.py`), 앱이 색을 칠함 | 같음 |
| `assets/particles/<이름>.png` (입자 16장, 2026-12-23) | 같음, 원본 폴더 `입자\` `pt_<이름>.png`(1024×1024, 투명, 19장) | 위와 같이 16×16 (`tool/art/icons.py`) | 같음 |
| ~~`assets/accessories/acc_*.png`~~ (액세서리 19장, 2026-12-18 넣고 2026-12-23 앱에서 뺌, 원본 폴더에만 남음) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 폴더 `액세서리\` 같은 이름(1024×1024, 투명, 프롬프트 `docs/ART_PROMPTS.md` 16·17장) | 그림 영역으로 바짝 잘라 긴 변 32px (`tool/art/icons.py`), 펫 칸별 위치 표는 `tool/art/accessory_anchors.py` | 같음 |
| `assets/onboarding/bg_intro_top·bottom.png`, `bg_pick_top·bottom.png` | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 `bg_onboarding_intro.png`·`bg_onboarding_pick.png`(1024×1536, 채움) | 256×384로 축소(면적 평균) → 가운데 종이색과 다른 줄까지 위·아래 띠로 자르고 종이색 부분은 투명으로 | 생성 도구 이용약관에 따름(출시 전 상업 이용 조건 확인, PRD 9장) |
| `assets/onboarding/bg_splash_top·bottom.png` | 같음, 원본 `bg_splash.png`(1024×1536, 채움) | 시작·펫 고르기 배경과 같은 방식(위·아래 띠) | 같음 |
| `assets/onboarding/splash_grass.png` | 같음, 원본 `splash_grass.png`(1536×1024, 투명) | 그림 영역으로 잘라 폭 384로 축소(면적 평균) → 투명도 이진화 | 같음 |
| `assets/onboarding/scene_intro.png` | 같음, 원본 `scene_intro.png`(1536×1024, 투명) | 그림 영역으로 잘라 폭 384로 축소(면적 평균) → 투명도 이진화 | 같음 |
| `assets/items/first_todo.png` | 같음, 원본 `item_first_todo.png`(1254×1254, 투명) | 먹이 아이콘과 같은 방식으로 64×64 | 같음 |
| `assets/backgrounds/bg_default·mint·night·garden.png` | 같음, 원본 같은 이름(1024×1536, 채움) | 바닥 무늬의 세로 주기를 찾아 아래쪽을 이어 붙여 1024×2048로 늘림 → 256×512로 축소(면적 평균) | 같음 |
| `assets/backgrounds/bg_sakura·beach·cloud.png` (희귀·에픽, 2026-12-07) | 같음, 원본 같은 이름(1024×1536, 채움) | 기본 방들과 같은 방식. 구름 위 방은 바닥 무늬 주기가 짧아 번져 보여서 바닥 아래쪽을 위아래로 뒤집어 이어 붙임 | 같음 |
| `assets/backgrounds/bg_cafe·camp·cabin·hanok.png` (테마 배경 4장, 2026-12-13) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 같은 이름(1024×1536, 채움, 프롬프트 `docs/ART_PROMPTS.md` 13장) | 기본 방들과 같은 방식(`tool/art/backgrounds.py`). 한옥 방은 마루 결이 소실점으로 모여서, 아래쪽은 바닥 맨 아래 띠를 소실점 기준으로 넓혀 가며 이어 붙임(`--perspective bg_hanok:462:135`, 결이 꺾이지 않음) | 같음 |
| `assets/backgrounds/bg_valley·playroom·study·greenhouse.png` (테마 2차 배경 4장, 2026-12-17) | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 같은 이름(1024×1536, 채움, 프롬프트 `docs/ART_PROMPTS.md` 15장) | 기본 방들과 같은 방식(`tool/art/backgrounds.py`). 유리 온실은 타일 줄이 안쪽으로 모여서 `--perspective bg_greenhouse:512:100` | 같음 |
| `assets/icon/app_icon.png`, Android `mipmap-*/ic_launcher.png`, iOS `AppIcon.appiconset/*.png` | ChatGPT 이미지 생성(OpenAI), 2026-12, 원본 `app_icon.png`(1254×1254, 채움) | 1024×1024로 축소, 플랫폼별 기존 크기로 다시 저장(투명도 없음) | 같음 |
| Android `mipmap-*/ic_launcher_foreground.png` (적응형 아이콘 앞쪽 그림) | 위 앱 아이콘과 같음 | 108dp 캔버스의 안전 영역(72dp)에 아이콘 전체를 넣음. 배경색 `#FDBD6D`(아이콘 테두리 평균색)은 `values/ic_launcher_background.xml` | 같음 |
| Android `drawable/ic_stat_paw.xml` (알림 상태 표시줄 아이콘) | Material Icons 'pets' 모양(Google) | 흰 실루엣 벡터로 옮김 | Apache License 2.0 |

| `assets/fonts/Jua-Regular.ttf` | Jua, Copyright 2018 The Jua Project Authors (Woowahan Brothers). Google Fonts 저장소(github.com/google/fonts, ofl/jua)에서 받음, 2026-11-27 | 없음 | SIL Open Font License 1.1 (`assets/fonts/OFL.txt`, 앱 라이선스 화면에 표시) |

- 원본은 저장소 밖(사용자 기획 폴더 `D:\Project\01. 기획용\todopet_이미지\픽셀아트\`, 앱 아이콘 제외)에 있다. 보정은 Pillow 스크립트(`tool/art/`, 사용법은 `tool/art/README.md`)로 했고, 같은 그림을 다시 넣을 때는 위 보정 순서를 따른다.
