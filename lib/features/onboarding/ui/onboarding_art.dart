import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../pet/domain/species.dart';
import '../../pet/ui/pet_sprite.dart';

/// 시작·펫 고르기 배경 (docs/ART_PROMPTS.md 9장). 가운데는 종이색, 위·아래 장식 띠는
/// 화면 폭에 맞춰 위·아래에 붙여 화면 비율이 달라도 모서리 장식이 잘리지 않는다.
enum OnboardingBackdrop {
  intro('bg_intro', Color(0xFFFEF5E8), 42),
  pick('bg_pick', Color(0xFFFEF3E3), 90),
  splash('bg_splash', Color(0xFFFEF5E9), 51);

  const OnboardingBackdrop(this.asset, this.paper, this.bottomBandRows);

  final String asset;

  /// 배경 그림 가운데 종이색.
  final Color paper;

  /// 아래 장식 띠 높이(그림 256×384 기준 줄 수). 버튼을 이 위로 올린다.
  final int bottomBandRows;

  /// 화면 폭이 [width]일 때 아래 장식 띠의 높이(dp).
  double bottomBandHeight(double width) => width * bottomBandRows / 256;
}

class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({
    super.key,
    required this.backdrop,
    required this.child,
  });

  final OnboardingBackdrop backdrop;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: backdrop.paper,
    child: Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _band('assets/onboarding/${backdrop.asset}_top.png'),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: _band('assets/onboarding/${backdrop.asset}_bottom.png'),
        ),
        Positioned.fill(child: SafeArea(child: child)),
      ],
    ),
  );

  Widget _band(String asset) => Image.asset(
    asset,
    fit: BoxFit.fitWidth,
    filterQuality: FilterQuality.none,
  );
}

/// 시작·펫 고르기·스플래시 화면 전체를 밝은 테마로 그린다. 밝은 종이 그림 위에 글자를
/// 쓰므로 어두운 테마에서도 밝게 둔다. [builder]의 context는 밝은 테마 안쪽이다.
class LightThemeScope extends StatelessWidget {
  const LightThemeScope({super.key, required this.builder});

  final WidgetBuilder builder;

  static final _light = buildAppTheme();

  @override
  Widget build(BuildContext context) => Theme(
    data: _light,
    child: Builder(builder: builder),
  );
}

/// '투두펫' 제목: 양옆 발바닥, 아래 분홍 밑줄.
class AppTitle extends StatelessWidget {
  const AppTitle({super.key});

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Icon(Icons.pets, color: context.palette.pink, size: 26),
          Text(
            '투두펫',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(color: context.palette.ink),
          ),
          Icon(Icons.pets, color: context.palette.pink, size: 26),
        ],
      ),
      Container(
        width: 96,
        height: 4,
        decoration: BoxDecoration(
          color: context.palette.pink,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ],
  );
}

/// 시작 장면: 잔디밭 그림 위에 1단계 펫 3마리(기쁨 칸)를 나란히 세운다.
/// 펫은 그림에 들어 있지 않고 펫 시트로 그린다(시트와 모습이 같게).
/// 도트가 고르게 보이도록 그림 한 픽셀이 화면 픽셀 정수 개가 되게 크기를 맞춘다
/// (2.5배처럼 정수가 아니면 픽셀 폭이 들쭉날쭉해 화면이 일렁여 보인다).
class IntroScene extends StatelessWidget {
  const IntroScene({super.key, required this.sidePadding});

  /// 화면 양옆 여백 합(dp). 화면 폭에서 빼서 장면 폭을 정한다.
  /// (LayoutBuilder는 IntrinsicHeight 안에서 쓸 수 없어 화면 폭으로 계산)
  final double sidePadding;

  /// 장면 그림 크기 (assets/onboarding/scene_intro.png).
  static const _w = 384, _h = 230;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final maxWidth = MediaQuery.sizeOf(context).width - sidePadding;
    return Builder(
      builder: (context) {
        // 그림 1픽셀 = 화면 k픽셀 (정수)
        final k = (maxWidth * dpr / _w).floor().clamp(1, 100);
        final width = k * _w / dpr;
        final height = k * _h / dpr;
        // 펫 시트 한 칸(64픽셀)도 정수 배로
        final petScale = (width * 0.17 * dpr / 64).floor().clamp(1, 100);
        final petSize = petScale * 64 / dpr;
        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/onboarding/scene_intro.png',
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                  ),
                ),
                // 잔디 가운데(빈 자리)에 발이 닿게
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: height * 0.42,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final s in starterSpecies)
                        PetSprite(
                          speciesId: s.id,
                          stage: 1,
                          cell: SpriteCell.happy,
                          size: petSize,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 가는 선 사이 발바닥 하나 (문구 사이 장식).
class PawDivider extends StatelessWidget {
  const PawDivider({super.key});

  @override
  Widget build(BuildContext context) {
    Widget line() => Container(
      width: 44,
      height: 2,
      decoration: BoxDecoration(
        color: context.palette.pink.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(1),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        line(),
        Icon(Icons.pets, color: context.palette.pink, size: 18),
        line(),
      ],
    );
  }
}

/// 앱 안 스플래시 (켤 때 약 1초, 2026-12-02 디자인 예시): 잔디 위에 모인 펫 3마리,
/// 큰 '투두펫' 글자·발바닥·밑줄, 한 줄 문구. 정해진 시간이 지나도 불러오는 중이면
/// ([loading]) 아래에 작은 로딩 표시를 더한다.
class SplashView extends StatelessWidget {
  const SplashView({super.key, this.loading = false});

  final bool loading;

  @override
  Widget build(BuildContext context) => LightThemeScope(builder: _build);

  Widget _build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: OnboardingBackground(
        backdrop: OnboardingBackdrop.splash,
        // 화면이 짧으면(가로 모드 등) 통째로 줄여서 넘치지 않게
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SplashPets(sidePadding: 64),
                  const SizedBox(height: 28),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Text(
                        '투두펫',
                        style: text.displayLarge?.copyWith(
                          color: context.palette.ink,
                          fontSize: 64,
                          height: 1.1,
                        ),
                      ),
                      Positioned(
                        right: -40,
                        bottom: 4,
                        child: Icon(
                          Icons.pets,
                          color: context.palette.pink,
                          size: 32,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 180,
                    height: 5,
                    decoration: BoxDecoration(
                      color: context.palette.pink,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '할 일도, 우리 펫도 함께 자라요',
                    style: text.titleMedium?.copyWith(
                      color: context.palette.ink,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: loading
                        ? CircularProgressIndicator(
                            strokeWidth: 3,
                            color: context.palette.pink,
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 스플래시의 잔디와 펫 3마리 (강아지 가운데 뒤, 고양이 왼쪽, 토끼 오른쪽).
/// 펫은 2단계 앉은 모습의 기쁨 칸. 잔디·펫 모두 정수 배율로 그린다(도트가 고르게).
class SplashPets extends StatelessWidget {
  const SplashPets({super.key, required this.sidePadding});

  /// 화면 양옆 여백 합(dp).
  final double sidePadding;

  /// 잔디 그림 크기 (assets/onboarding/splash_grass.png).
  static const _w = 384, _h = 173;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final maxWidth = MediaQuery.sizeOf(context).width - sidePadding;
    final k = (maxWidth * dpr / _w).floor().clamp(1, 100);
    final w = k * _w / dpr;
    final h = k * _h / dpr;
    // 펫 시트 한 칸(64픽셀)을 정수 배로: 강아지는 조금 크게
    double snap(double target) =>
        (target * dpr / 64).floor().clamp(1, 100) * 64 / dpr;
    final dog = snap(w * 0.40);
    final side = snap(w * 0.34);
    // 펫이 잔디 위로 올라오는 만큼 위 여백
    final top = dog * 0.75;

    Widget pet(String id, double size, {bool flip = false}) => Transform.flip(
      flipX: flip,
      child: PetSprite(
        speciesId: id,
        stage: 2,
        cell: SpriteCell.happy,
        size: size,
      ),
    );

    return SizedBox(
      width: w,
      height: h + top,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: h,
            child: Image.asset(
              'assets/onboarding/splash_grass.png',
              fit: BoxFit.fill,
              filterQuality: FilterQuality.none,
            ),
          ),
          // 뒤: 강아지 (가운데)
          Positioned(
            left: (w - dog) / 2,
            bottom: h * 0.55,
            child: pet('dog', dog),
          ),
          // 앞: 고양이(왼쪽, 가운데를 보게 뒤집음)·토끼(오른쪽)
          Positioned(
            left: w * 0.28 - side / 2,
            bottom: h * 0.36,
            child: pet('cat', side, flip: petArtFacesLeft),
          ),
          Positioned(
            left: w * 0.72 - side / 2,
            bottom: h * 0.36,
            child: pet('rabbit', side),
          ),
        ],
      ),
    );
  }
}
