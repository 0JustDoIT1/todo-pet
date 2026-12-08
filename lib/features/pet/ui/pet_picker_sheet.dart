import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/decor.dart';
import '../domain/pet_rules.dart';
import '../domain/species.dart';
import 'pet_sprite.dart';

/// 펫 고르기 결과.
typedef PetChoice = ({String speciesId, String name});

/// 펫 고르기를 시트로 띄운다 (홈에서 펫이 없을 때, 입양).
/// [excludeSpecies]에 있는 종은 고를 수 없다 (이미 함께하는 펫).
/// [initialSpecies]를 주면 그 펫을 고른 상태로 연다 (상점 자세히 보기에서 입양).
Future<PetChoice?> showPetPicker(
  BuildContext context, {
  Set<String> excludeSpecies = const {},
  String? initialSpecies,
}) => showModalBottomSheet<PetChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(
      left: 20,
      right: 20,
      top: 16,
      // 키보드가 없을 때는 제스처 바 높이만큼 띄운다
      bottom:
          math.max(
            MediaQuery.viewInsetsOf(context).bottom,
            MediaQuery.viewPaddingOf(context).bottom,
          ) +
          16,
    ),
    child: PetPickerForm(
      exclude: excludeSpecies,
      initialSpecies: initialSpecies,
      onDone: (choice) => Navigator.pop(context, choice),
    ),
  ),
);

/// 시작 계열 선택 + 이름짓기 (PRD F4·F6, 3.3). 시트와 온보딩이 같이 쓴다.
/// 1단계 모습만 보여주고(다 자란 모습은 상점 자세히 보기에서 실루엣으로),
/// 고르면 기본 이름을 이름 칸에 채운다.
class PetPickerForm extends StatefulWidget {
  const PetPickerForm({
    super.key,
    required this.onDone,
    this.exclude = const {},
    this.initialSpecies,
    this.buttonLabel = '함께하기',
    this.fillHeight = false,
  });

  final ValueChanged<PetChoice> onDone;
  final Set<String> exclude;
  final String? initialSpecies;
  final String buttonLabel;

  /// 온보딩 화면처럼 높이를 채울 때: 제목을 가운데에 크게, 버튼은 맨 아래.
  final bool fillHeight;

  @override
  State<PetPickerForm> createState() => _PetPickerFormState();
}

class _PetPickerFormState extends State<PetPickerForm> {
  final _name = TextEditingController();
  String? _speciesId;

  /// 칸마다 문제(빨간 테두리 + 칸 밑 문구).
  String? _speciesError;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final initial = speciesById(widget.initialSpecies ?? '');
    if (initial != null && !widget.exclude.contains(initial.id)) {
      _speciesId = initial.id;
      _name.text = initial.defaultName;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// 계열을 고르면 기본 이름을 채운다. 사용자가 직접 쓴 이름은 덮어쓰지 않는다.
  void _select(PetSpecies s) {
    final current = _name.text.trim();
    final isDefault =
        current.isEmpty || allSpecies.any((x) => x.defaultName == current);
    setState(() {
      _speciesId = s.id;
      _speciesError = null;
      if (isDefault) {
        _name.text = s.defaultName;
        _nameError = null;
      }
    });
  }

  /// 고를 수 있는 펫: 시작 계열, 상점에서 새 펫을 입양할 때는 그 펫도.
  List<PetSpecies> get _choices {
    final initial = speciesById(widget.initialSpecies ?? '');
    return [
      ...starterSpecies,
      if (initial != null && initial.shopOnly) initial,
    ];
  }

  void _done() {
    String? name;
    String? nameError;
    try {
      name = PetRules.validateName(_name.text);
    } on AppException catch (e) {
      nameError = e.message;
    }
    setState(() {
      _speciesError = _speciesId == null ? '함께할 펫을 골라 주세요.' : null;
      _nameError = nameError;
    });
    if (_speciesId == null || name == null) return;
    widget.onDone((speciesId: _speciesId!, name: name));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final full = widget.fillHeight;
    return Column(
      mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (full) const SizedBox(height: 32),
        if (full)
          Text(
            '함께할 펫을 골라 주세요',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          )
        else
          const Align(
            alignment: Alignment.centerLeft,
            child: SheetTitle('함께할 펫을 골라 주세요'),
          ),
        const SizedBox(height: 6),
        Text(
          '마음에 드는 친구를 선택해 주세요',
          textAlign: full ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: context.palette.inkSoft,
          ),
        ),
        SizedBox(height: full ? 28 : 16),
        Row(
          spacing: 10,
          children: [
            for (final s in _choices)
              Expanded(
                child: _PetCard(
                  species: s,
                  selected: _speciesId == s.id,
                  error: _speciesError != null,
                  enabled: !widget.exclude.contains(s.id),
                  onTap: () => _select(s),
                ),
              ),
          ],
        ),
        if (_speciesError != null) ...[
          const SizedBox(height: 8),
          Text(
            _speciesError!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        SizedBox(height: full ? 28 : 16),
        Text('펫 이름', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _name,
          maxLength: PetRules.nameMaxLength,
          decoration: InputDecoration(
            hintText: '이름을 입력해 주세요',
            errorText: _nameError,
          ),
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
          onSubmitted: (_) => _done(),
        ),
        if (full) const Spacer() else const SizedBox(height: 8),
        const SizedBox(height: 16),
        SizedBox(
          height: full ? 56 : 48,
          child: FilledButton(
            onPressed: _done,
            child: Text(widget.buttonLabel),
          ),
        ),
      ],
    );
  }
}

/// 펫 카드: 1단계 모습과 기본 이름. 고르면 분홍 테두리·바탕, 오류면 빨간 테두리.
class _PetCard extends StatelessWidget {
  const _PetCard({
    required this.species,
    required this.selected,
    required this.error,
    required this.enabled,
    required this.onTap,
  });

  final PetSpecies species;
  final bool selected;
  final bool error;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final border = error
        ? theme.colorScheme.error
        : selected
        ? context.palette.pink
        : context.palette.line;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: selected ? context.palette.pinkSoft : context.palette.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: border, width: selected || error ? 2.5 : 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              spacing: 10,
              children: [
                PetSprite(speciesId: species.id, stage: 1, size: 72),
                Text(species.defaultName, style: theme.textTheme.titleMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
