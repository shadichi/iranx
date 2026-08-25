// Project imports:
import '../res/enum/status_types.dart';

class Status {
  final StatusFlags status;
  final StatusType type;

  const Status({required this.status, required this.type});
}
