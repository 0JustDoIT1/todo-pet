# 에셋 출처·라이선스 (PRD 3.5)

앱에 들어가는 그림·소리 파일의 출처를 적는다. 생성 프롬프트와 규격은 [docs/ART_PROMPTS.md](docs/ART_PROMPTS.md).

| 파일 | 출처 (생성 도구·생성일) | 보정 내용 | 라이선스 |
| --- | --- | --- | --- |
| `assets/pets/cat/stage1~3.png` | ChatGPT 이미지 생성(OpenAI), 2026-11~12, 원본 `cat_stage1~3.png`(1536×1024, 투명) | 3×2 칸 분리 → 칸마다 큰 덩어리만 남김(효과선 제거) → 6칸 공통 영역으로 자르기 → 정사각형 맞춤(아래 기준) → 64×64 축소(면적 평균) → 투명도 이진화 → 384×64 시트. 방향은 원본 그대로(왼쪽) | 생성 도구 이용약관에 따름(출시 전 상업 이용 조건 확인, PRD 9장) |
| `assets/pets/dog/stage1~3.png` | 같음, 원본 `dog_stage1~3.png` | 같음(1단계 움직임 칸의 바닥 효과선 제거) | 같음 |
| `assets/pets/rabbit/stage1~3.png` | 같음, 원본 `rabbit_stage1~3.png` | 같음(1단계 움직임 칸의 효과선 제거) | 같음 |
| `assets/food/basic.png`, `snack.png`, `special.png` | ChatGPT 이미지 생성(OpenAI), 2026-11 | 그림 영역 자르기 → 정사각형 맞춤 → 32×32 축소 → 투명도 이진화 | 같음 |
| `assets/icon/app_icon.png`, Android `mipmap-*/ic_launcher.png`, iOS `AppIcon.appiconset/*.png` | ChatGPT 이미지 생성(OpenAI), 2026-11 | 1024×1024로 축소, 플랫폼별 기존 크기로 다시 저장(투명도 없음) | 같음 |
| Android `mipmap-*/ic_launcher_foreground.png` (적응형 아이콘 앞쪽 그림) | 위 앱 아이콘과 같음 | 108dp 캔버스의 안전 영역(72dp)에 아이콘 전체를 넣음. 배경색 `#FC5D01`은 `values/ic_launcher_background.xml` | 같음 |

| `assets/fonts/Jua-Regular.ttf` | Jua, Copyright 2018 The Jua Project Authors (Woowahan Brothers). Google Fonts 저장소(github.com/google/fonts, ofl/jua)에서 받음, 2026-11-27 | 없음 | SIL Open Font License 1.1 (`assets/fonts/OFL.txt`, 앱 라이선스 화면에 표시) |

- 원본은 저장소 밖(사용자 기획 폴더, 펫은 `D:\Project\01. 기획용\todopet_이미지\픽셀아트\`)에 있다. 보정은 일회성 Pillow 스크립트로 했고, 같은 그림을 다시 넣을 때는 위 보정 순서를 따른다.
- 특별식 그림에는 호랑가시나무(크리스마스) 장식이 있다. 계절감이 문제되면 프롬프트에 `no seasonal decorations`를 넣어 다시 만든다.
