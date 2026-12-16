import 'package:flutter_test/flutter_test.dart';
import 'package:todo_pet/core/text/josa.dart';
import 'package:todo_pet/features/pet/domain/diary_rules.dart';

void main() {
  group('DiaryRules.lines (PRD 3.13)', () {
    test('완료 수와 먹이로 문장을 만든다', () {
      expect(
        DiaryRules.lines(
          const DiaryDayInput(
            date: '2026-12-04',
            completed: 2,
            bestFoodName: '하트 쿠키',
            fedCount: 1,
          ),
        ),
        ['오늘 할 일 2개를 같이 끝냈어!', '맛있는 하트 쿠키를 먹었어!'],
      );
    });

    test('특별한 일이 먼저이고 최대 3문장', () {
      final lines = DiaryRules.lines(
        const DiaryDayInput(
          date: '2026-12-04',
          grewTo: 2,
          foundFoodName: '과일 퓨레',
          foundRoomName: '민트 방',
          completed: 6,
          bestFoodName: '젖병',
          fedCount: 2,
        ),
      );
      expect(lines, [
        '오늘 2단계로 쑥 자랐어!',
        '내가 과일 퓨레를 제일 좋아하는 걸 들켰어!',
        '민트 방에 있으면 기분이 정말 좋아!',
      ]);
    });

    test('출석 스트릭은 3·7·30일에만 쓴다', () {
      String? streakLine(int n) => DiaryRules.lines(
        DiaryDayInput(date: '2026-12-04', attendanceStreak: n),
      ).firstOrNull;
      expect(streakLine(3), '벌써 3일 연속으로 함께 해냈어!');
      expect(streakLine(7), isNotNull);
      expect(streakLine(30), isNotNull);
      expect(streakLine(4), isNull);
    });

    test('많이 끝낸 날·여러 번 먹은 날은 문구가 다르다', () {
      expect(
        DiaryRules.lines(
          const DiaryDayInput(
            date: '2026-12-04',
            completed: 5,
            bestFoodName: '마카롱',
            fedCount: 3,
          ),
        ),
        ['오늘 할 일을 5개나 같이 끝냈어. 정말 대단해!', '맛있는 마카롱을 먹었어. 오늘은 3번이나 먹었어!'],
      );
    });

    test('쓸 것이 없는 날은 빼고 최근 날짜부터', () {
      final days = DiaryRules.days(const [
        DiaryDayInput(date: '2026-12-02', completed: 1),
        DiaryDayInput(date: '2026-12-03'),
        DiaryDayInput(date: '2026-12-04', adopted: true),
      ]);
      expect([for (final d in days) d.date], ['2026-12-04', '2026-12-02']);
    });
  });

  test('날짜 제목: 오늘·어제·그 전·다른 해', () {
    expect(DiaryRules.dateLabel('2026-12-04', '2026-12-04'), '오늘 · 12월 4일 금요일');
    expect(DiaryRules.dateLabel('2026-12-03', '2026-12-04'), '어제 · 12월 3일 목요일');
    expect(DiaryRules.dateLabel('2026-12-01', '2026-12-04'), '12월 1일 화요일');
    expect(
      DiaryRules.dateLabel('2025-12-31', '2026-01-02'),
      '2025년 12월 31일 수요일',
    );
  });

  test('조사: 받침 있으면 을, 없으면 를', () {
    expect(Josa.object('쿠키'), '쿠키를');
    expect(Josa.object('정식'), '정식을');
  });

  test('친한 친구·단짝이 된 날은 성장 다음에 한 줄 (PRD 3.7)', () {
    expect(
      DiaryRules.lines(const DiaryDayInput(date: '2026-12-07', bondTo: 1)),
      ['우리 이제 친한 친구야! 더 많이 놀아 줄게.'],
    );
    expect(
      DiaryRules.lines(
        const DiaryDayInput(date: '2026-12-07', bondTo: 2, completed: 1),
      ),
      ['오늘부터 우린 단짝이야! 언제나 함께할게.', '오늘 할 일 1개를 같이 끝냈어!'],
    );
  });

  test('우정 레벨이 오른 날은 한 줄, Lv 10은 평생 친구 (PRD 3.7)', () {
    expect(
      DiaryRules.lines(
        const DiaryDayInput(date: '2026-12-15', friendLevelTo: 3),
      ),
      ['우정 레벨 3! 날마다 더 가까워지고 있어.'],
    );
    expect(
      DiaryRules.lines(
        const DiaryDayInput(date: '2026-12-15', friendLevelTo: 10),
      ),
      ['우정 레벨 10! 우린 이제 평생 친구야.'],
    );
  });

  test('문장마다 종류가 붙고, 특별한 일이 있는 날만 special (일기 아이콘·도장)', () {
    const input = DiaryDayInput(
      date: '2026-12-04',
      grewTo: 2,
      completed: 2,
      bestFoodName: '기본 사료',
    );
    expect(DiaryRules.entries(input).map((e) => e.kind), [
      DiaryKind.grew,
      DiaryKind.completed,
      DiaryKind.ate,
    ]);
    expect(DiaryRules.days([input]).single.special, isTrue);
    expect(
      DiaryRules.days([
        const DiaryDayInput(date: '2026-12-05', completed: 6),
      ]).single.special,
      isFalse,
    );
  });
}
