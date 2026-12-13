import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/parking.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'select_parking_spot_screen.dart';
import '../../core/constants/api_constants.dart';
import '../../data/services/api.services.dart';
import 'signin_screen.dart';

class ExploreScreen extends StatefulWidget {
  final VoidCallback? onReady;
  const ExploreScreen({super.key, this.onReady});
  @override
  State<ExploreScreen> createState() { 
    return _ExploreScreenState();
} }

class _ExploreScreenState extends State<ExploreScreen> {
  LatLng? userPosition;
  Parking? selectedParking;
  MapController mapController = MapController();

List<Parking> parkings = [];
WebSocketChannel? parkingChannel;
StreamSubscription? parkingSubscription;

// Real-time parking updates
void connectWebSocket() {
  parkingChannel = WebSocketChannel.connect(
    Uri.parse(ApiConstants.wsUrl),
  );
  parkingSubscription = parkingChannel!.stream.listen((message) {
    if (!mounted) return;
    final data = jsonDecode(message);
    if (data['type'] != 'parking_update') return;
    setState(() {
      for (final update in data['parkings']) {
        for (final parking in parkings) {
          if (parking.id == update['parkingId']) {
            parking.availableSpots = update['availableSpots'];
          }
        }
        if (selectedParking?.id == update['parkingId']) {
          selectedParking?.availableSpots = update['availableSpots'];
        }
      }
    });
  }, onError: (Object error) {
    debugPrint('WebSocket error: $error');
  });
}
//- Get Parkings
Future<void> getParkings(double lat, double lon) async {
  try {
    final response = await http.get(
      Uri.parse(
        '${ApiConstants.baseUrl}/parkings?lat=$lat&lon=$lon',
      ),
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      if (!mounted) return;
      setState(() {
        parkings = data.map((p) => Parking.fromJson(p)).toList();
      });
      widget.onReady?.call();
    }
  } catch (e) {
    debugPrint('Error loading parkings: $e');
  }
}

void searchParking(String name) {
  if (name.trim().isEmpty) return;
  for (Parking p in parkings) {
    if (p.name.toLowerCase().contains(name.trim().toLowerCase())) {
      mapController.move(
        LatLng(p.latitude, p.longitude),
        17,
      );
      break;
    }
  }  
}


Future<void> getUserPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    return;
  }
  LocationPermission permission =
      await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return;
  }
  Position position = await Geolocator.getCurrentPosition();
  if (!mounted) return;
  setState(() {
    userPosition = LatLng(
      position.latitude,
      position.longitude,
    );
  });
  //-- Centrage de la carte sur la position GPS
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || userPosition == null) return;
    mapController.move(userPosition!, 13.5);
  });
  await getParkings(position.latitude, position.longitude);
}


  @override
void initState() {
  super.initState();
  getUserPosition();
  connectWebSocket();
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

//*--------------- Map Container- -----------------
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    bottom: 89,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFFDEC0E8).withValues(alpha: 0.45),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(30),
                        ),
                      ),
                      clipBehavior: Clip.hardEdge,
//------------------------- Flutter Map
                      child: FlutterMap(
                        mapController: mapController,
                        options: MapOptions(
                          initialCenter: LatLng(34.6814, -1.9086),
                          initialZoom: 14,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.smart_parking_app',
                          ),
                          RichAttributionWidget(
                            attributions: [
                              TextSourceAttribution('OpenStreetMap contributors'),
                            ],
                          ),
//----------------------- Parking Markers 
                          MarkerLayer(
                            markers: [
                              for (Parking p in parkings)
                                Marker(
                                  point: LatLng(p.latitude, p.longitude),
                                  width: 40,
                                  height: 45,
                                  alignment: Alignment.topCenter,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedParking = p;
                                      });
                                    },
                                    child: SvgPicture.asset(
                                      'assets/parking-marker.svg',
                                    ),
                                  ),
                                ),
//----------------------- Position GPS 
                          if (userPosition != null)
                            Marker(
                              point: userPosition!,
                              width: 40,
                              height: 40,
                              child: SvgPicture.asset(
                                'assets/user-location.svg',
                              ),
                            ),
                            ],
                          ),
                        
                        ],
                      ),
                    ),
                  ),
//*------------------------------------------------
//*------------------- Search Bar -----------------
                  Positioned(
                    top: 25,
                    left: 25,
                    right: 20,
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: TextField(
                          onSubmitted: (value) {
                            searchParking(value);
                              },
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: 'Search parking ...',
                            hintStyle: TextStyle(
                              color: Color(0xFFAA89DA),
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.only(left: 20),
                            suffixIcon: Icon(
                              Icons.search,
                              color: Color(0xFFAA89DA),
                            ),
                          ),
                        ),
                    ),
                  ),
//*------------------------------------------------
//*--------------- Parking Details Card -----------
                  if (selectedParking != null)
                    Positioned(
                      bottom: 89,
                      left: 0,
                      right: 0,
                      child: Container(
                        height: 175,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Stack(
                            children: [
//--------------------------- Parking Image
                              Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  width: 170,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    image: DecorationImage(
                                      image: AssetImage(selectedParking!.image),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
//--------------------------- Parking Name
                              Positioned(
                                top: 10,
                                left: 190,
                                right: 10,
                                child: Text(
                                  selectedParking!.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
//--------------------------- Parking location
                              Positioned(
                                top: 38,
                                left: 190,
                                right: 10,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/explore_icon.svg',
                                      width: 20,
                                      height: 20,
                                      colorFilter: ColorFilter.mode(
                                        Color(0xFF5100F5),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        selectedParking!.address,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
//--------------------------- Parking rating
                              Positioned(
                                top: 63,
                                left: 190,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/star.svg',
                                      width: 20,
                                      height: 20,
                                      colorFilter: ColorFilter.mode(
                                        Color(0xFF5100F5),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      '${selectedParking!.rating}/5',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
//--------------------------- Parking available spots
                              Positioned(
                                top: 88,
                                left: 190,
                                child: Row(
                                  children: [
                                    SvgPicture.asset(
                                      'assets/point.svg',
                                      width: 20,
                                      height: 20,
                                      colorFilter: ColorFilter.mode(
                                        Color(0xFF26965B),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'spots available ${selectedParking!.availableSpots}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF26965B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
//--------------------------- Book Now Button
                              Positioned(
                                bottom: 12,
                                left: 10,
                                child: GestureDetector(
                                  onTap: () async {
                                    final token = await ApiService.getToken();
                                    if (!context.mounted) return;
                                    // Verification de l'authentification
                                    if (token == null || token.isEmpty) {
                                      final login = await showDialog<bool>(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: const Text('Authentication required'),
                                          content: const Text(
                                            'Please log in or create an account to book a parking spot.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(dialogContext, false),
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.pop(dialogContext, true),
                                              child: const Text('Log In'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (login == true && context.mounted) {
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const SigninScreen(),
                                          ),
                                        );
                                      }
                                      return;
                                    }
                                  // Vérification de la réservation active
                                  try {
                                    final response = await ApiService.get(
                                      '/bookings/current',
                                      authenticated: true,
                                    );
                                    if (!context.mounted) return;
                                    if (response['data'] != null) {
                                      await showDialog<void>(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: const Text('Active booking'),
                                          content: const Text(
                                            'You already have an active booking.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(dialogContext),
                                              child: const Text('OK'),
                                            ),
                                          ],
                                        ),
                                      );
                                      return;
                                    }
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Unable to verify your booking. Please try again.'),
                                      ),
                                    );
                                    return;
                                  }
                                  if (!context.mounted || selectedParking == null) return;


                                    // Navigation vers la reservation
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => SelectParkingSpotScreen(
                                          parking: selectedParking!,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 170,
                                    height: 35,
                                    decoration: BoxDecoration(
                                      color: Color(0xFF5100F5),
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/booking_icon.svg',
                                          width: 24,
                                          height: 24,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          'Book now',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
//--------------------------- Parking price
                              Positioned(
                                bottom: 18,
                                right: 20,
                                child: Text(
                                  '${selectedParking!.price} Dh/h',
                                  style: TextStyle(
                                    color: Color(0xFF5100F5),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ),
                    ),
//*------------------------------------------------


                ],
              ),
            ),
          );
  }
}