import 'dart:math' as math;

import 'pet_expression_rules.dart';
import 'pet_rules.dart';

/// 성격 (PRD 3.18). 입양할 때 무작위로 정하고 움직임만 바꾼다(수치에는 영향 없음).
enum Personality {
  active('활발'),
  calm('느긋'),
  shy('수줍');

  const Personality(this.label);

  final String label;

  /// 저장 id. 비었거나 모르는 값이면 null.
  static Personality? byId(String? id) {
    for (final p in values) {
      if (p.name == id) return p;
    }
    return null;
  }
}

/// 모션이 나오는 상태 (PRD 3.18).
enum BehaviorMood {
  /// 기분 80 이상
  excited,

  /// 기분 50~79
  calm,

  /// 밤 19~05시
  sleepy,

  /// 먹이를 먹은 뒤 1분 안 (한 번)
  full,

  /// 오늘 할 일을 모두 끝낸 날 (하루 한 번)
  celebrate,
}

/// 펫 모션. 그림 칸(기본 시트 + 모션 시트 잠·기지개·점프·고유 칸)을 늘이고·기울이고·움직여 만든다.
enum PetMove {
  stretch('기지개'),
  zoomies('우다다'),
  groom('그루밍'),
  lookAround('두리번'),
  doze('꾸벅꾸벅'),
  curl('웅크려 자기'),
  standDoze('선 채로 졸기'),
  sway('살랑살랑'),
  bellyPat('배 통통'),
  roll('데굴데굴'),
  bellyUp('배 보이기'),
  backflip('공중제비'),
  highJump('높이뛰기'),
  highJump3('높이뛰기 세 번'),
  tailChase('꼬리 쫓기'),
  tailChase3('꼬리 쫓기 세 바퀴'),
  hops('콩콩'),
  noseTwitch('코 씰룩'),
  wheelRun('쳇바퀴 달리기'),
  cheekPuff('볼 부풀리기'),
  flap('날개 파닥'),
  flapJump('날개 파닥 높이뛰기'),
  bellySlide('배 미끄럼'),
  waddle('뒤뚱 춤'),
  spin('빙글'),

  // 새 펫 고유 모션 (Phase 4 F26, docs/ART_PROMPTS.md 14장)
  pounce('덮치기'),
  peck('콕콕 쪼기'),
  rock('흔들흔들'),
  shyCurl('몸 말기'),

  /// 수줍은 펫이 탭받았을 때
  shyShiver('부끄러워 떨기');

  const PetMove(this.label);

  final String label;
}

/// 모션 중 보여줄 그림 칸. 앞 넷은 기본 시트, [sleep]부터는 모션 시트
/// (`stage<N>_moves.png`, docs/ART_PROMPTS.md 12장)의 잠·기지개·점프·고유 칸.
enum MoveFace { neutral, happy, blink, walk, sleep, stretch, air, special }

/// 모션의 한 순간 자세. [dx]·[dy]는 펫 크기에 대한 비율(위가 음수),
/// [angle]은 라디안, [flip]이면 바라보는 방향을 반대로.
class MovePose {
  const MovePose({
    this.dx = 0,
    this.dy = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.angle = 0,
    this.face = MoveFace.neutral,
    this.flip = false,
  });

  final double dx;
  final double dy;
  final double scaleX;
  final double scaleY;
  final double angle;
  final MoveFace face;
  final bool flip;
}

/// 행동 패턴 규칙 (PRD 3.18). 순수 함수만 둔다. 확률·시간은 초기값.
abstract final class BehaviorRules {
  /// 펫마다 상태별 모션 2개. 둘 중 하나를 무작위로 고른다.
  static const moves = <String, Map<BehaviorMood, List<PetMove>>>{
    'cat': {
      BehaviorMood.excited: [PetMove.stretch, PetMove.zoomies],
      BehaviorMood.calm: [PetMove.groom, PetMove.lookAround],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.curl],
      BehaviorMood.full: [PetMove.sway, PetMove.bellyPat],
      BehaviorMood.celebrate: [PetMove.backflip, PetMove.highJump],
    },
    'dog': {
      BehaviorMood.excited: [PetMove.tailChase, PetMove.zoomies],
      BehaviorMood.calm: [PetMove.hops, PetMove.lookAround],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.curl],
      BehaviorMood.full: [PetMove.sway, PetMove.bellyUp],
      BehaviorMood.celebrate: [PetMove.tailChase3, PetMove.backflip],
    },
    'rabbit': {
      BehaviorMood.excited: [PetMove.highJump, PetMove.hops],
      BehaviorMood.calm: [PetMove.noseTwitch, PetMove.lookAround],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.curl],
      BehaviorMood.full: [PetMove.bellyPat, PetMove.sway],
      BehaviorMood.celebrate: [PetMove.highJump3, PetMove.backflip],
    },
    'hamster': {
      BehaviorMood.excited: [PetMove.wheelRun, PetMove.roll],
      BehaviorMood.calm: [PetMove.cheekPuff, PetMove.noseTwitch],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.curl],
      BehaviorMood.full: [PetMove.cheekPuff, PetMove.bellyPat],
      BehaviorMood.celebrate: [PetMove.roll, PetMove.hops],
    },
    'penguin': {
      BehaviorMood.excited: [PetMove.flap, PetMove.bellySlide],
      BehaviorMood.calm: [PetMove.waddle, PetMove.lookAround],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.standDoze],
      BehaviorMood.full: [PetMove.bellyPat, PetMove.waddle],
      BehaviorMood.celebrate: [PetMove.flapJump, PetMove.spin],
    },
    'fox': {
      BehaviorMood.excited: [PetMove.pounce, PetMove.zoomies],
      BehaviorMood.calm: [PetMove.lookAround, PetMove.groom],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.curl],
      BehaviorMood.full: [PetMove.sway, PetMove.bellyPat],
      BehaviorMood.celebrate: [PetMove.backflip, PetMove.tailChase3],
    },
    'chick': {
      BehaviorMood.excited: [PetMove.flap, PetMove.hops],
      BehaviorMood.calm: [PetMove.peck, PetMove.lookAround],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.standDoze],
      BehaviorMood.full: [PetMove.bellyPat, PetMove.peck],
      BehaviorMood.celebrate: [PetMove.flapJump, PetMove.highJump3],
    },
    'bear': {
      BehaviorMood.excited: [PetMove.rock, PetMove.roll],
      BehaviorMood.calm: [PetMove.lookAround, PetMove.sway],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.curl],
      BehaviorMood.full: [PetMove.bellyPat, PetMove.rock],
      BehaviorMood.celebrate: [PetMove.highJump, PetMove.spin],
    },
    'hedgehog': {
      BehaviorMood.excited: [PetMove.hops, PetMove.roll],
      BehaviorMood.calm: [PetMove.noseTwitch, PetMove.lookAround],
      BehaviorMood.sleepy: [PetMove.doze, PetMove.shyCurl],
      BehaviorMood.full: [PetMove.bellyPat, PetMove.sway],
      BehaviorMood.celebrate: [PetMove.roll, PetMove.highJump],
    },
  };

  /// 계열마다 모션 시트 고유 칸을 쓰는 모션 (docs/ART_PROMPTS.md 12장).
  static const specialMoves = <String, PetMove>{
    'cat': PetMove.groom,
    'dog': PetMove.bellyUp,
    'rabbit': PetMove.noseTwitch,
    'hamster': PetMove.cheekPuff,
    'penguin': PetMove.bellySlide,
    'fox': PetMove.pounce,
    'chick': PetMove.peck,
    'bear': PetMove.rock,
    'hedgehog': PetMove.shyCurl,
  };

  /// [speciesId] 펫이 [move]의 [t] 순간 보여줄 칸. 고유 칸은 그 계열의 고유 모션일 때만 쓰고,
  /// 아니면(예: 햄찌의 코 씰룩) 기본 칸으로 바꾼다.
  static MoveFace faceFor(String speciesId, PetMove move, double t) {
    final face = pose(move, t).face;
    if (face != MoveFace.special || specialMoves[speciesId] == move) {
      return face;
    }
    return switch (move) {
      PetMove.noseTwitch || PetMove.peck || PetMove.pounce => MoveFace.neutral,
      PetMove.shyCurl => MoveFace.blink,
      _ => MoveFace.happy,
    };
  }

  /// 모션 시트가 없을 때 쓸 기본 시트 칸.
  static MoveFace withoutMoveArt(MoveFace face) => switch (face) {
    MoveFace.sleep || MoveFace.stretch => MoveFace.blink,
    MoveFace.air || MoveFace.special => MoveFace.happy,
    _ => face,
  };

  /// [speciesId]의 [mood] 모션 2개. 모르는 계열은 고양이 것을 쓴다.
  static List<PetMove> movesFor(String speciesId, BehaviorMood mood) =>
      (moves[speciesId] ?? moves['cat']!)[mood]!;

  /// 단계별로 열린 상태. 1단계는 차분·졸림·배부름만, 2단계부터 전부.
  static bool unlocked(BehaviorMood mood, int stage) =>
      stage >= 2 ||
      const {
        BehaviorMood.calm,
        BehaviorMood.sleepy,
        BehaviorMood.full,
      }.contains(mood);

  /// 멈춰 있을 때 지금 상태로 나올 수 있는 모션 종류. 배고프거나 우울하면 없음.
  static BehaviorMood? idleMood({
    required PetExpression expression,
    required int moodValue,
    required bool isNight,
    required int stage,
  }) {
    if (expression == PetExpression.hungry || expression == PetExpression.sad) {
      return null;
    }
    if (isNight) return BehaviorMood.sleepy;
    if (moodValue >= 80 && unlocked(BehaviorMood.excited, stage)) {
      return BehaviorMood.excited;
    }
    if (moodValue >= 50) return BehaviorMood.calm;
    return null;
  }

  /// 멈출 때 [mood] 모션이 나올 확률. 3단계는 1.5배, 활발한 펫은 1.4배.
  static double chance({
    required BehaviorMood mood,
    required int stage,
    Personality? personality,
  }) {
    final base = switch (mood) {
      BehaviorMood.excited => 0.25,
      BehaviorMood.calm => 0.15,
      BehaviorMood.sleepy => 0.30,
      BehaviorMood.full || BehaviorMood.celebrate => 1.0,
    };
    final c =
        base *
        (stage >= 3 ? 1.5 : 1) *
        (personality == Personality.active ? 1.4 : 1);
    return math.min(c, 0.9);
  }

  /// 우정 Lv 8 이상 (PRD 3.7): 멈출 때 계열 고유 모션이 이 확률로 더 나온다. 초기값.
  static const friendSpecialChance = 0.10;
  static const friendSpecialLevel = 8;

  /// 생활 시간대에 멈출 때 고유 모션이 나오는 확률 (PRD 3.26). 초기값.
  static const lifeTimeChance = 0.15;

  /// 느긋한 펫이 낮에도 멈출 때 조는 확률.
  static const calmDayDozeChance = 0.10;

  /// 수줍은 펫이 방 가장자리 쪽으로 걸어가는 확률.
  static const shyEdgeChance = 0.7;

  /// 먹은 뒤 배부름 모션이 나올 수 있는 시간.
  static const fullWindow = Duration(minutes: 1);

  /// 성격별 걷는 속도 배율.
  static double speedFactor(Personality? p) => switch (p) {
    Personality.active => 1.25,
    Personality.calm => 0.75,
    _ => 1.0,
  };

  /// 성격별 쉬는 시간 배율.
  static double pauseFactor(Personality? p) => switch (p) {
    Personality.active => 0.7,
    Personality.calm => 1.4,
    _ => 1.0,
  };

  /// 무작위 성격.
  static Personality pickPersonality(math.Random r) =>
      Personality.values[r.nextInt(Personality.values.length)];

  /// 모션과 함께 띄우는 감정 아이콘. 그 단계에 없는 아이콘이면 대신 쓸 것, 없으면 null.
  static Emote? emoteFor(BehaviorMood mood, int stage) {
    final have = PetExpressionRules.available(stage);
    final want = switch (mood) {
      BehaviorMood.excited => Emote.note,
      BehaviorMood.calm => null,
      BehaviorMood.sleepy => Emote.sleep,
      BehaviorMood.full => Emote.heart,
      BehaviorMood.celebrate =>
        have.contains(Emote.sparkle) ? Emote.sparkle : Emote.heart,
    };
    return want != null && have.contains(want) ? want : null;
  }

  /// 모션 길이(ms).
  static int durationMs(PetMove move) => switch (move) {
    PetMove.stretch => 1600,
    PetMove.zoomies => 1800,
    PetMove.groom => 2000,
    PetMove.lookAround => 1600,
    PetMove.doze => 3000,
    PetMove.curl => 4500,
    PetMove.standDoze => 3000,
    PetMove.sway => 1600,
    PetMove.bellyPat => 1400,
    PetMove.roll => 1400,
    PetMove.bellyUp => 1800,
    PetMove.backflip => 900,
    PetMove.highJump => 1000,
    PetMove.highJump3 => 2100,
    PetMove.tailChase => 1400,
    PetMove.tailChase3 => 1800,
    PetMove.hops => 1200,
    PetMove.noseTwitch => 1200,
    PetMove.wheelRun => 1800,
    PetMove.cheekPuff => 1400,
    PetMove.flap => 1400,
    PetMove.flapJump => 1200,
    PetMove.bellySlide => 1600,
    PetMove.waddle => 1800,
    PetMove.spin => 900,
    PetMove.shyShiver => 1200,
    PetMove.pounce => 1200,
    PetMove.peck => 1400,
    PetMove.rock => 1800,
    PetMove.shyCurl => 2400,
  };

  /// [move]의 [t](0~1) 순간 자세. t가 0과 1일 때는 원래 자세로 돌아온다.
  static MovePose pose(PetMove move, double t) {
    t = t.clamp(0.0, 1.0);
    const pi = math.pi;
    // 0에서 시작해 가운데 1, 끝에서 다시 0
    final env = math.sin(pi * t);
    // 처음·끝 1/4 동안 오르내리고 가운데는 유지
    final hold = math.min(1.0, math.min(t * 4, (1 - t) * 4));
    double jump(double u, double h) => -h * math.sin(pi * u.clamp(0.0, 1.0));
    return switch (move) {
      PetMove.stretch => MovePose(
        scaleX: 1 + 0.05 * env,
        scaleY: 1 - 0.04 * env,
        face: t > 0.15 && t < 0.85 ? MoveFace.stretch : MoveFace.neutral,
      ),
      PetMove.zoomies => MovePose(
        dx: 0.6 * math.sin(2 * pi * 2 * t),
        dy: -0.06 * math.sin(2 * pi * 8 * t).abs(),
        face: MoveFace.walk,
        flip: math.cos(2 * pi * 2 * t) < 0,
      ),
      PetMove.groom => MovePose(
        angle: 0.06 * math.sin(2 * pi * 3 * t) * env,
        face: t > 0.1 && t < 0.9 ? MoveFace.special : MoveFace.blink,
      ),
      PetMove.lookAround => MovePose(
        flip: (t > 0.2 && t < 0.45) || (t > 0.65 && t < 0.9),
      ),
      // 꾸벅꾸벅 두 번 졸다가 잠깐 웅크려 잠든다
      PetMove.doze => MovePose(
        angle: t < 0.5 ? 0.12 * math.max(0.0, math.sin(2 * pi * 4 * t)) : 0,
        dy: t < 0.5 ? 0.03 * math.max(0.0, math.sin(2 * pi * 4 * t)) : 0,
        face: t >= 0.5 && t < 0.92 ? MoveFace.sleep : MoveFace.blink,
      ),
      PetMove.curl => MovePose(
        scaleY: 1 + 0.03 * math.sin(2 * pi * 3 * t).abs() * hold,
        face: t > 0.08 && t < 0.92 ? MoveFace.sleep : MoveFace.blink,
      ),
      PetMove.standDoze => MovePose(
        angle: t < 0.6 ? 0.06 * math.sin(2 * pi * 2.5 * t) : 0,
        face: t >= 0.6 && t < 0.92 ? MoveFace.sleep : MoveFace.blink,
      ),
      PetMove.sway => MovePose(
        angle: 0.15 * math.sin(2 * pi * 2 * t),
        face: MoveFace.happy,
      ),
      PetMove.bellyPat => MovePose(
        scaleX: 1 + 0.08 * math.sin(2 * pi * 2 * t).abs(),
        scaleY: 1 + 0.08 * math.sin(2 * pi * 2 * t).abs(),
        face: MoveFace.happy,
      ),
      PetMove.roll => MovePose(
        dx: 0.5 * env,
        angle: 4 * pi * t,
        face: MoveFace.happy,
      ),
      PetMove.backflip => MovePose(
        dy: jump(t, 0.6),
        angle: -2 * pi * t,
        face: t > 0.1 && t < 0.9 ? MoveFace.air : MoveFace.happy,
      ),
      PetMove.bellyUp => MovePose(
        angle: 0.08 * math.sin(2 * pi * 3 * t) * hold,
        dy: -0.03 * math.sin(2 * pi * 6 * t).abs() * hold,
        face: t > 0.12 && t < 0.88 ? MoveFace.special : MoveFace.happy,
      ),
      PetMove.highJump => _highJump(t, 0.7),
      PetMove.highJump3 => _highJump((t * 3) % 1, 0.55),
      PetMove.tailChase => MovePose(
        angle: 2 * pi * 2 * t,
        dy: -0.1 * math.sin(2 * pi * 4 * t).abs(),
        face: MoveFace.walk,
      ),
      PetMove.tailChase3 => MovePose(
        angle: 2 * pi * 3 * t,
        dy: -0.1 * math.sin(2 * pi * 6 * t).abs(),
        face: MoveFace.walk,
      ),
      PetMove.hops => MovePose(
        dy: -0.25 * math.sin(3 * pi * t).abs(),
        face: math.sin(3 * pi * t).abs() > 0.35 ? MoveFace.air : MoveFace.happy,
      ),
      PetMove.noseTwitch => MovePose(
        scaleY: 1 + 0.02 * math.sin(2 * pi * 8 * t) * env,
        face: t > 0.1 && t < 0.9 ? MoveFace.special : MoveFace.neutral,
      ),
      PetMove.wheelRun => MovePose(
        dy: -0.05 * math.sin(2 * pi * 8 * t).abs(),
        face: MoveFace.walk,
      ),
      PetMove.cheekPuff => MovePose(
        scaleX: 1 + 0.04 * hold,
        scaleY: 1 + 0.03 * hold,
        face: t > 0.15 && t < 0.85 ? MoveFace.special : MoveFace.happy,
      ),
      // 날개를 든 칸(기지개)과 기쁨 칸을 번갈아 보여 파닥인다
      PetMove.flap => MovePose(
        angle: 0.1 * math.sin(2 * pi * 6 * t) * env,
        dy: -0.15 * math.sin(2 * pi * 3 * t).abs(),
        face: env > 0.2 && math.sin(2 * pi * 6 * t) > 0
            ? MoveFace.stretch
            : MoveFace.happy,
      ),
      PetMove.flapJump => MovePose(
        angle: 0.1 * math.sin(2 * pi * 6 * t) * env,
        dy: jump(t, 0.7),
        face: t > 0.1 && t < 0.9
            ? (math.sin(2 * pi * 6 * t) > 0 ? MoveFace.air : MoveFace.stretch)
            : MoveFace.happy,
      ),
      PetMove.bellySlide => MovePose(
        dx: 0.7 * env,
        face: t > 0.12 && t < 0.88 ? MoveFace.special : MoveFace.happy,
      ),
      PetMove.waddle => MovePose(
        angle: 0.22 * math.sin(2 * pi * 3 * t),
        dx: 0.1 * math.sin(2 * pi * 1.5 * t),
      ),
      PetMove.spin => MovePose(
        dy: jump(t, 0.3),
        angle: 2 * pi * t,
        face: t > 0.15 && t < 0.85 ? MoveFace.air : MoveFace.happy,
      ),
      // 몸을 살짝 움츠리고 좌우로 두 번 천천히 살랑인다 (빠르게 떨면 덜덜거려 보여서).
      PetMove.shyShiver => MovePose(
        dx: 0.035 * math.sin(2 * pi * 2 * t) * env,
        angle: 0.05 * math.sin(2 * pi * 2 * t) * env,
        scaleY: 1 - 0.07 * env,
        face: MoveFace.blink,
      ),
      // 웅크렸다가 앞으로 폴짝 덮친다
      PetMove.pounce => MovePose(
        dx: t < 0.35 ? 0 : 0.5 * math.sin(pi * (t - 0.35) / 0.65),
        dy: t < 0.35 ? 0 : jump((t - 0.35) / 0.65, 0.35),
        scaleY: t < 0.35 ? 1 - 0.08 * math.sin(pi * t / 0.35) : 1,
        face: t > 0.4 && t < 0.9 ? MoveFace.special : MoveFace.neutral,
      ),
      PetMove.peck => MovePose(
        angle: 0.18 * math.max(0.0, math.sin(2 * pi * 4 * t)),
        dy: 0.03 * math.max(0.0, math.sin(2 * pi * 4 * t)),
        face: t > 0.1 && t < 0.9 ? MoveFace.special : MoveFace.neutral,
      ),
      PetMove.rock => MovePose(
        angle: 0.14 * math.sin(2 * pi * 2 * t) * hold,
        face: t > 0.1 && t < 0.9 ? MoveFace.special : MoveFace.happy,
      ),
      PetMove.shyCurl => MovePose(
        scaleY: 1 - 0.06 * hold,
        face: t > 0.1 && t < 0.9 ? MoveFace.special : MoveFace.blink,
      ),
    };
  }

  /// 높게 뛰고 착지하며 살짝 찌그러진다.
  static MovePose _highJump(double t, double h) {
    if (t < 0.8) {
      final up = math.sin(math.pi * t / 0.8);
      return MovePose(
        dy: -h * up,
        face: up > 0.25 ? MoveFace.air : MoveFace.happy,
      );
    }
    final s = math.sin(math.pi * (t - 0.8) / 0.2);
    return MovePose(
      scaleX: 1 + 0.12 * s,
      scaleY: 1 - 0.18 * s,
      face: MoveFace.happy,
    );
  }
}
