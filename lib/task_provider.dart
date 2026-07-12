import 'package:flutter/foundation.dart';

// --- Typedef ---
typedef HistoryList = List<String>;

// --- Class Modifiers: Sealed Class ---
// 'sealed' ensures the compiler knows ALL possible subclasses.
// This is perfect for State or Actions.
sealed class CounterAction {}

final class Increment extends CounterAction {}

final class Decrement extends CounterAction {}

final class Reset extends CounterAction {}

// --- Class Modifiers: Interface Class ---
// 'interface' means others can 'implement' this, but not 'extend' it.
abstract interface class CounterBase {
  int get value;
  int get totalChanges;
}

// --- Class Modifiers: Mixin Class ---
// 'mixin class' can be used as both a regular class and a mixin.
mixin class AppLogger {
  void log(String message) {
    if (kDebugMode) print('[CounterApp] $message');
  }
}

// --- Class Modifiers: Final Class ---
// 'final' prevents this class from being inherited outside this file.
final class CounterState implements CounterBase {
  @override
  final int value;
  @override
  final int totalChanges;
  final DateTime? lastChanged;

  const CounterState({
    required this.value,
    required this.totalChanges,
    this.lastChanged,
  });

  factory CounterState.initial() => const CounterState(value: 0, totalChanges: 0);

  // --- Records ---
  // A record allows returning multiple values without a custom class.
  (int, int) get stats => (value, totalChanges);
}

class CounterProvider extends ChangeNotifier with AppLogger {
  CounterState _state = CounterState.initial();
  final HistoryList _history = [];

  CounterState get state => _state;
  HistoryList get history => List.unmodifiable(_history);

  // --- Switch Expression & Pattern Matching ---
  void handleAction(CounterAction action) {
    // A Switch Expression is concise and MUST be exhaustive (handle all cases).
    final int newValue = switch (action) {
      Increment() => _state.value + 1,
      Decrement() => _state.value - 1,
      Reset()     => 0,
    };

    _state = CounterState(
      value: newValue,
      totalChanges: _state.totalChanges + 1,
      lastChanged: DateTime.now(),
    );

    // --- Pattern Matching with Records ---
    // Destructuring the record into local variables 'val' and 'count'
    final (val, count) = _state.stats;
    
    _history.add('Change #$count: Value is now $val');
    log('State updated via ${action.runtimeType}: $val');
    notifyListeners();
  }

  // Simplified methods using the new Action classes
  void increment() => handleAction(Increment());
  void decrement() => handleAction(Decrement());
  void reset() => handleAction(Reset());
}
