//use for `withDrawWalletInfo` response api  in WithdrawDepositController

// Project imports:
import '/../res/common/universal_converter.dart';
import '/../res/enum/crypto_wallet_status.dart';

class PwsStatus {
  final String trackingId;
  final String walletAddress;
  final CryptoWalletStatus? pwsStatus;

  PwsStatus({
    required this.pwsStatus,
    required this.walletAddress,
    required this.trackingId,
  });

  factory PwsStatus.fromJson(Map<String, dynamic> json) {
    return PwsStatus(
      pwsStatus: convertStringToCryptoWalletStatus(
        DynamicConverter.toStringValue(json['pwsStatus']),
      ),
      trackingId: DynamicConverter.toStringValue(json['trackingId']),
      walletAddress: DynamicConverter.toStringValue(json['walletAddress']),
    );
  }
}
