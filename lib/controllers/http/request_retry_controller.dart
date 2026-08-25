// Dart imports:
import 'dart:async';

/*
* Retry asynchronous request functionality.
* This is often useful to avoid crashing on intermittent errors such as broken connections or temporarily overloaded servers.
* Defaults to 8 attempts, sleeping as following after 1st, 2nd, 3rd, ..., 7th attempt:
* 1- 400 ms
* 2- 800 ms
* 3- 1600 ms
* 4- 3200 ms
* 5- 6400 ms
* 6- 12800 ms
* 7- 25600 ms
*/
class RequestRetryController {
  static const int maxAttempts = 5;

  Duration initialDelay = const Duration(milliseconds: 400);

  Future<T> retry<T>(Future<T> Function() apiCall) async {
    int attempt = 0;

    Future<T> retryFunction() async {
      attempt++;

      try {
        return await apiCall();
      } catch (error) {
        if (attempt < maxAttempts) {
          // Calculate delay based on attempt number
          final delay = initialDelay * (1 << (attempt - 1));

          // Sleep before the next attempt
          await Future.delayed(delay);

          // Retry
          return await retryFunction();
        } else {
          // Max attempts reached, throw the error
          rethrow;
        }
      }
    }

    return await retryFunction();
  }
}
