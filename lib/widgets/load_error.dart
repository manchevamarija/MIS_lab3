import 'package:flutter/material.dart';

class LoadError extends StatelessWidget {
  final VoidCallback retry;
  const LoadError(this.retry, {super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Неуспешно вчитување.', textAlign: TextAlign.center),
          TextButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Повторно вчитување'),
          ),
        ],
      ),
    ),
  );
}
