/// 한국어 조사. 이름 끝 글자의 받침으로 고른다 (한글이 아니면 받침 없음으로 본다).
abstract final class Josa {
  /// 끝 글자에 받침이 있는지.
  static bool hasFinalConsonant(String word) {
    if (word.isEmpty) return false;
    final code = word.runes.last;
    if (code < 0xAC00 || code > 0xD7A3) return false;
    return (code - 0xAC00) % 28 != 0;
  }

  /// '은/는': 냥이는, 콩은.
  static String topic(String word) =>
      '$word${hasFinalConsonant(word) ? '은' : '는'}';

  /// '을/를': 쿠키를, 사료를.
  static String object(String word) =>
      '$word${hasFinalConsonant(word) ? '을' : '를'}';

  /// '이/가': 콩이, 냥이가.
  static String subject(String word) =>
      '$word${hasFinalConsonant(word) ? '이' : '가'}';

  /// '과/와': 콩과, 냥이와.
  static String and(String word) =>
      '$word${hasFinalConsonant(word) ? '과' : '와'}';
}
