// Project imports:
import '/../res/enum/order_type.dart';

//use for `requestForPrice` api props in trade controller

class RequestForPrice {
  final String selectedCurrency;
  final String? selectedNetwork;
  final bool isQtyToAmount;
  final String? qtyAmount;
  final String? priceAmount;
  final OrderType orderType;

  RequestForPrice({
    required this.selectedCurrency,
    required this.selectedNetwork,
    required this.isQtyToAmount,
    this.qtyAmount,
    this.priceAmount,
    required this.orderType,
  });
}
