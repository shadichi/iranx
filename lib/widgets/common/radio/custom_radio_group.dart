// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'custom_radio_button.dart';

/// Use this parent of the [CustomRadioButton]s Widget to prevent multiplate selection
class CustomRadioGroup<T> extends StatelessWidget {
  final T groupValue;
  final ValueChanged<T> onChanged;
  final List<CustomRadioButton> radioButtons;

  const CustomRadioGroup({
    super.key,
    required this.onChanged,
    required this.groupValue,
    required this.radioButtons,
  });

  @override
  Widget build(BuildContext context) {
    return RadioGroup(
      groupValue: groupValue,
      onChanged: (T? val) {
        if (val != null) onChanged(val);
      },
      child: Column(
        children: List.generate(
          radioButtons.length,
          (index) => radioButtons[index],
        ),
      ),
    );
  }
}
