import 'package:flutter/foundation.dart';

// --- Typedef ---
typedef HistoryList = List<String>;

// --- Enum ---
enum CounterAction { increment, decrement, reset }

// --- Abstract Class ---
abstract class CounterBase {
  int get value;
  int get totalChanges;
}

// --- Mixin ---
mixin AppLogger {
  void log(String message) {
    if (kDebugMode) {
      print('[CounterApp] $message');
    }
  }
}

// --- Class with final, Null Safety, and Factory Method ---
class CounterState implements CounterBase {
  @override
  final int value;
  @override
  final int totalChanges;
  final DateTime? lastChanged; // Nullable type

  const CounterState({
    required this.value,
    required this.totalChanges,
    this.lastChanged,
  });

  // Factory Method
  factory CounterState.initial() {
    return const CounterState(value: 0, totalChanges: 0);
  }

  // Generics example
  T fold<T>(T Function(int v, int c) folder) {
    return folder(value, totalChanges);
  }
}

// --- Extension Method ---
extension CounterStateExtension on CounterState {
  String get summary => 'Value: $value, Changes: $totalChanges';
}

// --- Provider implementing Abstract class and using Mixin ---
class CounterProvider extends ChangeNotifier with AppLogger {
  CounterState _state = CounterState.initial();
  final HistoryList _history = [];

  CounterState get state => _state;
  HistoryList get history => List.unmodifiable(_history);

  int get value => _state.value;
  int get totalChanges => _state.totalChanges;

  void _applyAction(CounterAction action) {
    int newValue = _state.value;
    
    // Control Flow
    switch (action) {
      case CounterAction.increment:
        newValue++;
      case CounterAction.decrement:
        newValue--;
      case CounterAction.reset:
        newValue = 0;
    }

    _state = CounterState(
      value: newValue,
      totalChanges: _state.totalChanges + 1,
      lastChanged: DateTime.now(),
    );
    
    _history.add('${action.name.toUpperCase()} performed at ${_state.lastChanged}');
    log('State updated to ${action.name}: $newValue');
    notifyListeners();
  }

  void increment() => _applyAction(CounterAction.increment);
  void decrement() => _applyAction(CounterAction.decrement);
  void reset() => _applyAction(CounterAction.reset);
}
