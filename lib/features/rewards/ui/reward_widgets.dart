import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_theme.dart';
import '../../pet/ui/paw_print.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/stat_bar.dart';
import '../data/reward_service.dart';
import '../domain/mission_rules.dart';
import 'reward_providers.dart';

/// 화폐 발자국 아이콘. 잔액은 하나지만 모양은 함께하는 펫 계열의 발자국 (PRD 3.25).
class FootprintIcon extends ConsumerWidget {
  const FootprintIcon({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final species = ref.watch(activePetProvider).value?.pet.speciesId ?? 'cat';
    return PawPrint(
      speciesId: species,
      color: context.palette.pink,
      size: size,
    );
  }
}

/// 발자국 아이콘 + 잔액.
class FootprintCount extends ConsumerWidget {
  const FootprintCount({super.key, this.style});

  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(footprintBalanceProvider).value ?? 0;
    return Semantics(
      label: '발자국 $balance개',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const FootprintIcon(),
          Text(
            '$balance',
            style: style ?? Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

/// 홈 상태 카드의 이번 주 목표 막대 'N / 목표' (PRD 3.23).
class WeeklyGoalBar extends ConsumerWidget {
  const WeeklyGoalBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekProgressProvider).value;
    if (week == null) return const SizedBox.shrink();
    return StatBar(
      icon: week.achieved ? Icons.emoji_events_rounded : Icons.flag_rounded,
      label: '이번 주',
      value: week.done,
      max: week.target,
      color: week.achieved ? context.palette.coin : context.palette.sage,
      caption: '${week.done}/${week.target}',
    );
  }
}

/// 홈 '오늘 할 일' 줄 위 다음 시작 미션 칸. 다 하면 사라진다 (PRD 3.24).
class MissionStrip extends ConsumerWidget {
  const MissionStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StartMission? mission = ref.watch(nextMissionProvider).value;
    if (mission == null) return const SizedBox.shrink();
    final small = Theme.of(context).textTheme.labelLarge;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
        decoration: BoxDecoration(
          color: context.palette.paper.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: context.palette.line, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Text('미션', style: small?.copyWith(color: context.palette.pink)),
            Flexible(
              child: Text(
                mission.label,
                style: small,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const FootprintIcon(size: 16),
            Text('+${MissionRules.footprints}', style: small),
          ],
        ),
      ),
    );
  }
}

/// 새로 받은 보상을 한 줄 안내로 (홈 SnackBar).
String rewardMessage(List<RewardResult> results) {
  final parts = <String>[];
  var footprints = 0;
  for (final r in results) {
    footprints += r.footprints;
    if (r.weeklyAchieved) parts.add('이번 주 목표 달성! 특별 먹이 1개');
    for (final a in r.achievements) {
      parts.add("업적 '${a.title}'");
    }
    if (r.missions.isNotEmpty) {
      parts.add(
        r.missions.length == 1 ? '미션 완료' : '미션 ${r.missions.length}개 완료',
      );
    }
    if (r.friendLevels > 0) parts.add('우정 레벨');
    if (r.challengeAll) {
      parts.add('이번 주 도전 모두 완료!');
    } else if (r.challenges.isNotEmpty) {
      parts.add(
        r.challenges.length == 1
            ? '주간 도전 완료'
            : '주간 도전 ${r.challenges.length}개 완료',
      );
    }
    for (final s in r.themeSets) {
      parts.add("${s.label} 테마 모으기 완성! 칭호 '${s.title}'");
    }
  }
  return '${parts.join(' · ')} · 발자국 +$footprints';
}
