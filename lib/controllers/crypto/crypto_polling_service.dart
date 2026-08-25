// Dart imports:
import 'dart:async';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/key/all_controllers_key.dart';
import '../utils/custom_stream_controller.dart';
import '/../models/crypto/crypto.dart';
import 'trade_controller.dart';

class CryptoPollingService {
  final String symbol;

  CryptoPollingService({required this.symbol});

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  //all variables
  Timer? _timer;
  bool _isDisposed = false;

  final CustomStreamController<Crypto?> _streamController =
      CustomStreamController<Crypto?>();

  final RxBool isPollingLoading = false.obs;

  //all getters
  CustomStreamController<Crypto?> get streamController => _streamController;

  Future<void> startPolling() async {
    try {
      // Initial request
      //final crypto = await tradeController.getCryptoDetails(symbol: symbol);
      if (_isDisposed) return;

      // Calculate next one-min interval
      final serverTimestamp =
          DateTime.now(); // Replace with real timestamp if available
      final startTime = _getNextFullMinute(serverTimestamp);
      final initialDelay = startTime.difference(DateTime.now());

      customLogger.info(
        'Next poll scheduled at $startTime (${initialDelay.inSeconds} seconds from now)',
      );

      // Delay until first interval
      await Future.delayed(initialDelay);

      // Start periodic polling
      _timer = Timer.periodic(
        Duration(seconds: TradeController.cryptoPollingDelayInSeconds),
        (timer) async {
          customLogger.info(
            'Polling started with current timestamp: ${DateTime.now()}',
          );
          if (_isDisposed) return;

          //set loading to true to update ui
          isPollingLoading.value = true;

          final updatedCrypto = await tradeController.getCryptoDetails(
            symbol: symbol,
          );
          //stream the updated crypto value
          _streamController.addValue(updatedCrypto);

          //set loading to false to update ui
          isPollingLoading.value = false;
        },
      );
    } catch (e) {
      // Handle errors
      _streamController.addValue(null);
      customLogger.error('Error during initial polling setup: $e');
      isPollingLoading.value = false;
    }
  }

  // Stop polling
  void stopPolling() {
    customLogger.info('Polling stopped');
    _timer?.cancel();
    _isDisposed = true;
    _streamController.dispose();
  }

  // Helper: Get next even 1-minute boundary/// Returns a [DateTime] representing the start of the minute immediately
  /// following the given [now] time.
  ///
  /// For example, if [now] is 15:18:14.750, it will return 15:19:00.000.
  /// If [now] is 15:18:00.000, it will return 15:19:00.000.
  DateTime _getNextFullMinute(DateTime now) {
    // Create a DateTime object representing the start of the current minute.
    // This effectively truncates seconds, milliseconds, and microseconds.
    final startOfCurrentMinute = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      0, // Set seconds to 0
      0, // Set milliseconds to 0
      0, // Set microseconds to 0
    );

    // Add one minute to get the start of the next minute.
    return startOfCurrentMinute.add(const Duration(minutes: 1));
  }
}
