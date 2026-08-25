// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../screens/invoice_screen.dart' deferred as invoice_screen;
import 'deferred_loader_helper.dart';

import '/../screens/received_factor_invoice_screen.dart'
    deferred as received_factor_invoice_screen;

class InvoiceDeferredHelper {
  final invoiceScreen = DeferredLoader<InvoiceScreenFactory>(
    () => invoice_screen.loadLibrary(),
    () =>
        ({
          String? source,
          required String factorId,
          required bool isDiscountCrypto,
        }) => invoice_screen.InvoiceScreen(
          source: source,
          factorId: factorId,
          isDiscountCrypto: isDiscountCrypto,
        ),
  );

  final receivedFactorInvoiceScreen =
      DeferredLoader<ReceivedFactorInvoiceScreenFactory>(
        () => received_factor_invoice_screen.loadLibrary(),
        () =>
            ({String? source, required String factorId}) =>
                received_factor_invoice_screen.ReceivedFactorInvoiceScreen(
                  source: source,
                  factorId: factorId,
                ),
      );
}

typedef InvoiceScreenFactory =
    Widget Function({
      String? source,
      required String factorId,
      required bool isDiscountCrypto,
    });

typedef ReceivedFactorInvoiceScreenFactory =
    Widget Function({String? source, required String factorId});
