import 'parking.dart';

class Booking {
  Parking parking;
  String spot;
  int duration;
  double totalPrice;
  Booking({
    required this.parking,
    required this.spot,
    required this.duration,
    required this.totalPrice,
  });
}