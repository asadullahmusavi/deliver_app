// Keep baisa as decimal strings on the wire. BigInt avoids rounding even on web.
String walletAmount(String raw, {bool signed = false}) {
  if (!RegExp(signed ? r'^-?\d+$' : r'^\d+$').hasMatch(raw)) {
    throw const FormatException('Invalid baisa amount');
  }
  final value = BigInt.parse(raw);
  final digits = value.abs().toString().padLeft(4, '0');
  final sign = value.isNegative
      ? '-'
      : signed && value > BigInt.zero
          ? '+'
          : '';
  return '$sign${digits.substring(0, digits.length - 3)}.${digits.substring(digits.length - 3)} OMR';
}

String balanceAfterPayment(String balance, String total) {
  BigInt baisa(String omr) {
    if (!RegExp(r'^\d+\.\d{3}$').hasMatch(omr)) {
      throw const FormatException('Invalid OMR');
    }
    return BigInt.parse(omr.replaceFirst('.', ''));
  }

  return walletAmount((baisa(balance) - baisa(total)).toString());
}

typedef WalletEntry = ({
  String type,
  String status,
  String amount,
  String balance,
  String reference,
  DateTime date
});

class WalletStatement {
  WalletStatement.fromJson(Map<String, dynamic> data) {
    final account = data['wallet'] as Map<String, dynamic>?;
    if (!data.containsKey('wallet') ||
        (account != null && account['currency'] != 'OMR')) {
      throw const FormatException('Invalid wallet');
    }
    if (account != null) {
      status = account['status'] as String;
      available = walletAmount(account['available_baisa'] as String);
      reserved = walletAmount(account['reserved_baisa'] as String);
      canPay = account['can_pay'] as bool;
    }
    before = data['next_before'] as String?;
    for (final entry in data['transactions'] as List) {
      entries.add((
        type: entry['type'] as String,
        status: entry['status'] as String,
        amount: walletAmount(entry['amount_baisa'] as String, signed: true),
        balance: walletAmount(entry['balance_after'] as String),
        reference: entry['reference'] as String,
        date: DateTime.parse(entry['created_at'] as String).toLocal()
      ));
    }
  }
  String? status, available, reserved, before;
  bool canPay = false;
  final entries = <WalletEntry>[];
}
