import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Phase 1 placeholder screen: proves the branded shell runs on both
/// Android and Windows. Real screens (auth, dashboards, etc.) land in
/// later phases per lib/features/*.
class BrandedHome extends StatelessWidget {
  const BrandedHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: WirraColors.heroGradient),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/logo.png', width: 260),
                const SizedBox(height: 24),
                const Text(
                  'NikoWirra',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Kenya's trusted marketplace, now in your pocket.",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
