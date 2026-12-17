import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/text/josa.dart';
import '../../../core/ui/app_theme.dart';
import '../data/dex_service.dart';
import '../domain/dex_rules.dart';
import '../domain/life_time_rules.dart';
import '../domain/species.dart';
import 'pet_sprite.dart';

/// 도감 쪽들. 열 때마다 새로 읽는다.
final dexPagesProvider = FutureProvider.autoDispose<List<DexPage>>(
  (ref) => ref.watch(dexServiceProvider).pages(),
);

/// 도감 (PRD 3.26). 계열마다 단계·색상·모션·취향·우정 칸을 채운다.
/// 못 본 칸은 '?', 함께한 적 없는 계열은 실루엣으로 보여 준다.
class DexScreen extends ConsumerWidget {
  const DexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(dexPagesProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('도감')),
      body: pages == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                _Total(percent: DexRules.percent(pages)),
                const SizedBox(height: 12),
                for (final p in pages) ...[
                  _DexCard(page: p),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      spacing: 6,
      children: [
        Text('$percent% 채웠어요', style: Theme.of(context).textTheme.titleMedium),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 10,
            color: palette.pink,
            backgroundColor: palette.line,
          ),
        ),
      ],
    );
  }
}

class _DexCard extends StatelessWidget {
  const _DexCard({required this.page});

  final DexPage page;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final species = speciesById(page.speciesId);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.paper,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.line, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              PetSprite(
                speciesId: page.speciesId,
                stage: page.stages < 1 ? 1 : page.stages,
                size: 64,
                silhouette: !page.adopted,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      page.adopted ? (species?.defaultName ?? '') : '???',
                      style: text.titleMedium,
                    ),
                    Text(
                      '${Josa.object(LifeTimeRules.speciesDefault(page.speciesId).label)} 좋아해요',
                      style: text.bodySmall?.copyWith(color: palette.inkSoft),
                    ),
                  ],
                ),
              ),
              Text('${page.filled} / ${page.total}', style: text.titleSmall),
            ],
          ),
          _Row(
            label: '단계',
            slots: [
              for (var s = 1; s <= DexRules.stageSlots; s++)
                page.stages >= s ? '$s단계' : null,
            ],
          ),
          _Row(
            label: '색상',
            slots: [
              for (var i = 0; i < page.skinCount; i++)
                i < page.skinsOwned ? '색상 ${i + 1}' : null,
            ],
          ),
          _Row(
            label: '모션',
            slots: [
              for (final m in page.moves)
                page.seenMoves.contains(m) ? m.label : null,
            ],
          ),
          _Row(
            label: '취향',
            slots: [
              for (var i = 0; i < DexRules.tasteSlots; i++)
                page.tastes[i] ? const ['먹이', '방', '할 일'][i] : null,
            ],
          ),
          _Row(
            label: '우정',
            slots: [page.bestie ? '단짝' : null, page.lifelong ? '평생 친구' : null],
          ),
        ],
      ),
    );
  }
}

/// 칸 한 줄. null인 칸은 '?'.
class _Row extends StatelessWidget {
  const _Row({required this.label, required this.slots});

  final String label;
  final List<String?> slots;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final small = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(label, style: small?.copyWith(color: palette.inkSoft)),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in slots)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: s == null ? palette.line : palette.butter,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(s ?? '?', style: small),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
