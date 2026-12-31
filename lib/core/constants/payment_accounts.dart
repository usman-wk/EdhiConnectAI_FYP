class PaymentAccount {
  final String id;
  final String provider;
  final String holderName;

  final String recipientLabel;
  final String maskedNumber;
  final String qrAsset;
  final String appName;

  final RegExp tidPattern;
  final String tidHint;

  const PaymentAccount({
    required this.id,
    required this.provider,
    required this.holderName,
    required this.recipientLabel,
    required this.maskedNumber,
    required this.qrAsset,
    required this.appName,
    required this.tidPattern,
    required this.tidHint,
  });

  static String normalizeTid(String raw) => raw
      .toUpperCase()
      .replaceAll(RegExp(r'^\s*(TID|TRX|TXN|ID)\s*[:#]?\s*'), '')
      .replaceAll(RegExp(r'[^A-Z0-9]'), '');

  String? validateTid(String raw) {
    final tid = normalizeTid(raw);
    if (tid.isEmpty) {
      return 'Paste the Transaction ID from your $appName receipt.';
    }
    if (!tidPattern.hasMatch(tid)) return tidHint;
    if (RegExp(r'^(\d)\1+$').hasMatch(tid)) {
      return 'That does not look like a real Transaction ID.';
    }
    return null;
  }
}

class PaymentAccounts {
  PaymentAccounts._();

  static final easypaisa = PaymentAccount(
    id: 'easypaisa',
    provider: 'easypaisa',
    holderName: 'MUHAMMAD USMAN WAQAR KHAN',
    recipientLabel: 'Edhi',
    maskedNumber: '*******9075',
    qrAsset: 'assets/images/easypaisa_qr.jpg',
    appName: 'easypaisa',
    tidPattern: RegExp(r'^\d{8,14}$'),
    tidHint:
        'An easypaisa Transaction ID is a number (usually 11 digits) shown on the success screen and in the SMS.',
  );

  static final all = [easypaisa];

  static const minAmount = 10.0;
  static const maxAmount = 1000000.0;
}
