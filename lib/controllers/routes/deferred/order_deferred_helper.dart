// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../screens/profile/payments_screen.dart' deferred as payments_screen;
import '/../screens/swap_screen.dart' deferred as swap_screen;
import 'deferred_loader_helper.dart';

import '/../screens/profile/order_list_screen.dart'
    deferred as order_list_screen;

import '/../screens/profile/order_details_screen.dart'
    deferred as order_details_screen;

import '/../screens/tether_gold/tether_gold_screen.dart'
    deferred as tether_gold_screen;

class OrderDeferredHelper {
  final orderListScreen = DeferredLoader<OrderListScreenFactory>(
    () => order_list_screen.loadLibrary(),
    () =>
        ({String? source}) => order_list_screen.OrderListScreen(),
  );

  final orderDetailScreen = DeferredLoader<OrderDetailsScreenFactory>(
    () => order_details_screen.loadLibrary(),
    () =>
        ({required String orderId}) =>
            order_details_screen.OrderDetailsScreen(orderId: orderId),
  );

  final paymentScreen = DeferredLoader(
    () => payments_screen.loadLibrary(),
    () =>
        () => payments_screen.PaymentsScreen(),
  );

  final swapScreen = DeferredLoader<SwapScreenFactory>(
    () => swap_screen.loadLibrary(),
    () =>
        ({String? source}) => swap_screen.SwapScreen(source: source),
  );

  final tetherGoldScreen = DeferredLoader<TetherGoldScreenFactory>(
    () => tether_gold_screen.loadLibrary(),
    () =>
        ({String? source}) =>
            tether_gold_screen.TetherGoldScreen(source: source),
  );
}

typedef SwapScreenFactory = Widget Function({String? source});

typedef OrderListScreenFactory = Widget Function({String? source});

typedef TetherGoldScreenFactory = Widget Function({String? source});

typedef OrderDetailsScreenFactory = Widget Function({required String orderId});
