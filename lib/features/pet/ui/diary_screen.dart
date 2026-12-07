import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/ui/app_theme.dart';
import '../data/diary_service.dart';
import '../../../core/db/app_database.dart';
import '../domain/diary_rules.dart';
import 'pet_sprite.dart';

/// 펫 한 마리의 일기 (PRD 3.13). 열 때마다 기록으로 새로 만든다.
final diaryProvider = FutureProvider.autoDispose.family<List<DiaryDay>, int>(
  (ref, petId) => ref.watch(diaryServiceProvider).forPet(petId),
);

/// 펫 일기장. 홈 상태 카드(함께하는 펫)나 내 펫 화면(펫마다)에서 연다.
class DiaryScreen extends ConsumerWidget {
  const DiaryScreen({super.key, required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = dateKey(ref.watch(nowProvider)());
    return Scaffold(
      appBar: AppBar(title: Text('${pet.name}의 일기')),
      body: ref
          .watch(diaryProvider(pet.id))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('일기를 불러오지 못했어요: $e')),
            data: (days) => days.isEmpty
                ? _Empty(pet: pet)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) =>
                        _DayCard(day: days[i], today: today),
                  ),
          ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.today});

  final DiaryDay day;
  final String today;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: context.palette.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            DiaryRules.dateLabel(day.date, today),
            style: text.titleSmall?.copyWith(color: context.palette.inkSoft),
          ),
          for (final line in day.lines) Text(line, style: text.bodyLarge),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.pet});

  final Pet pet;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            PetSprite(
              speciesId: pet.speciesId,
              stage: pet.stage,
              skinId: pet.skinId,
              size: 96,
            ),
            Text(
              '아직 일기가 없어요.\n할 일을 끝내거나 밥을 주면 일기가 생겨요.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
