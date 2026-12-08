import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/ui/app_theme.dart';
import '../data/diary_service.dart';
import '../../../core/db/app_database.dart';
import '../domain/diary_rules.dart';
import '../domain/pet_expression_rules.dart';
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
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, i) =>
                        _DayCard(day: days[i], today: today, pet: pet),
                  ),
          ),
    );
  }
}

/// 하루치 일기: 줄 공책 종이 위에 날짜 띠지, 오른쪽 위 펫 얼굴 도장, 문장마다 도트 아이콘.
class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.today, required this.pet});

  final DiaryDay day;
  final String today;
  final Pet pet;

  static Emote _emoteFor(DiaryKind kind) => switch (kind) {
    DiaryKind.adopted => Emote.bigHeart,
    DiaryKind.grew || DiaryKind.streak => Emote.sparkle,
    DiaryKind.bond => Emote.heart,
    DiaryKind.foundFood || DiaryKind.foundRoom => Emote.exclaim,
    DiaryKind.completed => Emote.note,
    DiaryKind.ate => Emote.food,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 공책 왼쪽 여백 선
          Positioned(
            left: 52,
            top: 0,
            bottom: 0,
            child: Container(
              width: 1.5,
              color: palette.pink.withValues(alpha: 0.35),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 12, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 날짜 띠지
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.fromLTRB(16, 5, 14, 5),
                      decoration: BoxDecoration(
                        color: palette.butter,
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(99),
                        ),
                      ),
                      child: Text(
                        DiaryRules.dateLabel(day.date, today),
                        style: text.titleSmall?.copyWith(color: palette.ink),
                      ),
                    ),
                    const Spacer(),
                    // 펫 얼굴 도장 (특별한 날은 기쁜 얼굴)
                    Transform.rotate(
                      angle: -0.12,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.pinkSoft,
                          border: Border.all(
                            color: palette.pink.withValues(alpha: 0.6),
                            width: 2,
                          ),
                        ),
                        padding: const EdgeInsets.all(2),
                        child: PetSprite(
                          speciesId: pet.speciesId,
                          stage: pet.stage,
                          skinId: pet.skinId,
                          cell: day.special
                              ? SpriteCell.happy
                              : SpriteCell.neutral,
                          size: 64,
                        ),
                      ),
                    ),
                  ],
                ),
                for (final e in day.entries)
                  Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: palette.line.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    child: Row(
                      spacing: 14,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: EmoteIcon(_emoteFor(e.kind), size: 32),
                        ),
                        Expanded(child: Text(e.text, style: text.bodyLarge)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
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
