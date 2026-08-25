// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../global_configs.dart';
import '/../widgets/shimmer/base/custom_shimmer.dart';

class AccountInfoSectionShimmer extends StatelessWidget {
  const AccountInfoSectionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomShimmer(
      child: Column(
        children: [
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Card(
                    elevation: 0,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: const SizedBox(height: 40, width: 40),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: globalBorderRadius * 1.5,
                        ),
                        child: const SizedBox(height: 18, width: 100),
                      ),
                      const SizedBox(height: 4),
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: globalBorderRadius * 1.5,
                        ),
                        child: const SizedBox(height: 18, width: 100),
                      ),
                    ],
                  ),
                ],
              ),
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: globalBorderRadius * 1.5,
                ),
                child: const SizedBox(height: 25, width: 80),
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}
