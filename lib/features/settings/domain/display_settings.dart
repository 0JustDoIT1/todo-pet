/// 글씨 크기 (PRD 3.11). DB `user_profile.text_size`에 이름으로 저장한다.
/// 보통은 휴대폰 글씨 크기 그대로, 작게·크게는 거기에 배율을 곱한다.
enum TextSizeSetting {
  small('작게', 0.85),
  normal('보통', 1.0),
  large('크게', 1.15);

  const TextSizeSetting(this.label, this.scale);

  final String label;

  /// 휴대폰 글씨 크기에 곱하는 배율 (초기값).
  final double scale;
}

/// 화면 테마 (PRD 3.11). DB `user_profile.theme_mode`에 이름으로 저장한다.
enum ThemeSetting {
  system('휴대폰 설정 따름'),
  light('밝게'),
  dark('어둡게');

  const ThemeSetting(this.label);

  final String label;
}
