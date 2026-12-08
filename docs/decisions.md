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
| 스택 | 패키지 매니저 / 고정 버전 | pub. flutter_riverpod 3.5.0, drift 2.35.4, drift_flutter 0.3.1, file_picker 13.4.1, flutter_local_notifications 22.3.3, timezone 0.11.2, home_widget 0.10.0, firebase_core 5.2.0, firebase_auth 7.1.0, cloud_firestore 7.2.0, google_sign_in 7.2.0, dev: drift_dev 2.35.3, build_runner 2.15.1, flutter_lints 6. SDK 포함: flutter_localizations |
| 구조 | 렌더링 방식 / 앱 구조 | Flutter 단일 앱, 하단 4탭(IndexedStack) + 온보딩 분기, 라우팅 패키지 없음 |
| 구조 | 상태관리 | Riverpod, 코드 생성 없이 Provider 직접 작성 |
| 구조 | API 방식 | 해당 없음 (Phase 1 로컬 전용, 서버 없음) |
| 구조 | 디렉터리 규칙 | 기능별: `lib/features/<기능>/{domain,data,ui}`, 공통 `lib/core/`. domain은 Flutter 의존 없는 순수 Dart |
| 데이터 | DB / ORM / 마이그레이션 도구 | 로컬 SQLite / Drift. 스키마 v12: todos·checklist_items·todo_occurrences·point_history·pets·user_profile + v2 owned_items(배경·소품 보유·소품 위치)·user_profile.equipped_background_id, v3 streak_freezes(프리즈 쓴 날), v4 pets.last_tap_gain_at(탭 쿨타임), v5 user_profile.text_size·theme_mode(화면 설정), v6 user_profile 알림 설정 7개(notify_morning·evening·habit 켜짐과 *_minute 시각, notification_asked), v7 pets 취향 4개(favorite_food_id·favorite_background_id·*_known), v8 pet_events(펫·종류·값·날짜·시각, 일기장용), v9 pets.skin_id(입은 색상), v10 todos.time_minute(할일 시각, 비면 없음). v11 user_profile.first_used_date(처음 쓴 날, 로그인 안내 기준)·cloud_backup_at(이 기기가 마지막으로 백업·되살리기 한 시각, 비면 자동 백업 안 함)·login_prompt_shown. v12 food_stock(먹이 등급별 가진 개수, 0이면 행 없음). 프리즈 개수는 저장하지 않고 구매 이력 수 − 사용한 날 수 |
| 데이터 | 시드·데이터 입력 방식 | 시드 없음. DB 생성 시 user_profile 1행만 넣음. 종·먹이·카테고리는 코드 상수(Phase 2에 카테고리 테이블을 만들면 같은 id로 시드) |
| 데이터 | 스키마 버전 관리 | Drift schemaVersion + `drift_schemas/`(`dart run drift_dev make-migrations`). 생성 코드(`*.g.dart`)는 커밋 |
| 데이터 | 저장 형식 | 날짜는 현지 'yyyy-MM-dd' 문자열. 취소한 회차는 행을 남기고 status만 바꾼다. pets.exp 컬럼은 애정도 |
| 인증 | 방식과 권한 모델 | Phase 1~3 없음. Phase 3.5: Firebase 로그인(Google, iOS 때 Apple), 로그인은 선택. 서버 백업은 본인 계정 문서만 읽고 쓰기(Firestore 보안 규칙) |
| 외부 서비스 | 사용 서비스와 월 비용 상한 | Phase 3.5부터 Firebase(Authentication·Cloud Firestore), 월 0원(무료 요금제 Spark 안에서만, 유료 요금제 Blaze 전환은 승인 후). Cloud Storage는 Blaze가 필요해 쓰지 않음. 에셋 생성은 개발자가 AI 이미지 도구로 수동 작업 |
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
| 달력 | 직접 구현 `MonthCalendar`(할일 캘린더 탭, 일요일 시작, 토 파랑·일 빨강, 화살표·밀어서 달 넘김). 날짜 고르는 창(등록 화면)은 내장 showDatePicker 그대로 | 내장 CalendarDatePicker는 날짜별 색을 줄 수 없음, 수십 줄 안의 화면이라 패키지 불필요 (사용자 선택) | 2026-12-08 |
| 날짜·시간 처리 | 내장 DateTime + `lib/core/date/`(날짜 키 변환, 현재 시각 Provider). 한국어 날짜 표시가 필요해지면 intl 검토 | 필요 기능이 고정 형식 문자열과 테스트용 시각 고정뿐, 시각 읽는 곳이 서비스 한 곳 | 2026-11-25 |
| 아이콘 | Material Icons (Flutter 기본) | 추가 패키지 불필요 | 2026-11-25 |
| HTTP 클라이언트 | 해당 없음 (Phase 1 로컬 전용) | | |
| 펫 그래픽 | 개발 시점 AI 생성(ChatGPT 이미지) 2D 픽셀아트. 펫은 동물을 참고한 오리지널 가상 캐릭터, 3/4 자세 1×6 시트(몸을 보는 사람 기준 왼쪽으로 살짝 돌림, 앱은 오른쪽으로 갈 때 반전, 표정 4 + 걷기 2, 칸 64×64, 굵은 진갈색 외곽선·부드러운 음영) + 코드 모션(`PetSprite`·`PetAvatar`), 감정 아이콘 도트 시트 1장, `docs/ART_PROMPTS.md`(참고 이미지 없이 쓰는 프롬프트, 공통 그림체 문장 + 원본 색 코드). 보정은 Pillow 스크립트 `tool/art/`(앱 패키지 아님), 출처는 `ASSETS.md`. 앱 아이콘도 같은 방식, 플랫폼 아이콘 파일을 직접 교체(아이콘 생성 패키지 없음). 화면 UI는 부드러운 파스텔 테마(`app_theme.dart`) | 일러스트 시험 생성이 원하는 느낌이 아니어서 도트 유지, 넓은 방을 돌아다니려면 측면·걷기 칸이 필요 (사용자 결정) | 2026-11-30 |
| 파일 내보내기·가져오기 | file_picker 13.4.1 (저장 창 `saveFile` + 파일 고르기 `pickFiles`), 내용은 내장 `dart:convert` JSON | 패키지 하나로 Android·iOS 저장 위치 고르기와 파일 열기를 모두 지원 (share_plus+file_selector, 직접 구현과 비교 후 사용자 선택) | 2026-12-03 |
| 로컬 알림 | flutter_local_notifications 22.3.3 + timezone 0.11.2 (날짜별 1건씩 7일치 예약. '알람 및 리마인더'(SCHEDULE_EXACT_ALARM)를 허용하면 정확한 시각, 아니면 늦어도 되는 방식(Android가 최대 1시간 늦출 수 있음). 휴대폰 시간대 패키지 없이 현지 시각을 그대로 넘김). 원격 푸시(FCM)는 쓰지 않음 | PRD 3.9 조건 충족, 지금 빌드 환경(AGP 9.0.1·compileSdk 36) 그대로 사용, 23은 빌드 설정을 올려야 해서 나중에 별도 작업 (사용자 선택) | 2026-12-03 |
| 홈 위젯 | home_widget 0.10.0 (앱→위젯 값 저장·다시 그리기·정해 둔 시각에 다시 그리기 예약). 위젯 화면은 Android XML 레이아웃(RemoteViews)과 Kotlin 위젯 클래스(`TodoPetWidgetProvider`), 펫 그림은 앱이 시트 첫 칸을 잘라 PNG로 넘김 | 가장 많이 쓰는 패키지, AGP 9 지원, iOS 위젯 때 같은 Dart 코드 사용 (직접 구현·glance_widget과 비교 후 사용자 선택) | 2026-12-07 |
| 계정·클라우드 백업 | Firebase: firebase_auth 7.1.0 + google_sign_in 7.2.0(로그인), cloud_firestore 7.2.0(계정별 백업 문서 1개, 내용은 내보내기 JSON), firebase_core 5.2.0. iOS는 sign_in_with_apple 8.2.0을 그때 추가 | 기획서 8.5(소셜 로그인 + 클라우드 백업), 무료 한도로 충분, Phase 4 유료 포인트로 확장 쉬움 (Supabase·Google 드라이브 앱 폴더와 비교 후 사용자 선택) | 2026-12-08 |
| 글꼴 | Jua(우아한형제들, OFL)를 `assets/fonts/`에 넣어 제목·버튼·숫자에만 사용, 본문은 기본 글꼴(패키지 없음). 라이선스는 앱 라이선스 화면에 등록, 출처는 `ASSETS.md` | 참고 디자인의 귀여운 느낌 (사용자 결정) | 2026-11-27 |

## 제품 수치·규칙

모두 초기값(조정 가능). '기획서'는 원본 기획서(PDF), 나머지는 구현하며 정한 값.

| 항목 | 값 | 근거 |
| --- | --- | --- |
| 포인트 | 하/중/상 5/10/20P, 일일 상한 100P(완료 지급·취소 차감만 합산, 지출 제외), 시작 0P | PRD 3.2, 사용자 확정 |
| 체크리스트 | 전체 완료 시 1회 지급, 하위항목 0개는 완료 불가 | PRD 3.2, 사용자 확정 |
| 카테고리 | 일/공부·운동/건강·집안일·자기계발·약속/모임·행정/서류·취미/휴식·기타 | 기획서 2.9 |
| 시작 펫 | 고양이(cat)·강아지(dog)·토끼(rabbit), 입양 300P. 새 펫(Phase 3) 햄스터(hamster)·펭귄(penguin)은 상점에서만 입양, 300P, 1~3단계 그림 | 사용자 결정, PRD 3.3, 새 펫 종류는 추천안 승인(2026-12-03) |
| 펫 상태 | 초기 80, 배고픔 24시간에 100→0, 기분 시간당 -2. 읽을 때 경과 시간으로 계산하고 먹이·탭·교체 때만 저장 | 기획서 3.4 + 초기값 |
| 먹이 | 기본 10P(배고픔+20·기분+5·애정도+5), 간식 30P(+10·+15·+5), 특별 100P(+50·+30·+15). 등급 id(basic·snack·special)와 수치는 단계와 무관. 상점에서 사서 등급별로 보관(펫 모두 함께, 개수 제한 없음, 배불러도 살 수 있음), 홈 돌보기에서 1개씩 줌. 포인트 이력은 살 때 | 기획서 3.5, 애정도는 초기값, 보관은 사용자 결정(2026-12-08) |
| 단계별 먹이 메뉴 | 1단계 젖병·과일 퓨레·말랑 푸딩 / 2단계 기본 사료·하트 쿠키·딸기 케이크(지금 그림) / 3단계 고급 사료·마카롱·특별 정식. 활성 펫 단계의 메뉴만 보여줌, 그림이 없는 단계는 2단계 그림 | 사용자 결정(①), 메뉴 이름은 초기값 |
| 탭 | 반응은 항상, 기분 +2·애정도 +1은 마지막으로 오른 뒤 1시간 쿨타임, 하루 최대 10회 | PRD F5 + 초기값, 쿨타임은 사용자 결정 |
| 성장 | 애정도 50에서 2단계, 150에서 3단계(마지막 단계). 읽을 때도 단계 재계산 | 기획서 3.2, 사용자 결정(4~5단계 없앰, 2026-12-07) |
| 단짝·색상 (Phase 3) | 애정도 300 '친한 친구'(탭하면 35% 확률로 빙글), 500 '단짝'(+ 멈춘 뒤 12% 확률로 혼자 기쁨 춤: 점프·빙글·반짝임 아이콘, 배고프거나 우울하면 안 함). 모습은 그대로, 내 펫 카드 하트 배지 1·2개, 처음 된 날 펫 이벤트 bonded(1·2) → 일기 한 줄. 애정도 게이지 목표는 50 → 150 → 300 → 500 → 숫자만. 색상은 계열마다 기본색 + 3색(고양이 회색 줄무늬·까망·크림, 강아지 흰둥이·초코·까망, 토끼 회색·갈색·까망, 햄스터 회색·초코·하양, 펭귄 까망·하늘·분홍), 하나 200P, owned_items(kind skin)에 보유, pets.skin_id에 입은 색(비면 기본색). 상점 '펫' 탭 '색상'에서 함께하고 있는 계열 것만 사고, 내 펫 카드 색상 칸(기본 + 산 색)에서 무료로 갈아입힘. 그림은 기본색 시트 털색만 스크립트로 바꿈(`docs/ART_PROMPTS.md` 11장) | 사용자 결정(2026-12-07), 확률·이름은 초기값 |
| 계열 기본 이름·색 | 고양이(cat) '냥이' 살구 주황 + 크림 얼굴·가슴 + 진주황 줄무늬, 강아지(dog) '멍이' 캐러멜 황갈색 + 크림 주둥이 + 짝짝이 처진 귀(황갈·진초콜릿), 토끼(rabbit) '토리' 흰 솜털 + 분홍 귀 속. 햄스터(hamster) '햄찌' 꿀색 등 + 크림 배·볼주머니·작은 둥근 귀, 펭귄(penguin) '펭이' 페리윙클(보라 섞인 파랑, 생성된 그림 색을 그대로 씀) 등 + 크림빛 흰 배·노란 부리와 발·머리 깃털(입 대신 부리 밑 `w` 웃음선, 걷기는 햄스터 종종걸음·펭귄 뒤뚱걸음). 1단계부터 계열을 알아보는 아기 동물(엎드린 찐빵 모양), 2단계 앉은 아기(펭귄은 선 아기), 3단계 크고 풍성(마지막 모습). 그림체는 2026-12-01 사용자 생성 펫 9장(원본 `D:\Project\01. 기획용\todopet_이미지\픽셀아트\`, `docs/ART_PROMPTS.md` 2장). 방울·스카프·꽃 같은 소품 없음. 기본 이름은 이름 칸에 미리 채우고 사용자가 바꿈(단계별 이름 없음). 펫 고르기에서는 1단계 모습만, 상점 입양 자세히 보기에서 1단계 → 2단계·3단계 실루엣으로 자라는 모습. 화면에는 계열·종류 이름("고양이 계열" 등)을 쓰지 않고 펫 이름만 쓴다(계열은 문서·코드 안의 구분일 뿐) | 사용자 결정(이름은 사용자가 짓기, 실루엣, 새 펫 그림체), 기본 이름은 초기값 |
| 펫 크기·행동 | 1단계 약 80dp·느리고 짧게, 2단계 96dp·보통, 3단계 112dp·빠르고 멀리 + 가끔 점프·빙글. 1단계부터 방 바닥을 돌아다님. 배고픔 30 이하면 멈춰서 배고픔 표정, 기분 30 이하(배고프지 않을 때)면 느리고 짧게 걷고 멈추면 우울 표정(시트 7번째 칸), 우울할 때는 가만히 있을 때의 감정 아이콘 없음. 탭 반응은 항상 | 사용자 결정(A+B), 수치는 초기값 |
| 감정 아이콘 | 1단계 하트·음표·밥그릇·Zzz, 2단계 + !·?, 3단계 + 반짝임·큰 하트(시트 8칸). 쓰다듬으면 수치가 오르지 않아도 하트(3단계 큰 하트). 가만히 있을 때 아이콘은 쓰다듬기·먹이 뒤 15초 쉬고, 걷는 중에는 Zzz 없음. 땀방울은 배고픔 표정 칸에 있어 아이콘에서 뺌. 글자 말풍선 없음 | 사용자 결정(C) |
| 스트릭 보너스 (Phase 2) | 습관 스트릭 3·7·30 이상 +10%·+25%·+50%(내림), 기본+보너스를 이력 1줄로, 일일 상한 포함 | 기획서 2.4, 사용자 결정(상한 포함) |
| 프리즈 (Phase 2) | 50P, 최대 2개, 날짜 넘김 때 출석 스트릭이 끊길 날마다 1개 자동 사용 | 기획서 2.5 + 초기값 |
| 아이템 (Phase 2) | 기본 방 배경(무료, 처음부터 장착) + 배경 일반 3종 200~300P(1개 장착), 소품 일반 4종 60~120P(홈 맵 자유 배치, 위치는 맵 크기 비율로 저장). Phase 3: 희귀 배경 2종 500P(벚꽃 방 bg_sakura·바닷가 테라스 bg_beach)·희귀 소품 3종(작은 텐트 prop_tent 300P·어항 prop_aquarium 250P·오르골 prop_musicbox 200P, 행동은 쉬기·구경(?)·음표 + 콩콩)·에픽 배경 1종 1000P(구름 위 방 bg_cloud)(모양·가격만 다름, 상점 카드 왼쪽 위 '희귀'·'에픽' 배지). 좋아하는 배경 무작위에 희귀·에픽 배경도 들어감. 상점 미리 보기: 배경·소품 카드의 그림이나 눈 아이콘을 누르면 내 방(배경은 그 배경, 소품은 지금 방 가운데)에 함께하는 펫과 놓아 본 화면, 아래에서 바로 살 수 있음(저장 안 함) | 기획서 9.3 + 초기값(종 수), 자유 배치·희귀 아이템 주제는 사용자 결정 |
| 설정 (Phase 2) | 글씨 크기 작게·보통(기본, 휴대폰 글씨 크기 그대로)·크게, 배율 0.85·1.0·1.15(휴대폰 글씨 크기에 곱함), 테마 휴대폰 따름(기본)·밝게·어둡게, 데이터 내보내기·가져오기(파일 1개, 통째로 교체, 두 번 확인)·초기화(두 번 확인) | 사용자 결정 |
| 알림 (Phase 2) | 설정은 '알림 받기'(전체, 끄면 셋 다 꺼지고 켜면 셋 다 켜짐) + 할 일 시각 알림(켜기·끄기만) + 남은 할 일 알림 21:00(남은 할일 있을 때) + 습관 알림 20:00(출석 스트릭 3일+, 오늘 습관 완료 없음). 설정 줄은 이름만(설명 줄 없음), 하루 한 번 알림은 줄을 누르면 시각을 바꿈. 남은 할 일·습관은 하루 최대 2건, 7일치 예약. 아침 알림은 없음(할일은 언제든 등록하므로). 남은 할 일 알림은 v6 notify_evening 칸, 할 일 시각 알림 켜짐은 v6 notify_morning 칸(notify_morning_minute은 안 씀). 할 일 시각 알림: 할일에 시각(선택)을 정하면 원타임·체크리스트는 그날부터 완료할 때까지 날마다(이월된 날도), 반복은 반복하는 날마다 그 시각에 1건, 제목은 할일 제목·본문 없음·큰 아이콘은 활성 펫 시트 첫 칸, 채널 'todo_times'(중요도 높음, 화면 위에 잠깐 뜸), 가까운 것부터 최대 60건 예약, 오늘 완료하면 오늘 것은 빠짐. 시각을 정하지 않은 할일은 남은 할 일 알림으로 챙김. 기본 모두 켜짐. 오늘 것만 조건을 보고, 내일부터는 할 일 알림은 매일, 습관 알림은 지금 출석 스트릭 3일+일 때. 앱을 열 때·자정·할일 변경·설정 변경 때 모두 지우고 다시 예약. 제목은 펫 이름, 본문은 펫 말투. 권한은 첫 완료 보상 안내를 닫은 직후 1회(허용하면 '알람 및 리마인더' 안내 창 → 휴대폰 설정 화면), 설정 알림 칸에 꺼져 있음·늦게 올 수 있음 줄과 "허용하기". 정확한 시각 알람은 사용자가 허용했을 때만 | 기획서 7.1 + 초기값, 정확한 시각은 사용자 결정(2026-12-03), 전체·할 일·습관 구성은 사용자 결정(2026-12-04) |
| 통계 (Phase 2) | 습관 달성률 = 완료/(완료+결석), 원타임·체크리스트는 완료 개수로 따로. 홈 맨 위 줄 통계 버튼으로 들어가고, 이번 주·이번 달 탭이 달성률·완료 수·카테고리에 적용(이번 주 포인트는 항상 이번 주). 막대는 주=요일 7개, 달=달 안의 주(월~일). 펫 한마디·표정은 이번 주 달성률 기준: 80% 이상 칭찬(기쁨), 50~79% 응원(기쁨), 50% 미만 위로(우울), 기록 없음 습관 권유(기본) | 사용자 결정, 진입 위치·탭·구간·문구는 초기값 |
| 시작 화면 | Android 12+ 기본 스플래시는 크림색 바탕만(아이콘 자리 비움), 앱 안 스플래시 2초(스플래시 그림 + 2단계 펫 3마리 + 제목) 뒤 0.4초 겹쳐 바꿈, 2초를 넘겨 로딩되면 작은 로딩 표시. 시작·스플래시 그림과 펫은 정수 배율로만 그림 | 사용자 확인 피드백(2026-12-02) |
| 취향 (Phase 3) | 입양 때 좋아하는 먹이 등급 1개·좋아하는 배경 1개(기본 방 포함) 무작위, 기존 펫은 처음 열 때 정함. 좋아하는 먹이는 기분·애정도 1.5배(내림)·큰 하트, 좋아하는 배경 장착 시 기분 감소 시간당 2 → 1. 처음 먹이거나 장착할 때 알려 주고, 알기 전에는 '?' | PRD 3.12 초기값 |
| 펫 일기장 (Phase 3) | 홈 상태 카드(카드 오른쪽 위 책 아이콘, 활성 펫)나 내 펫 화면의 펫마다 '일기'로 연다. 함께하기 시작한 날부터 기록 있는 날마다 최대 3문장, 순서는 입양·성장·좋아하는 먹이·좋아하는 방·출석 스트릭 3·7·30일 → 완료 수(5개 이상은 칭찬) → 먹은 먹이(가장 좋은 등급, 그날 단계 메뉴 이름). 입양·성장·취향 발견·먹이는 펫 이벤트, 완료 수·스트릭은 회차 기록. 할일 제목은 쓰지 않음. v8 전 펫은 상점 입양 기록 날짜부터(온보딩 펫은 처음부터) | PRD 3.13 초기값, 먹이 이벤트는 사용자 승인(2026-12-04) |
| 낮밤 (Phase 3) | 새벽 05~07 연분홍(#FFA6C1 18%), 낮 07~17 그대로, 저녁 17~19 주황(#FF7A2E 28%), 밤 19~05 남색(#1B2452 38%, 조금 어둡게). 방 전체에 색을 한 겹 덮고, 소품·펫은 그림 픽셀에만 같은 색(상태 카드·버튼·할 일 줄은 덮지 않음). 테마와 따로. 홈이 1분마다 다시 그릴 때 시간대도 바뀜. 창밖 그림은 그대로(새 그림 없음) | PRD 3.14 초기값 |
| 소품 상호작용 (Phase 3) | 멈춰 있다가 다음에 움직일 때 30% 확률로 놓인 소품(행동이 정해진 것) 중 하나에 감: 방석 위에 앉아 눈 감고 쉬기 6초(Zzz 반복), 화분 옆에서 냄새 맡기 3초(?, 1단계는 '?'가 없어 음표), 장난감 공 옆에서 콩콩 뛰기 3초(음표, 공은 움직이지 않음), 스탠드 조명 옆에서 쉬기 4.5초(하트, 기쁨 표정). 옆에 설 때는 펫과 가까운 쪽, 화면 밖이면 반대쪽. 배고프거나 우울하면 안 함, 행동 중 탭하면 바로 반응. 소품별 행동은 `PropPlayRules.actions`(새 소품은 여기에 하나 추가) | PRD 3.15 초기값 |
| 홈 위젯 (Phase 3) | Android 4×2 하나: 활성 펫 기본 칸·이름·오늘 완료/전체·남은 할일 제목 최대 3개(할 일이 없으면 "오늘 할 일이 없어요", 다 하면 "오늘 할 일을 다 했어요!"), 누르면 앱 열기. 앱은 오늘·내일 두 날을 저장(내일 = 오늘 못 끝낸 원타임·체크리스트 + 내일 날짜 할일 + 내일 반복)하고 다음 두 자정에 다시 그리게 예약해서, 위젯이 오늘 날짜와 같은 날을 고름(이틀 넘게 앱을 안 열면 "앱을 열면 오늘 할 일이 보여요"). 앱을 열 때·자정·할일을 바꿀 때·앱에서 나갈 때 새로 저장. 위젯 색은 밝은 테마 고정. iOS는 Mac 환경에서 이후 | PRD 3.16 초기값 |
| 내 펫·홈 버튼 | 홈 맨 위 줄은 앱 이름·포인트·발바닥 버튼·통계 버튼(출석 스트릭 '연속 N일'은 상태 카드 맨 아래 줄, 0일이면 숨김). 발바닥 버튼(포인트·통계 사이) → '내 펫' 화면: 보유 펫 카드(함께하는 펫이 맨 위). 카드에는 그림·이름·단계·애정도 게이지·함께하는 중 표시, 함께하는 펫은 기분·배고픔 게이지·좋아하는 먹이·방(그림 칸 2개: 먹이 그림·방 그림 + 작은 제목·이름, 모르면 도트 '?'와 '아직 몰라요', 누르면 알아내는 방법 안내)·이름·일기 버튼이 늘 보이고, 다른 펫은 눌러 펼치면 같은 내용 + 함께하기. 설명 문장 없이 게이지·아이콘으로만. 아래에 '입양하러 가기' 버튼(상점 탭으로). 상점 '펫' 탭에는 입양만. 홈 돌보기·꾸미기는 '오늘 할 일' 줄 오른쪽 52dp 동그라미 2개(글씨 없이 그림, 길게 누르면 이름). 바닥(펫·소품 영역) 밖이라 방을 가리지 않고 소품도 그 줄에는 놓이지 않음. 꾸미기 패널 배경·소품과 돌보기 먹이는 그림 칸을 눌러 고름(소품 칸이나 방에 놓인 소품을 누르면 패널을 숨기고 그 소품만 끌어 옮기는 상태, 아래 치우기·완료 버튼, 완료하면 패널로. 안 놓은 소품은 가운데에 놓고 시작. 배경·놓은 소품은 분홍 테두리, 먹이는 그림 + 가진 개수(×N), 0개는 흐리게·누르면 상점 먹이 탭, 돌보기 버튼에 가진 개수 합 배지, 배부르면 '배불러요') | 사용자 결정(2026-12-04) |
| 온보딩 | 소개 → 펫 고르기·이름 → 저장(첫 할일은 받지 않음). 할일을 한 번도 만든 적 없으면 홈 오늘 할 일 칸을 "아직 등록한 할 일이 없어요"로 강조(누르면 바로 등록), 할일 탭 빈 화면도 같은 문구. 오늘 0개면 "오늘 할 일이 없어요". 첫 완료 보상 안내는 첫 지급 직후 1회 | 기획서 5.9, 사용자 결정(2026-12-02) |

## PRD 반영 대기

없음 (2026-12-03 PRD 3.3에 반영).

## 변경 로그

형식: `- YYYY-MM-DD | 결정 | 이유 | 영향 문서`

- 2026-12-08 | 변경 로그 15줄(2026-12-03~04)을 정리. 내용은 위 표(기본 부품 파일 내보내기·로컬 알림, 제품 수치·규칙 설정·알림·취향·펫 일기장·낮밤·소품 상호작용·내 펫·홈 버튼, 결정 시트 스키마 v6~v8)와 PRD v0.13, docs/ART_PROMPTS.md 10장에 반영돼 있고, 지난 줄은 git 기록에 있음. PRD 수정 방식(채팅 승인 후 셸 스크립트로 고침)은 계속 따름 | 템플릿 규칙(20줄 초과 시 정리) | docs/decisions.md
- 2026-12-07 | PRD v0.14 F18을 4~5단계 대신 단짝 보상·색상으로: 3단계가 마지막, 애정도 300 친한 친구·500 단짝(새 행동·하트 배지·일기), 펫 색상 계열마다 3색 200P(털색만 바꾼 시트 27장). 스키마 v9(pets.skin_id, 추가만), 내보내기 파일 v9(v5~v8 파일은 기본색으로 받음), 그림 프롬프트는 18장으로 | 사용자 결정·승인(PRD·스키마), 4·5단계는 몸만 커지면 덜 귀여움 | docs/PRD.md(1장·2장·3.3·3.5·3.7·3.8·6장), docs/ART_PROMPTS.md(10·11장), ASSETS.md, CLAUDE.md, docs/decisions.md, lib/core/db/, drift_schemas/, lib/features/pet/, lib/features/shop/, lib/features/home/ui/home_screen.dart, lib/features/settings/data/backup_service.dart, lib/features/stats/ui/stats_screen.dart, lib/features/todo/ui/todo_screen.dart, assets/pets/
- 2026-12-07 | F19 새 펫·F20 희귀 아이템 그림 18장 적용: 햄스터 '햄찌'·펭귄 '펭이'(상점에서만 입양, 300P, 펫 고르기 창에 그 펫 칸이 붙음), 희귀·에픽 배경 3종·희귀 소품 3종(id는 bg_·prop_ 접두어), 상점 등급 배지와 미리 보기 화면. 스키마 변경 없음 | PRD 3.3·3.7, 사용자 승인 | assets/, pubspec.yaml, lib/features/pet/domain/species.dart·prop_play_rules.dart, lib/features/pet/ui/pet_picker_sheet.dart, lib/features/shop/, lib/features/home/ui/decor_layer.dart·room_background.dart, test/, ASSETS.md, docs/ART_PROMPTS.md, docs/decisions.md
- 2026-12-07 | F21 홈 위젯: home_widget 0.10.0 도입(직접 구현·glance_widget과 비교 후 사용자 선택), Android 위젯 4×2(Kotlin 위젯 클래스·XML 레이아웃·자정 예약 수신기), 앱은 오늘·내일 내용을 저장하고 다음 두 자정에 다시 그리게 예약. 스키마·권한 변경 없음(RECEIVE_BOOT_COMPLETED·SCHEDULE_EXACT_ALARM은 알림 때 넣은 것) | PRD 3.16, 사용자 선택(패키지) | pubspec.yaml, android/app/src/main/(AndroidManifest.xml, kotlin/.../TodoPetWidgetProvider.kt, res/layout·xml·drawable·values), lib/features/home_widget/, lib/features/pet/ui/pet_sprite.dart(petSheetPath), lib/core/ui/day_change_watcher.dart, lib/features/todo/ui/todo_providers.dart, test/features/home_widget/, CLAUDE.md, docs/decisions.md
- 2026-12-07 | 햄스터·펭귄 색상: 햄스터 회색·초코·하양, 펭귄 까망·하늘·분홍(시트 18장, 기본색 시트에서 스크립트로) | 사용자 승인(시안) | lib/features/pet/domain/pet_skins.dart, assets/pets/hamster·penguin/, test/features/pet/domain/pet_skins_test.dart, docs/ART_PROMPTS.md(11장), ASSETS.md, docs/decisions.md
- 2026-12-07 | 그림 보정 스크립트를 저장소 `tool/art/`에 둠(펫 시트·우울 칸·색상·배경·아이콘·시작 화면·앱 아이콘, 계열·이름은 인자로). 다시 돌려 저장소 그림과 같게 나오는 것 확인 | 사용자 결정 | tool/art/, CLAUDE.md, ASSETS.md, docs/decisions.md
- 2026-12-08 | 다듬기 1차: 홈 출석 스트릭 '연속 N일'을 맨 위 줄에서 상태 카드 맨 아래 줄로(맨 위 줄이 넘쳐 내 펫·통계 버튼이 밀려남), 어두운 테마 카테고리 칩 글자색·습관 결석 칸 색, 통계 카테고리 칸 폭을 글씨 크기에 맞춤, 설정 '정보'에 버전(코드 상수 `lib/core/app_info.dart`, pubspec과 같은지 테스트), 켤 때 DB를 못 열면 안내 화면(짧은 안내·다시 시도·문의용 코드 E1/E2/E9, 첫 실패부터 표시) | 사용자 선택(스트릭 위치·추가 항목), 사용자 피드백(안내 문구 짧게, 오류 이름 숨김) | docs/PRD.md(2장 F8), lib/app.dart, lib/core/app_info.dart, lib/core/ui/start_error_view.dart, lib/features/home/ui/home_screen.dart, lib/features/todo/ui/todo_screen.dart·habit_widgets.dart, lib/features/stats/ui/stats_screen.dart, lib/features/settings/ui/settings_screen.dart, test/core/app_info_test.dart, docs/decisions.md
- 2026-12-08 | 다듬기 2차: 할일 추가·수정, 펫 고르기·이름, 상점 입양 창의 버튼이 제스처 바에 붙던 것(아래 여백에 제스처 바 높이 더함), 홈 스낵바는 홈 전용 알림 자리에서 '오늘 할 일' 줄 위에 띄움(줄·돌보기 버튼을 가리던 것), 어두운 테마 고른 칸(SegmentedButton·FilterChip) 바탕을 버터색에서 분홍 계열(pinkSoft)로 | 사용자 선택(스낵바 위치·어두운 테마 선택 색) | lib/features/todo/ui/todo_form_sheet.dart, lib/features/pet/ui/pet_picker_sheet.dart, lib/features/shop/ui/shop_screen.dart, lib/features/home/ui/home_screen.dart, lib/core/ui/app_theme.dart, docs/decisions.md
- 2026-12-08 | PRD v0.15 할일 시각(선택)·할 일 시각 알림: 등록 창 '시각 (선택)'(지우기 버튼), 할일 카드 시각 칩, 스키마 v10(todos.time_minute, 추가만), 내보내기 파일 v10(v5~v9 파일은 시각 없이), 설정 알림 줄은 '할 일 시각 알림'·'남은 할 일 알림'(이름 바꿈)·'습관 알림' 이름만(설명 줄 뺌). 시각 고르는 창을 닫으면 제목 칸 키보드가 다시 올라오던 것도 고침 | 사용자 결정·승인(PRD·스키마, 시각 알림 모든 종류·제목만+펫 그림·이월된 날도 다시·설명 빼기) | docs/PRD.md(머리말·변경 표·F1·F11·3.1·3.9·6장·7장), docs/decisions.md, lib/core/db/, drift_schemas/, lib/features/todo/(domain/todo_rules.dart, data/todo_service.dart, ui/todo_form_sheet.dart·todo_screen.dart·date_label.dart), lib/features/notifications/, lib/features/pet/ui/pet_cell_image.dart, lib/features/home_widget/data/widget_bridge.dart, lib/features/settings/(data/backup_service.dart, ui/settings_screen.dart), test/
- 2026-12-08 | Phase 3.5 방향: 서버 Firebase(로그인 + Firestore에 백업 문서, Cloud Storage는 유료 요금제 필요라 안 씀), 로그인은 선택(Android Google 먼저, Apple은 iOS 작업 때), 백업은 로그인하면 하루 한 번 자동 + 설정 '지금 백업'·'백업에서 되살리기', 새 기기에서 로그인하면 되살릴지 물음, 로그인 권유는 쓴 지 3일째 홈 안내 한 번 + 설정. Supabase(무료는 약 7일 미사용 시 정지)·Google 드라이브 앱 폴더(계정 체계 없음)와 비교 후 사용자 선택. 패키지 4개(firebase_core 5.2.0·firebase_auth 7.1.0·cloud_firestore 7.2.0·google_sign_in 7.2.0)·PRD v0.16(F22·3.17, MVP 제외에서 뺌)·비용 상한 월 0원 승인 | 사용자 선택·승인, 기획서 8.5 | docs/PRD.md(머리말·변경 표·2장·3.17·4장·6장·9장), docs/decisions.md, pubspec.yaml
- 2026-12-08 | Phase 3.5 계정·클라우드 백업 구현: 스키마 v11(user_profile 3칸 추가만), 내보내기 파일 v11(v5~v10 파일은 새 칸 비움), Firestore 문서 backups/{uid}(gzip JSON, 900KiB 넘으면 거절)와 보안 규칙 `firebase/firestore.rules`, 자동 백업은 로그인했고 이 기기가 한 번이라도 백업·되살리기를 했을 때만 하루 한 번(초기화·새 기기에서 서버 백업을 덮어쓰지 않게), 로그인 후 서버 백업이 있으면 되살리기·이 기기 데이터 쓰기·나중에, 쓴 지 3일째 홈 로그인 안내 1회, Google 서비스 Gradle 플러그인 4.6.0. Firebase를 준비하지 못하면 계정 칸을 숨기고 로컬로만 씀 | 사용자 승인(스키마·패키지·PRD v0.16) | lib/main.dart, lib/core/db/, drift_schemas/, lib/core/error/app_exception.dart, lib/core/ui/day_change_watcher.dart, lib/features/account/, lib/features/home/ui/home_screen.dart, lib/features/settings/, android/(settings.gradle.kts, app/build.gradle.kts, app/google-services.json), firebase/firestore.rules, test/, CLAUDE.md, docs/decisions.md
- 2026-12-08 | 설정 정리: 첫 화면 '데이터' 칸에 '백업·데이터' 한 줄(로그인했으면 이메일·마지막 백업 날짜)만 두고, 누르면 하위 화면에서 클라우드 백업(로그인·지금 백업·되살리기)·파일(파일로 내보내기·파일에서 가져오기)·계정(로그아웃·계정 삭제)·데이터 초기화. 되살리기·가져오기·초기화 뒤에는 첫 화면으로 돌아감 | 사용자 선택(한 줄 + 하위 화면) | lib/features/settings/ui/settings_screen.dart·backup_data_screen.dart, lib/features/account/ui/account_section.dart, docs/decisions.md
- 2026-12-08 | 다듬기 3차: 로그인 후 '백업이 있어요' 창은 큰 버튼 2개(백업으로 되살리기·이 기기 데이터로 백업) + 아래 '나중에', 내 펫 게이지 아이콘을 도트 감정 아이콘(하트·음표·밥그릇)으로, 좋아하는 먹이·방을 그림 칸 2개로, 펫 일기를 줄 공책(날짜 띠지·문장 종류별 도트 아이콘·펫 얼굴 도장, 특별한 날은 기쁜 얼굴)으로 | 사용자 선택(줄 공책, '?' 안내) · 피드백(내 펫 줄이 난잡, 아이콘을 예쁘게) | lib/features/account/ui/account_section.dart, lib/features/pet/(domain/diary_rules.dart, ui/diary_screen.dart·my_pets_screen.dart·stat_bar.dart), test/features/pet/domain/diary_rules_test.dart, docs/decisions.md
- 2026-12-08 | 할일 캘린더를 직접 만든 달력으로(토요일 파랑·일요일 빨강, 색은 `AppPalette.saturday·sunday` 밝게·어둡게 두 벌) | 사용자 요청·선택(직접 만들기) | lib/features/todo/ui/month_calendar.dart·todo_screen.dart, lib/core/ui/app_theme.dart, docs/decisions.md
- 2026-12-08 | PRD v0.17 먹이 보관: 상점 먹이 탭에서 사서 보관(카드에 ×N), 홈 돌보기에서 가진 먹이를 줌(0개 칸은 흐리게·누르면 상점 먹이 탭, 버튼에 개수 배지), 배부르면 줄 수만 없음. 스키마 v12(food_stock 추가만), 내보내기 파일 v12(v5~v11 파일은 먹이 0개) | 사용자 결정·승인(PRD·스키마, 0개면 상점에서만) | docs/PRD.md(머리말·3.5·6장·7장), docs/decisions.md, lib/core/db/, drift_schemas/, lib/core/error/app_exception.dart, lib/features/pet/(data/pet_service.dart, ui/feed_sheet.dart·pet_actions.dart·pet_providers.dart), lib/features/shop/ui/shop_screen.dart, lib/features/home/ui/home_screen.dart, lib/features/settings/data/, test/
- 2026-12-08 | 다듬기 4차 디자인(사용자 시안 6장): 공용 장식 `lib/core/ui/decor.dart`(손글씨 밑줄·점선·마스킹 테이프·묶음 카드·메뉴 줄 등)와 연두색 `AppPalette.sage·sageSoft`, 고른 칸(SegmentedButton)·시각 고르는 창 테마. 내 펫 카드(동그라미 그림·게이지 3칸·좋아하는 것·이름 바꾸기|일기 보기), 일기(리본·점선 타임라인·날짜 띠지·도장), 할 일 추가 창(제목 밑줄·메모지·아이콘 소제목·날짜|시각 한 칸·넓은 저장 버튼, 시각 창 '시간 선택'), 백업·데이터(밑줄 소제목·묶음 카드, 이메일은 앞 3글자만 보이게), 통계(점선·점선 상자 한마디·아이콘 소제목·아이콘 칸·빈 칸 안내), 캘린더(카드·손글씨 밑줄 달 제목·동그라미 넘김 버튼·요일 띠, 오늘은 연분홍 동그라미). 시안의 빈 칸 일러스트는 새 그림 대신 펫 그림·아이콘으로 | 사용자 요청(시안·캘린더 통일감) | lib/core/ui/(app_theme.dart, decor.dart), lib/core/text/josa.dart, lib/features/pet/ui/my_pets_screen.dart·diary_screen.dart, lib/features/todo/ui/todo_form_sheet.dart·month_calendar.dart·todo_screen.dart, lib/features/account/ui/account_section.dart, lib/features/settings/ui/backup_data_screen.dart, lib/features/stats/ui/stats_screen.dart, test/core/text/, docs/decisions.md
