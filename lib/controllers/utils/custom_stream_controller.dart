// Dart imports:
import 'dart:async';

class CustomStreamController<T> {
  final StreamController<T> _controller = StreamController<T>.broadcast();
  T? _lastValue;

  // Stream getter for listeners
  Stream<T> get stream => _controller.stream;

  // Getter for the last emitted value
  T? get lastValue => _lastValue;

  // Add new value to the stream and store it
  void addValue(T value) {
    _lastValue = value;
    _controller.add(value);
  }

  // Close the stream
  void dispose() {
    _controller.close();
  }
}

class CustomBehaviorSubjectController<T> {
  final StreamController<T> _controller = StreamController<T>.broadcast();

  T? _lastValue;

  // Expose the stream, but replay last value to new subscribers
  Stream<T> get stream async* {
    if (_lastValue != null) {
      yield _lastValue as T;
      // reset after replay
      _lastValue = null;
    }
    yield* _controller.stream;
  }

  T? get lastValue => _lastValue;

  void addValue(T value) {
    _lastValue = value;
    _controller.add(value);
  }

  void clear() {
    _lastValue = null;
  }

  void dispose() {
    _controller.close();
  }
}
