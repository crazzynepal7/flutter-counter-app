import 'package:flutter/foundation.dart';

// 1. The Blueprint to hold both the counter and the change log
class CounterState {
  final int value;
  final int totalChanges;

  CounterState({required this.value, required this.totalChanges});
}

// 2. The Provider (ChangeNotifier) Engine
class CounterProvider extends ChangeNotifier {
  int _value = 0;
  int _totalChanges = 0;

  int get value => _value;
  int get totalChanges => _totalChanges;

  // Action: Increment value and log the change
  void increment() {
    _value++;
    _totalChanges++;
    notifyListeners();
  }

  // Action: Decrement value and log the change
  void decrement() {
    _value--;
    _totalChanges++;
    notifyListeners();
  }

  // Action: Reset value back to zero and log the change
  void reset() {
    _value = 0;
    _totalChanges++;
    notifyListeners();
  }
}
