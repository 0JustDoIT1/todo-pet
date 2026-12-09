import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/pet/domain/species.dart';
import 'package:todo_pet/features/pet/ui/paw_print.dart';

/// 일기 카드 발자국 도장: 모든 계열에 자기 발자국이 있고, 10×10 격자 안에 들어간다.
void main() {
  test('모든 계열에 서로 다른 발자국이 있고 격자 안에 들어간다', () {
    final seen = <String>{};
    for (final s in allSpecies) {
      final rows = pawPattern(s.id);
      expect(rows.length, inInclusiveRange(1, 10), reason: s.id);
      for (final r in rows) {
        expect(r.length, rows.first.length, reason: s.id);
        expect(r.length, lessThanOrEqualTo(10), reason: s.id);
        expect(RegExp(r'^[.#]+$').hasMatch(r), isTrue, reason: s.id);
      }
      seen.add(rows.join('/'));
    }
    expect(seen, hasLength(allSpecies.length));
    expect(pawPattern('unknown'), pawPattern('cat'));
  });
}
