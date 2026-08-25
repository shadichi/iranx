// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';

class ProfileCryptoWalletSectionShimmer extends StatelessWidget {
  const ProfileCryptoWalletSectionShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: globalBorderRadius * 2.5),
      child: SizedBox(height: 64, width: width),
    );
  }
}
