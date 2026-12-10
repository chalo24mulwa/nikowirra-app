import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/tawk_config.dart';
import '../../core/theme.dart';

/// Floating live-chat bubble — the app's equivalent of the website's
/// Tawk.to widget (same account/property, see core/tawk_config.dart).
/// Opens the direct chat link in the system browser; Tawk.to has no
/// Flutter SDK, and this avoids adding a WebView dependency that isn't
/// even officially supported on Windows.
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
        mode: LaunchMode.externalApplication,
      ),
      child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
    );
  }
}
