import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../pet/domain/species.dart';
import '../../pet/ui/pet_picker_sheet.dart';
import '../../pet/ui/pet_sprite.dart';
import '../data/onboarding_service.dart';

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
      ref.invalidate(onboardingDoneProvider);
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: switch (_step) {
            0 => _intro(context),
            _ => PetPickerForm(buttonLabel: '시작하기', onDone: _finish),
          },
        ),
      ),
    );
  }

  Widget _intro(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        const SizedBox(height: 48),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final s in starterSpecies)
              PetSprite(
                speciesId: s.id,
                stage: 1,
                cell: SpriteCell.happy,
                size: 88,
              ),
          ],
        ),
        Text(
          '할일을 끝내면 포인트가 쌓이고,\n그 포인트로 펫을 돌봐요',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const Text(
          '먹이를 주고 놀아 주면 펫이 조금씩 자라요.\n돌보지 못해도 아프거나 떠나지 않아요.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => setState(() => _step = 1),
          child: const Text('시작하기'),
        ),
      ],
    );
  }
}
