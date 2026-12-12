import 'package:flutter/material.dart';
import '../../domain/entities/parking.dart';
import '../../domain/entities/parking_spot.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'payment_screen.dart';
import '../../domain/entities/booking_draft.dart';
import '../../core/constants/api_constants.dart';

class SelectParkingSpotScreen extends StatefulWidget {
  final Parking parking;
  const SelectParkingSpotScreen({super.key, required this.parking});
  @override
  State<SelectParkingSpotScreen> createState() {
    return _SelectParkingSpotScreenState();
  }
}

class _SelectParkingSpotScreenState extends State<SelectParkingSpotScreen> {
  ParkingSpot? selectedSpot;


//--Parking Spot Widget
Widget buildParkingSpot(ParkingSpot spot) {
  Color spotColor;
  Color textColor = Colors.black;
  String spotIcon;
  if (spot.isUnavailable) {
    spotColor = Color(0xFFD1C6DB).withValues(alpha: 0.55);
    spotIcon = 'assets/spot-occupied.svg';
  } else if (selectedSpot == spot) {
    spotColor = Color(0xFF6200EE).withValues(alpha: 0.55);
    spotIcon = 'assets/spot-selected.svg';
    textColor = Colors.white;
  } else {
    spotColor = Colors.white.withValues(alpha: 0.55);
    spotIcon = 'assets/spot-available.svg';
  }
  return GestureDetector(
    onTap: () {
      if (!spot.isUnavailable) {
        setState(() {
          selectedSpot = selectedSpot == spot ? null : spot;
        });
      }
    },
    child: Container(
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
    ),
  );
}
  late final Parking parking = widget.parking;
WebSocketChannel? parkingChannel;
StreamSubscription? parkingSubscription;

// Update parking spot states
void updateSpots(List data) {
  if (!mounted) return;
  final spots = data.map((s) => ParkingSpot.fromJson(s)).toList();
  final selectedId = selectedSpot?.id;
  setState(() {
    parking.spots = spots;
    parking.availableSpots = spots.where((s) => !s.isUnavailable).length;
    selectedSpot = null;
    for (final spot in spots) {
      if (spot.id == selectedId && !spot.isUnavailable) {
        selectedSpot = spot;
      }
    }
  });
}

// Retrieve initial parking spots
Future<void> loadSpots() async {
  try {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/parkings/${parking.id}/spots'),
    );
    if (response.statusCode == 200) {
      updateSpots(jsonDecode(response.body));
    }
  } catch (e) {
    debugPrint('Error loading spots: $e');
  }
  if (mounted) connectWebSocket();
}

// Receive real-time updates
void connectWebSocket() {
  parkingChannel = WebSocketChannel.connect(
    Uri.parse(ApiConstants.wsUrl),
  );
  parkingSubscription = parkingChannel!.stream.listen((message) {
    final data = jsonDecode(message);
    if (data['type'] != 'parking_update') return;
    for (final update in data['parkings']) {
      if (update['parkingId'] == parking.id && update['spots'] is List) {
        updateSpots(update['spots']);
      }
    }
  }, onError: (Object error) {
    debugPrint('WebSocket error: $error');
  });
}

@override
void initState() {
  super.initState();
  loadSpots();
}

@override
void dispose() {
  parkingSubscription?.cancel();
  parkingChannel?.sink.close();
  super.dispose();
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.45, -0.05),
                  end: Alignment(0.94, 0.05),
                  colors: [
                    Color(0xFF712DF5),
                    Color(0xFF8B13D0),
                  ],
                ),
              ),
                child: Stack(
                  children: [
//----------------- Main Container
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      bottom: 25,
                      child: Stack(
                          children: [

//----------------------------- Page Title and Back Button
                                Positioned(
                                  top: 35,
                                  left: 12,
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.maybePop(context);
                                        },
                                        child: Icon(
                                          Icons.arrow_back,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        'Select Parking Spot',
                                        style: TextStyle(
                                          fontSize: 24,
                                          color: Colors.white,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
//----------------------------- Second Container
                                Positioned(
                                  top: 73,
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(35),
                                    ),
                                  ),
                                ),
//----------------------------- Third Container
                                Positioned(
                                  top: 73,
                                  left: 0,
                                  right: 0,
                                  bottom: 75,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(35),
                                    ),
                                  ),
                                ),
//----------------------------- Parking Name
                                Positioned(
                                  top: 91,
                                  left: 0,
                                  right: 0,
                                  child: Text(
                                    parking.name,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
//----------------------------- Available Spots
                                Positioned(
                                  top: 124,
                                  left: 0,
                                  right: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.circle,
                                        size: 6,
                                        color: Color(0xFF16A34A),
                                      ),
                                      SizedBox(width: 7),
                                      Text(
                                        'spots available ${parking.availableSpots}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF16A34A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
//----------------------------- Separator Line
                                Positioned(
                                  top: 158,
                                  left: 17,
                                  right: 6,
                                  child: Container(
                                    height: 1,
                                    color: Colors.black.withValues(alpha: 0.25),
                                  ),
                                ),
//----------------------------- Parking Status signs
                                Positioned(
                                  top: 170,
                                  left: 20,
                                  right: 20,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Icon(Icons.circle, size: 7, color: Color(0xFF4C00FF)),
                                      Text(
                                        'Selected',
                                        style: TextStyle(fontSize: 16, color: Colors.grey),
                                      ),
                                      Icon(Icons.circle, size: 7, color: Color(0xFFC9C0D2)),
                                      Text(
                                        'Occupied',
                                        style: TextStyle(fontSize: 16, color: Colors.grey),
                                      ),
                                      Icon(Icons.circle, size: 7, color: Colors.white),
                                      Text(
                                        'Available',
                                        style: TextStyle(fontSize: 16, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
//----------------------------- Parking Layout Container
                                Positioned(
                                  top: 205,
                                  left: 23,
                                  right: 17,
                                  bottom: 100,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Color(0xFFE6D8F0).withValues(alpha: 0.55),
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                  ),
                                ),
//----------------------------- Entrance
                                Positioned(
                                  top: 209,
                                  left: 0,
                                  right: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_downward,
                                        color: Color(0xFF6200EE),
                                        size: 18,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Entrance',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF712DF5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
//----------------------------- Exit
                                Positioned(
                                  bottom: 115,
                                  left: 0,
                                  right: 0,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.arrow_downward,
                                        color: Color(0xFF6200EE),
                                        size: 18,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Exit',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF712DF5),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
//----------------------------- Parking Road
                                Positioned(
                                  top: 223,
                                  bottom: 135,
                                  left: 10,
                                  right: 0,
                                  child: Center(
                                    child: SizedBox(
                                      width: 100,
                                      height: double.infinity,
                                      child: SvgPicture.asset(
                                        'assets/road.svg',
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                ),
//----------------------------- Left Parking Spots
                                Positioned(
                                  top: 215,
                                  bottom: 125,
                                  left: 33,
                                  width: 99,
                                  child: Column(
                                    children: [
                                      for (ParkingSpot spot in parking.spots)
                                        if (spot.number.startsWith('B'))
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(vertical: 2.5),
                                              child: buildParkingSpot(spot),
                                            ),
                                          ),
                                    ],
                                  ),
                                ),
//----------------------------- Right Parking Spots
                                Positioned(
                                  top: 215,
                                  bottom: 125,
                                  right: 33,
                                  width: 99,
                                  child: Column(
                                    children: [
                                      for (ParkingSpot spot in parking.spots)
                                        if (spot.number.startsWith('A'))
                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.symmetric(vertical: 2.5),
                                              child: buildParkingSpot(spot),
                                            ),
                                          ),
                                    ],
                                  ),
                                ),
//----------------------------- Selected Spot
                                Positioned(
                                  bottom: 18,
                                  right: 30,
                                  child: Column(
                                    children: [
                                      Text(
                                        'Selected spot',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.black,
                                          fontWeight:FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        selectedSpot?.number ?? '',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
//----------------------------- Continue Button
                                Positioned(
                                  bottom: 23,
                                  left: 24,
                                  child: SizedBox(
                                    width: 172,
                                    height: 35,
                                    child: ElevatedButton(
                                      onPressed: selectedSpot == null ? null : () {
                                          final spot = selectedSpot!;
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => PaymentScreen(
                                                parkingSpotId: spot.id,
                                                bookingDraft: BookingDraft(
                                                  parking: parking,
                                                  spot: spot.number,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0xFF4C00FF),
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.zero,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                        disabledBackgroundColor: Colors.grey,
                                        disabledForegroundColor: Colors.white,
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Continue',
                                            style: TextStyle(fontSize: 16),
                                          ),
                                          SizedBox(width: 20),
                                          Icon(Icons.arrow_forward, size: 22),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),



                          ],
                        ),
                    ),
                  ],
                ),
              ),
    );
  }
}


