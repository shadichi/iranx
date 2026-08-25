// Flutter imports:
import 'package:flutter/material.dart';

class AccountInfoItem extends StatelessWidget {
  final String title;
  final String value;
  final bool needLTRAlignment;

  const AccountInfoItem({
    super.key,
    required this.title,
    required this.value,
    this.needLTRAlignment = false,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(
            title,
            textAlign: TextAlign.start,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            textAlign: needLTRAlignment ? TextAlign.end : TextAlign.start,
            value,
            style: theme.textTheme.titleMedium,
          ),
        ),
      ],
    );
  }
}
