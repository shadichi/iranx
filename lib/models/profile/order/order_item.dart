// {
// _id	string
// example: 648020268049ae097a0582c2
// status	string
// example: finished
// display_id	integer
// example: 1787331
// type	string
// example: sell_to_iranicard
// module	string
// example: Crypto
// module_name	string
// example: رمز ارز
// order	{
// price	integer
// example: 1
// total	integer
// example: 10000
// payment_price	integer
// example: 0
// currency	{
// symbol	string
// example: USD
// string or can be null

// label	string
// example: تتر
// string or can be null
//         }
//     }
// product	{
// name	string
// example: Tether
// media	{
// url	string
// example: https: //s2.coinmarketcap.com/static/img/coins/64x64/825.png
//         }
//     }
// created_at	string
// example: 2023-06-07T06: 13: 58.413000Z
// payed_at	string
// example: 2023-06-07T06: 13: 58.413000Z
// string or can be null

// factor	{
// description:
// object or can be null

// _id	string
// example: 648020268049ae097a0582c2
//     }
// old_panel	boolean
// example: true
// }

// Project imports:
import '../../../controllers/utils/status_controller.dart';
import '../../../res/common/universal_converter.dart';
import '../../status.dart';

//use this model for orderListScreen
class OrderItem {
  final String id;
  final String displayId;
  final Status status;
  final String type;
  final String module;
  final String moduleName;
  final num orderPrice;
  final num orderTotal;
  final num? orderPaymentPrice;
  final String? currencyLabel;
  final String? currencySymbol;
  final String productName;
  final String? productMediaUrl;
  final DateTime createdAt;
  final DateTime? payedAt;
  final String? factorId;

  OrderItem({
    required this.id,
    required this.displayId,
    required this.status,
    required this.type,
    required this.module,
    required this.moduleName,
    required this.orderPrice,
    required this.orderTotal,
    required this.orderPaymentPrice,
    required this.currencyLabel,
    required this.currencySymbol,
    required this.productName,
    required this.productMediaUrl,
    required this.createdAt,
    required this.payedAt,
    required this.factorId,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: DynamicConverter.toStringValue(json['_id']),
      displayId: DynamicConverter.toStringValue(json['display_id']),
      status: StatusController().statusFinder(
        DynamicConverter.toNullableStringValue(json['status']),
      ),
      type: DynamicConverter.toStringValue(json['type']),
      module: DynamicConverter.toStringValue(json['module']),
      moduleName: DynamicConverter.toStringValue(json['module_name']),
      orderPrice: DynamicConverter.toNumValue(json['order']['price']),
      orderTotal: DynamicConverter.toNumValue(json['order']['total']),
      orderPaymentPrice: DynamicConverter.toNullableNumValue(
        json['order']['payment_price'],
      ),
      currencyLabel: DynamicConverter.toNullableStringValue(
        json['order']['currency']['label'],
      ),
      currencySymbol: DynamicConverter.toNullableStringValue(
        json['order']['currency']['symbol'],
      ),
      productName: DynamicConverter.toStringValue(json['product']['name']),
      productMediaUrl: DynamicConverter.toNullableStringValue(
        json['product']['media']['url'] is List
            ? (json['product']['media']['url'] as List)[0]['url']
            : (json['product']['media']['url']),
      ),
      createdAt: DynamicConverter.toDateTimeValue(json['created_at']),
      payedAt: DynamicConverter.toNullableDateTimeValue(json['payed_at']),
      factorId: DynamicConverter.toNullableStringValue(json['factor']?['_id']),
    );
  }
}
