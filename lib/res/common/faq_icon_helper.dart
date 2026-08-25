// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../iconsax.dart';

//this class use for Strapi icon for FAQ screen
class FaqIconHelper {
  // Map of icon names to Iconsax icons
  static final Map<String, IconData> iconsMap = {
    "MoneyRecive": Iconsax.money_recive_linear,
    "MoneySend": Iconsax.money_send_linear,
    "DiscountShape": Iconsax.discount_shape_linear,
    "FingerCricle": Iconsax.finger_cricle_linear,
    "AddCircle": Iconsax.add_circle_linear,
    "AddSquare": Iconsax.add_square_linear,
    "Alarm": Iconsax.alarm_linear,
    "AlignHorizontally": Iconsax.align_horizontally_linear,
    "AlignLeft": Iconsax.align_left_linear,
    "AlignRight": Iconsax.align_right_linear,
    "AlignVertically": Iconsax.align_vertically_linear,
    "ArrangeVertical": Iconsax.arrow_3_linear,
    "ArrowRotateLeft": Iconsax.rotate_left_linear,
    "Bank": Iconsax.bank_linear,
    "Bitcoin": Iconsax.bitcoin_refresh_linear,
    "BitcoinCard": Iconsax.bitcoin_card_linear,
    "BuyCrypto": Iconsax.buy_crypto_linear,
    "Candle": Iconsax.candle_linear,
    "Candle2": Iconsax.candle_2_linear,
    "CardCoin": Iconsax.card_coin_linear,
    "Cardano": Iconsax.bitcoin_refresh_linear,
    "Chainlink": Iconsax.bitcoin_refresh_linear,
    "Chart": Iconsax.chart_linear,
    "Chart1": Iconsax.chart_1_linear,
    "Lock": Iconsax.lock_linear,
    "Wallet": Iconsax.wallet_linear,
    "Wallet3": Iconsax.wallet_3_linear,
  };

  // Method to retrieve the icon based on the icon name
  static IconData getIcon(String? iconName) {
    // Default to Iconsax.category if icon not found
    return iconsMap[iconName] ?? Iconsax.category_linear;
  }
}
