import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/pill_tab_bar.dart';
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
    child: Scaffold(
      appBar: AppBar(
        title: const Text('통계'),
        bottom: const PillTabBar(labels: ['이번 주', '이번 달']),
      ),
      body: const TabBarView(
        children: [
          _StatsBody(period: StatsPeriod.week),
          _StatsBody(period: StatsPeriod.month),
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
                  child: _Tile(label: '한 번 할일', value: '${s.oneTimeDone}개'),
                ),
                Expanded(
                  child: _Tile(label: '체크리스트', value: '${s.checklistDone}개'),
                ),
                Expanded(
                  child: _Tile(
                    label: '이번 주 포인트',
                    value: '${s.weekPoints >= 0 ? '+' : ''}${s.weekPoints}P',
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
    ),
    child: child,
  );
}

/// 펫 한마디: 활성 펫 그림 + 이번 주 달성률 구간 문구.
class _PetComment extends ConsumerWidget {
  const _PetComment({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pet = ref.watch(activePetProvider).value;
    final weekRate = summary.weekHabitRate;
    return _Card(
      child: Row(
        spacing: 12,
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
        ],
      ),
    );
  }
}

/// 습관 달성률: 큰 숫자 + 날짜(주)·주(달)별 막대.
class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.summary});

  final StatsSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rate = summary.habitRate;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('습관 달성률', style: text.titleSmall),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 8,
            children: [
              Text(
                rate == null ? '-' : '$rate%',
                style: text.displaySmall?.copyWith(color: context.palette.ink),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  rate == null ? '아직 습관 기록이 없어요' : '완료 ÷ (완료 + 결석)',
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
          ),
        ],
      ),
    );
  }
}

/// 달성률 막대(0~100%, 한 가지 색). 기록이 없는 칸은 바닥선만.
/// 숫자는 고른 막대 하나에만 보여준다(누르면 바뀜). 처음엔 기록이 있는 마지막 칸.
class RateBars extends StatefulWidget {
  const RateBars({super.key, required this.labels, required this.rates});

  final List<String> labels;
  final List<int?> rates;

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
    const plotHeight = 110.0;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        SizedBox(
          height: plotHeight + 22,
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

/// 숫자 하나짜리 작은 칸.
class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: context.palette.paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.line, width: 1.5),
      ),
      child: Column(
        children: [
          Text(value, style: text.titleLarge),
          const SizedBox(height: 2),
          Text(
            label,
            style: text.labelSmall?.copyWith(color: context.palette.inkSoft),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
          Text('카테고리별 완료', style: text.titleSmall),
          if (list.isEmpty)
            Text(
              '아직 완료한 할일이 없어요',
              style: text.bodySmall?.copyWith(color: context.palette.inkSoft),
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
