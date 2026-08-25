// Project imports:
import '/../controllers/utils/status_controller.dart';
import '/../models/status.dart';
import '/../res/common/universal_converter.dart';
import 'factor_order.dart';

class Order {
  final String id;
  final String displayId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? finishedAt;
  final String productName;
  final String? productSlug;
  final String? productImageUrl;
  final String? productSymbol;
  final String? productNetworkName;
  final String moduleSlug;
  final String moduleName;
  final String type;
  final String currencyLabel;
  final num currencyPrice;
  final num productPrice;
  final num totalPrice;
  final num quantity;
  final List<Status> statuses;
  final num activeStatusIndex;
  final num discountPrice;
  final num clubScore;
  final List<String> mediaUrls;
  final String? operatorDescriptionForCustomer;
  final List<FactorOrder> factors;
  final bool isUpBuyMillion;
  final bool? automaticPaymentUpMillion;
  final String? walletAddress;
  final String? transactionId;
  final String? confirmTransactionLink;
  final bool preInvoiceRequested;
  final String? invoiceId;
  final String? npsScore;
  final num wage;

  // is refundable flag to check if the order is refundable and show cancel order button
  final bool isRefundable;

  Order({
    required this.id,
    required this.displayId,
    required this.createdAt,
    required this.updatedAt,
    required this.finishedAt,
    required this.productName,
    required this.productSlug,
    required this.productImageUrl,
    required this.productSymbol,
    required this.productNetworkName,
    required this.moduleSlug,
    required this.moduleName,
    required this.type,
    required this.currencyLabel,
    required this.currencyPrice,
    required this.productPrice,
    required this.quantity,
    required this.totalPrice,
    required this.statuses,
    required this.activeStatusIndex,
    required this.discountPrice,
    required this.clubScore,
    required this.mediaUrls,
    required this.operatorDescriptionForCustomer,
    required this.factors,
    required this.isUpBuyMillion,
    required this.automaticPaymentUpMillion,
    required this.walletAddress,
    required this.transactionId,
    required this.confirmTransactionLink,
    required this.preInvoiceRequested,
    required this.invoiceId,
    required this.npsScore,
    required this.wage,
    required this.isRefundable,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: DynamicConverter.toStringValue(json['_id']),
      displayId: DynamicConverter.toStringValue(json['display_id']),
      createdAt: DynamicConverter.toDateTimeValue(json['created_at']),
      updatedAt: DynamicConverter.toNullableDateTimeValue(json['updated_at']),
      finishedAt: DynamicConverter.toNullableDateTimeValue(json['finished_at']),
      productName: DynamicConverter.toStringValue(json['product']['name']),
      productSlug: DynamicConverter.toNullableStringValue(
        json['product']['slug'],
      ),
      productImageUrl: json['product']['media'] != null
          ? DynamicConverter.toNullableStringValue(
              json['product']['media']['url'],
            )
          : null,
      productSymbol: DynamicConverter.toNullableStringValue(
        json['product']['symbol'],
      ),
      productNetworkName: DynamicConverter.toNullableStringValue(
        json['product']['network_name'],
      ),
      moduleSlug: DynamicConverter.toStringValue(json['module_slug']),
      moduleName: DynamicConverter.toStringValue(json['module_name']),
      type: DynamicConverter.toStringValue(json['type']),
      currencyLabel: DynamicConverter.toStringValue(
        json['price_info']['currency_label'],
      ),
      currencyPrice: DynamicConverter.toNumValue(
        json['price_info']['currency_price'],
      ),
      productPrice: DynamicConverter.toNumValue(
        json['price_info']['product_price'],
      ),
      quantity: DynamicConverter.toNumValue(json['price_info']['quantity']),
      totalPrice: DynamicConverter.toNumValue(json['total']),
      statuses: json['statuses']
          .map<Status>(
            (status) => StatusController().statusFinder(
              DynamicConverter.toNullableStringValue(status['slug']),
            ),
          )
          .toList(),
      activeStatusIndex: DynamicConverter.toNumValue(
        json['active_status_index'],
      ),
      discountPrice: DynamicConverter.toNumValue(
        json['discount_info']['price'],
      ),
      clubScore: DynamicConverter.toNumValue(json['club_score']),
      mediaUrls: json['medias']
          .map<String>((media) => DynamicConverter.toStringValue(media['url']))
          .toList(),
      operatorDescriptionForCustomer: DynamicConverter.toNullableStringValue(
        json["operator_description_for_customer"],
      ),
      factors: json['factors']
          .map<FactorOrder>((factor) => FactorOrder.fromJson(factor))
          .toList(),
      isUpBuyMillion: DynamicConverter.toBoolValue(json['is_up_buy_million']),
      automaticPaymentUpMillion: DynamicConverter.toNullableBoolValue(
        json['automatic_payment_up_million'],
      ),
      walletAddress: DynamicConverter.toNullableStringValue(
        json['wallet_address'],
      ),
      transactionId: DynamicConverter.toNullableStringValue(
        json['transaction_id'],
      ),
      confirmTransactionLink: DynamicConverter.toNullableStringValue(
        json['transaction_confirm_link'],
      ),
      preInvoiceRequested: DynamicConverter.toBoolValue(
        json['pre_invoice_requested'],
      ),
      invoiceId: DynamicConverter.toNullableStringValue(json['invoice_id']),
      npsScore: DynamicConverter.toNullableStringValue(json['nps_score']),
      wage: DynamicConverter.toNumValue(json['wage']),
      isRefundable: DynamicConverter.toBoolValue(json['is_refundable']),
    );
  }
}
