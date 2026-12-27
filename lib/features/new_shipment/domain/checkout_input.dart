import 'package:flutter/services.dart';

/// Accept both Arabic digit sets from mobile keyboards. Keep the payload in
/// ASCII and leave unsupported separators intact so validation rejects them.
abstract final class CheckoutInput {
  // U+0660 and U+06F0 both begin on a multiple of 16.
  static String digits(String text) => text.replaceAllMapped(
      RegExp('[٠-٩۰-۹]'), (match) => (match[0]!.codeUnitAt(0) % 16).toString());

  static String decimal(String text) => digits(text).replaceAll('٫', '.');

  static final _omanNumber = RegExp(r'^(?:(?:\+|00)?968)?([0-9]{8})$');

  static String? _localNumber(String input) {
    final compact = digits(input).replaceAll(RegExp(r'\s+'), '');
    return _omanNumber.firstMatch(compact)?.group(1);
  }

  // The field already shows +968. Strip it only from a complete number and
  // leave extra digits visible so the user can correct them.
  static final phoneFormatter = TextInputFormatter.withFunction((_, value) {
    if (!value.composing.isCollapsed) return value;
    final local = _localNumber(value.text);
    if (local == null || local == value.text) return value;
    return TextEditingValue(
      text: local,
      selection: TextSelection.collapsed(offset: local.length),
    );
  });

  static bool validPhone(String input) => _localNumber(input) != null;

  static String phone(String input) {
    final number = _localNumber(input);
    if (number == null) {
      throw const FormatException('Invalid local phone number');
    }
    return '+968$number';
  }
}
