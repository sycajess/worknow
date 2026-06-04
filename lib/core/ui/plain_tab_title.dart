/// Plain text for main-app tab headers (no emoji suffixes).
abstract final class PlainTabTitle {
  static String display(String value) {
    final buffer = StringBuffer();
    for (final rune in value.runes) {
      if (_isEmojiLike(rune)) continue;
      buffer.write(String.fromCharCode(rune));
    }
    return buffer.toString().replaceAll(RegExp(r'\s{2,}'), ' ').trim();
  }

  static bool _isEmojiLike(int rune) {
    return (rune >= 0x1F300 && rune <= 0x1FAFF) ||
        (rune >= 0x2600 && rune <= 0x27BF) ||
        rune == 0xFE0F ||
        rune == 0x200D;
  }
}
