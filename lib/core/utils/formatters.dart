/// Small display helpers. They are kept out of widgets so they can be tested.
class Formatters {
  const Formatters._();

  /// 950 -> 950, 12500 -> 12.5K, 2400000 -> 2.4M.
  static String compactNumber(int value) {
    final sign = value < 0 ? '-' : '';
    final absolute = value.abs();
    if (absolute < 1000) return '$sign$absolute';
    if (absolute < 1000000) {
      return '$sign${_trimZero(absolute / 1000)}K';
    }
    return '$sign${_trimZero(absolute / 1000000)}M';
  }

  static String date(DateTime? value) {
    if (value == null) return 'غير معروف';
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}/$month/$day';
  }

  static String _trimZero(double value) {
    final text = value.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
}
