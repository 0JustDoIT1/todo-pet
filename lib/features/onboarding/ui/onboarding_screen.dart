import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/database_provider.dart';
import '../../../core/error/app_exception.dart';
import '../../pet/ui/pet_picker_sheet.dart';
import '../data/onboarding_service.dart';
import 'onboarding_art.dart';
import '../../../core/ui/app_toast.dart';

/// 온보딩 (PRD F6, 기획서 5.9): 소개 → 펫 고르기·이름 → 저장.
/// 첫 할일은 받지 않고, 홈에서 "아직 등록한 할 일이 없어요"로 안내한다.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _saving = false;

  Future<void> _finish(PetChoice pet) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(onboardingServiceProvider)
          .finish(speciesId: pet.speciesId, petName: pet.name);
      // DB 연결을 새로 열어 화면마다 들고 있던 값(초기화 전 값 포함)을 모두 버린다.
      // 그래야 새 펫·포인트가 홈·상점에 바로 맞게 보인다.
      ref.invalidate(appDatabaseProvider);
      ref.invalidate(onboardingDoneProvider);
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(appToast(e.message, kind: ToastKind.error));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => LightThemeScope(builder: _build);

  Widget _build(BuildContext context) {
    final intro = _step == 0;
    final backdrop = intro ? OnboardingBackdrop.intro : OnboardingBackdrop.pick;
    // 아래 버튼은 장식 띠 위에 둔다(장식을 가리지 않게).
    final bottomGap = backdrop.bottomBandHeight(
      MediaQuery.sizeOf(context).width,
    );
    return Scaffold(
      body: OnboardingBackground(
        backdrop: backdrop,
        child: _FillScroll(
          bottom: bottomGap * 0.85,
          child: intro
              ? _intro(context)
              : PetPickerForm(
                  buttonLabel: '시작하기',
                  fillHeight: true,
                  onDone: _finish,
                ),
        ),
      ),
    );
  }

  /// 시작 화면 (디자인 예시 기준): 제목, 장면(펫 3마리), 소개 문구, 아래 시작하기.
  Widget _intro(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Center(child: AppTitle()),
        const SizedBox(height: 20),
        const IntroScene(sidePadding: 48),
        const SizedBox(height: 20),
        Text(
          '할일을 끝내면 포인트가 쌓이고,\n그 포인트로 펫을 돌봐요',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        const PawDivider(),
        const SizedBox(height: 16),
        Text(
          '먹이를 주고 놀아 주면 펫이 조금씩 자라요.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const Spacer(),
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: () => setState(() => _step = 1),
            child: const Text('시작하기'),
          ),
        ),
      ],
    );
  }
}

/// 화면보다 짧으면 화면 높이를 채우고(아래 버튼을 바닥에), 길면 스크롤한다.
class _FillScroll extends StatelessWidget {
  const _FillScroll({required this.child, required this.bottom});

  final Widget child;

  /// 아래 여백(아래 장식 띠 높이만큼).
  final double bottom;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: c.maxHeight - 8 - bottom),
        child: IntrinsicHeight(child: child),
      ),
    ),
  );
}
