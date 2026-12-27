// Keep numeric parsing independent of the Flutter input and UI layers.
abstract final class LocalDigits {
  // U+0660 and U+06F0 both begin on a multiple of 16.
  static String digits(String text) => text.replaceAllMapped(
      RegExp('[٠-٩۰-۹]'), (match) => (match[0]!.codeUnitAt(0) % 16).toString());

  static String decimal(String text) => digits(text).replaceAll('٫', '.');
}
