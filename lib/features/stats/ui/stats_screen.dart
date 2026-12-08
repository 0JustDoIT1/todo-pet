import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../../../core/ui/pill_tab_bar.dart';
import '../../pet/domain/pet_expression_rules.dart';
import '../../pet/ui/pet_providers.dart';
import '../../pet/ui/pet_sprite.dart';
import '../../todo/domain/categories.dart';
import '../data/stats_service.dart';
import '../domain/stats_rules.dart';

/// 통계 (PRD 3.10): 이번 주·이번 달 습관 달성률, 원타임·체크리스트 완료 수,
/// 카테고리별 비중, 이번 주 획득 포인트, 펫 한마디. 홈 맨 위 줄에서 들어온다.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Stack(
      children: [
        const Scaffold(
          appBar: _StatsAppBar(),
          body: TabBarView(
            children: [
              _StatsBody(period: StatsPeriod.week),
              _StatsBody(period: StatsPeriod.month),
            ],
          ),
        ),
        // 오른쪽 위 마스킹 테이프 장식 (누름은 통과)
        Positioned(
          right: -22,
          top: MediaQuery.paddingOf(context).top + 30,
          child: IgnorePointer(
            child: WashiTape(
              width: 100,
              angle: 0.75,
              color: context.palette.pink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// 제목 아래 점선 + 이번 주·이번 달 탭.
class _StatsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _StatsAppBar();

  static const _tabs = PillTabBar(labels: ['이번 주', '이번 달']);

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + 10 + _tabs.preferredSize.height);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('통계'),
    bottom: PreferredSize(
      preferredSize: Size.fromHeight(10 + _tabs.preferredSize.height),
      child: const Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 9),
            child: DashedLine(),
          ),
          _tabs,
        ],
      ),
    ),
  );
}

class _StatsBody extends ConsumerWidget {
  const _StatsBody({required this.period});

  final StatsPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(statsProvider(period))
      .when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('통계를 불러오지 못했어요: $e')),
        data: (s) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _PetComment(summary: s),
            const SizedBox(height: 12),
            _HabitCard(summary: s),
            const SizedBox(height: 12),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: _Tile(
                    icon: Icons.assignment_turned_in_outlined,
                    label: '한 번 할 일',
                    value: '${s.oneTimeDone}개',
                    accent: context.palette.pinkSoft,
                  ),
                ),
                Expanded(
                  child: _Tile(
                    icon: Icons.checklist_rounded,
                    label: '체크리스트',
                    value: '${s.checklistDone}개',
                    accent: context.palette.sageSoft,
                  ),
                ),
                Expanded(
                  child: _Tile(
                    icon: Icons.pets,
                    coin: true,
                    label: '이번 주 포인트',
                    value: '${s.weekPoints >= 0 ? '+' : ''}${s.weekPoints}P',
                    accent: context.palette.pinkSoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _CategoryCard(summary: s),
          ],
        ),
      );
}

/// 카드 공통 모양.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
    decoration: BoxDecoration(
      color: context.palette.paper,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.palette.line, width: 1.5),
      boxShadow: [
        BoxShadow(
          color: context.palette.line.withValues(alpha: 0.6),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );
}

/// 카드 제목: 연두 동그라미 아이콘 + 연한 띠 위 제목.
class _ChipTitle extends StatelessWidget {
  const _ChipTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.sageSoft,
          ),
          child: Icon(icon, size: 20, color: palette.sage),
        ),
        Container(
          margin: const EdgeInsets.only(left: 6),
          padding: const EdgeInsets.fromLTRB(6, 3, 12, 3),
          decoration: BoxDecoration(
            color: palette.sageSoft.withValues(alpha: 0.6),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(99),
            ),
          ),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      ],
    );
  }
}

/// 빈 칸 안내: 그림 + 양옆 반짝 표시 + 문구.
class _EmptyArt extends StatelessWidget {
  const _EmptyArt({required this.art, required this.text});

  final Widget art;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      spacing: 8,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Transform.flip(flipX: true, child: const SparkMarks()),
            art,
            const SparkMarks(),
          ],
        ),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: context.palette.inkSoft),
        ),
      ],
    ),
  );
}

/// 펫 한마디: 점선 상자, 활성 펫 그림 + 이번 주 달성률 구간 문구 + 하트.
class _PetComment extends ConsumerWidget {
  const _PetComment({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(activePetProvider).value;
    final weekRate = summary.weekHabitRate;
    return DashedBox(
      child: Row(
        spacing: 10,
        children: [
          if (pet != null)
            PetSprite(
              speciesId: pet.pet.speciesId,
              stage: pet.pet.stage,
              skinId: pet.pet.skinId,
              size: 56,
              cell: switch (weekRate) {
                null => SpriteCell.neutral,
                >= 50 => SpriteCell.happy,
                _ => SpriteCell.sad,
              },
            ),
          Expanded(
            child: Text(
              summary.petComment,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Icon(Icons.favorite_border, size: 20, color: context.palette.pink),
        ],
      ),
    );
  }
}

/// 습관 달성률: 큰 숫자 + 날짜(주)·주(달)별 막대. 기록이 없으면 펫 그림 안내.
class _HabitCard extends ConsumerWidget {
  const _HabitCard({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final rate = summary.habitRate;
    final pet = ref.watch(activePetProvider).value;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _ChipTitle(icon: Icons.bar_chart_rounded, title: '습관 달성률'),
          const SizedBox(height: 8),
          if (rate == null)
            Center(
              child: _EmptyArt(
                art: pet == null
                    ? const EmoteIcon(Emote.question, size: 64)
                    : PetSprite(
                        speciesId: pet.pet.speciesId,
                        stage: pet.pet.stage,
                        skinId: pet.pet.skinId,
                        cell: SpriteCell.happy,
                        size: 96,
                      ),
                text: '아직 습관 기록이 없어요',
              ),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 8,
              children: [
                Text(
                  '$rate%',
                  style: text.displaySmall?.copyWith(
                    color: context.palette.ink,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '완료 ÷ (완료 + 결석)',
                    style: text.bodySmall?.copyWith(
                      color: context.palette.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          RateBars(
            key: ValueKey(summary.period),
            labels: [
              for (var i = 0; i < summary.buckets.length; i++)
                summary.period == StatsPeriod.week
                    ? const ['월', '화', '수', '목', '금', '토', '일'][i]
                    : '${i + 1}주',
            ],
            rates: summary.bucketRates,
            compact: rate == null,
          ),
        ],
      ),
    );
  }
}

/// 달성률 막대(0~100%, 한 가지 색). 기록이 없는 칸은 바닥선만.
/// 숫자는 고른 막대 하나에만 보여준다(누르면 바뀜). 처음엔 기록이 있는 마지막 칸.
class RateBars extends StatefulWidget {
  const RateBars({
    super.key,
    required this.labels,
    required this.rates,
    this.compact = false,
  });

  final List<String> labels;
  final List<int?> rates;

  /// 기록이 하나도 없을 때: 막대 자리 없이 바닥선과 이름만.
  final bool compact;

  @override
  State<RateBars> createState() => _RateBarsState();
}

class _RateBarsState extends State<RateBars> {
  late int? _selected = _lastWithData();

  int? _lastWithData() {
    for (var i = widget.rates.length - 1; i >= 0; i--) {
      if (widget.rates[i] != null) return i;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final plotHeight = widget.compact ? 0.0 : 110.0;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(
          height: widget.compact ? 0 : plotHeight + 22,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < widget.rates.length; i++)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _selected = i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // 고른 막대 위에만 값
                        SizedBox(
                          height: 22,
                          child: i == _selected
                              ? Text(
                                  widget.rates[i] == null
                                      ? '기록 없음'
                                      : '${widget.rates[i]}%',
                                  style: text.labelMedium?.copyWith(
                                    color: context.palette.ink,
                                  ),
                                )
                              : null,
                        ),
                        Container(
                          width: 18,
                          height: widget.rates[i] == null
                              ? 0
                              : (plotHeight * widget.rates[i]! / 100).clamp(
                                  4.0,
                                  plotHeight,
                                ),
                          decoration: BoxDecoration(
                            color: context.palette.pink.withValues(
                              alpha: i == _selected ? 1 : 0.55,
                            ),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        // 바닥선
        Container(height: 1.5, color: context.palette.line),
        const SizedBox(height: 4),
        Row(
          children: [
            for (var i = 0; i < widget.labels.length; i++)
              Expanded(
                child: Text(
                  widget.labels[i],
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(
                    color: i == _selected
                        ? context.palette.ink
                        : context.palette.inkSoft,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// 숫자 하나짜리 작은 칸: 왼쪽 아이콘, 오른쪽 숫자·이름, 오른쪽 아래 모서리 색 장식.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    this.coin = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  /// 동전 모양 아이콘 (포인트)
  final bool coin;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.line, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -14,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 6, 12),
            child: Row(
              spacing: 6,
              children: [
                coin
                    ? Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.coin,
                          border: Border.all(
                            color: palette.ink.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Icon(icon, size: 16, color: Colors.white),
                      )
                    : Icon(icon, size: 26, color: palette.sage),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(value, style: text.titleLarge),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          style: text.labelSmall?.copyWith(
                            color: palette.inkSoft,
                          ),
                          maxLines: 1,
                        ),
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

/// 카테고리별 완료 수 비중: 가로 막대(한 가지 색), 많은 순.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final list = summary.categories;
    // 이름·숫자 칸은 글씨 크기 설정에 맞춰 넓힌다(고정 폭이면 '카테고리 없음'이 잘림)
    final scaler = MediaQuery.textScalerOf(context);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          const _ChipTitle(icon: Icons.sell_outlined, title: '카테고리별 완료'),
          if (list.isEmpty)
            Center(
              child: _EmptyArt(
                art: Icon(
                  Icons.assignment_outlined,
                  size: 64,
                  color: context.palette.sage,
                ),
                text: '아직 완료한 할 일이 없어요',
              ),
            )
          else
            for (final c in list)
              Row(
                spacing: 10,
                children: [
                  SizedBox(
                    width: scaler.scale(84),
                    child: Text(
                      categoryById(c.categoryId)?.name ?? '카테고리 없음',
                      style: text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Stack(
                        children: [
                          Container(height: 10, color: context.palette.cream),
                          FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: c.percent / 100,
                            child: Container(
                              height: 10,
                              color: context.palette.pink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: scaler.scale(76),
                    child: Text(
                      '${c.count}개 · ${c.percent}%',
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      softWrap: false,
                      style: text.labelSmall?.copyWith(
                        color: context.palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
