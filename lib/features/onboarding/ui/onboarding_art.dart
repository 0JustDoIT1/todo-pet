import 'package:flutter/material.dart';

import '../../../core/ui/app_theme.dart';
import '../../pet/domain/species.dart';
import '../../pet/ui/pet_sprite.dart';

/// 시작·펫 고르기 배경 (docs/ART_PROMPTS.md 9장). 가운데는 종이색, 위·아래 장식 띠는
/// 화면 폭에 맞춰 위·아래에 붙여 화면 비율이 달라도 모서리 장식이 잘리지 않는다.
enum OnboardingBackdrop {
  intro('bg_intro', Color(0xFFFEF5E8), 42),
  pick('bg_pick', Color(0xFFFEF3E3), 90);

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
          const Icon(Icons.pets, color: AppColors.pink, size: 26),
          Text(
            '투두펫',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(color: AppColors.ink),
          ),
          const Icon(Icons.pets, color: AppColors.pink, size: 26),
        ],
      ),
      Container(
        width: 96,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.pink,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ],
  );
}

/// 시작 장면: 잔디밭 그림 위에 1단계 펫 3마리(기쁨 칸)를 나란히 세운다.
/// 펫은 그림에 들어 있지 않고 펫 시트로 그린다(시트와 모습이 같게).
class IntroScene extends StatelessWidget {
  const IntroScene({super.key});

  /// 장면 그림 비율 (assets/onboarding/scene_intro.png 384×230).
  static const _aspect = 384 / 230;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: _aspect,
    child: LayoutBuilder(
      builder: (context, c) {
        final petSize = c.maxWidth * 0.17;
        return Stack(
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
              bottom: c.maxHeight * 0.42,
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
        );
      },
    ),
  );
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
        color: AppColors.pink.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(1),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        line(),
        const Icon(Icons.pets, color: AppColors.pink, size: 18),
        line(),
      ],
    );
  }
}

/// 앱 안 스플래시 (켤 때 약 1초): 시작 배경 위에 제목과 시작 장면.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: OnboardingBackground(
      backdrop: OnboardingBackdrop.intro,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 24,
            children: const [AppTitle(), IntroScene()],
          ),
        ),
      ),
    ),
  );
}
