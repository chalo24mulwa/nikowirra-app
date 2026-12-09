import 'package:flutter/material.dart';

/// Shown instead of a screen's empty-state when the initial load itself
/// failed (offline, timeout, server error) — so that genuinely having no
/// data is never confused with having failed to check.
class LoadErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const LoadErrorView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 100),
        const Icon(Icons.cloud_off, size: 40, color: Colors.grey),
        const SizedBox(height: 12),
        const Center(child: Text("Couldn't load this. Check your connection and try again.")),
        const SizedBox(height: 12),
        Center(child: OutlinedButton(onPressed: onRetry, child: const Text('Retry'))),
      ],
    );
  }
}
