import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';

/// A small floating "back to top" button that fades in once [controller]
/// has scrolled past [showAfter] pixels, and animates back to the top of
/// the list on tap. Position it in a Stack alongside the scrollable list —
/// it has no opinion on where on screen it sits.
class ScrollToTopButton extends StatefulWidget {
  final ScrollController controller;
  final double showAfter;

  const ScrollToTopButton({super.key, required this.controller, this.showAfter = 400});

  @override
  State<ScrollToTopButton> createState() => _ScrollToTopButtonState();
}

class _ScrollToTopButtonState extends State<ScrollToTopButton> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = widget.controller.hasClients && widget.controller.offset > widget.showAfter;
    if (shouldShow != _visible) setState(() => _visible = shouldShow);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !_visible,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: FloatingActionButton.small(
          heroTag: 'scrollToTop_${widget.controller.hashCode}',
          backgroundColor: WirraColors.navy,
          onPressed: () => widget.controller.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
          child: const Icon(LucideIcons.arrowUp, color: Colors.white),
        ),
      ),
    );
  }
}
