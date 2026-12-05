import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/parking.dart';
import '../../domain/entities/parking_spot.dart';

class FindMySpotScreen extends StatelessWidget {
  const FindMySpotScreen({super.key});
//--Parking Spot Widget
Widget buildParkingSpot(ParkingSpot spot, String reservedSpot) {
  Color spotColor;
  Color textColor = Colors.black;
  String spotIcon;
  if (spot.number == reservedSpot) {
    spotColor = Color(0xFF6200EE).withValues(alpha: 0.55);
    spotIcon = 'assets/spot-selected.svg';
    textColor = Colors.white;
  } else if (spot.isReserved) {
    spotColor = Color(0xFFD1C6DB).withValues(alpha: 0.55);
    spotIcon = 'assets/spot-occupied.svg';
  } else {
    spotColor = Colors.white.withValues(alpha: 0.55);
    spotIcon = 'assets/spot-available.svg';
  }
  return Container(
    width: 99,
    height: 41,
    decoration: BoxDecoration(
      color: spotColor,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Text(
          spot.number,
          style: TextStyle(
            fontSize: 16,
            color: textColor,
          ),
        ),
        SvgPicture.asset(
          spotIcon,
          width: 24,
          height: 24,
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    Booking booking = ModalRoute.of(context)!.settings.arguments as Booking;
    Parking parking = booking.parking;
    String reservedSpot = booking.spot;
    return Dialog(
      backgroundColor: Color(0xFFE6D8F0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      child: SizedBox(
        width: 350,
        height: 455,
        child: Stack(
          children: [
//--------- Close Button
            Positioned(
              top: 12,
              right: 12,
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
//--------- Entrance
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.arrow_downward, color: Color(0xFF6200EE), size: 18),
                  SizedBox(width: 4),
                  Text('Entrance', style: TextStyle(fontSize: 13, color: Color(0xFF712DF5))),
                ],
              ),
            ),
//--------- Exit
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.arrow_downward, color: Color(0xFF6200EE), size: 18),
                  SizedBox(width: 4),
                  Text('Exit', style: TextStyle(fontSize: 13, color: Color(0xFF712DF5))),
                ],
              ),
            ),
//--------- Parking Road
            Positioned(
              top: 30,
              bottom: 35,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 100,
                  height: double.infinity,
                  child: SvgPicture.asset('assets/road.svg', fit: BoxFit.fill),
                ),
              ),
            ),
//--------- Left Parking spots
            Positioned(
              top: 30,
              bottom: 35,
              left: 10,
              width: 90,
              child: Column(
                children: [
                  for (ParkingSpot spot in parking.spots)
                    if (spot.number.startsWith('B'))
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.5),
                          child: buildParkingSpot(spot, reservedSpot),
                        ),
                      ),
                ],
              ),
            ),
//--------- Right Parking spots
            Positioned(
              top: 30,
              bottom: 35,
              right: 10,
              width: 90,
              child: Column(
                children: [
                  for (ParkingSpot spot in parking.spots)
                    if (spot.number.startsWith('A'))
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 2.5),
                          child: buildParkingSpot(spot, reservedSpot),
                        ),
                      ),
                ],
              ),
            ),
//**--------- Indoor Route

Positioned.fill(
  child: IgnorePointer(
    child: LayoutBuilder(
      builder: (context, constraints) {
        bool isLeft = reservedSpot.startsWith('B');
        List<ParkingSpot> sideSpots = parking.spots
            .where((spot) => spot.number.startsWith(isLeft ? 'B' : 'A'))
            .toList();
        int index = sideSpots.indexWhere((spot) => spot.number == reservedSpot);
        if (index == -1) return SizedBox.shrink();
        double centerX = constraints.maxWidth / 2 - 1.5;
        double rowHeight = (constraints.maxHeight - 30 - 35) / sideSpots.length;
        double targetY = 30 + (index + 0.5) * rowHeight;
        return Stack(
          children: [
//---------- Vertical Line
            Positioned(
              top: 32,
              left: centerX - 3,
              child: Container(
                width: 6,
                height: targetY - 30,
                color: Color(0xFFB34FF5),
              ),
            ),
//--------- Horizontal Line
            Positioned(
              top: targetY - 3,
              left: isLeft ? 100 : centerX - 2,
              child: Container(
                width: isLeft ? centerX - 98 : constraints.maxWidth - 98 - centerX,
                height: 6,
                color: Color(0xFFB34FF5),
              ),
            ),
          ],
        );
      },
    ),
  ),
),
//--------- User Position
            Positioned(
              top: 18,
              left: 0,
              right: 3,
              child: Center(
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Color(0xFF4285F4),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            ),



          ],
        ),
      ),
    );
  }
}