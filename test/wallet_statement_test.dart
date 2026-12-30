import 'package:delivery_portal/features/account/data/wallet_statement.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Baisa stay exact including web amounts larger than 2^53', () {
    expect(walletAmount('9007199254740993'), '9007199254740.993 OMR');
    expect(walletAmount('-1', signed: true), '-0.001 OMR');
    expect(balanceAfterPayment('3.000', '2.850'), '0.150 OMR');
    expect(() => walletAmount('-1'), throwsFormatException);
    expect(() => walletAmount('1.2'), throwsFormatException);
  });
  test('An unfunded account has no invented balance', () {
    expect(
        WalletStatement.fromJson({'wallet': null, 'transactions': []})
            .available,
        isNull);
    expect(() => WalletStatement.fromJson({'transactions': []}),
        throwsFormatException);
  });
}
