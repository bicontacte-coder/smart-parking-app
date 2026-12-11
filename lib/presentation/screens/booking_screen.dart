import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/parking.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'find_my_spot_screen.dart';
import '../../domain/entities/parking_spot.dart';
import '../../data/services/api.services.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() {
    return _BookingScreenState();
  }
}

class _BookingScreenState extends State<BookingScreen> {
    DateTime? lastRouteRequest;
    bool isRecalculating = false;
    List<LatLng> routePoints = [];
    MapController mapController = MapController();
    LatLng? userPosition;
    StreamSubscription<Position>? positionSubscription;
    Booking? currentBooking;
    String? currentBookingId;
    bool isCancelling = false;
    bool isLoadingBooking = true;
    String? bookingError;

//--cancel Booking
Future<void> cancelBooking() async {
  if (currentBookingId == null || isCancelling) return;
  setState(() => isCancelling = true);
  try {
    final token = await ApiService.getToken();
    if (token == null) {
      throw Exception('Session expired');
    }
    final response = await http.patch(
      Uri.parse(
        'http://10.0.2.2:3000/api/bookings/$currentBookingId/cancel',
      ),
      headers: {'Authorization': 'Bearer $token'},
    );
    final body = jsonDecode(response.body);
    if (response.statusCode != 200) {
      throw Exception(body['message']);
    }
    await positionSubscription?.cancel();
    if (!mounted) return;
    setState(() {
      currentBooking = null;
      currentBookingId = null;
      routePoints.clear();
    });
  } catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  } finally {
    if (mounted) setState(() => isCancelling = false);
  }
}


//-- Récupération de la réservation active
Future<void> loadCurrentBooking() async {
  try {
    final response = await ApiService.get(
      '/bookings/current',
      authenticated: true,
    );
    final data = response['data'];
    if (data == null) {
      if (!mounted) return;
      setState(() => isLoadingBooking = false);
      return;
    }
    // Récupération des places du parking
    final spotsResponse = await http.get(
      Uri.parse(
        'http://10.0.2.2:3000/api/parkings/${data['parking_id']}/spots',
      ),
    );
    if (spotsResponse.statusCode != 200) {
      throw Exception('Unable to load parking spots');
    }
    final List spotsData = jsonDecode(spotsResponse.body);
    final spots = spotsData.map((s) => ParkingSpot.fromJson(s)).toList();
    final reservedSpot = spots.firstWhere(
      (s) => s.id == data['parking_spot_id'],
    );
    if (!mounted) return;
    setState(() {
      currentBookingId = data['booking_id'];
      currentBooking = Booking(
        parking: Parking(
          id: data['parking_id'],
          name: data['parking_name'],
          address: data['parking_address'],
          latitude: double.parse(data['latitude'].toString()),
          longitude: double.parse(data['longitude'].toString()),
          price: double.parse(data['price_per_hour'].toString()),
          rating: double.parse(data['rating'].toString()),
          image: data['image_url'],
          availableSpots: spots.where((s) => !s.isUnavailable).length,
          spots: spots,
        ),
        spot: reservedSpot.number,
        duration: data['duration_minutes'],
        totalPrice: double.parse(data['total_price'].toString()),
      );
      isLoadingBooking = false;
    });
  } catch (e) {
    if (!mounted) return;
    setState(() {
      bookingError = e.toString();
      isLoadingBooking = false;
    });
    return;
  }
  if (mounted) getUserPosition();
}
  
//--Get user position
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
  getRoute();
  startTracking();
  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (mounted) {
    fitMap();
  }
});
}
  
//--Automatic Zoom
  void fitMap() {
    if (userPosition == null || currentBooking == null) return;
    mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: [
          userPosition!,
          LatLng(
            currentBooking!.parking.latitude,
            currentBooking!.parking.longitude,
          ),
        ],
        padding: EdgeInsets.all(45),
        maxZoom: 18,
      ),
    );
  }
  
//--Get Route from OSRM
Future<void> getRoute() async {
  if (userPosition == null || currentBooking == null) return;
  Parking p = currentBooking!.parking;
  String url =
      'https://router.project-osrm.org/route/v1/driving/'
      '${userPosition!.longitude},${userPosition!.latitude};'
      '${p.longitude},${p.latitude}'
      '?overview=full&geometries=geojson';
  try {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['code'] != 'Ok') return;
      final coordinates =
          data['routes'][0]['geometry']['coordinates'];
      List<LatLng> points = [];
      for (var c in coordinates) {
        points.add(LatLng(
          c[1].toDouble(),
          c[0].toDouble(),
        ));
      }
      if (!mounted) return;
      setState(() {
        routePoints = points;
      });
    }
  } catch (e) {
    debugPrint('OSRM Error: $e');
  }
}
  
//--Update Route 
Future<void> updateRoute() async {
  if (userPosition == null || routePoints.isEmpty) return;
  int closestIndex = 0;
  double minDistance = double.infinity;
  for (int i = 0; i < routePoints.length; i++) {
    double distance = Geolocator.distanceBetween(
      userPosition!.latitude,
      userPosition!.longitude,
      routePoints[i].latitude,
      routePoints[i].longitude,
    );
    if (distance < minDistance) {
      minDistance = distance;
      closestIndex = i;
    }
  }
  if (closestIndex > 0 && minDistance <= 30) {
  setState(() {
    routePoints = routePoints.sublist(closestIndex);
  });
  }
  else if (minDistance > 80 && !isRecalculating) {
    if (lastRouteRequest != null &&
        DateTime.now().difference(lastRouteRequest!).inSeconds < 20) {
      return;
    }
    isRecalculating = true;
    lastRouteRequest = DateTime.now();
    try {
  await getRoute();
    if (mounted) {
      fitMap();
    }
  } finally {
    isRecalculating = false;
  }
  }
}
  
//--Start GPS Tracking
void startTracking() {
  if (currentBooking == null) return;
  positionSubscription = Geolocator.getPositionStream(
    locationSettings: LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    ),
  ).listen((Position position) {
    if (!mounted) return;
    setState(() {
      userPosition = LatLng(
        position.latitude,
        position.longitude,
      );
    });
    updateRoute();
  });
}
  
  @override
  void initState() {
    super.initState();
    loadCurrentBooking();
  }
  
//--Stop GPS Tracking
  @override
  void dispose() {
    positionSubscription?.cancel();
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
//*--------------- Bottom Navigator Bar -----------
                  Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 65,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(35),
                      ),
                    child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
//------------------------- Profil Button 
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/profile_icon.svg',
                                  width: 24,
                                  height: 24,
                                ),
                                Text(
                                  'Profile',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
//------------------------- History Button 
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'assets/history_icon.svg',
                                  width: 24,
                                  height: 24,
                                ),
                                Text(
                                  'History',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
//------------------------- My Booking Button
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 55,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Color(0xFF5100F5),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      'assets/booking_icon.svg',
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ),
                                Text(
                                  'My Booking',
                                  style: TextStyle(color:Color(0xFF5100F5),),
                                ),
                              ],
                            ),
//------------------------- Explore Button
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                    SvgPicture.asset(
                                      'assets/explore_icon.svg',
                                      width: 24,
                                      height: 24,
                                    ),
                                Text(
                                  'Explore',
                                  style: TextStyle(color:Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ),
                  ),
//*------------------------------------------------
                  // Current Booking Title
                  Positioned(
                    top: 34,
                    left: 32,
                    child: Text(
                      'Current booking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
//**--------------- Booking Container --------------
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
                      child: Stack(
                        children: [
//*------------------------- No Current Booking ----
                            if (currentBooking == null)
                              Positioned(
                                child: Center(
                                  child: Text(
                                    isLoadingBooking
                                      ? 'Loading...'
                                      : bookingError ?? 'No current booking',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.65),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              )
//*------------------------------------------------
//*------------------------- Current Booking Parking info-
                            else
                              Positioned(
                                top: 73,
                                left: 0,
                                right: 0,
                                bottom: 185,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(35),
                                  ),
                                  child: Stack(
                                    children: [
//--------------------------------- Parking Image 
                                    Positioned(
                                      top: 16,
                                      left: 21,
                                      child: Container(
                                        width: 172,
                                        height: 97,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(25),
                                          image: DecorationImage(
                                            image: AssetImage(currentBooking!.parking.image),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
//--------------------------------- Parking Name
                                    Positioned(
                                      top: 26,
                                      left: 212,
                                      right: 10,
                                      child: Text(
                                        currentBooking!.parking.name,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
//--------------------------------- Parking Location 
                                    Positioned(
                                      top: 54,
                                      left: 208,
                                      right: 10,
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/explore_icon.svg',
                                            width: 18,
                                            height: 18,
                                            colorFilter: ColorFilter.mode(
                                              Color(0xFF5100F5),
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              currentBooking!.parking.address,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(fontSize: 12),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
//--------------------------------- Parking Rating 
                                    Positioned(
                                      top: 80,
                                      left: 208,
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
                                            '${currentBooking!.parking.rating}/5',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
//--------------------------------- Available Spots 
                                    Positioned(
                                      top: 103,
                                      left: 208,
                                      child: Row(
                                        children: [
                                          SvgPicture.asset(
                                            'assets/point.svg',
                                            width: 20,
                                            height: 20,
                                            colorFilter: ColorFilter.mode(
                                              Color(0xFF16A34A),
                                              BlendMode.srcIn,
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          Text(
                                            'spots available ${currentBooking!.parking.availableSpots}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF16A34A),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
//--------------------------------- Parking Price 
                                    Positioned(
                                      top: 125,
                                      left: 21,
                                      width: 172,
                                      child: Text(
                                        '${currentBooking!.parking.price} Dh/h',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: Color(0xFF712DF5),
                                        ),
                                      ),
                                    ),
//--------------------------------- Parking Map 
                                    Positioned(
                                      top: 158,
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(35),
                                        ),
                                        clipBehavior: Clip.hardEdge,
//-------------------------------------- FlutterMap
                                        child: FlutterMap(
                                          mapController: mapController,
                                          options: MapOptions(
                                            initialCenter: LatLng(
                                              currentBooking!.parking.latitude,
                                              currentBooking!.parking.longitude,
                                            ),
                                            initialZoom: 16,
                                          ),
                                          children: [
                                            TileLayer(
                                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                              userAgentPackageName: 'com.example.smart_parking_app',
                                            ),
//----------------------------------------- Route Polyline
                                          if (routePoints.isNotEmpty)
                                            PolylineLayer(
                                              polylines: [
                                                Polyline(
                                                  points: routePoints,
                                                  color: Color(0xFF9C27E0),
                                                  strokeWidth: 5,
                                                ),
                                              ],
                                            ),
                                            RichAttributionWidget(
                                              attributions: [
                                                TextSourceAttribution('OpenStreetMap contributors'),
                                              ],
                                            ),
//------------------------------------------- Reserved Parking Marker
                                              MarkerLayer(
                                                markers: [
                                                  Marker(
                                                    point: LatLng(
                                                      currentBooking!.parking.latitude,
                                                      currentBooking!.parking.longitude,
                                                    ),
                                                    width: 40,
                                                    height: 45,
                                                    alignment: Alignment.topCenter,
                                                    child: SvgPicture.asset(
                                                      'assets/parking-marker.svg',
                                                    ),
                                                  ),
                                                
//------------------------------------------- User Location Marker
                                              if (userPosition != null)
                                                Marker(
                                                  point: userPosition!,
                                                  width: 40,
                                                  height: 40,
                                                  alignment: Alignment.center,
                                                  child: SvgPicture.asset(
                                                    'assets/user-location.svg',
                                                  ),
                                                ),
                                              ],),
                                        ],
                                        ),
                                      ),
                                    ),
                                    ],
                                  ),
                                ),
                              ),
//*-----------------------------------------------------
//*-------------------------------- Seecond Booking Details Container
                                  if (currentBooking != null)
                                    Positioned(
                                      bottom: 10,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        height: 165,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.85),
                                          borderRadius: BorderRadius.circular(35),
                                        ),
                                        child: Stack(
                                          children: [
//----------------------------------------- Parking Spot 
                                            Positioned(
                                              top: 10,
                                              left: 20,
                                              width: 145,
                                              child: Text(
                                                'Parking Spot',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF712DF5),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 10,
                                              right: 25,
                                              width: 145,
                                              child: Text(
                                                currentBooking!.spot,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF712DF5),
                                                ),
                                              ),
                                            ),
//----------------------------------------- Duration
                                            Positioned(
                                              top: 38,
                                              left: 20,
                                              width: 145,
                                              child: Text(
                                                'Duration',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF712DF5),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 38,
                                              right: 25,
                                              width: 145,
                                              child: Text(
                                                '${currentBooking!.duration ~/ 60} h : ${(currentBooking!.duration % 60).toString().padLeft(2, '0')} m',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF712DF5),
                                                ),
                                              ),
                                            ),
//----------------------------------------- Total Price
                                            Positioned(
                                              top: 66,
                                              left: 20,
                                              width: 145,
                                              child: Text(
                                                'Total Price',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF712DF5),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 66,
                                              right: 25,
                                              width: 145,
                                              child: Text(
                                                '${currentBooking!.totalPrice} Dh',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF712DF5),
                                                ),
                                              ),
                                            ),
//----------------------------------------- Find My Spot
                                            Positioned(
                                              bottom: 27,
                                              left: 0,
                                              right: 0,
                                              child: Center(
                                                child: GestureDetector(
                                                  onTap: () {
                                                    if (currentBooking != null) {
                                                      showDialog(
                                                        context: context,
                                                        routeSettings: RouteSettings(
                                                          arguments: currentBooking,
                                                        ),
                                                        builder: (context) {
                                                          return FindMySpotScreen();
                                                        },
                                                      );
                                                    }
                                                  },
                                                  child: Container(
                                                    width: 250,
                                                    height: 42,
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFF4C00FF),
                                                      borderRadius: BorderRadius.circular(30),
                                                    ),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          'Find my spot',
                                                          style: TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                        SizedBox(width: 10),
                                                        Icon(
                                                          Icons.map_outlined,
                                                          color: Colors.white,
                                                          size: 23,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
//----------------------------------------- Cancel Booking
                                            Positioned(
                                              bottom: 4,
                                              left: 0,
                                              right: 0,
                                              child: Center(
                                                child: GestureDetector(
                                                  onTap: cancelBooking,
                                                  child: Text(
                                                    'Cancel booking',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.bold,
                                                      color: Color(0xFFFF0004).withValues(alpha: 0.53),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
//*---------------------------------------------------
                        ],
                      ),
                    ),
                  ),
//**------------------------------------------------
                
                
                
                ],),
            ),
    );
  }
}







