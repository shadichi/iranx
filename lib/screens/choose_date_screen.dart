// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:dual_custom_date_picker/custom_date_picker.dart';
import 'package:dual_custom_date_picker/utils/enums/picker_mode.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/routes/app_navigator.dart';
import '/../res/common/button_style.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_scaffold.dart';

class ChooseDateScreen extends StatefulWidget {
  final DateTime? initialDate;
  final DateTime? lastDate;
  final DateTime? currentMonth;
  final String? origin;
  final String? destination;
  final bool isReturnSelection;
  final bool needToLoadPrices;

  final PickerMode datePickerMode;
  final bool fixedMode;
  final (DateTime?, DateTime?)? selectedDates;

  final PickerType datePickerType;

  const ChooseDateScreen({
    super.key,
    this.initialDate,
    this.lastDate,
    this.currentMonth,
    this.origin,
    this.destination,
    this.isReturnSelection = false,
    this.needToLoadPrices = false,
    this.datePickerMode = PickerMode.single,
    this.fixedMode = true,
    this.selectedDates,
    this.datePickerType = PickerType.jalali,
  });

  @override
  State<ChooseDateScreen> createState() => _ChooseDateScreenState();
}

class _ChooseDateScreenState extends State<ChooseDateScreen> {
  late DateTime currentMonth;
  List<String>? prices;

  DateTime? selectedStartDate;
  DateTime? selectedEndDate;

  late PickerMode datePickerMode;
  late PickerType pickerType;

  //if page exist in memory setState is called
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void initState() {
    initVariables();
    super.initState();
  }

  void initVariables() {
    datePickerMode = widget.datePickerMode;
    pickerType = widget.datePickerType;
    currentMonth = widget.currentMonth ?? DateTime.now();
    selectedStartDate = widget.selectedDates?.$1;
    selectedEndDate = widget.selectedDates?.$2;
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      appBar: AppBar(
        title: Text(
          'select_date'.tr,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        bottom: const BottomAppBarSection(isDivider: true),
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => AppNavigator.pop(),
          icon: const Icon(Icons.close),
        ),
      ),
      bottomSheet: FilledButton(
        style: buttonStyle,
        onPressed:
            (datePickerMode == PickerMode.single &&
                    selectedStartDate == null) ||
                (datePickerMode == PickerMode.range &&
                    (selectedStartDate == null || selectedEndDate == null))
            ? null
            : () {
                AppNavigator.pop(
                  result: datePickerMode == PickerMode.range
                      ? (selectedStartDate, selectedEndDate)
                      : selectedStartDate,
                );
              },
        child: Text('choose'.tr),
      ),
      bodyBuilder: (BuildContext context) => ListView(
        shrinkWrap: true,
        children: [
          CustomDatePicker(
            currentMonth: currentMonth,
            prices: prices,
            initialDate: widget.initialDate,
            lastDate: widget.lastDate,
            datePickerMode: datePickerMode,
            rangeDates: widget.selectedDates,
            datePickerType: pickerType,
            fixedMode: widget.fixedMode,
            needToShowSelectedDaysBox: false,
            onDateSelected: (date) {
              setState(() {
                selectedStartDate = date;
              });
            },
            onRangeDateSelected: (startDate, endDate) {
              setState(() {
                selectedStartDate = startDate;
                selectedEndDate = endDate;
              });
            },
            onClearEndDate: () {
              setState(() {
                selectedEndDate = null;
              });
            },
            onChangePickerMode: (PickerMode mode) {
              setState(() {
                datePickerMode = mode;
              });
            },
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}
