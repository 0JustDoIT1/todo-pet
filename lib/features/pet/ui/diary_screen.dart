import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/date/date_key.dart';
import '../../../core/date/now_provider.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/text/josa.dart';
import '../../../core/ui/decor.dart';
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
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text('${pet.name}의 일기')),
      body: Stack(
        children: [
          // 모서리 마스킹 테이프 장식
          Positioned(
            right: -18,
            top: -6,
            child: WashiTape(width: 110, angle: 0.55, color: palette.pink),
          ),
          Positioned(
            left: -22,
            bottom: 26,
            child: WashiTape(width: 110, angle: 0.5, color: palette.sage),
          ),
          ref
              .watch(diaryProvider(pet.id))
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('일기를 불러오지 못했어요: $e')),
                data: (days) => days.isEmpty
                    ? _Empty(pet: pet)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(12, 0, 16, 32),
                        children: [
                          Center(
                            child: _Ribbon('${Josa.and(pet.name)} 함께한 순간들'),
                          ),
                          const SizedBox(height: 18),
                          for (final (i, day) in days.indexed)
                            _TimelineItem(
                              first: i == 0,
                              last: i == days.length - 1,
                              child: _DayCard(day: day, today: today, pet: pet),
                            ),
                        ],
                      ),
              ),
        ],
      ),
    );
  }
}

/// 제목 아래 연두 리본: 양옆 발바닥.
class _Ribbon extends StatelessWidget {
  const _Ribbon(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Icon(Icons.pets, size: 18, color: palette.sage),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          decoration: BoxDecoration(
            color: palette.sageSoft,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(text, style: Theme.of(context).textTheme.titleSmall),
        ),
        Icon(Icons.pets, size: 18, color: palette.sage),
      ],
    );
  }
}

/// 왼쪽 점선 타임라인 + 날짜마다 분홍 점.
class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.child,
    required this.first,
    required this.last,
  });

  final Widget child;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: CustomPaint(
              painter: _TimelinePainter(
                line: palette.pink.withValues(alpha: 0.35),
                dot: palette.pink,
                ring: palette.paper,
                first: first,
                last: last,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  _TimelinePainter({
    required this.line,
    required this.dot,
    required this.ring,
    required this.first,
    required this.last,
  });

  final Color line;
  final Color dot;
  final Color ring;
  final bool first;
  final bool last;

  static const _dotY = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1.5;
    final top = first ? _dotY : 0.0;
    final bottom = last ? _dotY : size.height;
    for (var y = top; y < bottom; y += 8) {
      canvas.drawLine(Offset(x, y), Offset(x, (y + 4).clamp(0, bottom)), paint);
    }
    canvas.drawCircle(Offset(x, _dotY), 8, Paint()..color = ring);
    canvas.drawCircle(Offset(x, _dotY), 6, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.line != line || old.first != first || old.last != last;
}

/// 하루치 일기 카드: 달력 아이콘 날짜 꼬리표, 오른쪽 위 펫 얼굴 도장(특별한 날은 기쁜 얼굴),
/// 문장마다 도트 아이콘과 가는 세로선.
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
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      decoration: BoxDecoration(
        color: palette.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.line, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: palette.line.withValues(alpha: 0.6),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.fromLTRB(10, 5, 14, 5),
                    decoration: BoxDecoration(
                      color: palette.sageSoft,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: palette.pink,
                        ),
                        Flexible(
                          child: Text(
                            DiaryRules.dateLabel(day.date, today),
                            style: text.titleSmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Transform.rotate(
                angle: -0.1,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.pinkSoft,
                    border: Border.all(
                      color: palette.pink.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: PetSprite(
                    speciesId: pet.speciesId,
                    stage: pet.stage,
                    skinId: pet.skinId,
                    cell: day.special ? SpriteCell.happy : SpriteCell.neutral,
                    size: 52,
                  ),
                ),
              ),
            ],
          ),
          for (final e in day.entries)
            IntrinsicHeight(
              child: Row(
                children: [
                  EmoteIcon(_emoteFor(e.kind), size: 32),
                  Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    color: palette.pink.withValues(alpha: 0.3),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(e.text, style: text.bodyLarge),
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
