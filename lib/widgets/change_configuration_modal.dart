// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart' hide AllControllerKeys;

// Project imports:
import '/../global_configs.dart';

class ChangeConfigurationModal extends StatefulWidget {
  const ChangeConfigurationModal({super.key});

  @override
  State<ChangeConfigurationModal> createState() =>
      _ChangeConfigurationModalState();
}

class _ChangeConfigurationModalState extends State<ChangeConfigurationModal> {
  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      physics: defaultScrollPhysics,
      children: [const TotoSecretSection(), const SizedBox(height: 16)],
    );
  }
}
