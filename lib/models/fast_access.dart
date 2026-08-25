// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../res/enum/fast_access_type.dart';

class FastAccess {
  IconData icon;
  FastAccessType type;
  Function(BuildContext context) onTap;
  bool needAuth;
  bool checkEnable;

  FastAccess({
    required this.icon,
    required this.type,
    required this.onTap,
    this.needAuth = true,
    this.checkEnable = false,
  });
}
