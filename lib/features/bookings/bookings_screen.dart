import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme.dart';
import '../../shared/widgets/load_error_view.dart';
import '../../shared/widgets/wirra_app_bar.dart';
import '../../shared/widgets/wirra_button.dart';
import '../../shared/widgets/wirra_card.dart';
import '../auth/auth_controller.dart';
import '../professional_profile/professional_profile_screen.dart';
import 'bookings_repository.dart';
import 'models.dart';

/// One screen for both roles — GET /api/bookings already branches
/// server-side by who's asking: a CUSTOMER's bookings arrive with the
/// professional's contact and (once COMPLETED) a "leave a review" action;
/// a PROFESSIONAL's bookings arrive with the customer's contact and
/// status-update controls. This widget just renders whichever fields are
/// present and gates the role-specific action off the signed-in user's
/// role, matching how the website splits the same Booking shape across
/// CustomerBookingsList.tsx and ProfessionalBookingsList.tsx.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => BookingsScreenState();
}

class BookingsScreenState extends State<BookingsScreen> {
  List<Booking> _bookings = [];
  bool _loading = true;
  bool _loadError = false;
  String? _updatingId;

  bool get _isProfessional => AuthController.instance.user?.role == 'PROFESSIONAL';

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => _loadError = false);
    try {
      final bookings = await BookingsRepository.instance.list();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  Future<void> _updateStatus(Booking booking, String next) async {
    setState(() => _updatingId = booking.id);
    try {
      await BookingsRepository.instance.updateStatus(booking.id, next);
      await refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update the booking. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _updatingId = null);
    }
  }

  Future<void> _leaveReview(Booking booking) async {
    final result = await showDialog<_ReviewResult>(
      context: context,
      builder: (_) => const _ReviewDialog(),
    );
    if (result == null) return;
    try {
      await BookingsRepository.instance.submitReview(
        booking.id,
        rating: result.rating,
        comment: result.comment,
      );
      await refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not submit your review. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WirraAppBar(title: 'My Bookings'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError
              ? LoadErrorView(onRetry: refresh)
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_bookings.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          children: [
            const SizedBox(height: 120),
            Icon(LucideIcons.calendarCheck, size: 36, color: WirraColors.navyAlpha(0.3)),
            const SizedBox(height: 12),
            const Center(child: Text('No bookings yet.')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          final booking = _bookings[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _BookingCard(
              booking: booking,
              isProfessional: _isProfessional,
              updating: _updatingId == booking.id,
              onUpdateStatus: (next) => _updateStatus(booking, next),
              onLeaveReview: () => _leaveReview(booking),
            ),
          );
        },
      ),
    );
  }
}

/// (background, foreground) — matches the website's STATUS_STYLES map.
(Color, Color) _statusColors(String status) => switch (status) {
      'CONFIRMED' => (const Color(0xFFDBEAFE), const Color(0xFF1D4ED8)),
      'IN_PROGRESS' => (const Color(0xFFFEF3C7), const Color(0xFFB45309)),
      'COMPLETED' => (const Color(0xFFDCFCE7), const Color(0xFF15803D)),
      'CANCELLED' => (const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
      _ => (WirraColors.navyAlpha(0.05), WirraColors.navyAlpha(0.6)),
    };

/// Professional-only next action for a given status, matching the
/// website's NEXT_ACTION map (CANCELLED is also allowed server-side but the
/// website's UI never offers it, so neither do we).
({String label, String next})? _nextAction(String status) => switch (status) {
      'CONFIRMED' => (label: 'Start job', next: 'IN_PROGRESS'),
      'IN_PROGRESS' => (label: 'Mark completed', next: 'COMPLETED'),
      _ => null,
    };

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final bool isProfessional;
  final bool updating;
  final ValueChanged<String> onUpdateStatus;
  final VoidCallback onLeaveReview;

  const _BookingCard({
    required this.booking,
    required this.isProfessional,
    required this.updating,
    required this.onUpdateStatus,
    required this.onLeaveReview,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (statusBg, statusFg) = _statusColors(booking.status);
    final contact = isProfessional ? booking.customer : booking.professional;
    final action = isProfessional ? _nextAction(booking.status) : null;

    return WirraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.categoryName, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    if (isProfessional)
                      Text(booking.description, style: textTheme.bodySmall)
                    else if (contact != null)
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProfessionalProfileScreen(professionalId: booking.professionalId),
                          ),
                        ),
                        child: Text(
                          'with ${contact.name}',
                          style: textTheme.bodySmall?.copyWith(
                            color: WirraColors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      booking.status.replaceAll('_', ' '),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusFg),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(booking.quotation.priceLabel, style: textTheme.titleMedium?.copyWith(fontSize: 14)),
                ],
              ),
            ],
          ),
          if (isProfessional && contact != null) ...[
            const SizedBox(height: 6),
            Text('Customer: ${contact.name}', style: textTheme.bodySmall),
          ],
          if (contact != null && (contact.phone != null || contact.email != null)) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                if (contact.phone != null)
                  _ContactLine(icon: LucideIcons.phone, text: contact.phone!),
                if (contact.email != null)
                  _ContactLine(icon: LucideIcons.mail, text: contact.email!),
              ],
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 12),
            WirraButton(
              label: updating ? 'Updating…' : action.label,
              variant: WirraButtonVariant.outline,
              onPressed: updating ? null : () => onUpdateStatus(action.next),
            ),
          ],
          if (!isProfessional && booking.status == 'COMPLETED') ...[
            const SizedBox(height: 10),
            if (booking.review != null)
              Row(
                children: [
                  Icon(LucideIcons.star, size: 14, color: WirraColors.gold),
                  const SizedBox(width: 4),
                  Text('You rated this job ${booking.review!.rating}/5', style: textTheme.bodySmall),
                ],
              )
            else
              GestureDetector(
                onTap: onLeaveReview,
                child: Text(
                  'Leave a review',
                  style: textTheme.bodyMedium?.copyWith(color: WirraColors.orange, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ContactLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: WirraColors.navyAlpha(0.5)),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ReviewResult {
  final int rating;
  final String? comment;
  const _ReviewResult(this.rating, this.comment);
}

/// Matches the website's inline ReviewForm — a 1-5 star picker plus an
/// optional comment, submitted as POST /api/bookings/{id}/review.
class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog();

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  int _rating = 5;
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rate this job'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (i) {
              final n = i + 1;
              return IconButton(
                padding: EdgeInsets.zero,
                onPressed: () => setState(() => _rating = n),
                icon: Icon(
                  LucideIcons.star,
                  color: n <= _rating ? WirraColors.gold : WirraColors.navyAlpha(0.15),
                ),
              );
            }),
          ),
          TextField(
            controller: _commentController,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'Optional comment…'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(
            _ReviewResult(_rating, _commentController.text.trim().isEmpty ? null : _commentController.text.trim()),
          ),
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
