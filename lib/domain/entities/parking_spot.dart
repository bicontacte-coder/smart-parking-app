class ParkingSpot {
  String? id;
  String number;
  bool isReserved;
  bool isOccupied;
  ParkingSpot({
    this.id,
    required this.number,
    required this.isReserved,
    this.isOccupied = false,
  });

  bool get isUnavailable => isReserved || isOccupied;

  factory ParkingSpot.fromJson(Map<String, dynamic> json) {
    final n = int.parse(json['spotNumber'].toString());
    final number = n <= 10
        ? 'A${n.toString().padLeft(2, '0')}'
        : 'B${(n - 10).toString().padLeft(2, '0')}';
    return ParkingSpot(
      id: json['id'],
      number: number,
      isReserved: json['isReserved'],
      isOccupied: json['isOccupied'],
    );
  }
}