import 'package:flutter/material.dart';
import '../../features/dashboard/role_router.dart';
import 'wirra_live_chat_button.dart';

/// Common layout for auth screens: logo header + centered card, matching
/// the website's /login, /register, /verify page structure.
class BrandedScaffold extends StatelessWidget {
  final String title;
  final Widget child;

  const BrandedScaffold({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => goHome(context),
                        child: Image.asset('assets/logo.png', height: 48),
                      ),
                      const SizedBox(height: 32),
                      Text(title, style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 16),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const Positioned(bottom: 16, right: 16, child: WirraLiveChatButton()),
      ],
    );
  }
}
