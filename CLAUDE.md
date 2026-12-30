# todopet

이 파일은 두 구역으로 나뉜다.
- **공통 구역 (v1.2)**: 모든 프로젝트에 같은 규칙이다. 이 저장소에서는 수정하지 않는다. 바꾸려면 템플릿 저장소에서 고치고 버전을 올린다.
- **프로젝트 구역**: 이 프로젝트에만 해당한다. 해당 없는 칸은 지운다. 빈칸이 남아 있으면 Claude가 추측으로 채운다.

@docs/decisions.md

---

# 공통 구역 v1.2

## 1. 기준 문서
- `docs/PRD.md`가 기능 기준선이다. Claude는 사용자 승인을 받은 경우에만 이 파일을 수정한다 (`.claude/settings.json`에서 수정할 때마다 확인 창이 뜬다).
- 요청이 PRD나 `docs/decisions.md`와 충돌하면, 작업하기 전에 충돌 내용을 보고하고 결정을 요청한다.
- PRD의 "MVP 제외" 목록에 있는 기능은 요청받아도 구현하지 않고 보고한다.

## 2. 불확실할 때
- 결과에 큰 영향을 주는 정보가 없으면 진행하지 않고 질문한다.
- 사소한 건 합리적으로 가정하고 진행하되, 사용한 가정을 결과 보고에 적는다.
- `docs/decisions.md`에서 `미정`인 항목에 걸리는 작업이면, 구현하기 전에 그 항목의 결정부터 요청한다.
- 버전, API, 설정 문법은 기억에 의존하지 않는다. 공식 문서나 레지스트리에서 확인하고, 확인하지 못했으면 그렇다고 적는다.

## 3. 범위
- 작업 프롬프트에 적힌 수정 대상 밖의 파일은 수정하지 않는다. 필요하면 먼저 제안한다.
- 리팩터링은 요청 범위 안에서만 한다. 범위 밖에서 발견한 문제는 결과 보고에 목록으로 남긴다.
- 요청하지 않은 기능, 옵션, 추상화를 추가하지 않는다.

## 4. 라이브러리와 직접 구현
- 새 패키지는 승인 없이 설치하지 않는다.
- 작업 프롬프트에 패키지 허용 여부가 없는데 새 패키지가 필요해 보이면, 설치하지 말고 `.claude/commands/pick-lib.md`의 비교 형식으로 선택지를 먼저 제시한다.
- 확인 순서: `docs/decisions.md`의 기본 부품 → 프레임워크 내장 기능·이미 설치된 의존성 → 외부 라이브러리 → 직접 구현
- 라이브러리를 우선하는 영역: 인증·암호화·보안, 날짜·시간대, 입력 검증, 결제, 표준 프로토콜·포맷
- 직접 구현을 우선하는 영역: 도메인 규칙, 수십 줄 안에 끝나는 유틸, PRD에서 직접 구현하기로 한 기능
- 도입한 패키지는 버전을 고정한다. 메이저 업그레이드는 승인을 받고 별도 작업으로 한다.

## 5. 테스트
- 이 프로젝트의 테스트 수준은 `docs/decisions.md`의 결정 시트를 따른다.
  - L0: 실행 확인만 / L1: 도메인 로직 단위 테스트 / L2: L1 + API·DB 통합 / L3: L2 + 핵심 흐름 E2E
- 수준과 관계없이 필수:
  - 권한·접근 제어 규칙 (RLS, 인가 로직)
  - 비용이 걸린 로직 (유료 API 호출 한도 등)
  - 버그를 고칠 때는 재현 테스트를 먼저 작성
- 외부 API는 mock으로 처리한다. 테스트에서 실제 유료 API를 호출하지 않는다.
- 테스트 DB는 개발 DB와 분리한다.
- 테스트를 통과시키려고 기대값을 바꾸거나 테스트를 지우거나 skip하지 않는다. 바꿔야 한다면 이유를 보고하고 승인을 받는다.
- 정한 수준을 넘는 테스트는 제안만 하고 만들지 않는다.

## 6. 권한
| 구분 | 내용 |
| --- | --- |
| 바로 해도 됨 | 코드 읽기·수정, 로컬 실행·빌드·테스트·린트 |
| 승인 후 | 커밋, 푸시, 패키지 추가·삭제, DB 스키마 변경, 외부 API 실제 호출, 배포 |
| 금지 | force push, `reset --hard`, 볼륨·DB 삭제·초기화, 운영 리소스 변경 |

실제 차단은 `.claude/settings.json`이 맡는다. 이 표는 그 의도를 설명한다.

## 7. 안전장치
- 작업을 시작하기 전에 현재 브랜치와 커밋하지 않은 변경을 확인한다. main에서 바로 작업하지 않는다.
- `.env`, 키 파일, 인증 정보는 읽거나 출력하거나 로그에 남기지 않는다. 필요한 키 이름은 `.env.example`에서 확인한다.
- 저장소 전체를 검색할 때는 비밀 파일을 제외한다 (`grep -r --exclude='.env*' --exclude-dir=secrets`, `rg`는 기본으로 `.gitignore` 대상을 제외). 검색 결과에 비밀값이 섞여 나오면 출력을 반복하지 말고 바로 알린다.
- 클라이언트(웹 번들, 앱 바이너리)에 서버용 비밀값을 넣지 않는다.
- 커밋은 작은 단위로 나눈다. 하나의 커밋에 하나의 목적만 담는다.

## 8. 결정 기록과 전파
- 사용자가 방향을 바꾸거나 새로 확정한 내용은 `docs/decisions.md` 변경 로그에 한 줄로 남긴다 (`.claude/commands/decide.md` 절차).
- 결정이 바뀌면 영향받는 문서와 코드를 모두 찾아 갱신하고, 갱신한 목록을 보고한다. 가장 최근 파일만 고치고 끝내지 않는다.
- PRD 내용에 영향을 주는 결정이면 바꿔야 할 위치와 문장을 먼저 제안하고, 사용자가 승인하면 PRD를 고친다.

## 9. 완료 기준과 결과 보고
작업이 끝나면 다음을 보고한다.
1. 변경 파일 목록과 파일마다의 변경 요지 (추가 / 변경 / 삭제)
2. 검증 수준: **실행 검증 완료** / **정적 검토만** / **미검증** 중 하나와 근거 (실행한 명령, 결과)
3. 사용한 가정
4. 남은 문제, 범위 밖에서 발견한 것, 사용자가 확인해야 할 점
5. `docs/decisions.md`에 남길 내용이 있으면 그 줄

실행하지 않은 것을 "테스트 완료"나 "동작 확인"이라고 쓰지 않는다. 작업 프롬프트의 완료 기준을 하나라도 확인하지 못했으면 완료로 보고하지 않는다.
- 이 환경에서 원래 확인할 수 없는 항목(실기기, 운영 환경, 유료 API 실제 호출 등)은 '미완료'가 아니라 **확인 불가(이유)**로 따로 적는다. 나머지 완료 기준이 모두 확인됐으면 **조건부 완료**로 보고하고, 사용자가 확인할 방법을 함께 적는다.

## 10. 문서 동기화
- API, DB 스키마, 환경변수, 실행 명령이 바뀌면 관련 문서(`docs/`, `.env.example`, 이 파일의 실행 환경)를 같은 작업 안에서 갱신한다.

---

# 프로젝트 구역

## 맥락
- 한 줄 설명: 할일 완료 보상으로 도트 펫을 돌보는 Flutter 앱
- 대상 사용자: 할일 관리와 가벼운 펫 육성을 함께 원하는 사용자
- 핵심 기능: 할일 관리, 완료 포인트, 펫 돌보기, 먹이 구매, 온보딩
- 상세: `docs/PRD.md`

## 실행 환경
- 개발 OS / 셸: Windows / PowerShell
- Flutter 3.44.8 / Dart 3.12.2 (다른 버전으로 올리지 않는다)
- 설치: `flutter pub get`
- 실행: `flutter run` (Android 에뮬레이터·기기)
- 테스트: `flutter test`
- 린트 / 포맷: `flutter analyze` / `dart format .`
- 빌드: `flutter build apk --debug` (iOS는 이 환경에서 확인 불가)
- 에뮬레이터: Windows가 TCP 5502~5601을 예약해 기본 포트로는 "too many emulator instances" 오류가 난다. `emulator -avd Pixel_4_API_35_2 -port 5620`로 띄우고 기기 이름은 `emulator-5620`. Claude 셸에서는 샌드박스 밖에서 실행해야 포트를 연다. 에뮬레이터 저장 공간이 부족하면 `flutter build apk --debug --target-platform android-x64`로 빌드해 설치한다(약 146MB). 그래도 모자라면 `flutter build apk --release --target-platform android-x64`(약 45MB, 2026-12-29 기준, 디버그 키 서명이라 덮어쓰기 가능, 데이터 유지)
- 환경변수: `.env.example` 참고 (결제·광고 키는 빌드할 때 `--dart-define`·`-PADMOB_APP_ID`로 넘기는 공개 값. 없으면 결제는 꺼지고 광고는 Google 테스트 광고)

## 구조
```text
lib/core/: 공통 (db/ DB, date/ 날짜 키·현재 시각 Provider, error/ 도메인 예외, ui/ 앱 셸·테마(app_theme.dart 색·글꼴)·공용 위젯)
lib/app.dart, lib/core/ui/main_shell.dart: 앱 진입과 하단 4탭
lib/core/db/: Drift 테이블·DB·Provider (app_database.g.dart는 생성 코드, 직접 수정 금지)
drift_schemas/: 버전별 스키마 기록 (build.yaml에서 설정)
firebase/firestore.rules: Firestore 보안 규칙 (콘솔에 붙여 넣어 게시). android/app/google-services.json: Firebase 설정 파일(공개 값)
lib/features/<home|todo|points|pet|shop|stats|onboarding|settings|notifications|home_widget|account|lock_screen|store|ads|rewards>/{domain,data,ui}: 기능별 코드. domain은 순수 Dart (rewards는 주간 목표·업적·시작 미션·발자국, home_widget은 휴대폰 홈 화면 위젯, account는 로그인·클라우드 백업, lock_screen은 잠금화면 꾸미기, store는 유료 포인트·광고 제거 결제, ads는 광고)
test/: lib 구조를 따라간다
android/, ios/: 플랫폼 폴더 (패키지명 com.justdoit.todopet). Android 홈 위젯은 kotlin/.../TodoPetWidgetProvider.kt + res/layout/todopet_widget.xml + res/xml/todopet_widget_info.xml
assets/pets/<species>/stage<N>.png: 펫 시트 1×8 512×64 (표정 4 + 걷기 2 + 우울 1 + 먹기 1, 원본은 12칸 한 장 → tool/art/pet_sheet12.py, 그림은 왼쪽을 봄. lib/features/pet/ui/pet_sprite.dart가 칸을 잘라 보여줌). 색상은 stage<N>_<색>.png (털색만 바꾼 시트, lib/features/pet/domain/pet_skins.dart). 행동 패턴 모션 시트는 stage<N>_moves.png 1×4 256×64 (잠·기지개·점프·고유 칸, 색상은 stage<N>_moves_<색>.png). 소품 자세 시트는 stage<N>_poses.png 1×6 384×64 (킁킁·앞발 밀기·올라앉기·빼꼼·올려다보기·물장구, 원본 3×2 → tool/art/pet_poses.py, 색상은 stage<N>_poses_<색>.png)
assets/food/<id>.png, <id>_s1.png, <id>_s3.png: 먹이 아이콘 32×32 (2단계·1단계·3단계 메뉴). 테마 먹이는 assets/food/food_<id>.png 한 장
assets/emotes/emotes.png: 감정 아이콘 시트 1×8 256×32
assets/props/<id>.png: 소품 64×64, assets/particles/<id>.png: 톡톡 효과·반짝임 입자 16×16, assets/paws/<계열>.png: 계열 발자국 16×16(한 색, 앱이 색을 칠함, 일기·화폐 아이콘·무지개 발자국). 감정 아이콘 머리 위치 표 lib/features/pet/domain/head_anchors.dart는 tool/art/head_anchors.py 생성 파일
assets/backgrounds/<id>.png: 방 배경 256×512 (위 384가 원래 그림·위쪽 약 30% 벽, 아래는 이어 붙인 바닥. 홈은 맨 위 줄 아래부터 화면 폭에 맞춰 그림). 밤(19~05시) 그림은 <id>_night.png
assets/onboarding/: 시작·펫 고르기·스플래시 배경 위·아래 장식 띠(가운데 종이색은 코드), 시작 장면·스플래시 잔디(펫은 코드로 위에 그림, 정수 배율)
assets/fonts/: Jua 글꼴(제목·버튼·숫자용)과 라이선스 OFL.txt
assets/icon/app_icon.png: 앱 아이콘 원본 1024×1024 (플랫폼 아이콘 파일은 android/·ios/에 크기별로 저장)
docs/: 기획(PRD)·결정 기록·그림 프롬프트(ART_PROMPTS.md)·출시 준비와 직접 확인 목록(RELEASE.md)·모듈 규칙
tool/art/: 그림 보정 Pillow 스크립트(원본 → 앱 규격, 색상 시트 만들기). 앱 빌드와 무관, 사용법은 tool/art/README.md
ASSETS.md: 에셋 출처·라이선스
.claude/: 개발 명령 템플릿·권한 설정
```

## 불변식
PRD에서 절대 깨지면 안 되는 규칙. 위반하는 코드는 작성하지 않는다.
- 포인트 지급과 사용은 이력에 기록하고 중복 지급하지 않는다.
- 활성 펫은 한 마리이며 교체해도 각 펫의 성장 상태를 보존한다.
- 기분·배고픔이 낮아져도 질병·죽음 페널티를 주지 않는다.
- 미완료 원타임 할일은 다음날 이월하고, 반복 습관은 결석으로 기록한다.
- 일일 기준은 현지 자정 00:00으로 한다.
- 앱은 실행 중에 AI를 호출하지 않는다 (펫 그래픽은 개발 시점에 생성한 정적 에셋).

## 고정 제약
- 쓰지 말 것: 펫 애니메이션용 게임 엔진·스프라이트 패키지 (Flutter 기본 위젯·Transform으로 처리), 런타임 AI/이미지 생성 API
- 반드시 따를 것:
  - 상태관리 Riverpod(flutter_riverpod, 코드 생성 없이 Provider 직접 작성), DB Drift(SQLite)
  - Drift 코드 생성: `dart run build_runner build`
  - Git: 작업마다 `feat/`·`fix/`·`docs/`·`chore/` 등 브랜치를 main에서 새로 만들고, 끝나면 main에 `git merge --ff-only`로 합친다. 커밋 메시지는 한국어 `종류: 요약`, Co-Authored-By 트레일러는 넣지 않는다
  - 종·먹이·카테고리는 코드 상수로 둔다. DB에는 사용자 데이터만 둔다
  - 그림은 2D 픽셀아트(도트)이며 `FilterQuality.none`으로 그린다. 화면 UI 색·모양은 `lib/core/ui/app_theme.dart`(밝은·어두운 색 두 벌 `AppPalette`, 화면에서는 `context.palette.색`으로 쓴다. 그림 위 그림자·실루엣과 시작·스플래시 화면은 테마와 상관없이 밝은 색)
  - 새 그림은 `docs/ART_PROMPTS.md` 규격을 따르고 `ASSETS.md`에 출처를 적는다

## 적용 모듈
기본값은 아무 모듈도 적용하지 않는 것이다. 적용할 모듈의 줄을 아래 코드 블록 **밖**으로 옮긴다. 코드 블록 안의 줄은 불러오지 않는다. 쓰지 않는 모듈 파일은 `docs/modules/`에서 지운다.

@docs/modules/db.md
@docs/modules/mobile.md
