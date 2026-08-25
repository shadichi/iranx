// Project imports:
import '../../res/enum/alert_types.dart';

class AlertType {
  final AlertTypes type;
  final String alertTitle;
  String alertDesc;
  final String? button;

  AlertType({
    required this.type,
    required this.alertTitle,
    required this.alertDesc,
    this.button,
  });
}
