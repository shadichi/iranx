// Project imports:
import '../controllers/utils/status_controller.dart';
import '../res/common/universal_converter.dart';
import 'status.dart';

class Payment {
  final String id;
  final num price;
  final String? userDescription;
  final DateTime? settlementDate;
  final DateTime? verifyDate;
  final DateTime createdDate;
  final Status status;
  final String title;

  Payment({
    required this.id,
    required this.price,
    required this.userDescription,
    required this.settlementDate,
    required this.verifyDate,
    required this.createdDate,
    required this.status,
    required this.title,
  });

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: DynamicConverter.toStringValue(json["_id"]),
    price: DynamicConverter.toNumValue(json["price"]),
    userDescription:
        DynamicConverter.toNullableStringValue(
          json["user_description"],
        )?.replaceAll(
          '\n',
          '',
        ), // remove possible next lines from the userDescription
    settlementDate: DynamicConverter.toNullableDateTimeValue(
      json["settlement_date"],
    ),
    verifyDate: DynamicConverter.toNullableDateTimeValue(json["verify_date"]),
    createdDate: DynamicConverter.toDateTimeValue(json["created_date"]),
    status: StatusController().statusFinder(
      DynamicConverter.toNullableStringValue(json["status"]),
    ),
    title: DynamicConverter.toStringValue(json["title"]),
  );
}
