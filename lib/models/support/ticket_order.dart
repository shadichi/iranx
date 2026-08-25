// Project imports:
import '../../res/enum/order_type.dart';

class TicketOrder {
  final String id;
  final String displayId;
  final String title;
  final String moduleSlug;
  final OrderType orderType;

  TicketOrder({
    required this.id,
    required this.displayId,
    required this.title,
    required this.moduleSlug,
    required this.orderType,
  });

  factory TicketOrder.fromJson(Map<String, dynamic> json) {
    return TicketOrder(
      id: json['_id'],
      displayId: json['display_id'].toString(),
      title: json['product']['name'],
      moduleSlug: json['module'],
      orderType: json['type'] == 'buy_from_iranicard'
          ? OrderType.buyFromIranicard
          : OrderType.sellToIranicard,
    );
  }
}
