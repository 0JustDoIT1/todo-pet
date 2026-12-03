import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/app_database.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/text/josa.dart';
import '../../../core/ui/app_theme.dart';
import '../data/pet_service.dart';
import '../../shop/domain/shop_items.dart';
import '../domain/foods.dart';
import '../domain/pet_rules.dart';
import 'pet_providers.dart';
import 'pet_sprite.dart';

/// 보유 펫 목록: 활성 펫 교체·이름 변경 (PRD 3.3, 상점 '펫' 탭).
class OwnedPetsList extends ConsumerWidget {
  const OwnedPetsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pets = ref.watch(ownedPetsProvider).value ?? const <Pet>[];
    final activeId = ref.watch(activePetProvider).value?.pet.id;
    if (pets.isEmpty) return const SizedBox.shrink();
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('함께하는 펫', style: textTheme.titleMedium),
        for (final pet in pets)
          Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            decoration: BoxDecoration(
              color: pet.id == activeId
                  ? context.palette.pinkSoft
                  : context.palette.paper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.palette.line, width: 1.5),
            ),
            child: Row(
              spacing: 8,
              children: [
                PetSprite(speciesId: pet.speciesId, stage: pet.stage, size: 48),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pet.name, style: textTheme.titleMedium),
                      Text(
                        '${pet.stage}단계'
                        '${pet.id == activeId ? ' · 함께하는 중' : ''}',
                        style: textTheme.bodySmall?.copyWith(
                          color: context.palette.inkSoft,
                        ),
                      ),
                      // 알게 된 취향만 보여주고, 아직 모르면 '?' (PRD 3.12)
                      Text(
                        '좋아하는 것 · ${_favoriteFood(pet)} · '
                        '${_favoriteRoom(pet)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: context.palette.inkSoft,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: '이름 바꾸기',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _rename(context, ref, pet),
                ),
                if (pet.id != activeId)
                  FilledButton.tonal(
                    onPressed: () => _switch(context, ref, pet),
                    child: const Text('함께하기'),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// 좋아하는 먹이: 그 펫 단계의 메뉴 이름, 모르면 '?'.
  static String _favoriteFood(Pet pet) {
    final food = pet.favoriteFoodKnown && pet.favoriteFoodId != null
        ? foodById(pet.favoriteFoodId!)
        : null;
    return food?.nameFor(pet.stage) ?? '?';
  }

  /// 좋아하는 방 이름, 모르면 '?'.
  static String _favoriteRoom(Pet pet) {
    final id = pet.favoriteBackgroundId;
    if (!pet.favoriteBackgroundKnown || id == null) return '?';
    return id == defaultBackgroundId ? '기본 방' : shopItemById(id)?.name ?? '?';
  }

  Future<void> _switch(BuildContext context, WidgetRef ref, Pet pet) async {
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final likesRoom = await ref.read(petServiceProvider).setActive(pet.id);
      message = likesRoom
          ? '함께하는 펫: ${pet.name} · ${Josa.topic(pet.name)} 이 방을 정말 좋아해요!'
          : '함께하는 펫: ${pet.name}';
    } on AppException catch (e) {
      message = e.message;
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Pet pet) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: pet.name),
    );
    if (name == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      await ref.read(petServiceProvider).rename(pet.id, name);
      message = '이름을 바꿨어요';
    } on AppException catch (e) {
      message = e.message;
    }
    ref.invalidate(activePetProvider);
    ref.invalidate(ownedPetsProvider);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('이름 바꾸기'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: PetRules.nameMaxLength,
      decoration: const InputDecoration(labelText: '이름'),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('취소'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: const Text('저장'),
      ),
    ],
  );
}
