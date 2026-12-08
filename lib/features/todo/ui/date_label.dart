import '../../../core/date/date_key.dart';

const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

/// 'yyyy-MM-dd' → '11월 25일 (수)'.
String dateLabel(String key) {
  final p = key.split('-').map(int.parse).toList();
  final weekday = DateTime.utc(p[0], p[1], p[2]).weekday;
  return '${p[1]}월 ${p[2]}일 (${_weekdays[weekday - 1]})';
}

/// 반복 요일 비트마스크 → '매일' 또는 '월·수·금'.
String weekdaysLabel(int mask) {
  if (mask == 127) return '매일';
  return [
    for (var i = 0; i < 7; i++)
      if (mask & (1 << i) != 0) _weekdays[i],
  ].join('·');
}

/// 'yyyy-MM-dd'의 요일 번호 (월=0 … 일=6).
int weekdayIndex(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]).weekday - 1;
}

/// 요일 이름 (월=0 … 일=6).
String weekdayName(int index) => _weekdays[index];

/// 날짜 선택 창 결과를 DB 형식으로.
String keyFromDate(DateTime date) => dateKey(date);

/// 하루 중 몇 분째 → '오전 7:05'·'오후 3:00' (자정은 '오전 12:00', 정오는 '오후 12:00').
String timeLabel(int minute) {
  final h = minute ~/ 60;
  final m = (minute % 60).toString().padLeft(2, '0');
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '${h < 12 ? '오전' : '오후'} $h12:$m';
}
