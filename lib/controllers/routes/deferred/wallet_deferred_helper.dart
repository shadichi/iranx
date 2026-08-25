// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../res/enum/charge_wallet_type.dart';
import 'deferred_loader_helper.dart';

import '/../screens/wallet/withdraw/crypto_withdraw_screen.dart'
    deferred as crypto_withdraw_screen;
import '/../screens/wallet/crypto_deposit_screen.dart'
    deferred as crypto_deposit_screen;
import '/../screens/profile/wallet/charge_with_id/deposit_wallet_charge_screen.dart'
    deferred as deposit_wallet_charge_screen;
import '/../screens/profile/wallet/charge_wallet_screen.dart'
    deferred as charge_wallet_screen;
import '/../screens/wallet/withdraw/toman_withdraw_screen.dart'
    deferred as toman_withdraw_screen;
import '/../screens/profile/wallet/wallet_payment_status_screen.dart'
    deferred as wallet_payment_status_screen;
import '/../screens/wallet/wallet_transaction_screen.dart'
    deferred as wallet_transaction_screen;

class WalletDeferredHelper {
  DeferredLoader cryptoWithdraw = DeferredLoader<CryptoWithdrawScreenFactory>(
    () => crypto_withdraw_screen.loadLibrary(),
    () =>
        ({String? source, String? symbol}) =>
            crypto_withdraw_screen.CryptoWithdrawScreen(
              source: source,
              symbol: symbol,
            ),
  );

  DeferredLoader cryptoDeposit = DeferredLoader<CryptoDepositScreenFactory>(
    () => crypto_deposit_screen.loadLibrary(),
    () =>
        ({String? source, String? symbol}) =>
            crypto_deposit_screen.CryptoDepositScreen(
              source: source,
              symbol: symbol,
            ),
  );

  DeferredLoader depositWalletCharge =
      DeferredLoader<DepositWalletChargeScreenFactory>(
        () => deposit_wallet_charge_screen.loadLibrary(),
        () =>
            ({
              String? source,
              String? balance,
              String? depositAmount,
              String? type,
            }) => deposit_wallet_charge_screen.DepositWalletChargeScreen(
              source: source,
              balance: balance,
              depositAmount: depositAmount,
              type: convertToChargeWalletType(type),
            ),
      );

  DeferredLoader onlineCharge = DeferredLoader<OnlineChargeScreenFactory>(
    () => charge_wallet_screen.loadLibrary(),
    () =>
        ({String? source, String? balance, String? targetUrlAfterPayment}) =>
            charge_wallet_screen.ChargeWalletScreen(
              source: source,
              balance: balance,
              targetUrlAfterPayment: targetUrlAfterPayment,
            ),
  );

  DeferredLoader tomanWithdraw = DeferredLoader<TomanWithdrawScreenFactory>(
    () => toman_withdraw_screen.loadLibrary(),
    () =>
        ({String? source}) =>
            toman_withdraw_screen.TomanWithdrawScreen(source: source),
  );

  DeferredLoader walletPaymentStatusScreen =
      DeferredLoader<WalletPaymentStatusScreenFactory>(
        () => wallet_payment_status_screen.loadLibrary(),
        () =>
            ({required String factorId, String? targetDestination}) =>
                wallet_payment_status_screen.WalletPaymentStatusScreen(
                  factorId: factorId,
                  targetDestination: targetDestination,
                ),
      );

  DeferredLoader walletTransactionScreen =
      DeferredLoader<WalletTransactionScreenFactory>(
        () => wallet_transaction_screen.loadLibrary(),
        () =>
            ({
              String? source,
              String? symbol,
              bool? isComeFromPaymentStatus,
              required ValueKey key,
            }) => wallet_transaction_screen.WalletTransactionScreen(
              key: key,
              source: source,
              symbol: symbol,
              isComeFromPaymentStatus: isComeFromPaymentStatus ?? false,
            ),
      );
}

typedef TomanWithdrawScreenFactory = Widget Function({String? source});

typedef CryptoWithdrawScreenFactory =
    Widget Function({String? source, String? symbol});

typedef CryptoDepositScreenFactory =
    Widget Function({String? source, String? symbol});

typedef WalletPaymentStatusScreenFactory =
    Widget Function({required String factorId, String? targetDestination});

typedef DepositWalletChargeScreenFactory =
    Widget Function({
      String? source,
      String? balance,
      String? depositAmount,
      String? type,
    });

typedef OnlineChargeScreenFactory =
    Widget Function({
      String? source,
      String? balance,
      String? targetUrlAfterPayment,
    });

typedef WalletTransactionScreenFactory =
    Widget Function({
      required ValueKey key,
      String? source,
      String? symbol,
      bool? isComeFromPaymentStatus,
    });
