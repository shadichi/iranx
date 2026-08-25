// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../screens/deferred_loading_screen.dart';
import 'invoice_deferred_helper.dart';
import 'order_deferred_helper.dart';
import 'other_deferred_helper.dart';
import 'profile_deferred_helper.dart';
import 'support_deferred_helper.dart';
import 'wallet_deferred_helper.dart';

class DeferredLoaderHelper {
  static WalletDeferredHelper walletScreen = WalletDeferredHelper();

  static ProfileDeferredHelper profileScreen = ProfileDeferredHelper();

  static OtherDeferredHelper otherScreen = OtherDeferredHelper();

  static OrderDeferredHelper orderScreen = OrderDeferredHelper();

  static InvoiceDeferredHelper invoiceScreen = InvoiceDeferredHelper();

  static SupportDeferredHelper supportScreen = SupportDeferredHelper();
}

// Deferred loader helper class ------------------------
class DeferredLoader<T> {
  Future<void>? _future;
  final Future<void> Function() _load;
  final T Function() _ns; // closure returning the constructor

  DeferredLoader(this._load, this._ns);

  Future<void> load() => _future ??= _load();

  Widget build({
    required Widget Function(T ns) builder,
    Widget loading = const DeferredLoadingScreen(),
  }) {
    return FutureBuilder<void>(
      future: load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return builder(_ns());
        }
        return loading;
      },
    );
  }
}
