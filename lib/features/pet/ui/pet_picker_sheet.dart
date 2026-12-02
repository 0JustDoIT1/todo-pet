import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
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
      bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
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
  });

  final ValueChanged<PetChoice> onDone;
  final Set<String> exclude;
  final String? initialSpecies;
  final String buttonLabel;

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
        current.isEmpty || starterSpecies.any((x) => x.defaultName == current);
    setState(() {
      _speciesId = s.id;
      _speciesError = null;
      if (isDefault) {
        _name.text = s.defaultName;
        _nameError = null;
      }
    });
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text('함께할 펫을 골라 주세요', style: theme.textTheme.titleLarge),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final s in starterSpecies)
              ChoiceChip(
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    spacing: 4,
                    children: [
                      PetSprite(speciesId: s.id, stage: 1, size: 64),
                      Text(s.defaultName),
                    ],
                  ),
                ),
                showCheckmark: false,
                side: _speciesError == null
                    ? null
                    : BorderSide(color: theme.colorScheme.error, width: 1.5),
                selected: _speciesId == s.id,
                onSelected: widget.exclude.contains(s.id)
                    ? null
                    : (_) => _select(s),
              ),
          ],
        ),
        if (_speciesError != null)
          Text(
            _speciesError!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        TextField(
          controller: _name,
          maxLength: PetRules.nameMaxLength,
          decoration: InputDecoration(labelText: '이름', errorText: _nameError),
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
          onSubmitted: (_) => _done(),
        ),
        FilledButton(onPressed: _done, child: Text(widget.buttonLabel)),
      ],
    );
  }
}
