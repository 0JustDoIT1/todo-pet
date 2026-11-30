import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../domain/pet_rules.dart';
import '../domain/species.dart';
import 'pet_sprite.dart';

/// 펫 고르기 결과.
typedef PetChoice = ({String speciesId, String name});

/// 펫 고르기를 시트로 띄운다 (홈에서 펫이 없을 때, 입양).
/// [excludeSpecies]에 있는 종은 고를 수 없다 (이미 함께하는 펫).
Future<PetChoice?> showPetPicker(
  BuildContext context, {
  Set<String> excludeSpecies = const {},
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
      onDone: (choice) => Navigator.pop(context, choice),
    ),
  ),
);

/// 시작 계열 선택 + 이름짓기 (PRD F4·F6, 3.3). 시트와 온보딩이 같이 쓴다.
/// 1단계 모습과 3단계 실루엣만 보여주고, 고르면 기본 이름을 이름 칸에 채운다.
class PetPickerForm extends StatefulWidget {
  const PetPickerForm({
    super.key,
    required this.onDone,
    this.exclude = const {},
    this.buttonLabel = '함께하기',
  });

  final ValueChanged<PetChoice> onDone;
  final Set<String> exclude;
  final String buttonLabel;

  @override
  State<PetPickerForm> createState() => _PetPickerFormState();
}

class _PetPickerFormState extends State<PetPickerForm> {
  final _name = TextEditingController();
  String? _speciesId;
  String? _error;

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
      _error = null;
      if (isDefault) _name.text = s.defaultName;
    });
  }

  void _done() {
    if (_speciesId == null) {
      setState(() => _error = '함께할 펫을 골라 주세요.');
      return;
    }
    try {
      final name = PetRules.validateName(_name.text);
      widget.onDone((speciesId: _speciesId!, name: name));
    } on AppException catch (e) {
      setState(() => _error = e.message);
    }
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
                      PetSprite(speciesId: s.id, stage: 1, size: 56),
                      // 다 자란 모습은 실루엣으로만 (PRD 3.3)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 2,
                        children: [
                          PetSprite(
                            speciesId: s.id,
                            stage: 3,
                            size: 28,
                            silhouette: true,
                          ),
                          Text('?', style: theme.textTheme.titleSmall),
                        ],
                      ),
                      Text(s.defaultName),
                    ],
                  ),
                ),
                showCheckmark: false,
                selected: _speciesId == s.id,
                onSelected: widget.exclude.contains(s.id)
                    ? null
                    : (_) => _select(s),
              ),
          ],
        ),
        Text(
          '아래 그림자는 다 자란 모습이에요. 무엇이 될지는 키우면서 알게 돼요.',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        TextField(
          controller: _name,
          maxLength: PetRules.nameMaxLength,
          decoration: const InputDecoration(labelText: '이름'),
          onSubmitted: (_) => _done(),
        ),
        if (_error != null)
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        FilledButton(onPressed: _done, child: Text(widget.buttonLabel)),
      ],
    );
  }
}
