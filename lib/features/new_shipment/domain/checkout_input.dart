/// Accept both Arabic digit sets from mobile keyboards. Keep the payload in
/// ASCII and leave unsupported separators intact so validation rejects them.
abstract final class CheckoutInput {
  static final digit = RegExp('[0-9٠-٩۰-۹]');

  // U+0660 and U+06F0 both begin on a multiple of 16.
  static String digits(String text) => text.replaceAllMapped(
      RegExp('[٠-٩۰-۹]'), (match) => (match[0]!.codeUnitAt(0) % 16).toString());

  static String decimal(String text) => digits(text).replaceAll('٫', '.');

  static String phone(String input) {
    final number = digits(input);
    if (!RegExp(r'^[0-9]{8}$').hasMatch(number)) {
      throw const FormatException('Invalid local phone number');
    }
    return '+968$number';
  }
}
