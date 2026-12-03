# 결정 기록

이 파일은 CLAUDE.md에서 불러와 매번 읽힌다. 짧게 유지한다.
- **결정 시트**: 프로젝트를 시작할 때 채운다. 정하지 못한 칸은 `미정`으로 둔다.
- **기본 부품**: 흔한 기능에 무엇을 쓰기로 했는지. 같은 종류의 요청은 조사 없이 이 표를 따른다.
- **제품 수치·규칙**: PRD를 구현하며 정한 수치와 해석. 바꾸면 이 표와 변경 로그를 함께 고친다.
- **PRD 반영 대기**: 사용자가 정했지만 PRD에 아직 반영되지 않은 내용. 이 표가 PRD 해당 문장보다 우선한다. PRD에 반영되면 줄을 지운다.
- **변경 로그**: 확정되거나 바뀐 결정을 한 줄씩. 오래된 줄이 20개를 넘으면 위 표에 반영한 뒤 정리한다.

## 결정 시트

| 분류 | 항목 | 결정 |
| --- | --- | --- |
| 플랫폼 | 대상 플랫폼·기기 | 모바일 앱. Phase 1 개발·검증은 Android, ios/ 폴더는 생성만(빌드는 Mac 필요). 패키지명 `com.justdoit.todopet` (변경 금지), 앱 이름 '투두펫' |
| 플랫폼 | 개발 OS / 셸 | Windows / PowerShell |
| 스택 | 언어·프레임워크 (버전까지) | Flutter 3.44.8 (stable) / Dart 3.12.2. Dart 패키지명 `todo_pet` |
| 스택 | 패키지 매니저 / 고정 버전 | pub. flutter_riverpod 3.5.0, drift 2.35.4, drift_flutter 0.3.1, file_picker 13.4.1, dev: drift_dev 2.35.3, build_runner 2.15.1, flutter_lints 6. SDK 포함: flutter_localizations |
| 구조 | 렌더링 방식 / 앱 구조 | Flutter 단일 앱, 하단 4탭(IndexedStack) + 온보딩 분기, 라우팅 패키지 없음 |
| 구조 | 상태관리 | Riverpod, 코드 생성 없이 Provider 직접 작성 |
| 구조 | API 방식 | 해당 없음 (Phase 1 로컬 전용, 서버 없음) |
| 구조 | 디렉터리 규칙 | 기능별: `lib/features/<기능>/{domain,data,ui}`, 공통 `lib/core/`. domain은 Flutter 의존 없는 순수 Dart |
| 데이터 | DB / ORM / 마이그레이션 도구 | 로컬 SQLite / Drift. 스키마 v5: todos·checklist_items·todo_occurrences·point_history·pets·user_profile + v2 owned_items(배경·소품 보유·소품 위치)·user_profile.equipped_background_id, v3 streak_freezes(프리즈 쓴 날), v4 pets.last_tap_gain_at(탭 쿨타임), v5 user_profile.text_size·theme_mode(화면 설정). 프리즈 개수는 저장하지 않고 구매 이력 수 − 사용한 날 수 |
| 데이터 | 시드·데이터 입력 방식 | 시드 없음. DB 생성 시 user_profile 1행만 넣음. 종·먹이·카테고리는 코드 상수(Phase 2에 카테고리 테이블을 만들면 같은 id로 시드) |
| 데이터 | 스키마 버전 관리 | Drift schemaVersion + `drift_schemas/`(`dart run drift_dev make-migrations`). 생성 코드(`*.g.dart`)는 커밋 |
| 데이터 | 저장 형식 | 날짜는 현지 'yyyy-MM-dd' 문자열. 취소한 회차는 행을 남기고 status만 바꾼다. pets.exp 컬럼은 애정도 |
| 인증 | 방식과 권한 모델 | Phase 1 없음, Phase 3.5~4 소셜 로그인·클라우드 백업 |
| 외부 서비스 | 사용 서비스와 월 비용 상한 | Phase 1 앱 런타임 외부 서비스 없음 (에셋 생성은 개발자가 AI 이미지 도구로 수동 작업) |
| 품질 | 테스트 수준 (L0~L3) | L1 |
| 품질 | 린터 / 포매터 | flutter_lints 6 (템플릿 기본) / `dart format` |
| 코드 규칙 | 에러 처리 / 로깅 / 주석 언어 | 규칙 위반은 sealed 도메인 예외(`lib/core/error/`)로 던지고 화면에서 한국어로 안내 / `debugPrint`만, 개인 데이터(할일 제목 등)는 로그 금지 / 한국어 주석 |
| Git | 브랜치 전략 / 커밋 형식 | main + 작업별 브랜치(`feat/`·`fix/`·`docs/`·`chore/`·`refactor/`·`test/` + 내용). 작업이 끝나면 main에 `git merge --ff-only`로 로컬 병합(PR 없음). 커밋은 `feat\|fix\|refactor\|test\|docs\|chore: 요약`(한국어), Co-Authored-By 트레일러 없음. 커밋·병합·푸시는 승인 후 |
| 배포 | 환경 구분 / CI / 배포 대상 | 미정 (릴리스 서명 키 없음, 지금은 디버그 키) |

## 기본 부품

| 용도 | 선택 | 이유 | 날짜 |
| --- | --- | --- | --- |
| 토스트·알림 | Flutter 내장 SnackBar | 앱 안 알림은 이 정도로 충분 (사용자 선택) | 2026-11-25 |
| 모달·다이얼로그 | Flutter 내장 AlertDialog, 등록·고르기는 ModalBottomSheet | 패키지 불필요 (사용자 선택) | 2026-11-25 |
| 폼 검증 | 직접 구현: 도메인 규칙 함수(`TodoRules.validate`, `PetRules.validateName`)가 도메인 예외를 던지고 폼이 문구를 보여줌 | 규칙이 도메인에 있고 수가 적음 | 2026-11-25 |
| 달력 | Flutter 내장 CalendarDatePicker (+ flutter_localizations) | 한국어 달력 기본 제공, 날짜별 표시(점)는 미지원 | 2026-11-25 |
| 날짜·시간 처리 | 내장 DateTime + `lib/core/date/`(날짜 키 변환, 현재 시각 Provider). 한국어 날짜 표시가 필요해지면 intl 검토 | 필요 기능이 고정 형식 문자열과 테스트용 시각 고정뿐, 시각 읽는 곳이 서비스 한 곳 | 2026-11-25 |
| 아이콘 | Material Icons (Flutter 기본) | 추가 패키지 불필요 | 2026-11-25 |
| HTTP 클라이언트 | 해당 없음 (Phase 1 로컬 전용) | | |
| 펫 그래픽 | 개발 시점 AI 생성(ChatGPT 이미지) 2D 픽셀아트. 펫은 동물을 참고한 오리지널 가상 캐릭터, 3/4 자세 1×6 시트(몸을 보는 사람 기준 왼쪽으로 살짝 돌림, 앱은 오른쪽으로 갈 때 반전, 표정 4 + 걷기 2, 칸 64×64, 굵은 진갈색 외곽선·부드러운 음영) + 코드 모션(`PetSprite`·`PetAvatar`), 감정 아이콘 도트 시트 1장, `docs/ART_PROMPTS.md`(참고 이미지 없이 쓰는 프롬프트, 공통 그림체 문장 + 원본 색 코드). 보정은 일회성 Pillow 스크립트(새 패키지 없음), 출처는 `ASSETS.md`. 앱 아이콘도 같은 방식, 플랫폼 아이콘 파일을 직접 교체(아이콘 생성 패키지 없음). 화면 UI는 부드러운 파스텔 테마(`app_theme.dart`) | 일러스트 시험 생성이 원하는 느낌이 아니어서 도트 유지, 넓은 방을 돌아다니려면 측면·걷기 칸이 필요 (사용자 결정) | 2026-11-30 |
| 파일 내보내기·가져오기 | file_picker 13.4.1 (저장 창 `saveFile` + 파일 고르기 `pickFiles`), 내용은 내장 `dart:convert` JSON | 패키지 하나로 Android·iOS 저장 위치 고르기와 파일 열기를 모두 지원 (share_plus+file_selector, 직접 구현과 비교 후 사용자 선택) | 2026-12-03 |
| 글꼴 | Jua(우아한형제들, OFL)를 `assets/fonts/`에 넣어 제목·버튼·숫자에만 사용, 본문은 기본 글꼴(패키지 없음). 라이선스는 앱 라이선스 화면에 등록, 출처는 `ASSETS.md` | 참고 디자인의 귀여운 느낌 (사용자 결정) | 2026-11-27 |

## 제품 수치·규칙

모두 초기값(조정 가능). '기획서'는 원본 기획서(PDF), 나머지는 구현하며 정한 값.

| 항목 | 값 | 근거 |
| --- | --- | --- |
| 포인트 | 하/중/상 5/10/20P, 일일 상한 100P(완료 지급·취소 차감만 합산, 지출 제외), 시작 0P | PRD 3.2, 사용자 확정 |
| 체크리스트 | 전체 완료 시 1회 지급, 하위항목 0개는 완료 불가 | PRD 3.2, 사용자 확정 |
| 카테고리 | 일/공부·운동/건강·집안일·자기계발·약속/모임·행정/서류·취미/휴식·기타 | 기획서 2.9 |
| 시작 펫 | 고양이(cat)·강아지(dog)·토끼(rabbit), 입양 300P | 사용자 결정, PRD 3.3 |
| 펫 상태 | 초기 80, 배고픔 24시간에 100→0, 기분 시간당 -2. 읽을 때 경과 시간으로 계산하고 먹이·탭·교체 때만 저장 | 기획서 3.4 + 초기값 |
| 먹이 | 기본 10P(배고픔+20·기분+5·애정도+5), 간식 30P(+10·+15·+5), 특별 100P(+50·+30·+15). 등급 id(basic·snack·special)와 수치는 단계와 무관 | 기획서 3.5, 애정도는 초기값 |
| 단계별 먹이 메뉴 | 1단계 젖병·과일 퓨레·말랑 푸딩 / 2단계 기본 사료·하트 쿠키·딸기 케이크(지금 그림) / 3단계 고급 사료·마카롱·특별 정식. 활성 펫 단계의 메뉴만 보여줌, 그림이 없는 단계는 2단계 그림 | 사용자 결정(①), 메뉴 이름은 초기값 |
| 탭 | 반응은 항상, 기분 +2·애정도 +1은 마지막으로 오른 뒤 1시간 쿨타임, 하루 최대 10회 | PRD F5 + 초기값, 쿨타임은 사용자 결정 |
| 성장 | 애정도 50에서 2단계, 150에서 3단계(Phase 2). 읽을 때도 단계 재계산 | 기획서 3.2, 사용자 결정 |
| 계열 기본 이름·색 | 고양이(cat) '냥이' 살구 주황 + 크림 얼굴·가슴 + 진주황 줄무늬, 강아지(dog) '멍이' 캐러멜 황갈색 + 크림 주둥이 + 짝짝이 처진 귀(황갈·진초콜릿), 토끼(rabbit) '토리' 흰 솜털 + 분홍 귀 속. 1단계부터 계열을 알아보는 아기 동물(엎드린 찐빵 모양), 2단계 앉은 아기, 3단계 크고 풍성. 그림체는 2026-12-01 사용자 생성 펫 9장(원본 `D:\Project\01. 기획용\todopet_이미지\픽셀아트\`, `docs/ART_PROMPTS.md` 2장). 방울·스카프·꽃 같은 소품 없음. 기본 이름은 이름 칸에 미리 채우고 사용자가 바꿈(단계별 이름 없음). 펫 고르기에서는 1단계 모습만, 상점 입양 자세히 보기에서 1단계 → 2단계·3단계 실루엣으로 자라는 모습. 화면에는 계열·종류 이름("고양이 계열" 등)을 쓰지 않고 펫 이름만 쓴다(계열은 문서·코드 안의 구분일 뿐) | 사용자 결정(이름은 사용자가 짓기, 실루엣, 새 펫 그림체), 기본 이름은 초기값 |
| 펫 크기·행동 | 1단계 약 80dp·느리고 짧게, 2단계 96dp·보통, 3단계 112dp·빠르고 멀리 + 가끔 점프·빙글. 1단계부터 방 바닥을 돌아다님. 배고픔 30 이하면 멈춰서 배고픔 표정, 기분 30 이하(배고프지 않을 때)면 느리고 짧게 걷고 멈추면 우울 표정(시트 7번째 칸), 우울할 때는 가만히 있을 때의 감정 아이콘 없음. 탭 반응은 항상 | 사용자 결정(A+B), 수치는 초기값 |
| 감정 아이콘 | 1단계 하트·음표·밥그릇·Zzz, 2단계 + !·?, 3단계 + 반짝임·큰 하트(시트 8칸). 쓰다듬으면 수치가 오르지 않아도 하트(3단계 큰 하트). 가만히 있을 때 아이콘은 쓰다듬기·먹이 뒤 15초 쉬고, 걷는 중에는 Zzz 없음. 땀방울은 배고픔 표정 칸에 있어 아이콘에서 뺌. 글자 말풍선 없음 | 사용자 결정(C) |
| 스트릭 보너스 (Phase 2) | 습관 스트릭 3·7·30 이상 +10%·+25%·+50%(내림), 기본+보너스를 이력 1줄로, 일일 상한 포함 | 기획서 2.4, 사용자 결정(상한 포함) |
| 프리즈 (Phase 2) | 50P, 최대 2개, 날짜 넘김 때 출석 스트릭이 끊길 날마다 1개 자동 사용 | 기획서 2.5 + 초기값 |
| 아이템 (Phase 2) | 기본 방 배경(무료, 처음부터 장착) + 배경 일반 3종 200~300P(1개 장착), 소품 일반 4종 60~120P(홈 맵 자유 배치, 위치는 맵 크기 비율로 저장) | 기획서 9.3 + 초기값(종 수), 자유 배치는 사용자 결정 |
| 설정 (Phase 2) | 글씨 크기 작게·보통(기본, 휴대폰 글씨 크기 그대로)·크게, 배율 0.85·1.0·1.15(휴대폰 글씨 크기에 곱함), 테마 휴대폰 따름(기본)·밝게·어둡게, 데이터 내보내기·가져오기(파일 1개, 통째로 교체, 두 번 확인)·초기화(두 번 확인) | 사용자 결정 |
| 알림 (Phase 2) | 아침 08:00 / 저녁 21:00(미완료 있을 때) / 습관 위기 20:00(출석 스트릭 3일+, 오늘 완료 없음), 하루 최대 3건, 7일치 예약 | 기획서 7.1 + 초기값 |
| 통계 (Phase 2) | 습관 달성률 = 완료/(완료+결석), 원타임·체크리스트는 완료 개수로 따로. 홈 맨 위 줄 통계 버튼으로 들어가고, 이번 주·이번 달 탭이 달성률·완료 수·카테고리에 적용(이번 주 포인트는 항상 이번 주). 막대는 주=요일 7개, 달=달 안의 주(월~일). 펫 한마디·표정은 이번 주 달성률 기준: 80% 이상 칭찬(기쁨), 50~79% 응원(기쁨), 50% 미만 위로(우울), 기록 없음 습관 권유(기본) | 사용자 결정, 진입 위치·탭·구간·문구는 초기값 |
| 온보딩 | 소개 → 펫 고르기·이름 → 저장(첫 할일은 받지 않음). 할일을 한 번도 만든 적 없으면 홈 오늘 할 일 칸을 "아직 등록한 할 일이 없어요"로 강조(누르면 바로 등록), 할일 탭 빈 화면도 같은 문구. 오늘 0개면 "오늘 할 일이 없어요". 첫 완료 보상 안내는 첫 지급 직후 1회 | 기획서 5.9, 사용자 결정(2026-12-02) |

## PRD 반영 대기

없음 (2026-12-03 PRD 3.3에 반영).

## 변경 로그

형식: `- YYYY-MM-DD | 결정 | 이유 | 영향 문서`

- 2026-12-01 | 변경 로그 14줄(2026-11-25~30)을 정리. 내용은 결정 시트·기본 부품·제품 수치·규칙 표와 PRD v0.4~v0.9에 반영돼 있고, 지난 줄은 git 기록에 있음 | 템플릿 규칙(20줄 초과 시 정리) | docs/decisions.md
- 2026-12-01 | 펫 그림체를 사용자가 만든 9장으로 확정하고 그대로 사용: 몸을 왼쪽으로 살짝 돌린 3/4 자세, 계열 무늬 허용(고양이 줄무늬·강아지 짝짝이 귀), 1단계도 아기 동물 모습. 펫 프롬프트는 GPT 안(성장 단계 구분·털 절제·소품 금지)과 합쳐 원본 묘사로 재작성하되 참고 이미지 없이 쓰도록 공통 그림체 문장과 원본 색 코드를 넣음, 배고픔 칸은 모든 계열 땀방울, 나머지 그림 프롬프트도 같은 결로 재작성, 펫 시트 생성 크기 1536×1024. 9장을 앱에 넣고(6칸·3단계 사용, 그림이 왼쪽을 보는 기준으로 반전) 원본 파일 이름을 `<species>_stage<N>.png`로 바꿈 | 이전 프롬프트 결과가 마음에 들지 않음 (사용자 결정) | docs/ART_PROMPTS.md, docs/decisions.md, ASSETS.md, CLAUDE.md, assets/pets/, lib/features/pet/ui/ (PRD는 v0.10에서 반영)
- 2026-12-01 | PRD v0.10: 3.5 펫 그래픽 문장을 확정 그림체로 수정(1단계 아기 동물, 왼쪽으로 살짝 돈 3/4 자세, 계열 무늬 유지·소품 없음, 배고픔 칸 땀방울). PRD 반영 대기 비움 | 사용자 승인 | docs/PRD.md, docs/decisions.md
- 2026-12-01 | 스키마 v2~v4(추가만, 버전 하나에 목적 하나): owned_items·장착 배경 / streak_freezes / pets.last_tap_gain_at. PRD 6장의 PlacedItem은 owned_items 위치 컬럼으로, UserItem 장착 여부는 user_profile 장착 배경 id로 단순화. 아이템 가격 배경 200·250·300P, 소품 60~120P, 프리즈 50P(초기값) | 사용자 승인(이전 세션) | docs/decisions.md, docs/PRD.md, lib/core/db/, drift_schemas/
- 2026-12-01 | 남은 그림 19장 적용(먹이 9·감정 아이콘·소품 4·프리즈·배경 4, 2단계 먹이도 새 그림체로 교체). 방 배경은 코드 그림 대신 그림(화면 채움, 위쪽 기준 자름), 감정 아이콘은 Material 임시 아이콘 대신 시트. 먹이 프롬프트에 얼굴(눈·입·표정) 금지 문장 추가 | 사용자 생성·요청 | assets/, lib/features/pet/ui/pet_sprite.dart, lib/features/shop/ui/item_images.dart, lib/features/home/ui/room_background.dart, pubspec.yaml, docs/ART_PROMPTS.md, ASSETS.md, CLAUDE.md
- 2026-12-01 | 홈 배경은 맨 위 줄 아래부터 화면 폭에 맞춰 그림(좌우 자르지 않음, 배경 그림 256×512로 아래 바닥 이어 붙임). 펫 시트는 칸마다 발 높이를 맞추고 발이 칸 바닥에 닿게 다시 만듦, 홈에서 발을 그림자 위에 두고 숨쉬기는 아래 기준 늘였다 줄이기로(떠 보임 해결) | 사용자 앱 확인 피드백 | assets/pets/, assets/backgrounds/, lib/features/home/ui/, lib/features/pet/ui/pet_roamer.dart, docs/ART_PROMPTS.md, ASSETS.md, CLAUDE.md
- 2026-12-01 | 앱 아이콘을 새 그림체(고양이 1단계가 체크 표시 뒤에서 내다봄)로 교체, Android 적응형 배경색 #FC5D01 → #FDBD6D | 사용자 생성·요청 | assets/icon/, android/app/src/main/res/, ios/Runner/Assets.xcassets/, ASSETS.md, docs/ART_PROMPTS.md
- 2026-12-01 | 배고픔 30 이하면 펫이 멈춰서 배고픔 표정, 기분 30 이하면 느리고 짧게 걷고 우울 표정(새 그림, 시트 7번째 칸). 우울 칸 프롬프트 9개 추가 | 사용자 앱 확인 피드백·결정 | lib/features/pet/, lib/features/home/ui/home_screen.dart, docs/ART_PROMPTS.md, docs/PRD.md(v0.11, 사용자 승인)
- 2026-12-01 | 우울 칸 그림 9장 적용(펫 시트 7칸 448×64) | 사용자 생성 | assets/pets/, lib/features/pet/ui/pet_sprite.dart, docs/ART_PROMPTS.md, ASSETS.md, CLAUDE.md
- 2026-12-01 | F12 통계 화면 구현(홈 맨 위 줄 버튼, 이번 주·이번 달 탭, 펫 한마디 구간·문구 초기값) | PRD 3.10 + 초기값 | lib/features/stats/, lib/features/home/ui/home_screen.dart, docs/decisions.md, CLAUDE.md
- 2026-12-02 | F13 화면 설정 1단계: 스키마 v5(user_profile.text_size·theme_mode, 추가만), 설정 화면에 글씨 크기(작게·보통·크게)·테마 고르기, 글씨 크기는 앱 전체에 바로 적용. 어두운 테마 색은 2단계 | 사용자 결정(글씨 크기 3가지)·승인(스키마) | lib/core/db/, drift_schemas/, lib/features/settings/, lib/app.dart, lib/core/ui/, docs/decisions.md, docs/PRD.md(3.11·6장·10장, 사용자 승인)
- 2026-12-02 | 온보딩에서 첫 할일 입력 빼기(홈에서 "아직 등록한 할 일이 없어요" 강조 안내), 3단계 실루엣은 상점 입양 자세히 보기로 이동, 입력 오류는 칸에 빨간 테두리·칸 밑 문구, 감정 아이콘이 상황과 어긋나는 문제 수정(탭은 항상 하트, 상호작용 뒤 15초 쉼, 걷는 중 Zzz 없음) | 사용자 앱 확인 피드백·결정 | lib/features/onboarding/, lib/features/pet/, lib/features/home/, lib/features/todo/, lib/features/shop/, docs/PRD.md(v0.12, 사용자 승인)
- 2026-12-02 | 시작·펫 고르기 화면을 디자인 예시대로(도트 장식 배경·시작 장면·큰 펫 카드·펫 이름 칸·아래 버튼), 스플래시는 Android 기본(크림색 + 앱 아이콘) 뒤 앱 안 1.2초(제목 + 시작 장면), 홈 첫 할일 안내 칸에 수첩 그림. 그림 4장은 ART_PROMPTS 9장 | 사용자 요청·디자인 예시 | assets/onboarding/, assets/items/first_todo.png, android/app/src/main/res/(splash), lib/app.dart, lib/features/onboarding/ui/, lib/features/pet/ui/pet_picker_sheet.dart, lib/features/home/ui/home_screen.dart, docs/ART_PROMPTS.md, ASSETS.md, CLAUDE.md
- 2026-12-02 | 시작 화면 정리: 스플래시→다음 화면은 0.4초 겹쳐 바꾸기, 시작 장면·펫은 정수 배율로만 그려 도트가 일렁이지 않게, 불필요한 설명 문구 삭제(시작 화면 둘째 줄, 상점 실루엣 설명, 설정 글씨 크기·테마 설명), 스플래시가 1.2초를 넘기면 작은 로딩 표시. 새 스플래시 그림 프롬프트(9-5·9-6) 추가 | 사용자 앱 확인 피드백 | lib/app.dart, lib/features/onboarding/ui/, lib/features/shop/ui/shop_screen.dart, lib/features/settings/ui/settings_screen.dart, docs/ART_PROMPTS.md
- 2026-12-02 | 새 스플래시(디자인 예시): 스플래시 배경·잔디 그림 위에 2단계 앉은 펫 3마리(강아지 가운데 뒤, 고양이·토끼 앞, 기쁨 칸, 소품 없음), 큰 '투두펫'·발바닥·밑줄, "할 일도, 우리 펫도 함께 자라요" | 사용자 디자인 예시 | assets/onboarding/, lib/features/onboarding/ui/onboarding_art.dart, docs/ART_PROMPTS.md, ASSETS.md, CLAUDE.md
- 2026-12-02 | 스플래시 한 번만 보이게: Android 12+ 기본 스플래시는 아이콘 자리를 비워 크림색 바탕만, 앱 안 스플래시는 1.2초 → 2초 | 사용자 확인 피드백(아이콘 뒤 그림이 따로 떠 짧게 느껴짐) | android/app/src/main/res/(splash_blank, values-v31), lib/app.dart, docs/ART_PROMPTS.md
- 2026-12-02 | 어두운 테마: 화면 색을 밝은·어두운 두 벌(AppPalette)로 나누고 화면 코드 114곳을 지금 테마 색으로 바꿈. 어두운 색은 짙은 갈색 바탕·크림 글자·분홍 강조 그대로(초기값). 그림(펫·아이템·배경)과 그 위 그림자·실루엣, 시작·펫 고르기·스플래시 화면은 테마와 상관없이 밝게 | 사용자 요청(F13 2단계) | lib/core/ui/app_theme.dart, lib/app.dart, lib/features/*/ui/, CLAUDE.md
- 2026-12-03 | 화면에서 계열·종류 이름 빼기(홈 상태 카드의 "고양이" 줄, 상점 자세히 보기의 "고양이 계열 · 냥이" → "냥이") | 사용자 피드백("계열"이 몬스터 같아 어색함) | lib/features/home/ui/home_screen.dart, lib/features/shop/ui/shop_screen.dart, docs/decisions.md
- 2026-12-03 | 입양 카드에서 "입양·1단계부터" 문구와 탭 위 "새 펫은 1단계부터 시작해요" 빼기, 입양 자세히 보기는 1단계 → 2단계 → 3단계(2·3단계 실루엣)로 | 사용자 피드백 | lib/features/shop/ui/shop_screen.dart, docs/decisions.md, docs/PRD.md(3.3, 사용자 승인)
- 2026-12-03 | 데이터 초기화(F13): 설정 '데이터' 칸에서 두 번 확인 후 모든 표를 비우고 빈 프로필 1행만 남겨 시작 화면부터. 다시 시작하면 홈 탭, 온보딩을 마치면 DB 연결을 새로 열어 지난 값이 남지 않게. 초기화 전 내보내기 권유는 내보내기 구현 때 넣음 | PRD 3.11 | lib/features/settings/, lib/features/onboarding/ui/onboarding_screen.dart, docs/decisions.md, docs/PRD.md(10장, 사용자 승인)
- 2026-12-03 | 데이터 내보내기·가져오기(F13): file_picker 13.4.1 도입(패키지 비교 후 사용자 선택). 파일은 JSON 1개(`todopet_backup_yyyyMMdd.json`, app·format 1·schemaVersion·표별 행), 저장 창에서 위치 선택. 가져오기는 파일 검사 → 두 번 확인 → 한 트랜잭션으로 통째로 교체(실패하면 지금 데이터 유지) → 홈 탭. 다른 앱 파일·망가진 파일·더 새 버전 파일은 확인 전에 거절. 초기화 첫 확인 창에 '내보내기' 버튼 | PRD 3.11, 사용자 선택(패키지) | pubspec.yaml, lib/features/settings/, lib/core/error/app_exception.dart, docs/decisions.md, docs/PRD.md(8장·10장, 사용자 승인)
