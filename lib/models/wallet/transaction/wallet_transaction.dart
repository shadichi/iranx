// Project imports:
import '../../../controllers/utils/status_controller.dart';
import '../../../res/enum/status_types.dart';
import '../../status.dart';
import '/../res/common/universal_converter.dart';
import 'wallet_transaction_type.dart';

class WalletTransaction {
  final WalletTransactionType type;
  final DateTime createdAt;
  final String? moduleSlug;
  final String? symbol;
  final String? traceCode;
  final String? moduleName;
  final String? productName;
  final num? amount;
  final String? description;
  final num? price;
  final Status status;
  final String? displayId;
  final String? orderId;
  final String? factorId;
  final String? walletInfoStatus;
  final String? txId;
  final String? exploreUrl;

  WalletTransaction({
    required this.type,
    required this.createdAt,
    required this.moduleSlug,
    required this.symbol,
    required this.traceCode,
    required this.moduleName,
    required this.productName,
    required this.price,
    required this.amount,
    required this.description,
    required this.status,
    required this.displayId,
    required this.orderId,
    required this.factorId,
    required this.walletInfoStatus,
    this.txId,
    this.exploreUrl,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      type: getWalletTransactionType(
        DynamicConverter.toStringValue(json["type"]),
      ),
      createdAt: DynamicConverter.toDateTimeValue(
        json["createdAt"] ?? json["created_at"],
      ),
      moduleSlug: DynamicConverter.toNullableStringValue(json["module_slug"]),
      symbol: DynamicConverter.toNullableStringValue(json["symbol"]),
      traceCode: DynamicConverter.toNullableStringValue(json["traceCode"]),
      moduleName: DynamicConverter.toNullableStringValue(json["module_name"]),
      productName: DynamicConverter.toNullableStringValue(json["product_name"]),
      amount: DynamicConverter.toNullableNumValue(json["amount"]),
      description: DynamicConverter.toNullableStringValue(json["description"]),
      price: DynamicConverter.toNullableNumValue(json["price"]),
      status:
          DynamicConverter.toNullableStringValue(
                json["status"]?.toLowerCase(),
              ) ==
              StatusFlags.pending.name
          ? StatusController().statusFinder(
              DynamicConverter.toNullableStringValue(
                '${DynamicConverter.toStringValue(json["type"]).toLowerCase()}_${json["status"]?.toLowerCase()}',
              ),
            )
          : StatusController().statusFinder(
              DynamicConverter.toNullableStringValue(
                json["status"]?.toLowerCase(),
              ),
            ),
      displayId: DynamicConverter.toNullableStringValue(json["display_id"]),
      orderId: DynamicConverter.toNullableStringValue(json["orderId"]),
      factorId: DynamicConverter.toNullableStringValue(json["factor_id"]),
      walletInfoStatus: DynamicConverter.toNullableStringValue(
        json["wallet_info_status"],
      ),
      txId: DynamicConverter.toNullableStringValue(json["txId"]),
      exploreUrl: DynamicConverter.toNullableStringValue(json["exploreUrl"]),
    );
  }
}
