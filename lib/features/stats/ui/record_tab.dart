import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_theme.dart';
import '../../rewards/data/reward_service.dart';
import '../../rewards/domain/achievement_rules.dart';
import '../../rewards/domain/challenge_rules.dart';
import '../../rewards/domain/mission_rules.dart';
import '../../rewards/domain/weekly_goal_rules.dart';
import '../../rewards/ui/reward_providers.dart';
import '../../rewards/ui/reward_widgets.dart';
import '../../shop/domain/theme_set_rules.dart';
import '../../shop/ui/shop_providers.dart';
import 'stats_screen.dart';

/// 통계 '기록' 탭 (PRD 3.24): 이번 주 목표(한 번 바꾸기), 시작 미션(모두 끝내면 숨김), 칭호, 업적 진행, 지난 주간 목표.
class RecordTab extends ConsumerWidget {
  const RecordTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statuses = ref.watch(achievementStatusesProvider).value ?? const [];
    final past = ref.watch(pastWeeksProvider).value ?? const [];
    final missionsDone = ref.watch(doneMissionKeysProvider).value;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        const _WeekCard(),
        const SizedBox(height: 14),
        if (missionsDone != null &&
            MissionRules.next(missionsDone) != null) ...[
          _MissionCard(done: missionsDone),
          const SizedBox(height: 14),
        ],
        const _ChallengeCard(),
        const SizedBox(height: 14),
        const _TitleCard(),
        const SizedBox(height: 14),
        _AchievementCard(statuses: statuses),
        const SizedBox(height: 14),
        const _ThemeSetCard(),
        if (past.isNotEmpty) ...[
          const SizedBox(height: 14),
          _PastWeeksCard(weeks: past),
        ],
      ],
    );
  }
}

class _WeekCard extends ConsumerWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(weekProgressProvider).value;
    final small = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.palette.inkSoft);
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            children: [
              const StatsChipTitle(icon: Icons.flag_rounded, title: '이번 주 목표'),
              const Spacer(),
              FootprintCount(style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          if (week != null) ...[
            const WeeklyGoalBar(),
            Text(
              week.achieved
                  ? '달성했어요! 발자국 ${WeeklyGoalRules.footprints}개와 특별 먹이를 받았어요.'
                  : '이번 주 할 일 ${week.target}개를 끝내면 발자국 ${WeeklyGoalRules.footprints}개와 특별 먹이를 받아요.',
              style: small,
            ),
            if (!week.adjusted)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text('목표 바꾸기 (주에 한 번)'),
                  onPressed: () => _adjust(context, ref, week),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _adjust(
    BuildContext context,
    WidgetRef ref,
    WeekProgress week,
  ) async {
    var value = week.target;
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('이번 주 목표'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '할 일 $value개',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Slider(
                value: value.toDouble(),
                min: WeeklyGoalRules.minTarget.toDouble(),
                max: WeeklyGoalRules.maxTarget.toDouble(),
                divisions:
                    WeeklyGoalRules.maxTarget - WeeklyGoalRules.minTarget,
                label: '$value',
                onChanged: (v) => setState(() => value = v.round()),
              ),
              Text(
                '이번 주에는 한 번만 바꿀 수 있어요.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, value),
              child: const Text('바꾸기'),
            ),
          ],
        ),
      ),
    );
    if (picked == null || picked == week.target) return;
    await ref.read(rewardServiceProvider).adjustTarget(picked);
    // 목표를 낮춰 바로 채웠을 수도 있다.
    await ref.read(rewardCheckProvider.notifier).check();
  }
}

/// 시작 미션 6개 (PRD 3.24). 끝낸 것은 체크, 다음 미션은 굵게. 모두 끝내면 카드를 숨긴다.
class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.done});

  final Set<String> done;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final next = MissionRules.next(done);
    final count = StartMission.values.where((m) => done.contains(m.key)).length;
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatsChipTitle(
                icon: Icons.checklist_rounded,
                title: '시작 미션',
              ),
              const Spacer(),
              Text(
                '$count / ${StartMission.values.length}',
                style: text.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final m in StartMission.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    done.contains(m.key)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    size: 22,
                    color: done.contains(m.key)
                        ? context.palette.sage
                        : context.palette.line,
                  ),
                  Expanded(
                    child: Text(
                      m.label,
                      style: m == next
                          ? text.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            )
                          : text.bodyMedium?.copyWith(
                              color: done.contains(m.key)
                                  ? context.palette.inkSoft
                                  : null,
                            ),
                    ),
                  ),
                  Opacity(
                    opacity: done.contains(m.key) ? 0.45 : 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        const FootprintIcon(size: 16),
                        Text(
                          '+${MissionRules.footprints}',
                          style: text.labelLarge,
                        ),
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

class _TitleCard extends ConsumerWidget {
  const _TitleCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(titleProvider).value;
    final earned = ref.watch(earnedTitlesProvider).value ?? const [];
    return StatsCard(
      child: Row(
        children: [
          const StatsChipTitle(icon: Icons.military_tech_rounded, title: '칭호'),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title?.title ?? (earned.isEmpty ? '업적을 이루면 받아요' : '고르지 않았어요'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: title == null ? context.palette.inkSoft : null,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (earned.isNotEmpty)
            TextButton(
              onPressed: () => _pick(context, ref, earned, title),
              child: const Text('고르기'),
            ),
        ],
      ),
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    List<EarnedTitle> earned,
    EarnedTitle? current,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                '칭호 고르기',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ListTile(
              title: const Text('칭호 없음'),
              trailing: current == null ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final a in earned)
              ListTile(
                title: Text(a.title),
                subtitle: Text(a.label),
                trailing: current?.key == a.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => Navigator.pop(context, a.key),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    await ref
        .read(rewardServiceProvider)
        .setTitle(picked.isEmpty ? null : picked);
    ref.invalidate(titleProvider);
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.statuses});

  final List<AchievementStatus> statuses;

  @override
  Widget build(BuildContext context) {
    final done = statuses.where((s) => s.achieved).length;
    final small = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: context.palette.inkSoft);
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatsChipTitle(
                icon: Icons.emoji_events_rounded,
                title: '업적',
              ),
              const Spacer(),
              Text(
                '$done / ${statuses.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          for (final group in AchievementGroup.values) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 4),
              child: Text(group.label, style: small),
            ),
            for (final s in statuses)
              if (s.def.group == group) _AchievementRow(status: s),
          ],
        ],
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.status});

  final AchievementStatus status;

  @override
  Widget build(BuildContext context) {
    final def = status.def;
    final text = Theme.of(context).textTheme;
    final shown = status.progress > def.goal ? def.goal : status.progress;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        spacing: 10,
        children: [
          Icon(
            status.achieved
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked,
            size: 22,
            color: status.achieved
                ? context.palette.sage
                : context.palette.line,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(def.label, style: text.bodyMedium),
                Text(
                  status.achieved
                      ? "칭호 '${def.title}'"
                      : '$shown / ${def.goal}',
                  style: text.bodySmall?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Opacity(
            opacity: status.achieved ? 0.45 : 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                const FootprintIcon(size: 16),
                Text('+${def.footprints}', style: text.labelLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PastWeeksCard extends StatelessWidget {
  const _PastWeeksCard({required this.weeks});

  final List<WeekProgress> weeks;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    String md(String key) {
      final d = DateTime.parse(key);
      return '${d.month}/${d.day}';
    }

    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatsChipTitle(icon: Icons.history_rounded, title: '지난 주간 목표'),
          const SizedBox(height: 8),
          for (final w in weeks.take(12))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${md(w.weekStart)} ~ ${md(WeeklyGoalRules.weekEnd(w.weekStart))}',
                      style: text.bodyMedium,
                    ),
                  ),
                  Text('${w.done} / ${w.target}', style: text.bodyMedium),
                  const SizedBox(width: 10),
                  Icon(
                    w.achieved
                        ? Icons.emoji_events_rounded
                        : Icons.remove_rounded,
                    size: 20,
                    color: w.achieved
                        ? context.palette.coin
                        : context.palette.line,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 이번 주 도전 3개 (PRD 3.29). 월요일마다 바뀐다.
class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(challengeStatusesProvider).value;
    if (list == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    final count = list.where((c) => c.done).length;
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatsChipTitle(
                icon: Icons.local_fire_department_rounded,
                title: '이번 주 도전',
              ),
              const Spacer(),
              Text('$count / ${list.length}', style: text.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          for (final c in list)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    c.done
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    size: 22,
                    color: c.done ? context.palette.sage : context.palette.line,
                  ),
                  Expanded(
                    child: Text(
                      c.label,
                      style: text.bodyMedium?.copyWith(
                        color: c.done ? context.palette.inkSoft : null,
                      ),
                    ),
                  ),
                  Text(
                    '${c.progress.clamp(0, c.challenge.goal)}/${c.challenge.goal}',
                    style: text.labelLarge?.copyWith(
                      color: context.palette.inkSoft,
                    ),
                  ),
                  Opacity(
                    opacity: c.done ? 0.45 : 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        const FootprintIcon(size: 16),
                        Text(
                          '+${ChallengeRules.footprints}',
                          style: text.labelLarge,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            '셋 다 끝내면 발자국 ${ChallengeRules.allBonus}개를 더 받아요. 월요일마다 바뀌어요.',
            style: text.bodySmall?.copyWith(color: context.palette.inkSoft),
          ),
        ],
      ),
    );
  }
}

/// 테마 모으기 (PRD 3.30): 테마마다 모은 수, 다 모으면 칭호.
class _ThemeSetCard extends ConsumerWidget {
  const _ThemeSetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owned = {
      for (final i in ref.watch(ownedItemsProvider).value ?? const []) i.itemId,
    };
    final done = ref.watch(doneThemeSetKeysProvider).value ?? const {};
    final text = Theme.of(context).textTheme;
    final sets = [
      for (final s in ThemeSetRules.all)
        if (s.items.isNotEmpty) s,
    ];
    return StatsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const StatsChipTitle(
                icon: Icons.collections_bookmark_rounded,
                title: '테마 모으기',
              ),
              const Spacer(),
              Text(
                '${sets.where((s) => done.contains(s.key)).length} / ${sets.length}',
                style: text.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final s in sets)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                spacing: 10,
                children: [
                  Icon(
                    done.contains(s.key)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    size: 22,
                    color: done.contains(s.key)
                        ? context.palette.sage
                        : context.palette.line,
                  ),
                  Expanded(
                    child: Text(
                      done.contains(s.key)
                          ? '${s.label} · ${s.title}'
                          : s.label,
                      style: text.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${s.items.where((i) => owned.contains(i.id)).length}/${s.items.length}',
                    style: text.labelLarge?.copyWith(
                      color: context.palette.inkSoft,
                    ),
                  ),
                  Opacity(
                    opacity: done.contains(s.key) ? 0.45 : 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        const FootprintIcon(size: 16),
                        Text(
                          '+${ThemeSetRules.footprints}',
                          style: text.labelLarge,
                        ),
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
