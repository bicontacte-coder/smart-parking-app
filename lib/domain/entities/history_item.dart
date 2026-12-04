import 'package:smart_parking_app/domain/entities/booking.dart';

class HistoryItem {
  final Booking booking;
  final DateTime date;
  final String status;

  HistoryItem({
    required this.booking,
    required this.date,
    required this.status,
  });
}
