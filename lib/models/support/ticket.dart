// Project imports:
import '../../controllers/utils/status_controller.dart';
import '../status.dart';
import 'message.dart';

class Ticket {
  final String id;
  final String displayId;
  final String title;
  final String departmentName;
  final DateTime createdAt;
  List<Message> messages;
  final Status status;
  final Status operatorStatus;
  final String? orderId;

  Ticket({
    required this.id,
    required this.displayId,
    required this.title,
    required this.departmentName,
    required this.createdAt,
    required this.messages,
    required this.status,
    required this.operatorStatus,
    this.orderId,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['_id'],
      displayId: json['display_id'].toString(),
      title: json['subject'],
      departmentName: json['department'],
      createdAt: DateTime.parse(json['created_at']),
      messages: (json['messages'] as List)
          .map((e) => Message.fromJson(e))
          .toList(),
      status: StatusController().statusFinder(json["status"].toLowerCase()),
      operatorStatus: StatusController().statusFinder(
        json['operator_status'].toLowerCase(),
      ),
      orderId: json['order_id'],
    );
  }
}
