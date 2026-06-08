import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_screen.dart';

void main() {
  runApp(
    // The ProviderScope activates Riverpod for your entire Flutter app
    const ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TaskScreen(),
      ),
    ),
  );
}