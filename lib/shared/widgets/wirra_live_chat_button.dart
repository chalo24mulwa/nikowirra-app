import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/tawk_config.dart';
import '../../core/theme.dart';

/// Floating live-chat bubble — the app's equivalent of the website's
/// Tawk.to widget (same account/property, see core/tawk_config.dart).
/// Tawk.to has no Flutter SDK, so this opens the direct chat link. On
/// Android/iOS it opens as an in-app Custom Tab (stays inside the app, no
/// switch to the browser); Windows has no in-app web view backend in
/// url_launcher, so it falls back to the system browser there.
class WirraLiveChatButton extends StatelessWidget {
  const WirraLiveChatButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isTawkConfigured) return const SizedBox.shrink();
    return FloatingActionButton(
      heroTag: 'wirra_live_chat',
      backgroundColor: WirraColors.navy,
      tooltip: 'Live chat with WIRRA support',
      onPressed: () => launchUrl(
        Uri.parse('https://tawk.to/chat/$kTawkPropertyId/$kTawkWidgetId'),
        mode: defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS
            ? LaunchMode.inAppWebView
            : LaunchMode.externalApplication,
      ),
      child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
    );
  }
}
