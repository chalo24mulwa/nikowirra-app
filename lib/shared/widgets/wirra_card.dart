import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Website card convention: `rounded-2xl border border-black/5 bg-white
/// shadow-sm`, with an optional `hover:-translate-y-0.5 hover:shadow-md`
/// lift when [onTap] is set (ProfessionalCard.tsx pattern), or a dashed
/// empty-state variant (`border-dashed border-black/15`).
class WirraCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool dashed;

  const WirraCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.dashed = false,
  });

  @override
  State<WirraCard> createState() => _WirraCardState();
}

class _WirraCardState extends State<WirraCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final decoration = widget.dashed
        ? BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(WirraSurface.radius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.15), width: 1),
          )
        : BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(WirraSurface.radius),
            border: WirraSurface.border,
            boxShadow: _pressed && widget.onTap != null ? WirraSurface.shadowMd : WirraSurface.shadow,
          );

    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      transform: _pressed && widget.onTap != null
          ? (Matrix4.identity()..translate(0.0, -2.0))
          : Matrix4.identity(),
      decoration: decoration,
      padding: widget.padding,
      child: widget.child,
    );

    if (widget.onTap == null) return card;
    return MouseRegion(
      onEnter: (_) => setState(() => _pressed = true),
      onExit: (_) => setState(() => _pressed = false),
      child: GestureDetector(onTap: widget.onTap, child: card),
    );
  }
}
