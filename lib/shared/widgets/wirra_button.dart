import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Website button convention: there is no Button.tsx component — every
/// button is one of three inline Tailwind patterns, always pill-shaped
/// (`rounded-full`), repeated everywhere:
///  - primary: `wira-gradient-cta` (orange->gold) with navy text, for the
///    main call-to-action on a screen.
///  - outline: `border border-white/30 text-white`, for a CTA on a dark
///    (hero/gradient) background.
///  - ghost: `text-navy hover:bg-navy/5`, for a secondary/tertiary action.
enum WirraButtonVariant { primary, outline, ghost }

class WirraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final WirraButtonVariant variant;
  final IconData? icon;
  final bool expand;
  final bool loading;

  const WirraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WirraButtonVariant.primary,
    this.icon,
    this.expand = false,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final onPressed = loading ? null : this.onPressed;
    final content = loading
        ? SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: _foreground),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: _foreground), const SizedBox(width: 8)],
              Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: _foreground)),
            ],
          );

    final button = switch (variant) {
      WirraButtonVariant.primary => Material(
          // Ink only reliably paints its decoration when it can find a
          // Material ancestor to paint onto — wrapping it here guarantees
          // that regardless of how deeply this button ends up nested
          // (e.g. inside a WirraCard inside a ListView), instead of
          // silently losing its gradient when that search comes up short.
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              gradient: onPressed == null ? null : WirraColors.ctaGradient,
              color: onPressed == null ? WirraColors.navy.withValues(alpha: 0.1) : null,
              borderRadius: BorderRadius.circular(WirraSurface.pillRadius),
            ),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(WirraSurface.pillRadius),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), child: content),
            ),
          ),
        ),
      WirraButtonVariant.outline => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(WirraSurface.pillRadius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(WirraSurface.pillRadius),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), child: content),
          ),
        ),
      WirraButtonVariant.ghost => InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(WirraSurface.pillRadius),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: content),
        ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Color get _foreground => switch (variant) {
        WirraButtonVariant.primary => WirraColors.navy,
        WirraButtonVariant.outline => Colors.white,
        WirraButtonVariant.ghost => WirraColors.navy,
      };
}
