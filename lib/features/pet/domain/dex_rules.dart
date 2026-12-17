import 'behavior_rules.dart';
import 'pet_rules.dart';

/// 도감에 남기는 기록 종류 (PRD 3.26). 이름이 DB(dex_seen.kind)에 저장되므로 바꾸지 않는다.
enum DexKind {
  /// 본 모션. value = PetMove 이름
  move,
}

/// 계열 하나의 도감 재료. 같은 계열 펫이 여럿이면 가장 앞선 기록을 모은다.
class DexInput {
  const DexInput({
    required this.speciesId,
    this.adopted = false,
    this.maxStage = 0,
    this.skinsOwned = 0,
    this.skinCount = 3,
    this.seenMoves = const {},
    this.foodKnown = false,
    this.roomKnown = false,
    this.categoryKnown = false,
    this.bestAffection = 0,
  });

  final String speciesId;

  /// 이 계열 펫을 한 번이라도 함께했는지.
  final bool adopted;

  /// 본 가장 높은 단계 (0이면 못 봄).
  final int maxStage;

  /// 산 색상 수와 이 계열 색상 수.
  final int skinsOwned;
  final int skinCount;

  /// 본 모션 이름들.
  final Set<String> seenMoves;

  /// 찾은 취향 (먹이·방·할 일).
  final bool foodKnown;
  final bool roomKnown;
  final bool categoryKnown;

  /// 이 계열 펫 중 가장 높은 애정도.
  final int bestAffection;
}

/// 계열 하나의 도감 쪽.
class DexPage {
  const DexPage({
    required this.speciesId,
    required this.adopted,
    required this.stages,
    required this.skinsOwned,
    required this.skinCount,
    required this.moves,
    required this.seenMoves,
    required this.tastes,
    required this.bestie,
    required this.lifelong,
  });

  final String speciesId;
  final bool adopted;

  /// 본 단계 수 (0~3).
  final int stages;
  final int skinsOwned;
  final int skinCount;

  /// 이 계열이 하는 모션 전부와 그중 본 것.
  final List<PetMove> moves;
  final Set<PetMove> seenMoves;

  /// 찾은 취향: 먹이·방·할 일 순서.
  final List<bool> tastes;

  /// 찾은 취향 수 (0~3).
  int get tastesKnown => tastes.where((t) => t).length;

  /// 단짝(애정도 500)·평생 친구(우정 Lv 10)가 됐는지.
  final bool bestie;
  final bool lifelong;

  int get filled =>
      stages +
      skinsOwned +
      seenMoves.length +
      tastesKnown +
      (bestie ? 1 : 0) +
      (lifelong ? 1 : 0);

  int get total =>
      DexRules.stageSlots +
      skinCount +
      moves.length +
      DexRules.tasteSlots +
      DexRules.friendSlots;
}

/// 도감 규칙 (PRD 3.26). 순수 함수만 둔다.
abstract final class DexRules {
  static const stageSlots = 3;
  static const tasteSlots = 3;
  static const friendSlots = 2;

  /// [speciesId]가 하는 모션(상태별 모션 + 고유 모션), 겹치지 않게 정한 순서대로.
  /// 수줍은 펫의 탭 반응처럼 계열과 상관없는 모션은 넣지 않는다.
  static List<PetMove> movesOf(String speciesId) {
    final table = BehaviorRules.moves[speciesId] ?? BehaviorRules.moves['cat']!;
    final set = <PetMove>{
      for (final list in table.values) ...list,
      ?BehaviorRules.specialMoves[speciesId],
    };
    return [
      for (final m in PetMove.values)
        if (set.contains(m)) m,
    ];
  }

  /// 도감에 남길 모션인지. 그 계열이 하는 모션만 남긴다.
  static bool countsMove(String speciesId, PetMove move) =>
      movesOf(speciesId).contains(move);

  static DexPage page(DexInput d) {
    final moves = movesOf(d.speciesId);
    final level = PetRules.friendshipLevel(d.bestAffection);
    return DexPage(
      speciesId: d.speciesId,
      adopted: d.adopted,
      stages: d.maxStage.clamp(0, stageSlots),
      skinsOwned: d.skinsOwned.clamp(0, d.skinCount),
      skinCount: d.skinCount,
      moves: moves,
      seenMoves: {
        for (final m in moves)
          if (d.seenMoves.contains(m.name)) m,
      },
      tastes: [d.foodKnown, d.roomKnown, d.categoryKnown],
      bestie: d.bestAffection >= PetRules.bestieAffection,
      lifelong: level >= PetRules.maxFriendshipLevel,
    );
  }

  /// 전체 채운 비율 (0~100, 내림). 칸이 없으면 0.
  static int percent(Iterable<DexPage> pages) {
    var filled = 0;
    var total = 0;
    for (final p in pages) {
      filled += p.filled;
      total += p.total;
    }
    return total == 0 ? 0 : filled * 100 ~/ total;
  }
}
