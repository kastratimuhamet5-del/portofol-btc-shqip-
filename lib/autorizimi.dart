import 'package:flutter/
abstract class BitcoinOffRampService {
  Future<Map<String, dynamic>> checkAvailability({
    required String country,
    required String currency,
  });

  Future<Map<String, dynamic>> getQuote({
    required int satoshis,
    required String currency,
  });

  Future<Map<String, dynamic>> checkLiquidity({
    required int satoshis,
    required String currency,
  });

  Future<Map<String, dynamic>> sellBitcoin({
    required String quoteId,
    required bool userApproval,
  });

  Future<Map<String, dynamic>> getTransactionStatus({
    required String transactionId,
  });

  Future<Map<String, dynamic>> withdrawFiat({
    required String transactionId,
    required String iban,
    required String currency,
    required bool userApproval,
  });
}

const supportedCurrencies = ['EUR', 'USD', 'CHF'];

const userCountry = 'XK';

class BitcoinExchangeRules {
  static bool isSupportedCurrency(String currency) {
    return supportedCurrencies.contains(currency);
  }

  static bool canExecute({
    required bool providerAvailable,
    required bool liquidityAvailable,
    required bool userApproval,
    required bool kycVerified,
    required bool quoteValid,
  }) {
    return providerAvailable &&
        liquidityAvailable &&
        userApproval &&
        kycVerified &&
        quoteValid;
  }

  static void requireApproval(bool approved) {
    if (!approved) {
      throw Exception('Transaksioni nuk u autorizua nga përdoruesi.');
    }
  }
}

class KerkeseAutorizimi {
  final String llojiVeprimit;
  final String shuma;
  final String tarifat;
  final String marresi;
  final String rezultatiIPritshme;

  const KerkeseAutorizimi({
    required this.llojiVeprimit,
    required this.shuma,
    required this.tarifat,
    required this.marresi,
    required this.rezultatiIPritshme,
  });
}

/// Kërkon miratim të shprehur dhe të veçantë për një veprim të vetëm.
/// Asnjë miratim i mëparshëm nuk ruhet ose nuk vlen për veprime të ardhshme.
Future<bool> kerkoMiratimTeVecante(
  BuildContext context,
  KerkeseAutorizimi kerkesa,
) async {
  final rezultati = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: Text('Konfirmim: ${kerkesa.llojiVeprimit}'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Shuma: ${kerkesa.shuma}'),
            const SizedBox(height: 6),
            Text('Tarifat: ${kerkesa.tarifat}'),
            const SizedBox(height: 6),
            Text('Marrësi: ${kerkesa.marresi}'),
            const SizedBox(height: 6),
            Text('Rezultati i pritshëm: ${kerkesa.rezultatiIPritshme}'),
            const SizedBox(height: 12),
            const Text(
              'Ky miratim vlen vetëm për këtë veprim të vetëm dhe nuk autorizon asnjë veprim të ardhshëm.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Anulo'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Mirato vetëm këtë veprim'),
        ),
      ],
    ),
  );
  return rezultati ?? false;
}
