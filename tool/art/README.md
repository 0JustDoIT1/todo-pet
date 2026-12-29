# 그림 보정 스크립트

ChatGPT로 만든 원본 그림을 앱 규격으로 바꾸는 Pillow 스크립트. 앱 빌드와 상관없고, 새 그림을 넣거나
다시 만들 때만 쓴다. 규격은 `docs/ART_PROMPTS.md`, 출처는 `ASSETS.md`.

- 필요한 것: Python 3, Pillow, numpy (앱 의존성 아님, 개발 PC에만)
- 원본 폴더: `D:\Project\01. 기획용\todopet_이미지\픽셀아트\` (저장소 밖)
- 저장소 루트에서 실행한다. 아래 `<원본>`은 원본 폴더 경로, 미리보기 파일은 아무 곳에나.

| 스크립트 | 하는 일 | 예 |
| --- | --- | --- |
| `pet_sheet12.py` | 펫 12칸 원본 `<계열>_stage<N>_all.png`(4×3) → `stage<N>.png`(1×8, 먹기 칸 포함) + `stage<N>_moves.png`(1×4). 지금 펫 그림(A안)은 이것으로 만든다. 배경에 옅은 얼룩이 깔린 원본은 `--alpha 계열:단계:200` | `python tool/art/pet_sheet12.py <원본>/캐릭터_A안 assets/pets pv.png cat fox` |
| `pet_poses.py` | 소품 자세 원본 `<계열>_stage<N>_poses.png`(3×2) → `stage<N>_poses.png`(1×6 킁킁·앞발 밀기·올라앉기·빼꼼·올려다보기·물장구, 기본 시트 서 있는 칸과 몸 넓이를 맞춤, `pet_sheet12.py` 다음에) | `python tool/art/pet_poses.py <원본>/캐릭터_A안 assets/pets pv.png cat fox` |
| `pet_sheets.py` (예전 그림) | 펫 원본 `<계열>_stage<N>.png`(3×2) → `assets/pets/<계열>/stage<N>.png`(1×6, 64px, 발 맞춤, 효과선 제거) | `python tool/art/pet_sheets.py <원본> assets/pets pv.png hamster penguin` |
| `pet_sad.py` (예전 그림) | 우울 칸 원본 `<계열>_stage<N>_sad.png` → 시트 7번째 칸 (`pet_sheets.py` 다음에) | `python tool/art/pet_sad.py <원본> assets/pets pv.png hamster penguin` |
| `pet_moves.py` (예전 그림) | 모션 원본 `<계열>_stage<N>_moves.png`(2×2) → `assets/pets/<계열>/stage<N>_moves.png`(1×4 잠·기지개·점프·고유 칸, 기본 시트 크기에 맞춤, `pet_sheets.py` 다음에) | `python tool/art/pet_moves.py <원본> assets/pets pv.png cat dog rabbit hamster penguin` |
| `pet_skins.py` | 기본색 시트의 털색만 바꿔 색상 시트 `stage<N>_<색>.png`(모션·소품 자세 시트가 있으면 `stage<N>_moves_<색>.png`·`stage<N>_poses_<색>.png`도) (색 표는 파일 안 `SKINS`, `lib/features/pet/domain/pet_skins.dart`와 맞춤) | `python tool/art/pet_skins.py assets/pets pv.png hamster` |
| `backgrounds.py` | 방 배경 1024×1536 → 256×512 (바닥 무늬를 이어 붙여 늘림, `--mirror`는 뒤집어 붙임, `--perspective 이름:x:y`는 소실점으로 모이는 마루 결을 원근대로 이어 붙임 — 한옥 방 `bg_hanok:462:135`. 밤 그림 `<이름>_night`는 낮 그림과 같은 간격으로 이어 붙임 — 밤도 `--mirror bg_cloud_night`·`--perspective bg_hanok_night:462:135`) | `python tool/art/backgrounds.py <원본> assets/backgrounds pv.png bg_cloud --mirror bg_cloud` |
| `icons.py` | 먹이·프리즈(32px)·소품(64px)·감정 아이콘 시트(1×8)·계열 발자국(원본 옆 `발자국` 폴더 → `assets/paws/<계열>.png` 16px)·테마 먹이(원본 옆 `먹이` 폴더 `food_<id>` → `assets/food/food_<id>.png` 32px)·입자(원본 옆 `입자` 폴더 `pt_<이름>` → `assets/particles/<이름>.png` 16px). 액세서리는 2026-12-23 앱에서 빼 더 만들지 않음 | `python tool/art/icons.py <원본> assets pv_dir` |
| `head_anchors.py` | 펫 시트(기본 8칸 + 모션 4칸)마다 머리 위·목 위치와 폭을 찾아(지금은 감정 아이콘 머리 위치에만 씀) `lib/features/pet/domain/head_anchors.dart`(생성 파일)를 씀. 잠 칸은 목 액세서리를 숨김, 칸별 손 보정은 파일 안 `OVERRIDES`, 계열 배율은 `HEAD_SCALE` | `python tool/art/head_anchors.py assets lib/features/pet/domain/head_anchors.dart pv.png` |
| `onboarding.py` | 시작·펫 고르기 배경의 위·아래 장식 띠, 시작 장면, 첫 할일 그림 | `python tool/art/onboarding.py <원본> assets pv_dir` |
| `splash.py` | 스플래시 배경 띠·잔디 | `python tool/art/splash.py <원본> assets` |
| `app_icon.py` | 앱 아이콘 → `assets/icon/app_icon.png` + Android·iOS 아이콘 파일(지금 크기 그대로) + 적응형 아이콘 배경색 | `python tool/art/app_icon.py <원본>/app_icon.png .` |

- 새 펫(12칸 원본): `pet_sheet12.py` → (소품 자세 원본이 있으면) `pet_poses.py` → `pet_skins.py`(파일 안 `SRC`에 원본 털색, `SKINS`에 새 색을 적는다)
- 예전 3×2 원본: `pet_sheets.py` → `pet_sad.py` → (모션 그림이 있으면) `pet_moves.py` → (색상이 있으면) `pet_skins.py`
- `icons.py`는 정해진 목록 전체를 다시 만든다. 새 먹이·소품을 더하면 파일 안 목록에 이름을 넣는다.
- 펫 그림을 바꾸면 `head_anchors.py`를 다시 돌려 위치 표를 새로 만든다.
- 2026-12-07에 모든 스크립트를 다시 돌려 저장소 그림과 같게 나오는 것을 확인했다. 다만 햄스터 초코 색상은
  몇 픽셀이 색 값 1만큼 다르고(소수점 계산 순서, 눈으로 구별 안 됨), 앱 아이콘은 원본 폴더의 `app_icon.png`가
  앱에 넣은 뒤 바뀌어서 다르게 나온다(지금 앱 아이콘을 다시 만들면 새 원본 그림으로 바뀐다).
