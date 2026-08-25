// Project imports:
import '/../models/crypto/crypto_network.dart';
import '/../res/common/universal_converter.dart';
import 'crypto_withdrawal_fee_detail.dart';

class WalletDepositWithdrawal {
  final String? priceFormId;
  final num? fee;
  final num? min;
  final num? max;
  final bool isActive;
  final List<CryptoNetwork> networks;
  final List<CryptoWithDrawalFeeDetail> cryptoWithdrawalFeeDetails;

  WalletDepositWithdrawal({
    this.priceFormId,
    required this.fee,
    required this.min,
    required this.max,
    required this.isActive,
    required this.networks,
    required this.cryptoWithdrawalFeeDetails,
  });

  factory WalletDepositWithdrawal.fromJson(Map<String, dynamic> json) {
    return WalletDepositWithdrawal(
      priceFormId: DynamicConverter.toNullableStringValue(json['priceFormId']),
      fee: DynamicConverter.toNullableNumValue(json['fee']),
      min: DynamicConverter.toNullableNumValue(json['min']),
      max: DynamicConverter.toNullableNumValue(json['max']),
      isActive: json['active'] == 1,
      networks: List<CryptoNetwork>.from(
        json['network_list'].map((x) => CryptoNetwork.fromJson(x)),
      ),
      cryptoWithdrawalFeeDetails: json["child_fee_details"] == null
          ? []
          : List<CryptoWithDrawalFeeDetail>.from(
              json["child_fee_details"].map(
                (x) => CryptoWithDrawalFeeDetail.fromJson(x),
              ),
            ),
    );
  }
}
