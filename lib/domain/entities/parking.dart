import 'parking_spot.dart';

class Parking {
  String? id;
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
    this.id,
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
//-- JSON to Parking
factory Parking.fromJson(Map<String, dynamic> json) {
  return Parking(
    id: json['id'],
    name: json['name'],
    address: json['address'],
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    price: (json['price'] as num).toDouble(),
    availableSpots: json['availableSpots'],
    rating: (json['rating'] as num).toDouble(),
    image: json['image'],
  );
}
}