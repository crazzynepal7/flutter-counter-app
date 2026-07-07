import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'task_provider.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Using final and Provider
    final provider = context.watch<CounterProvider>();
    final state = provider.state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advanced Dart Counter'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text(
              'Current Counter Value:',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            Text(
              '${state.value}',
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
            ),
            
            // Debugging Practice: 
            // 1. Put a breakpoint on the line below.
            // 2. Add 'state.lastChanged' to your Watch List.
            // 3. Notice it starts as null, then changes when you click 'Plus'.
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Year: ${state.lastChanged?.year ?? "N/A"}',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
              ),
            ),

            const SizedBox(height: 20),

            // Control Flow in Collections (if)
            if (state.totalChanges > 0)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Chip(
                  label: Text('Last change: ${state.lastChanged?.toString().split('.').first ?? "N/A"}'),
                  backgroundColor: Colors.amber.shade100,
                ),
              ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => context.read<CounterProvider>().decrement(),
                  child: const Text('Minus'),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  onPressed: () => context.read<CounterProvider>().increment(),
                  child: const Text('Plus'),
                ),
              ],
            ),

            const Divider(height: 60),
            const Text('Action History:', style: TextStyle(fontWeight: FontWeight.bold)),
            
            // Control Flow in Collections (for and if)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  for (var log in provider.history.reversed.take(5))
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.history, size: 16),
                      title: Text(log),
                    ),
                  if (provider.history.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No actions yet.', style: TextStyle(fontStyle: FontStyle.italic)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<CounterProvider>().reset(),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
