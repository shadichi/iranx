// Project imports:
import '/../models/status.dart';
import '/../res/enum/status_types.dart';

class StatusController {
  Status statusFinder(String? flag) {
    StatusType? statusType;
    StatusFlags statusFlag = changeStringToStatusFlags(flag);

    for (var entry in statusTypeMap.entries) {
      if (entry.value.any((status) => status == statusFlag)) {
        statusType = entry.key;
        break;
      }
    }
    return Status(
      status: statusFlag,
      type: statusType ?? StatusType.inProgress,
    );
  }
}
