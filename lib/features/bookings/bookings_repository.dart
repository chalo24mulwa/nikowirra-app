import '../../core/api_client.dart';
import 'models.dart';

/// All calls here hit the shared WIRRA backend directly — see
/// src/app/api/bookings/route.ts, src/app/api/bookings/[id]/status/route.ts
/// and src/app/api/bookings/[id]/review/route.ts on the website for the
/// exact request/response shapes.
class BookingsRepository {
  BookingsRepository._();
  static final instance = BookingsRepository._();

  /// Server branches by role: a CUSTOMER gets their requests' bookings, a
  /// PROFESSIONAL gets bookings assigned to them — same endpoint either way.
  Future<List<Booking>> list() async {
    final res = await ApiClient.instance.dio.get('/api/bookings');
    return (res.data['bookings'] as List<dynamic>)
        .map((b) => Booking.fromJson(b as Map<String, dynamic>))
        .toList();
  }

  /// Professional-only. Allowed transitions (enforced server-side too):
  /// CONFIRMED -> IN_PROGRESS | CANCELLED, IN_PROGRESS -> COMPLETED | CANCELLED.
  Future<void> updateStatus(String bookingId, String status) async {
    await ApiClient.instance.dio.post('/api/bookings/$bookingId/status', data: {'status': status});
  }

  /// Customer-only, and only once the booking is COMPLETED and has no
  /// review yet (server rejects otherwise).
  Future<void> submitReview(String bookingId, {required int rating, String? comment}) async {
    await ApiClient.instance.dio.post('/api/bookings/$bookingId/review', data: {
      'rating': rating,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    });
  }
}
