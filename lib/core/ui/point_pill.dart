import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// 포인트 잔액 알약 (동전 + "125 P"). [plus]면 끝에 작은 '+'를 붙여 누를 수 있다는 걸 알린다.
/// 잔액이 바뀌면 숫자가 그쪽으로 세어지고 알약이 통통 튄다. 늘 때는 날아온 '+NP'가
/// 닿을 즈음 튄다 (`flying_points.dart`).
class PointPill extends StatefulWidget {
  const PointPill(this.balance, {super.key, this.plus = false});

  final int balance;
  final bool plus;

  /// 지금 화면에 보이는 포인트 알약의 가운데 (숨은 탭·뒤에 깔린 화면은 뺀다). 없으면 null.
  static Offset? visibleCenter() {
    for (final s in _PointPillState._live) {
      if (!s.mounted) continue;
      if (!TickerMode.valuesOf(s.context).enabled) continue;
      if (ModalRoute.of(s.context)?.isCurrent == false) continue;
      final box = s.context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize || !box.attached) continue;
      return box.localToGlobal(box.size.center(Offset.zero));
    }
    return null;
  }

  @override
  State<PointPill> createState() => _PointPillState();
}

class _PointPillState extends State<PointPill>
    with SingleTickerProviderStateMixin {
  static final _live = <_PointPillState>{};

  /// 첫 동전이 칩에 닿는 때쯤 (FlyingPoints 동전 0.62초).
  static const _arrive = Duration(milliseconds: 600);

  late final _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  /// 화면에 보이는 숫자 (늘 때는 날아온 뒤에 세기 시작한다).
  late int _shown = widget.balance;

  @override
  void initState() {
    super.initState();
    _live.add(this);
  }

  @override
  void didUpdateWidget(PointPill old) {
    super.didUpdateWidget(old);
    final next = widget.balance;
    if (next == old.balance) return;
    if (next > old.balance) {
      Future.delayed(_arrive, () {
        if (!mounted || widget.balance != next) return;
        setState(() => _shown = next);
        _bump.forward(from: 0);
      });
    } else {
      setState(() => _shown = next);
      _bump.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _live.remove(this);
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    final pill = Container(
      padding: EdgeInsets.fromLTRB(4, 4, widget.plus ? 4 : 14, 4),
      decoration: BoxDecoration(
        color: context.palette.butter,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: context.palette.ink, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.palette.coin,
              shape: BoxShape.circle,
              border: Border.all(color: context.palette.ink, width: 1.5),
            ),
            child: Text(
              'P',
              style: style?.copyWith(fontSize: 14, color: context.palette.ink),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: _shown.toDouble()),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text('${v.round()} P', style: style),
          ),
          if (widget.plus)
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.palette.pink,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, size: 16, color: Colors.white),
            ),
        ],
      ),
    );
    return AnimatedBuilder(
      animation: _bump,
      builder: (_, child) => Transform.scale(
        scale: 1 + 0.12 * math.sin(_bump.value * math.pi),
        child: child,
      ),
      child: pill,
    );
  }
}
