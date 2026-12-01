import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/features/stats/domain/stats_rules.dart';
import 'package:todo_pet/features/todo/domain/todo_enums.dart';

void main() {
  group('기간 (PRD 3.10)', () {
    test('이번 주는 월~일', () {
      expect(StatsRules.week('2026-12-02'), (
        start: '2026-11-30',
        end: '2026-12-06',
      )); // 수요일
      expect(StatsRules.week('2026-11-30'), (
        start: '2026-11-30',
        end: '2026-12-06',
      )); // 월요일
      expect(StatsRules.week('2026-12-06'), (
        start: '2026-11-30',
        end: '2026-12-06',
      )); // 일요일
    });

    test('이번 달은 1일~말일 (윤년 2월 포함)', () {
      expect(StatsRules.month('2026-02-15'), (
        start: '2026-02-01',
        end: '2026-02-28',
      ));
      expect(StatsRules.month('2028-02-10'), (
        start: '2028-02-01',
        end: '2028-02-29',
      ));
      expect(StatsRules.month('2026-12-31'), (
        start: '2026-12-01',
        end: '2026-12-31',
      ));
    });

    test('막대 묶음: 주는 7일, 달은 달 안의 주(월~일)마다', () {
      expect(StatsRules.buckets(StatsPeriod.week, '2026-12-02').length, 7);
      // 2026-12-01은 화요일
      expect(StatsRules.buckets(StatsPeriod.month, '2026-12-15'), [
        (start: '2026-12-01', end: '2026-12-06'),
        (start: '2026-12-07', end: '2026-12-13'),
        (start: '2026-12-14', end: '2026-12-20'),
        (start: '2026-12-21', end: '2026-12-27'),
        (start: '2026-12-28', end: '2026-12-31'),
      ]);
    });
  });

  test('묶음별 달성률: 완료 / (완료 + 결석), 기록 없으면 null', () {
    final buckets = [
      (start: '2026-12-01', end: '2026-12-01'),
      (start: '2026-12-02', end: '2026-12-02'),
    ];
    final rates = StatsRules.bucketRates(buckets, [
      (date: '2026-12-01', status: OccurrenceStatus.completed),
      (date: '2026-12-01', status: OccurrenceStatus.completed),
      (date: '2026-12-01', status: OccurrenceStatus.absent),
    ]);
    expect(rates, [66, null]);
  });

  test('카테고리 비중: 많은 순, 같으면 목록 순서, 없음은 맨 뒤', () {
    final shares = StatsRules.categoryShares(
      ['health', null, 'work', 'health', 'work', null],
      ['work', 'health'],
    );
    expect(shares, [
      (categoryId: 'work', count: 2, percent: 33),
      (categoryId: 'health', count: 2, percent: 33),
      (categoryId: null, count: 2, percent: 33),
    ]);
    expect(StatsRules.categoryShares([], ['work']), isEmpty);
  });

  test('펫 한마디는 이번 주 달성률 구간별', () {
    final top = StatsRules.petComment(80);
    final mid = StatsRules.petComment(50);
    final low = StatsRules.petComment(49);
    final none = StatsRules.petComment(null);
    expect(StatsRules.petComment(100), top);
    expect(StatsRules.petComment(79), mid);
    expect(StatsRules.petComment(0), low);
    expect({top, mid, low, none}.length, 4);
  });
}
