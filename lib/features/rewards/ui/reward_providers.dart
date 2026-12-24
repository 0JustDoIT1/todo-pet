import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/day_change_watcher.dart';
import '../../pet/ui/pet_providers.dart';
import '../data/reward_service.dart';
import '../domain/mission_rules.dart';

/// 발자국 잔액 (PRD 3.25).
final footprintBalanceProvider = FutureProvider<int>(
  (ref) => ref.watch(rewardServiceProvider).balance(),
);

/// 이번 주 목표 진행 (PRD 3.23). 날짜가 바뀌면 새 주를 연다.
final weekProgressProvider = FutureProvider<WeekProgress>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(rewardServiceProvider).weekProgress();
});

/// 지난 주간 목표 기록 (기록 탭).
final pastWeeksProvider = FutureProvider<List<WeekProgress>>((ref) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(rewardServiceProvider).pastWeeks();
});

/// 끝낸 시작 미션 키 (PRD 3.24).
final doneMissionKeysProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(rewardServiceProvider).doneMissionKeys(),
);

/// 홈에 보여줄 다음 시작 미션. 모두 했으면 null (PRD 3.24).
final nextMissionProvider = FutureProvider<StartMission?>((ref) async {
  return MissionRules.next(await ref.watch(doneMissionKeysProvider.future));
});

/// 업적 진행·달성 (기록 탭).
final achievementStatusesProvider = FutureProvider<List<AchievementStatus>>(
  (ref) => ref.watch(rewardServiceProvider).achievementStatuses(),
);

/// 고른 칭호. 없으면 null.
final titleProvider = FutureProvider<EarnedTitle?>((ref) async {
  final key = await ref.watch(rewardServiceProvider).titleKey();
  return key == null ? null : EarnedTitle.byKey(key);
});

/// 고를 수 있는 칭호 (업적·테마 모음).
final earnedTitlesProvider = FutureProvider<List<EarnedTitle>>(
  (ref) => ref.watch(rewardServiceProvider).earnedTitles(),
);

/// 이번 주 도전 진행 (PRD 3.29). 날짜가 바뀌면 새 주.
final challengeStatusesProvider = FutureProvider<List<ChallengeStatus>>((
  ref,
) async {
  await ref.watch(dayRolloverProvider.future);
  return ref.watch(rewardServiceProvider).challengeStatuses();
});

/// 다 모은 테마 모음 키 (PRD 3.30).
final doneThemeSetKeysProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(rewardServiceProvider).doneThemeSetKeys(),
);

/// 새로 받은 보상을 확인하고, 홈에서 알려 줄 때까지 쌓아 둔다.
/// 할 일을 바꾼 뒤·먹이를 준 뒤·꾸민 뒤·앱을 열 때 [check]를 부른다.
class RewardCheck extends Notifier<List<RewardResult>> {
  @override
  List<RewardResult> build() => const [];

  bool _running = false;
  bool _again = false;

  Future<void> check() async {
    // 확인 중에 또 부르면 끝난 뒤 한 번 더 돈다(겹쳐 돌지 않게).
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        final result = await ref.read(rewardServiceProvider).sync();
        ref
          ..invalidate(footprintBalanceProvider)
          ..invalidate(weekProgressProvider)
          ..invalidate(pastWeeksProvider)
          ..invalidate(doneMissionKeysProvider)
          ..invalidate(achievementStatusesProvider)
          ..invalidate(earnedTitlesProvider)
          ..invalidate(challengeStatusesProvider)
          ..invalidate(doneThemeSetKeysProvider);
        if (result.weeklyAchieved) ref.invalidate(foodStockProvider);
        if (!result.isEmpty) state = [...state, result];
      } while (_again);
    } finally {
      _running = false;
    }
  }

  /// 홈이 알려 준 보상을 비운다.
  List<RewardResult> take() {
    final taken = state;
    state = const [];
    return taken;
  }
}

final rewardCheckProvider = NotifierProvider<RewardCheck, List<RewardResult>>(
  RewardCheck.new,
);
