import 'parking_spot.dart';

class Parking {
  String name;
  String address;
  double latitude;
  double longitude;
  double price;
  int availableSpots;
  double rating;
  String image;
  List<ParkingSpot> spots = [];
  Parking({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.price,
    required this.availableSpots,
    required this.rating,
    required this.image,
    List<ParkingSpot>? spots,}) 
  {
  if (spots != null) {
    this.spots = spots;
  }
}
}