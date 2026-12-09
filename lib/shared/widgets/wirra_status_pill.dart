import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';

/// Matches ProfessionalCard.tsx's online/offline pill: a tiny dot + label,
/// green when online, muted navy when offline.
class WirraStatusPill extends StatelessWidget {
  final bool isOnline;
  const WirraStatusPill({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? const Color(0xFF15803D) : WirraColors.navyAlpha(0.4);
    final bg = isOnline ? const Color(0xFFDCFCE7) : WirraColors.navyAlpha(0.05);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(
            isOnline ? 'Online' : 'Offline',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}

/// Matches the website's verified-professional badge (BadgeCheck icon).
class WirraVerifiedBadge extends StatelessWidget {
  final double size;
  const WirraVerifiedBadge({super.key, this.size = 14});

  @override
  Widget build(BuildContext context) {
    return Icon(LucideIcons.badgeCheck, size: size, color: WirraColors.orange);
  }
}

/// Matches category-tag chips: `rounded-full bg-navy/5 text-navy/70`.
class WirraTagChip extends StatelessWidget {
  final String label;
  const WirraTagChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: WirraColors.navyAlpha(0.05), borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: WirraColors.navyAlpha(0.7))),
    );
  }
}
