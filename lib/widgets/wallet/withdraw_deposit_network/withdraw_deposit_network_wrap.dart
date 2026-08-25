// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../models/crypto/crypto_network.dart';

class WithdrawDepositNetworkWrap extends StatefulWidget {
  final RxInt selectedNetworkIndex;
  final List<CryptoNetwork> cryptoNetwork;
  final Function(int index, bool selected) onSelect;

  const WithdrawDepositNetworkWrap({
    super.key,
    required this.cryptoNetwork,
    required this.onSelect,
    required this.selectedNetworkIndex,
  });

  @override
  State<WithdrawDepositNetworkWrap> createState() =>
      _WithdrawDepositNetworkWrapState();
}

class _WithdrawDepositNetworkWrapState
    extends State<WithdrawDepositNetworkWrap> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'transfer_network'.tr,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: List.generate(widget.cryptoNetwork.length, (int index) {
              return FilterChip(
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                label: SizedBox(
                  height: 32,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text(widget.cryptoNetwork[index].name)],
                  ),
                ),
                side: BorderSide(
                  color: widget.selectedNetworkIndex.value == index
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                selected: widget.selectedNetworkIndex.value == index,
                onSelected: widget.cryptoNetwork[index].withdrawEnable
                    ? (bool selected) {
                        if (selected) {
                          widget.onSelect(index, selected);
                        }
                      }
                    : null,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
