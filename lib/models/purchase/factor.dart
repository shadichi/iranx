// Project imports:
import '../../res/common/universal_converter.dart';
import '../../res/enum/order_type.dart';
import 'currency.dart';

class Factor {
  final String id;

  //final String factorTitle;
  final num totalPrice;
  num discountPrice;
  String discountCode;
  final num paymentPrice;
  final bool? enterSelectedNumberCard;
  final bool? isFirstBuyFromICMoneyOrder;

  //final BankCard selectedBankCard;
  final Currency selectedCurrency;
  final num customerClubScore;

  //final Gateway selectedGateway;
  final DateTime createdAt;

  //gateway wage related
  final num gatewayWage;

  //tax related
  final num wagePercentTax;
  final num vat;

  //variables need for purchase Item
  final String orderId;
  final String productId;
  final String productName;
  final num productPrice;
  final String? categoryName;

  //String isSellingAutomatic;

  final OrderType type;

  //after save details related vars
  //crypto
  final num? qty;
  final String? productSymbol;
  final num? selectCurrencyPrice;
  final num? withdrawFee;
  final num? withdrawPercent;
  final num? priceMakerWage;
  final String? walletAddress;
  final String? memoTag;

  //after save details related vars
  //crypto giftCard
  final String? network;
  final String? networkName;
  final String? clientDeliveryType;
  final String? address;
  final String? postalCode;

  final String? receiverMobile;

  final String? receiverEmail;

  Factor({
    required this.id,
    //required this.factorTitle,
    required this.totalPrice,
    required this.discountPrice,
    required this.discountCode,
    required this.paymentPrice,
    required this.enterSelectedNumberCard,
    required this.isFirstBuyFromICMoneyOrder,
    //required this.selectedBankCard,
    required this.selectedCurrency,
    required this.customerClubScore,
    //required this.selectedGateway,
    required this.createdAt,
    required this.gatewayWage,
    required this.wagePercentTax,
    required this.vat,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.productPrice,
    this.categoryName,

    //required this.isSellingAutomatic,
    required this.type,

    //after save details related vars
    //crypto
    this.qty,
    this.productSymbol,
    this.selectCurrencyPrice,
    this.withdrawFee,
    this.withdrawPercent,
    this.priceMakerWage,
    this.walletAddress,
    this.memoTag,

    //after save details related vars
    //crypto giftCard
    this.network,
    this.networkName,
    this.clientDeliveryType,
    this.address,
    this.postalCode,
    this.receiverMobile,
    this.receiverEmail,
  });

  factory Factor.fromJson(Map<String, dynamic> json) {
    return Factor(
      id: DynamicConverter.toStringValue(json['_id']),
      totalPrice: DynamicConverter.toNumValue(json['total']),
      discountPrice: DynamicConverter.toNumValue(json['discount_value']),
      discountCode: DynamicConverter.toStringValue(json['discount_code']),
      paymentPrice: DynamicConverter.toNumValue(json['payment_price']),
      enterSelectedNumberCard: DynamicConverter.toNullableBoolValue(
        json['enterSelectedNumberCard'],
      ),
      isFirstBuyFromICMoneyOrder: DynamicConverter.toNullableBoolValue(
        json['order']['is_first_buy_from_IC_money_order'],
      ),
      selectedCurrency: Currency.fromJson(json['selected_currency']),
      customerClubScore: DynamicConverter.toNumValue(json['score']),
      createdAt: DynamicConverter.toDateTimeValue(json['created_at']),
      gatewayWage: DynamicConverter.toNumValue(
        json['gateway_pay_wage_factor_value'],
      ),
      wagePercentTax: DynamicConverter.toNumValue(
        json['wage_percent_for_tax_calculation'],
      ),
      vat: DynamicConverter.toNumValue(json['vat']),
      orderId: DynamicConverter.toStringValue(json['order']['_id']),
      productId:
          DynamicConverter.toNullableStringValue(json['order']['product_id']) ??
          DynamicConverter.toStringValue(json['order']['product']['_id']),
      productName:
          DynamicConverter.toNullableStringValue(
            json['order']['product_name'],
          ) ??
          DynamicConverter.toStringValue(json['order']['product']['name']),
      productPrice:
          DynamicConverter.toNullableNumValue(
            json['order']['product']?['price'],
          ) ??
          DynamicConverter.toNumValue(json['order']['product_price']),
      categoryName: DynamicConverter.toNullableStringValue(
        json['category_name'],
      ),
      type: orderTypeFromString(
        DynamicConverter.toStringValue(json['order']['type']),
      ),
      qty: DynamicConverter.toNullableNumValue(json['order']['qty']),
      productSymbol: DynamicConverter.toNullableStringValue(
        json['order']['product_symbol'],
      ),
      selectCurrencyPrice: DynamicConverter.toNullableNumValue(
        json['selected_currency']?['price'],
      ),
      withdrawFee: DynamicConverter.toNullableNumValue(
        json['order']['transaction_fee'],
      ),
      withdrawPercent: DynamicConverter.toNullableNumValue(
        json['order']['withdraw_percent'],
      ),
      priceMakerWage: DynamicConverter.toNullableNumValue(
        json['order']['wage'],
      ),
      walletAddress: DynamicConverter.toNullableStringValue(json['wallet']),
      memoTag: DynamicConverter.toNullableStringValue(json['tagAddress']),
      network: DynamicConverter.toNullableStringValue(json['order']['network']),
      networkName: DynamicConverter.toNullableStringValue(
        json['order']['networkName'],
      ),
      clientDeliveryType: DynamicConverter.toNullableStringValue(
        json['order']['client_delivery_type'],
      ),
      address: DynamicConverter.toNullableStringValue(json['order']['address']),
      postalCode: DynamicConverter.toNullableStringValue(
        json['order']['postal_code'],
      ),
      receiverMobile: DynamicConverter.toNullableStringValue(
        json['order']['receiver_mobile'],
      ),
      receiverEmail: DynamicConverter.toNullableStringValue(
        json['order']['receiver_email'],
      ),
    );
  }
}
