import '../../../core/utils/oman_phone.dart';

/// Live and preview checkout share the same Omani phone rules as account forms.
abstract final class CheckoutInput {
  static String digits(String text) => OmanPhone.digits(text);
  static String decimal(String text) => digits(text).replaceAll('٫', '.');
  static final phoneFormatter = OmanPhone.formatter;
  static bool validPhone(String input) => OmanPhone.local(input) != null;
  static String phone(String input) => OmanPhone.international(input);
}
