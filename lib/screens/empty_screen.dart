// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../widgets/common/custom_scaffold.dart';

class EmptyScreen extends StatelessWidget {
  const EmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: null,
      isSafeAreaBottom: false,
      bodyBuilder: (context) => Container(color: theme.colorScheme.surface),
    );
  }
}
