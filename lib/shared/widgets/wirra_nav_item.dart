import 'package:flutter/widgets.dart';

/// One entry in a role's dashboard nav (mirrors a `{ href, label, icon }`
/// entry in the website's src/app/dashboard/layout.tsx link arrays).
class WirraNavItem {
  final String label;
  final IconData icon;
  final WidgetBuilder builder;

  const WirraNavItem({required this.label, required this.icon, required this.builder});
}
