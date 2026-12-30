import '../../shop/domain/pet_flair.dart';
import '../../shop/domain/prop_scale.dart';
import '../../shop/domain/theme_set_rules.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/ui/app_theme.dart';
import '../domain/head_anchors.dart';
import '../domain/behavior_rules.dart';
import '../domain/pet_expression_rules.dart';
import '../domain/pet_rules.dart';
import '../domain/prop_play_rules.dart';
import 'pet_flair_widgets.dart';
import 'pet_sprite.dart';

/// 홈 방 바닥을 돌아다니는 펫 (PRD 3.5). 부모가 정한 영역(바닥) 안에서 움직인다.
/// - 임의 지점으로 천천히 걸어가고 멈추기를 반복한다. 걸을 때 걷기 두 칸을 번갈아 보여주고
///   가는 방향에 따라 좌우 반전한다. 단계가 오를수록 크고 빠르다.
/// - [jumpSignal]이 바뀌면(탭·먹이) 그 자리에서 기쁨 칸 + 점프.
/// - [emoteSignal]이 바뀌면 머리 위에 [emote]를 잠깐 띄운다.
/// - 멈춰 있다가 가끔 [props] 중 하나에 걸어가 소품마다 정한 행동을 한다 (PRD 3.15).
/// - 단짝 보상 (PRD 3.7): [bondLevel] 1(친한 친구)부터 탭하면 가끔 빙글,
///   2(단짝)는 가끔 혼자 기쁨 춤(점프 + 빙글 + 반짝임).
/// - 행동 패턴 (PRD 3.18): 멈춰 있을 때 상태(신남·차분·졸림)에 따라 펫마다 정한 모션,
///   [fullSignal]이 바뀌면(먹이) 1분 안에 배부름 모션 한 번, [celebrateSignal]이 바뀌면
///   (오늘 할 일을 다 끝냄) 축하 모션 한 번. [personality]에 따라 빠르기·쉬는 시간·
///   가는 곳·탭 반응이 다르다.
class PetRoamer extends StatefulWidget {
  const PetRoamer({
    super.key,
    required this.speciesId,
    required this.stage,
    required this.expression,
    required this.onTap,
    this.jumpSignal = 0,
    this.emote,
    this.emoteSignal = 0,
    this.props = const [],
    this.propSize = 72,
    this.skinId,
    this.trailId,
    this.auraId,
    this.bubbleId,
    this.bedPropId,
    this.bondLevel = 0,
    this.friendshipLevel = 0,
    this.personality,
    this.moodValue = 70,
    this.isNight = false,
    this.fullSignal = 0,
    this.feed,
    this.celebrateSignal = 0,
    this.inLifeTime = false,
    this.fullThemeRoom = false,
    this.onMove,
    this.onPropPlay,
  });

  /// 소품에서 놀기 시작할 때 그 소품 id를 알린다 (소품도 함께 움직임, PRD 3.32).
  final ValueChanged<String>? onPropPlay;

  /// 테마 방을 다 꾸몄는지 (PRD 3.30). 그러면 멈춰 있을 때 가끔 기쁨 춤 + 반짝임.
  final bool fullThemeRoom;

  /// 지금이 펫의 생활 시간대인지 (PRD 3.26). 그때는 멈춰 있을 때 가끔 고유 모션 + 반짝임.
  final bool inLifeTime;

  /// 모션을 시작할 때마다 알린다 (도감 기록, PRD 3.26).
  final ValueChanged<PetMove>? onMove;

  final Personality? personality;

  /// 지금 기분 (0~100). 신남·차분 모션을 고르는 기준.
  final int moodValue;

  /// 밤(19~05시)이면 졸림 모션, 걸음도 느리게.
  final bool isNight;
  final int fullSignal;

  /// 먹이를 줄 때([fullSignal]과 함께) 펫 앞에 보일 먹이 그림과 오른 수치.
  final FeedShow? feed;
  final int celebrateSignal;

  final String speciesId;
  final String? skinId;

  /// 펫 꾸밈 (PRD 3.27): 톡톡 효과·주변 반짝임·생각 풍선 id, 전용 자리 소품 id.
  final String? trailId;
  final String? auraId;
  final String? bubbleId;
  final String? bedPropId;
  final int bondLevel;

  /// 우정 레벨 (PRD 3.7). 8 이상이면 고유 모션이 더 자주 나온다.
  final int friendshipLevel;
  final int stage;
  final PetExpression expression;
  final VoidCallback onTap;
  final int jumpSignal;
  final Emote? emote;
  final int emoteSignal;

  /// 방에 놓인 소품. 펫과 같은 영역 기준이다.
  final List<PropSpot> props;

  /// 소품 그림 크기(dp). 소품 위치 비율을 화면 좌표로 바꿀 때 쓴다.
  final double propSize;

  @override
  State<PetRoamer> createState() => _PetRoamerState();
}

/// 방에 놓인 소품 하나. [pos]는 영역에서 (영역 − 소품 크기)에 대한 소품 왼쪽 위 비율
/// (PlacedPropsLayer와 같은 방식).
typedef PropSpot = ({String id, Offset pos});

/// 먹는 모습 (PRD 3.5): 펫 앞에 놓일 먹이 그림과 먹은 뒤 떠오를 배고픔·애정도,
/// 다 먹은 뒤 반응 (PRD 3.31).
typedef FeedShow = ({
  Widget food,
  int hunger,
  int affection,
  FeedReaction reaction,
});

/// 먹이 등급별 다 먹은 뒤 반응 (PRD 3.31).
enum FeedReaction {
  /// 기본: 콩 뛰기
  plain,

  /// 간식: 콩 뛰기 두 번
  happy,

  /// 특별: 빙글 + 톡톡 효과(꾸밈이 없으면 하트)
  delight,
}

class _PetRoamerState extends State<PetRoamer> with TickerProviderStateMixin {
  final _random = math.Random();
  late final Ticker _ticker;
  late final AnimationController _jump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _emotePop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final AnimationController _moveCtl = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _move = null);
        _pauseUntil = _last + const Duration(milliseconds: 600);
      }
    });
  late final Timer _blinkTimer;

  /// 먹는 모습: 먹이가 나타나 세 입에 줄어든다 (0~1).
  late final AnimationController _eatCtl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _eatMs),
  );

  /// 다 먹은 뒤 '+배고픔 +애정도' 숫자가 떠오른다 (0~1).
  late final AnimationController _gainCtl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// 지금 먹고 있는 먹이(먹는 동안·숫자가 떠오르는 동안 유지).
  FeedShow? _feedShow;

  // 행동 패턴 (PRD 3.18)
  /// 지금 하는 모션. 끝나면 null.
  PetMove? _move;

  /// 다음에 멈출 때 축하·배부름 모션을 할지.
  bool _celebratePending = false;
  bool _fullPending = false;
  Duration _fullUntil = Duration.zero;

  /// 영역 안 위치 (0~1 비율). 펫 그림의 왼쪽 위 기준.
  Offset _pos = const Offset(0.45, 0.4);
  Offset _target = const Offset(0.45, 0.4);
  bool _walking = false;
  bool _facingLeft = false;
  Duration _last = Duration.zero;
  Duration _auraPainted = Duration.zero;
  Duration _pauseUntil = const Duration(seconds: 1);
  double _walkClockMs = 0;
  bool _blinking = false;
  bool _cheering = false;
  Timer? _cheerTimer;

  /// 먹이를 받아 먹는 중(먹기 칸). 끝나면 잠깐 기쁨 칸.
  bool _eating = false;
  Size _area = Size.zero;

  /// 펫 칸 위의 감정 아이콘 자리.
  static const _emoteSpace = 44.0;

  // 소품 상호작용 (PRD 3.15)
  /// 걸어가는 중인 소품.
  PropSpot? _goingTo;

  /// 지금 하고 있는 행동. 끝나면 null.
  PropAction? _playing;
  Duration _playUntil = Duration.zero;

  /// 지금 놀고 있는 소품 (김·물방울 자리).
  PropSpot? _playSpot;

  /// 전용 자리에 자러 가는 중이면 소품 행동 대신 쉬기를 한다 (PRD 3.27).
  bool _toBed = false;

  /// 따뜻하게 졸기의 김: 나온 시각, 가로 흔들림.
  final _puffs = <({Duration born, double sway})>[];
  static const _puffLife = Duration(milliseconds: 1500);

  /// 행동 중 다음 동작(공: 콩콩 뛰기, 방석: Zzz 다시 띄우기) 시각.
  Duration _nextBeat = Duration.zero;

  /// 소품 행동이 띄운 감정 아이콘. 부모가 감정 아이콘을 보내면 그쪽이 우선.
  Emote? _ownEmote;

  PetMotion get _motion =>
      PetExpressionRules.motionFor(widget.stage, widget.expression);

  @override
  void initState() {
    super.initState();
    // late 초기화는 처음 접근할 때 실행되므로 여기서 바로 만들고 시작한다.
    _ticker = createTicker(_tick)..start();
    _blinkTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || _walking) return;
      setState(() => _blinking = true);
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) setState(() => _blinking = false);
      });
    });
  }

  @override
  void didUpdateWidget(PetRoamer old) {
    super.didUpdateWidget(old);
    if (old.fullSignal != widget.fullSignal) {
      _fullPending = true;
      _fullUntil = _last + BehaviorRules.fullWindow;
    }
    if (old.celebrateSignal != widget.celebrateSignal) {
      _celebratePending = true;
    }
    if (old.jumpSignal != widget.jumpSignal) {
      // 행동 중에도 탭하면 바로 반응한다.
      _walking = false;
      _goingTo = null;
      _playing = null;
      _stopMove();
      _pauseUntil = _last + const Duration(milliseconds: 1500);
      // 수줍은 펫은 탭받으면(먹이가 아닐 때) 부끄러워 떤다.
      if (widget.personality == Personality.shy &&
          old.fullSignal == widget.fullSignal) {
        _startMove(PetMove.shyShiver, null);
        _burst();
        return;
      }
      // 먹이를 받으면 먼저 먹기 칸을 보여 주고 기뻐한다.
      if (old.fullSignal != widget.fullSignal) {
        _eat();
        return;
      }
      _jump.forward(from: 0);
      _burst();
      // 친한 친구부터는 가끔 빙글 돈다.
      if (widget.bondLevel >= 1 && _random.nextDouble() < _bondSpinChance) {
        _spin.forward(from: 0);
      }
      _cheer(const Duration(milliseconds: 700));
    }
    if (old.emoteSignal != widget.emoteSignal && widget.emote != null) {
      _ownEmote = null;
      // 걷거나 뛰거나 노는 중에 Zzz는 어색해서 띄우지 않는다.
      if (!(widget.emote == Emote.sleep && !_zzzFits)) {
        _emotePop.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _jump.dispose();
    _spin.dispose();
    _moveCtl.dispose();
    _emotePop.dispose();
    _eatCtl.dispose();
    _gainCtl.dispose();
    _blinkTimer.cancel();
    _cheerTimer?.cancel();
    super.dispose();
  }

  /// 친한 친구가 탭에 빙글 도는 확률, 단짝이 멈춘 뒤 혼자 춤추는 확률 (초기값).
  static const _bondSpinChance = 0.35;
  static const _bestieDanceChance = 0.12;

  /// 잠깐 기쁨 칸을 보여준다.
  void _cheer(Duration d) {
    _cheerTimer?.cancel();
    setState(() => _cheering = true);
    _cheerTimer = Timer(d, () {
      if (mounted) setState(() => _cheering = false);
    });
  }

  /// 먹이 반응 (PRD 3.5): 펫 앞에 먹이가 나타나고 먹기 칸으로 세 입에 먹는다([_eatMs])
  /// → 기쁨 칸 + 콩 뛰기 + 오른 수치가 떠오른다.
  static const _eatMs = 1900;

  /// 먹이가 한 입씩 줄어드는 때(먹는 모습 0~1 중).
  static const _bites = [0.42, 0.64, 0.86];

  void _eat() {
    _cheerTimer?.cancel();
    setState(() {
      _cheering = false;
      _eating = true;
      _feedShow = widget.feed;
    });
    _pauseUntil = _last + const Duration(milliseconds: _eatMs + 1100);
    _gainCtl.value = 0;
    _eatCtl.forward(from: 0);
    _cheerTimer = Timer(const Duration(milliseconds: _eatMs), () {
      if (!mounted) return;
      setState(() => _eating = false);
      final reaction = _feedShow?.reaction ?? FeedReaction.plain;
      _jump.forward(from: 0);
      switch (reaction) {
        case FeedReaction.plain:
          _burst();
          _cheer(const Duration(milliseconds: 700));
        case FeedReaction.happy:
          _burst();
          _cheer(const Duration(milliseconds: 1100));
          // 한 번 더 콩
          Timer(const Duration(milliseconds: 460), () {
            if (mounted) _jump.forward(from: 0);
          });
        case FeedReaction.delight:
          _spin.forward(from: 0);
          _burst(fallback: Particle.heart);
          _cheer(const Duration(milliseconds: 1200));
      }
      _gainCtl.forward(from: 0).whenComplete(() {
        if (mounted) setState(() => _feedShow = null);
      });
    });
  }

  /// 남은 먹이 크기 비율: 나타날 때 커지고 한 입마다 1/3씩 준다.
  double get _foodLeft {
    final t = _eatCtl.value;
    if (!_eating) return 0;
    if (t < 0.14) return Curves.easeOutBack.transform(t / 0.14);
    final eaten = _bites.where((b) => t >= b).length;
    return 1 - eaten / _bites.length;
  }

  /// 방금 한 입 먹었는지(0~1, 한 입 직후 짧게). 부스러기와 오물오물에 쓴다.
  double get _biteT {
    final t = _eatCtl.value;
    for (final b in _bites) {
      final d = (t - b) / 0.12;
      if (d >= 0 && d < 1) return d;
    }
    return -1;
  }

  void _startMove(PetMove move, BehaviorMood? mood) {
    setState(() => _move = move);
    if (mood == BehaviorMood.celebrate) _burst();
    widget.onMove?.call(move);
    _moveCtl
      ..duration = Duration(milliseconds: BehaviorRules.durationMs(move))
      ..forward(from: 0);
    if (mood != null) {
      final emote = BehaviorRules.emoteFor(mood, widget.stage);
      if (emote != null) _popOwnEmote(emote);
    }
  }

  void _stopMove() {
    if (_move == null) return;
    _moveCtl.stop();
    _move = null;
  }

  /// 멈춰 있을 때 할 모션을 고른다. 할 게 없으면 null.
  (PetMove, BehaviorMood)? _pickMove() {
    if (!PropPlayRules.canPlay(widget.expression)) return null;
    PetMove pick(BehaviorMood mood) {
      final list = BehaviorRules.movesFor(widget.speciesId, mood);
      return list[_random.nextInt(list.length)];
    }

    if (_celebratePending) {
      _celebratePending = false;
      if (BehaviorRules.unlocked(BehaviorMood.celebrate, widget.stage)) {
        return (pick(BehaviorMood.celebrate), BehaviorMood.celebrate);
      }
    }
    if (_fullPending) {
      _fullPending = false;
      if (_last < _fullUntil) {
        return (pick(BehaviorMood.full), BehaviorMood.full);
      }
    }
    final mood = BehaviorRules.idleMood(
      expression: widget.expression,
      moodValue: widget.moodValue,
      isNight: widget.isNight,
      stage: widget.stage,
    );
    if (mood != null &&
        _random.nextDouble() <
            BehaviorRules.chance(
              mood: mood,
              stage: widget.stage,
              personality: widget.personality,
            )) {
      return (pick(mood), mood);
    }
    // 느긋한 펫은 낮에도 가끔 존다.
    if (widget.personality == Personality.calm &&
        !widget.isNight &&
        _random.nextDouble() < BehaviorRules.calmDayDozeChance) {
      return (pick(BehaviorMood.sleepy), BehaviorMood.sleepy);
    }
    return null;
  }

  /// Zzz가 어울리는 때: 가만히 있거나 조는 모션·쉬는 소품 행동 중일 때만.
  bool get _zzzFits =>
      !_walking &&
      !_eating &&
      !_jump.isAnimating &&
      !_spin.isAnimating &&
      (_move == null || _drowsyMoves.contains(_move)) &&
      (_playing == null ||
          _playing == PropAction.rest ||
          _playing == PropAction.warm);

  static const _drowsyMoves = {
    PetMove.doze,
    PetMove.standDoze,
    PetMove.curl,
    PetMove.shyCurl,
  };

  void _tick(Duration elapsed) {
    _tickMain(elapsed);
    if (!mounted || _area.isEmpty) return;
    // Zzz가 떠 있는데 움직이기 시작하면 바로 옅어지게 한다.
    if (_emotePop.isAnimating &&
        _emotePop.value < 0.8 &&
        (_ownEmote ?? widget.emote) == Emote.sleep &&
        !_zzzFits) {
      _emotePop.forward(from: 0.8);
    }
    // 톡톡 효과가 남아 있거나 반짝임이 있으면 서 있을 때도 매 프레임 다시 그린다
    // (걷지 않을 때는 위에서 다시 그리지 않아 멈춘 채로 보인다).
    if (_walking) return;
    _puffs.removeWhere((p) => elapsed - p.born > _puffLife);
    if (_sparks.isNotEmpty || _puffs.isNotEmpty) {
      _sparks.removeWhere((s) => elapsed - s.born > _sparkLife);
      setState(() {});
    } else if (widget.auraId != null &&
        elapsed - _auraPainted >= const Duration(milliseconds: 33)) {
      // 반짝임만 있을 때는 천천히 도는 입자라 초당 약 30번이면 충분하다.
      _auraPainted = elapsed;
      setState(() {});
    }
  }

  void _tickMain(Duration elapsed) {
    // 다른 탭에 있다 돌아오면 멈춘 시간만큼 건너뛰지 않게 한 번에 최대 0.1초만 움직인다.
    final dtMs = math.min((elapsed - _last).inMicroseconds / 1000, 100.0);
    _last = elapsed;
    if (_area.isEmpty) return;
    final m = _motion;
    // 모션 중에는 그 자리에 있다. 배고파지면 멈춘다.
    if (_move != null) {
      if (!m.roams) setState(_stopMove);
      return;
    }
    final personality = widget.personality;
    final speedFactor =
        BehaviorRules.speedFactor(personality) * (widget.isNight ? 0.7 : 1);
    final pauseFactor = BehaviorRules.pauseFactor(personality);

    if (!m.roams) {
      // 배고프면 그 자리에 멈춰서 기다린다(먹이를 주면 다시 돌아다닌다).
      _goingTo = null;
      if (_walking || _playing != null) {
        setState(() {
          _walking = false;
          _playing = null;
        });
      }
    } else if (_playing != null) {
      _tickPlay(elapsed);
    } else if (_walking) {
      // 영역 너비 기준 속도로 목표까지 걷는다(세로도 같은 실제 속도).
      final delta = _target - _pos;
      final px = Offset(delta.dx * _area.width, delta.dy * _area.height);
      final step = m.speed * speedFactor * _area.width * dtMs / 1000;
      if (px.distance <= step) {
        _pos = _target;
        _walking = false;
        if (_startPlay(elapsed)) {
          setState(() {});
          return;
        }
        _pauseUntil =
            elapsed +
            Duration(
              milliseconds:
                  ((m.pauseMinMs +
                              _random.nextInt(m.pauseMaxMs - m.pauseMinMs)) *
                          pauseFactor)
                      .round(),
            );
        // 3단계는 멈출 때 가끔 점프나 빙글.
        if (m.tricks && _random.nextDouble() < 0.3) {
          _random.nextBool() ? _jump.forward(from: 0) : _spin.forward(from: 0);
        }
      } else {
        final dir = px / px.distance;
        _pos += Offset(
          dir.dx * step / _area.width,
          dir.dy * step / _area.height,
        );
        _walkClockMs += dtMs;
      }
      setState(() {});
    } else if (elapsed >= _pauseUntil && !_jump.isAnimating) {
      // 상태·성격에 따른 모션 (PRD 3.18)
      final next = _pickMove();
      if (next != null) {
        // 졸리면 전용 자리가 방에 있을 때 그 위로 가서 잔다 (PRD 3.27).
        final bed = widget.props
            .where((p) => p.id == widget.bedPropId)
            .firstOrNull;
        if (next.$2 == BehaviorMood.sleepy && bed != null) {
          _goTo(bed, elapsed, toBed: true);
          return;
        }
        _startMove(next.$1, next.$2);
        return;
      }
      final special = BehaviorRules.specialMoves[widget.speciesId];
      // 펫의 생활 시간대에는 가끔 고유 모션 + 반짝임 (PRD 3.26, 분위기만).
      if (special != null &&
          widget.inLifeTime &&
          PropPlayRules.canPlay(widget.expression) &&
          _random.nextDouble() < BehaviorRules.lifeTimeChance) {
        _startMove(special, null);
        final have = PetExpressionRules.available(widget.stage);
        _popOwnEmote(have.contains(Emote.sparkle) ? Emote.sparkle : Emote.note);
        return;
      }
      // 우정 Lv 8부터 계열 고유 모션이 더 자주 나온다 (PRD 3.7).
      if (special != null &&
          widget.friendshipLevel >= BehaviorRules.friendSpecialLevel &&
          PropPlayRules.canPlay(widget.expression) &&
          _random.nextDouble() < BehaviorRules.friendSpecialChance) {
        _startMove(special, null);
        return;
      }
      // 단짝은 가끔 그 자리에서 기쁨 춤을 춘다. 배고프거나 우울하면 안 한다.
      if (widget.bondLevel >= 2 &&
          PropPlayRules.canPlay(widget.expression) &&
          _random.nextDouble() < _bestieDanceChance) {
        _jump.forward(from: 0);
        _spin.forward(from: 0);
        _popOwnEmote(Emote.sparkle);
        _cheer(const Duration(milliseconds: 900));
        _pauseUntil = elapsed + const Duration(milliseconds: 1600);
        return;
      }
      // 테마 방을 다 꾸몄으면 가끔 기뻐서 춤춘다 (PRD 3.30, 수치 효과 없음).
      if (widget.fullThemeRoom &&
          PropPlayRules.canPlay(widget.expression) &&
          _random.nextDouble() < ThemeSetRules.fullRoomChance) {
        _jump.forward(from: 0);
        _spin.forward(from: 0);
        final have = PetExpressionRules.available(widget.stage);
        _popOwnEmote(have.contains(Emote.sparkle) ? Emote.sparkle : Emote.note);
        _cheer(const Duration(milliseconds: 900));
        _pauseUntil = elapsed + const Duration(milliseconds: 1600);
        return;
      }
      // 가끔 소품에 간다. 배고프거나 우울하면 가지 않는다.
      if (_random.nextDouble() < PropPlayRules.chance &&
          PropPlayRules.canPlay(widget.expression)) {
        final spots = [
          for (final p in widget.props)
            if (PropPlayRules.actionFor(p.id) != null) p,
        ];
        if (spots.isNotEmpty) {
          _goTo(spots[_random.nextInt(spots.length)], elapsed);
          return;
        }
      }
      // 수줍은 펫은 방 가장자리 쪽으로 자주 간다.
      final toEdge =
          personality == Personality.shy &&
          _random.nextDouble() < BehaviorRules.shyEdgeChance;
      _target = Offset(
        toEdge
            ? (_random.nextBool()
                  ? _random.nextDouble() * 0.15
                  : 0.85 + _random.nextDouble() * 0.15)
            : (_pos.dx + (_random.nextDouble() * 2 - 1) * m.maxStep).clamp(
                0,
                1,
              ),
        (_pos.dy + (_random.nextDouble() * 2 - 1) * m.maxStep).clamp(0, 1),
      );
      if ((_target - _pos).distance > 0.03) {
        _facingLeft = _target.dx < _pos.dx;
        _walking = true;
        _walkClockMs = 0;
      } else {
        _pauseUntil = elapsed + const Duration(seconds: 1);
      }
    }
  }

  /// 소품으로 걸어가기 시작한다(이미 옆이면 바로 행동).
  void _goTo(PropSpot spot, Duration elapsed, {bool toBed = false}) {
    final action = PropPlayRules.actionFor(spot.id);
    if (action == null) return;
    _goingTo = spot;
    _toBed = toBed;
    _target = _standPoint(spot, action);
    if ((_target - _pos).distance > 0.01) {
      _facingLeft = _target.dx < _pos.dx;
      _walking = true;
      _walkClockMs = 0;
    } else {
      _startPlay(elapsed);
    }
    setState(() {});
  }

  // 톡톡 효과 (PRD 3.27): 누를 때·기쁜 순간(할 일 완료 반응·먹이를 다 먹음·축하) 몸 둘레로
  // 입자가 퍼졌다가 사라진다.
  /// 떠 있는 입자: 나온 자리(펫 칸 Stack 기준), 나온 시각, 몇 번째, 퍼지는 방향·거리, 돌기, 크기.
  final _sparks =
      <
        ({
          Offset at,
          Duration born,
          int n,
          Offset drift,
          double spin,
          double scale,
        })
      >[];
  int _sparkCount = 0;
  static const _sparkLife = Duration(milliseconds: 800);

  /// 톡톡 효과 입자. 꾸밈이 없을 때 [fallback]이 있으면 그 입자로 퍼진다(특별 먹이, PRD 3.31).
  Particle? _burstParticle;

  void _burst({Particle? fallback, Particle? only}) {
    final particle = only ?? flairById(widget.trailId)?.particle ?? fallback;
    if (particle == null || _area.isEmpty) return;
    _burstParticle = particle;
    final size = _motion.size;
    final r = _random;
    // 몸 가운데쯤에서 7개가 고르게(조금씩 흔들어) 퍼지고, 위쪽으로 조금 더 간다.
    final center = Offset(
      _pos.dx * _area.width + size / 2,
      _pos.dy * _area.height + _emoteSpace + size * 0.55,
    );
    const count = 7;
    final turn = r.nextDouble() * math.pi * 2;
    for (var k = 0; k < count; k++) {
      final a = turn + k * math.pi * 2 / count + (r.nextDouble() - 0.5) * 0.5;
      final dist = size * (0.5 + r.nextDouble() * 0.25);
      _sparks.add((
        at: center + Offset(math.cos(a), math.sin(a)) * size * 0.22,
        born: _last,
        n: _sparkCount++,
        drift: Offset(
          math.cos(a) * dist,
          math.sin(a) * dist * 0.8 - size * 0.18,
        ),
        spin: (r.nextDouble() - 0.5) * 1.6,
        scale: 0.75 + r.nextDouble() * 0.4,
      ));
    }
    if (_sparks.length > 21) _sparks.removeRange(0, _sparks.length - 21);
    setState(() {});
  }

  /// 소품에 도착했으면 행동을 시작한다. 시작했으면 true.
  bool _startPlay(Duration elapsed) {
    final spot = _goingTo;
    _goingTo = null;
    // 걸어가는 사이 소품을 치웠으면 하지 않는다.
    if (spot == null || !widget.props.any((p) => p.id == spot.id)) {
      return false;
    }
    final own = PropPlayRules.actionFor(spot.id);
    if (own == null) return false;
    // 전용 자리에서는 그 소품 위·속에서 쉰다.
    final action = _toBed && own != PropAction.hide ? PropAction.rest : own;
    _toBed = false;
    _playing = action;
    _playSpot = spot;
    _puffs.clear();
    if (PropPlayRules.motionFor(spot.id) != null) {
      widget.onPropPlay?.call(spot.id);
    }
    _playUntil =
        elapsed +
        Duration(
          milliseconds: PropPlayRules.durationFor(widget.speciesId, action),
        );
    _nextBeat = elapsed + const Duration(milliseconds: 600);
    // 소품 쪽을 본다.
    final propCenter = _propRect(spot).center.dx;
    final petCenter = _pos.dx * _area.width + _motion.size / 2;
    _facingLeft = propCenter < petCenter;
    // 좋아하는 놀이는 하트로 시작한다 (PRD 3.26).
    _popOwnEmote(
      PropPlayRules.isFavorite(widget.speciesId, action)
          ? Emote.heart
          : PropPlayRules.emoteFor(action, widget.stage),
    );
    return true;
  }

  void _tickPlay(Duration elapsed) {
    final action = _playing!;
    if (elapsed >= _playUntil) {
      setState(() {
        _playing = null;
        _playSpot = null;
      });
      _pauseUntil = elapsed + const Duration(milliseconds: 800);
      return;
    }
    if (elapsed < _nextBeat) return;
    switch (action) {
      // 공을 밀듯 콩콩 뛴다.
      case PropAction.push:
        _jump.forward(from: 0);
        _nextBeat = elapsed + const Duration(milliseconds: 900);
      // 쉬는 동안 Zzz를 다시 띄운다.
      case PropAction.rest:
        if (!_emotePop.isAnimating) {
          _popOwnEmote(PropPlayRules.emoteFor(action, widget.stage));
        }
        _nextBeat = elapsed + const Duration(milliseconds: 2400);
      // 따뜻하게 졸며 김이 피어오른다.
      case PropAction.warm:
        if (!_emotePop.isAnimating) {
          _popOwnEmote(PropPlayRules.emoteFor(action, widget.stage));
        }
        _puffs.add((born: elapsed, sway: _random.nextDouble() - 0.5));
        if (_puffs.length > 6) _puffs.removeAt(0);
        _nextBeat = elapsed + const Duration(milliseconds: 700);
      // 올라앉아 가끔 들썩인다.
      case PropAction.climb:
        _jump.forward(from: 0.55);
        _nextBeat = elapsed + const Duration(milliseconds: 1500);
      // 물장구: 콩 뛰며 물방울이 튄다.
      case PropAction.splash:
        _jump.forward(from: 0);
        _burst(only: Particle.droplet);
        _nextBeat = elapsed + const Duration(milliseconds: 800);
      // 빼꼼: 가끔 다시 고개를 갸웃.
      case PropAction.hide:
        if (!_emotePop.isAnimating) {
          _popOwnEmote(PropPlayRules.emoteFor(action, widget.stage));
        }
        _nextBeat = elapsed + const Duration(milliseconds: 2200);
      case PropAction.sniff || PropAction.cozy || PropAction.lookUp:
        _nextBeat = _playUntil;
    }
  }

  void _popOwnEmote(Emote emote) {
    _ownEmote = emote;
    _emotePop.forward(from: 0);
  }

  /// 소품 그림의 화면 위치(영역 안 좌표).
  Rect _propRect(PropSpot spot) {
    final full = Size(
      _area.width + _motion.size,
      _area.height + _motion.size + _emoteSpace,
    );
    final s = widget.propSize;
    final slot = Rect.fromLTWH(
      spot.pos.dx * math.max(1, full.width - s),
      spot.pos.dy * math.max(1, full.height - s),
      s,
      s,
    );
    // 방에 그릴 때처럼 바닥 가운데 기준으로 크기 배율을 적용한다.
    final k = propScale(spot.id);
    return Rect.fromLTRB(
      slot.center.dx - s * k / 2,
      slot.bottom - s * k,
      slot.center.dx + s * k / 2,
      slot.bottom,
    );
  }

  /// 소품에서 행동할 때 펫이 설 자리(위치 비율). 방석은 위에 앉고, 나머지는 옆에 선다.
  Offset _standPoint(PropSpot spot, PropAction action) {
    final size = _motion.size;
    final prop = _propRect(spot);
    // 펫 칸 안에서 발은 맨 아래에서 조금 위(그림자 자리), 칸 위로는 감정 아이콘 자리
    double topForFeet(double feetY) => feetY - size - _emoteSpace + size * 0.04;
    double left;
    double top;
    final onTop = action == PropAction.rest || _toBed;
    if (onTop) {
      left = prop.center.dx - size / 2;
      top = topForFeet(prop.top + prop.height * 0.75);
    } else if (action == PropAction.climb) {
      // 소품 윗면에 올라앉는다.
      left = prop.center.dx - size / 2;
      top = topForFeet(prop.top + prop.height * 0.45);
    } else if (action == PropAction.hide) {
      // 소품 속, 아래가 소품에 가려진 자리. 빼꼼 자세 그림은 낮게 엎드려 있어 조금 위에 둔다.
      final peekArt = petPoseArtSpecies.contains(widget.speciesId);
      left = prop.center.dx - size / 2;
      top = topForFeet(prop.bottom - prop.height * (peekArt ? 0.3 : 0.1));
    } else {
      final leftSide = prop.left - size * 0.8;
      final rightSide = prop.right - size * 0.2;
      final petCenter = _pos.dx * _area.width + size / 2;
      final preferLeft = petCenter < prop.center.dx;
      final fitsLeft = leftSide >= 0;
      final fitsRight = rightSide <= _area.width;
      left = (preferLeft && fitsLeft) || !fitsRight ? leftSide : rightSide;
      top = topForFeet(prop.bottom - prop.height * 0.05);
    }
    // 소품 위·속 자리는 소품이 바닥 맨 위에 있어도 그 위로 올라가게, 펫 칸 높이만큼
    // 영역 위로 나가도 된다 (안 그러면 소품 아래로 밀려 엉뚱한 자리에서 쉰다).
    final onProp =
        onTop || action == PropAction.climb || action == PropAction.hide;
    return Offset(
      _area.width <= 0 ? 0 : (left / _area.width).clamp(0, 1),
      standTopRatio(
        top: top,
        areaHeight: _area.height,
        petBox: size + _emoteSpace,
        onProp: onProp,
      ),
    );
  }

  /// 모션 중 모션 시트 칸. 모션 시트가 없는 계열이면 null(기본 시트 칸으로).
  MoveCell? get _moveCell {
    final move = _move;
    if (move == null || !petMoveArtSpecies.contains(widget.speciesId)) {
      return null;
    }
    return switch (BehaviorRules.faceFor(
      widget.speciesId,
      move,
      _moveCtl.value,
    )) {
      MoveFace.sleep => MoveCell.sleep,
      MoveFace.stretch => MoveCell.stretch,
      MoveFace.air => MoveCell.jump,
      MoveFace.special => MoveCell.special,
      _ => null,
    };
  }

  /// 소품 행동 중 자세 시트 칸 (PRD 3.32). 자세 시트가 없는 계열이거나 쉬기류면 null.
  PoseCell? get _poseCell {
    final play = _playing;
    if (play == null ||
        _walking ||
        _move != null ||
        !petPoseArtSpecies.contains(widget.speciesId)) {
      return null;
    }
    return switch (play) {
      PropAction.sniff => PoseCell.sniff,
      PropAction.push => PoseCell.push,
      PropAction.climb => PoseCell.perch,
      PropAction.hide => PoseCell.peek,
      PropAction.lookUp => PoseCell.lookUp,
      PropAction.splash => PoseCell.splash,
      PropAction.rest || PropAction.cozy || PropAction.warm => null,
    };
  }

  SpriteCell get _cell {
    if (_move case final move?) {
      switch (BehaviorRules.withoutMoveArt(
        BehaviorRules.faceFor(widget.speciesId, move, _moveCtl.value),
      )) {
        case MoveFace.happy:
          return SpriteCell.happy;
        case MoveFace.blink:
          return SpriteCell.blink;
        case MoveFace.walk:
          final ms = _moveCtl.value * BehaviorRules.durationMs(move);
          return (ms ~/ (_motion.stepMs * 0.6)).isEven
              ? SpriteCell.walk1
              : SpriteCell.walk2;
        case MoveFace.neutral:
        case MoveFace.sleep:
        case MoveFace.stretch:
        case MoveFace.air:
        case MoveFace.special:
          return SpriteCell.neutral;
      }
    }
    if (_eating) return SpriteCell.eat;
    if (_cheering) return SpriteCell.happy;
    if (_playing != null && !_walking) {
      return switch (_playing!) {
        PropAction.rest || PropAction.warm => SpriteCell.blink,
        PropAction.push ||
        PropAction.cozy ||
        PropAction.climb ||
        PropAction.splash => SpriteCell.happy,
        PropAction.sniff ||
        PropAction.hide ||
        PropAction.lookUp => SpriteCell.neutral,
      };
    }
    if (_walking) {
      return (_walkClockMs ~/ _motion.stepMs).isEven
          ? SpriteCell.walk1
          : SpriteCell.walk2;
    }
    return switch (widget.expression) {
      PetExpression.hungry => SpriteCell.hungry,
      PetExpression.sad => SpriteCell.sad,
      PetExpression.happy => SpriteCell.happy,
      PetExpression.neutral =>
        _blinking ? SpriteCell.blink : SpriteCell.neutral,
    };
  }

  @override
  Widget build(BuildContext context) {
    final size = _motion.size;
    return LayoutBuilder(
      builder: (context, constraints) {
        // 펫 그림이 영역 밖으로 나가지 않게, 움직일 수 있는 범위는 영역에서 펫 칸
        // (펫 크기, 세로는 위 감정 아이콘 자리 포함)을 뺀 만큼. 그래야 맨 아래에서도
        // 발이 영역 안에 있어 아래 '오늘 할 일' 줄 뒤로 들어가지 않는다.
        _area = Size(
          math.max(0, constraints.maxWidth - size),
          math.max(0, constraints.maxHeight - size - _emoteSpace),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: _pos.dx * _area.width,
              top: _pos.dy * _area.height,
              width: size,
              height: size + _emoteSpace,
              child: GestureDetector(
                onTap: widget.onTap,
                behavior: HitTestBehavior.opaque,
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _jump,
                    _spin,
                    _emotePop,
                    _moveCtl,
                    _eatCtl,
                    _gainCtl,
                  ]),
                  builder: (context, _) => _buildPet(size),
                ),
              ),
            ),
            ..._puffLayer(),
            ..._burstLayer(),
          ],
        );
      },
    );
  }

  /// 따뜻하게 졸기의 김 (PRD 3.32): 소품 위에서 동그란 김이 올라가며 옅어진다.
  List<Widget> _puffLayer() {
    final spot = _playSpot;
    if (spot == null || _puffs.isEmpty) return const [];
    final prop = _propRect(spot);
    final life = _puffLife.inMilliseconds;
    return [
      for (final p in _puffs)
        if ((_last - p.born).inMilliseconds case final age when age < life)
          () {
            final t = age / life;
            final d = 8 + t * 10;
            return Positioned(
              left: prop.center.dx - d / 2 + p.sway * 14 * t,
              top: prop.top + prop.height * 0.2 - t * 36,
              child: IgnorePointer(
                child: Container(
                  width: d,
                  height: d,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55 * (1 - t)),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }(),
    ];
  }

  Widget _buildPet(double size) {
    // 발이 바닥(그림자)에서 떨어지지 않게: 멈춰 있을 때는 아래를 기준으로 몸만 살짝
    // 늘었다 줄고(숨쉬기), 걸을 때는 발걸음마다 아주 조금만 튄다. 점프할 때만 크게 뜬다.
    final t = _last.inMilliseconds / 1000;
    final hop = _walking
        ? -(math.sin(_walkClockMs / _motion.stepMs * math.pi)).abs() * 2
        : 0.0;
    // 모션 중 자세 (PRD 3.18). 모션이 없으면 원래 자세.
    final pose = _move == null
        ? const MovePose()
        : BehaviorRules.pose(_move!, _moveCtl.value);
    // 먹는 동안은 한 입마다 몸을 살짝 눌렀다 편다(오물오물).
    final bite = _biteT;
    final breathe = _eating
        ? (bite >= 0 ? 1 - math.sin(bite * math.pi) * 0.06 : 1.0)
        : _walking || _move != null
        ? 1.0
        : 1 + math.sin(t * math.pi * 1.25) * 0.025;
    final jump =
        math.sin(_jump.value * math.pi) * -size * 0.35 + pose.dy * size;
    // 몸이 뜰수록 그림자가 작아진다.
    final lift = ((hop + jump).abs() / (size * 0.35)).clamp(0.0, 1.0);
    final emoteT = _emotePop.value;
    final emote = _ownEmote ?? widget.emote;
    final showEmote = emote != null && _emotePop.isAnimating;
    // 감정 아이콘은 그 칸 그림의 실제 머리 위에 띄운다 (칸 위쪽 빈자리 때문에 떠 보이지 않게).
    final moveCell = _moveCell;
    final cellIndex = moveCell != null
        ? petSheetCells + moveCell.index
        : _cell.index;
    final anchor = headAnchors[widget.speciesId]?[widget.stage]
        ?.elementAtOrNull(cellIndex);
    final flipped = (_facingLeft != petArtFacesLeft) != pose.flip;
    final headTop = (anchor?.hy ?? 0) * size / 64;
    final headX = anchor == null
        ? 0.0
        : (anchor.hx - 32) * size / 64 * (flipped ? -1 : 1);
    // 소품 행동 자세 (PRD 3.32): 빼꼼은 아래를 가리고, 올려다보기는 고개를 살짝 든다.
    final hiding = _playing == PropAction.hide && !_walking;
    final poseCell = _poseCell;
    // 자세 그림이 있으면 고개를 기울이지 않는다 (그림이 올려다봄).
    final lookTilt =
        _playing == PropAction.lookUp && !_walking && poseCell == null
        ? (flipped ? 0.12 : -0.12)
        : 0.0;
    Widget body = PetSprite(
      speciesId: widget.speciesId,
      stage: widget.stage,
      skinId: widget.skinId,
      cell: _cell,
      moveCell: _moveCell,
      poseCell: poseCell,
      size: size,
    );
    if (hiding) {
      // 빼꼼 자세 그림은 머리·앞발이 칸 아래쪽에 있어 덜 자른다.
      body = ClipRect(
        clipper: _TopPart(poseCell == PoseCell.peek ? 0.82 : 0.6),
        child: body,
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // 바닥 그림자 (빼꼼 숨으면 소품 속이라 없음)
        if (!hiding)
          Positioned(
            bottom: 0,
            left: (size - size * 0.6 * (1 - lift * 0.4)) / 2 + pose.dx * size,
            child: Container(
              width: size * 0.6 * (1 - lift * 0.4),
              height: size * 0.12 * (1 - lift * 0.4),
              decoration: BoxDecoration(
                // 방 그림 위 그림자라 테마와 상관없이 진한 갈색
                color: AppPalette.light.ink.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        // 시트의 발은 칸 바닥에 맞춰져 있다. 발이 그림자 가운데쯤 오도록 놓는다.
        Positioned(
          bottom: size * 0.04,
          child: Transform.translate(
            offset: Offset(pose.dx * size, hop + jump),
            child: Transform.scale(
              scaleX: (2 - breathe) * pose.scaleX,
              scaleY: breathe * pose.scaleY,
              alignment: Alignment.bottomCenter,
              child: Transform.rotate(
                angle: _spin.value * 2 * math.pi + pose.angle + lookTilt,
                child: Transform.flip(
                  // 그림이 보는 방향과 가는 방향이 다를 때만 뒤집는다.
                  flipX: flipped,
                  child: body,
                ),
              ),
            ),
          ),
        ),
        ..._feedLayer(size, flipped),
        ..._auraLayer(size),
        if (showEmote)
          Positioned(
            // 펫 칸 바닥(size * 0.04) + 머리 윗면까지, 뛰면 같이 올라간다.
            bottom: size * 0.04 + size - headTop - (hop + jump),
            child: Transform.translate(
              offset: Offset(pose.dx * size + headX, 0),
              child: Opacity(
                opacity: emoteT < 0.8 ? 1 : (1 - emoteT) / 0.2,
                child: Transform.scale(
                  scale: emoteT < 0.15 ? emoteT / 0.15 : 1,
                  alignment: Alignment.bottomCenter,
                  child: ThoughtBubble(
                    emote,
                    style:
                        flairById(widget.bubbleId)?.bubbleStyle ??
                        BubbleStyle.round,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// 톡톡 효과 입자: 톡 커지며 퍼지고, 절반쯤부터 옅어지며 작아진다. 펫보다 앞에 그린다.
  List<Widget> _burstLayer() {
    final particle = _burstParticle;
    if (particle == null || _sparks.isEmpty) return const [];
    const base = 18.0;
    final life = _sparkLife.inMilliseconds;
    return [
      for (final sp in _sparks)
        if ((_last - sp.born).inMilliseconds case final age when age < life)
          () {
            final t = age / life;
            // 처음엔 빨리, 끝에선 천천히 멈추듯
            final ease = Curves.easeOutCubic.transform(t);
            final pop = t < 0.15 ? Curves.easeOutBack.transform(t / 0.15) : 1.0;
            final s =
                base * sp.scale * pop * (1 - (t - 0.45).clamp(0, 1) * 0.6);
            return Positioned(
              left: sp.at.dx + sp.drift.dx * ease - s / 2,
              top: sp.at.dy + sp.drift.dy * ease - s / 2,
              child: IgnorePointer(
                child: Opacity(
                  opacity: (1 - (t - 0.45) / 0.55).clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: sp.spin * t,
                    child: ParticleIcon(
                      particle,
                      size: s,
                      speciesId: widget.speciesId,
                      index: sp.n,
                    ),
                  ),
                ),
              ),
            );
          }(),
    ];
  }

  /// 주변 반짝임: 몸 바깥 둘레를 천천히 도는 입자 네 개(위아래로 살랑, 깜빡).
  List<Widget> _auraLayer(double size) {
    final particle = flairById(widget.auraId)?.particle;
    if (particle == null) return const [];
    final t = _last.inMilliseconds / 1000;
    final s = size * 0.22;
    return [
      for (var k = 0; k < 4; k++)
        () {
          final a = t * 0.5 + k * math.pi / 2;
          final dx = math.cos(a) * size * 0.55;
          final dy = math.sin(a) * size * 0.22;
          final blink = 0.55 + 0.45 * math.sin(t * 2.2 + k * 1.7);
          return Positioned(
            // 몸 가운데(바닥에서 0.45) 둘레의 납작한 타원
            bottom: size * 0.45 + dy - s / 2,
            child: Transform.translate(
              offset: Offset(dx, math.sin(t * 1.6 + k) * 3),
              child: IgnorePointer(
                child: Opacity(
                  opacity: blink.clamp(0.0, 1.0),
                  child: ParticleIcon(
                    particle,
                    size: s,
                    speciesId: widget.speciesId,
                  ),
                ),
              ),
            ),
          );
        }(),
    ];
  }

  /// 먹는 모습: 펫 앞(보는 쪽) 바닥의 먹이, 한 입마다 튀는 부스러기, 다 먹은 뒤 떠오르는 수치.
  List<Widget> _feedLayer(double size, bool flipped) {
    final show = _feedShow;
    if (show == null) return const [];
    // 그림은 기본으로 왼쪽을 본다. 뒤집혔으면 오른쪽 앞.
    final facesLeft = petArtFacesLeft != flipped;
    final foodSize = size * 0.46;
    final dx = (facesLeft ? -1 : 1) * size * 0.38;
    final left = _foodLeft;
    final bite = _biteT;
    final crumb = AppPalette.light.ink.withValues(alpha: 0.55);
    final widgets = <Widget>[
      if (left > 0)
        Positioned(
          bottom: 0,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: SizedBox.square(
              dimension: foodSize,
              child: Transform.scale(
                scale: left,
                alignment: Alignment.bottomCenter,
                child: show.food,
              ),
            ),
          ),
        ),
      if (bite >= 0)
        for (var k = 0; k < 3; k++)
          Positioned(
            bottom: foodSize * 0.5 + math.sin(bite * math.pi) * 10,
            child: Transform.translate(
              offset: Offset(dx + (k - 1) * (6 + bite * 10), 0),
              child: Opacity(
                opacity: 1 - bite,
                child: Container(width: 3, height: 3, color: crumb),
              ),
            ),
          ),
    ];
    final g = _gainCtl.value;
    if (_gainCtl.isAnimating && (show.hunger > 0 || show.affection > 0)) {
      widgets.add(
        // 머리 위 감정 풍선과 겹치지 않게 먹이가 있던 자리에서 떠오른다.
        Positioned(
          bottom: foodSize * 0.6 + g * 30,
          child: Transform.translate(
            offset: Offset(dx * 1.3, 0),
            child: Opacity(
              opacity: g < 0.7 ? 1 : (1 - g) / 0.3,
              child: _GainChip(hunger: show.hunger, affection: show.affection),
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}

/// 먹은 뒤 떠오르는 '배고픔 +N · 애정도 +N' (방 그림 위라 테마와 상관없이 밝은 색).
class _GainChip extends StatelessWidget {
  const _GainChip({required this.hunger, required this.affection});

  final int hunger;
  final int affection;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.light;
    final style = TextStyle(
      fontFamily: 'Jua',
      fontSize: 14,
      color: palette.ink,
      height: 1,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: palette.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          if (hunger > 0) ...[
            Icon(Icons.restaurant, size: 13, color: palette.hunger),
            Text('+$hunger', style: style),
          ],
          if (hunger > 0 && affection > 0) const SizedBox(width: 4),
          if (affection > 0) ...[
            Icon(Icons.favorite, size: 13, color: palette.affection),
            Text('+$affection', style: style),
          ],
        ],
      ),
    );
  }
}

/// 위쪽 [fraction]만 보이게 자른다(빼꼼 숨기, PRD 3.32).
class _TopPart extends CustomClipper<Rect> {
  const _TopPart(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    -size.width,
    -size.height,
    size.width * 3,
    size.height * (1 + fraction),
  );

  @override
  bool shouldReclip(_TopPart old) => old.fraction != fraction;
}

/// 소품 행동 자리의 세로 위치 비율. 보통은 영역 안(0~1)이고, 소품 위·속 자리([onProp])는
/// 소품이 바닥 맨 위에 있어도 그 위에 서도록 펫 칸 높이([petBox])만큼 위로 나갈 수 있다.
@visibleForTesting
double standTopRatio({
  required double top,
  required double areaHeight,
  required double petBox,
  required bool onProp,
}) {
  if (areaHeight <= 0) return 0;
  final minTop = onProp ? -petBox / areaHeight : 0.0;
  return (top / areaHeight).clamp(minTop, 1.0);
}
