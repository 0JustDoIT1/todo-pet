/// 계절·기념일 한정 (PRD 3.28, Phase 5-5). 기기 날짜로 정하고 매년 다시 나온다.
/// 기간은 결정 기록(제품 수치·규칙 '계절 한정')의 초기값.
library;

enum LimitedPeriod {
  spring('봄'),
  summer('여름'),
  autumn('가을'),
  winter('겨울'),
  seollal('설날'),
  chuseok('추석'),
  christmas('크리스마스');

  const LimitedPeriod(this.label);

  final String label;
}

abstract final class LimitedRules {
  /// 설날·추석 앞뒤로 나오는 날 수.
  static const holidayDays = 7;

  /// 설날(음력 1월 1일)의 양력 날짜. 음력 계산 없이 표로 둔다(표 밖의 해에는 설날 묶음이 안 나온다).
  /// 출처: 연도별 설날 날짜 목록(superkts.com). 출처마다 하루씩 다른 해가 있지만 앞뒤 7일 안이라 영향 없다.
  static final Map<int, DateTime> seollal = {
    2026: DateTime(2026, 2, 17),
    2027: DateTime(2027, 2, 7),
    2028: DateTime(2028, 1, 27),
    2029: DateTime(2029, 2, 13),
    2030: DateTime(2030, 2, 3),
    2031: DateTime(2031, 1, 23),
    2032: DateTime(2032, 2, 11),
    2033: DateTime(2033, 1, 31),
    2034: DateTime(2034, 2, 19),
    2035: DateTime(2035, 2, 8),
    2036: DateTime(2036, 1, 28),
  };

  /// 추석(음력 8월 15일)의 양력 날짜. 출처: 추석 위키백과 표·연도별 추석 날짜 목록(서로 같음).
  static final Map<int, DateTime> chuseok = {
    2026: DateTime(2026, 9, 25),
    2027: DateTime(2027, 9, 15),
    2028: DateTime(2028, 10, 3),
    2029: DateTime(2029, 9, 22),
    2030: DateTime(2030, 9, 12),
    2031: DateTime(2031, 10, 1),
    2032: DateTime(2032, 9, 19),
    2033: DateTime(2033, 9, 8),
    2034: DateTime(2034, 9, 27),
    2035: DateTime(2035, 9, 16),
    2036: DateTime(2036, 10, 4),
  };

  /// [now] 날짜에 열려 있는 기간인지.
  static bool isOpen(LimitedPeriod period, DateTime now) {
    final m = now.month;
    return switch (period) {
      LimitedPeriod.spring => m >= 3 && m <= 5,
      LimitedPeriod.summer => m >= 6 && m <= 8,
      LimitedPeriod.autumn => m >= 9 && m <= 11,
      LimitedPeriod.winter => m == 12 || m <= 2,
      LimitedPeriod.christmas => m == 12 && now.day <= 25,
      LimitedPeriod.seollal => _near(seollal[now.year], now),
      LimitedPeriod.chuseok => _near(chuseok[now.year], now),
    };
  }

  /// [now] 날짜에 열려 있는 기간들 (기념일이 계절보다 먼저).
  static List<LimitedPeriod> open(DateTime now) => [
    for (final p in const [
      LimitedPeriod.seollal,
      LimitedPeriod.chuseok,
      LimitedPeriod.christmas,
      LimitedPeriod.spring,
      LimitedPeriod.summer,
      LimitedPeriod.autumn,
      LimitedPeriod.winter,
    ])
      if (isOpen(p, now)) p,
  ];

  static bool _near(DateTime? day, DateTime now) {
    if (day == null) return false;
    // 서머타임이 있는 시간대에서도 하루가 24시간이 되게 UTC 날짜로 센다.
    final today = DateTime.utc(now.year, now.month, now.day);
    final target = DateTime.utc(day.year, day.month, day.day);
    return today.difference(target).inDays.abs() <= holidayDays;
  }
}
