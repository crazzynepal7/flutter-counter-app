import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. The Blueprint to hold both the counter and the change log
class CounterState {
  final int value;
  final int totalChanges;

  CounterState({required this.value, required this.totalChanges});
}

// 2. The Riverpod Notifier Engine
class CounterNotifier extends Notifier<CounterState> {

  @override
  CounterState build() {
    return CounterState(value: 0, totalChanges: 0);
  }

  // Action: Increment value and log the change
  void increment() {
    state = CounterState(
      value: state.value + 1,
      totalChanges: state.totalChanges + 1,
    );
  }

  // Action: Decrement value and log the change
  void decrement() {
    state = CounterState(
      value: state.value - 1,
      totalChanges: state.totalChanges + 1,
    );
  }

  // Action: Reset value back to zero and log the change
  void reset() {
    state = CounterState(
      value: 0,
      totalChanges: state.totalChanges + 1,
    );
  }
}

// 3. The Global Provider matching your current file import
final counterProvider = NotifierProvider<CounterNotifier, CounterState>(() {
  return CounterNotifier();
});