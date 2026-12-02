import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/ui/app_theme.dart';
import '../domain/pet_expression_rules.dart';
import '../domain/pet_rules.dart';
import 'pet_sprite.dart';

/// 홈 방 바닥을 돌아다니는 펫 (PRD 3.5). 부모가 정한 영역(바닥) 안에서 움직인다.
/// - 임의 지점으로 천천히 걸어가고 멈추기를 반복한다. 걸을 때 걷기 두 칸을 번갈아 보여주고
///   가는 방향에 따라 좌우 반전한다. 단계가 오를수록 크고 빠르다.
/// - [jumpSignal]이 바뀌면(탭·먹이) 그 자리에서 기쁨 칸 + 점프.
/// - [emoteSignal]이 바뀌면 머리 위에 [emote]를 잠깐 띄운다.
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
  });

  final String speciesId;
  final int stage;
  final PetExpression expression;
  final VoidCallback onTap;
  final int jumpSignal;
  final Emote? emote;
  final int emoteSignal;

  @override
  State<PetRoamer> createState() => _PetRoamerState();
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
  late final Timer _blinkTimer;

  /// 영역 안 위치 (0~1 비율). 펫 그림의 왼쪽 위 기준.
  Offset _pos = const Offset(0.45, 0.4);
  Offset _target = const Offset(0.45, 0.4);
  bool _walking = false;
  bool _facingLeft = false;
  Duration _last = Duration.zero;
  Duration _pauseUntil = const Duration(seconds: 1);
  double _walkClockMs = 0;
  bool _blinking = false;
  bool _cheering = false;
  Timer? _cheerTimer;
  Size _area = Size.zero;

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
    if (old.jumpSignal != widget.jumpSignal) {
      _walking = false;
      _pauseUntil = _last + const Duration(milliseconds: 1500);
      _jump.forward(from: 0);
      _cheerTimer?.cancel();
      setState(() => _cheering = true);
      _cheerTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted) setState(() => _cheering = false);
      });
    }
    if (old.emoteSignal != widget.emoteSignal && widget.emote != null) {
      // 걷는 중에 Zzz는 어색해서 띄우지 않는다.
      if (!(widget.emote == Emote.sleep && _walking)) {
        _emotePop.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _jump.dispose();
    _spin.dispose();
    _emotePop.dispose();
    _blinkTimer.cancel();
    _cheerTimer?.cancel();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final dtMs = (elapsed - _last).inMicroseconds / 1000;
    _last = elapsed;
    if (_area.isEmpty) return;
    final m = _motion;

    if (!m.roams) {
      // 배고프면 그 자리에 멈춰서 기다린다(먹이를 주면 다시 돌아다닌다).
      if (_walking) setState(() => _walking = false);
    } else if (_walking) {
      // 영역 너비 기준 속도로 목표까지 걷는다(세로도 같은 실제 속도).
      final delta = _target - _pos;
      final px = Offset(delta.dx * _area.width, delta.dy * _area.height);
      final step = m.speed * _area.width * dtMs / 1000;
      if (px.distance <= step) {
        _pos = _target;
        _walking = false;
        _pauseUntil =
            elapsed +
            Duration(
              milliseconds:
                  m.pauseMinMs + _random.nextInt(m.pauseMaxMs - m.pauseMinMs),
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
      _target = Offset(
        (_pos.dx + (_random.nextDouble() * 2 - 1) * m.maxStep).clamp(0, 1),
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

  SpriteCell get _cell {
    if (_cheering) return SpriteCell.happy;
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
        // 펫 그림이 영역 밖으로 나가지 않게, 움직일 수 있는 범위는 영역에서 펫 크기를 뺀 만큼.
        _area = Size(
          math.max(0, constraints.maxWidth - size),
          math.max(0, constraints.maxHeight - size),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: _pos.dx * _area.width,
              top: _pos.dy * _area.height,
              width: size,
              height: size + 44,
              child: GestureDetector(
                onTap: widget.onTap,
                behavior: HitTestBehavior.opaque,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_jump, _spin, _emotePop]),
                  builder: (context, _) => _buildPet(size),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPet(double size) {
    // 발이 바닥(그림자)에서 떨어지지 않게: 멈춰 있을 때는 아래를 기준으로 몸만 살짝
    // 늘었다 줄고(숨쉬기), 걸을 때는 발걸음마다 아주 조금만 튄다. 점프할 때만 크게 뜬다.
    final t = _last.inMilliseconds / 1000;
    final hop = _walking
        ? -(math.sin(_walkClockMs / _motion.stepMs * math.pi)).abs() * 2
        : 0.0;
    final breathe = _walking ? 1.0 : 1 + math.sin(t * math.pi * 1.25) * 0.025;
    final jump = math.sin(_jump.value * math.pi) * -size * 0.35;
    // 몸이 뜰수록 그림자가 작아진다.
    final lift = ((hop + jump).abs() / (size * 0.35)).clamp(0.0, 1.0);
    final emoteT = _emotePop.value;
    final showEmote = widget.emote != null && _emotePop.isAnimating;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // 바닥 그림자
        Positioned(
          bottom: 0,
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
            offset: Offset(0, hop + jump),
            child: Transform.scale(
              scaleX: 2 - breathe,
              scaleY: breathe,
              alignment: Alignment.bottomCenter,
              child: Transform.rotate(
                angle: _spin.value * 2 * math.pi,
                child: Transform.flip(
                  // 그림이 보는 방향과 가는 방향이 다를 때만 뒤집는다.
                  flipX: _facingLeft != petArtFacesLeft,
                  child: PetSprite(
                    speciesId: widget.speciesId,
                    stage: widget.stage,
                    cell: _cell,
                    size: size,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (showEmote)
          Positioned(
            bottom: size + 4 + jump.abs() * 0.5,
            child: Opacity(
              opacity: emoteT < 0.8 ? 1 : (1 - emoteT) / 0.2,
              child: Transform.scale(
                scale: emoteT < 0.15 ? emoteT / 0.15 : 1,
                child: EmoteIcon(widget.emote!),
              ),
            ),
          ),
      ],
    );
  }
}
