import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../domain/entities/parking.dart';
import 'package:geolocator/geolocator.dart';

// Pages d'authentification
import 'signin_screen.dart';
import 'signup_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() { 
    return _ExploreScreenState();
} }

class _ExploreScreenState extends State<ExploreScreen> {
  LatLng? userPosition;
  Parking? selectedParking;
  MapController mapController = MapController();

List<Parking> parkings = [
  Parking(
    name: 'Parking de la Gare',
    address: 'Boulevard Zerktouni, Oujda',
    latitude: 34.6814,
    longitude: -1.9086,
    price: 5,
    availableSpots: 8,
    rating: 3.8,
    image: 'assets/parking-gare.png',
  ),
  Parking(
    name: 'Parking Centre Ville',
    address: 'Centre Ville, Oujda',
    latitude: 34.6780,
    longitude: -1.9160,
    price: 4,
    availableSpots: 12,
    rating: 4.2,
    image: 'assets/parking-centre.png',
  ),
];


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
}


  @override
void initState() {
  super.initState();
  getUserPosition();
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
              /*    Positioned(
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
                                SvgPicture.asset(
                                  'assets/booking_icon.svg',
                                  width: 24,
                                  height: 24,
                                ),
                                Text(
                                  'My Booking',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
//------------------------- Explore Button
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
                                      'assets/explore_icon.svg',
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ),
                                Text(
                                  'Explore',
                                  style: TextStyle(color: Color(0xFF5100F5)),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ),
                  ),*/
//*------------------------------------------------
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

                             
 // --------------------------- Book Now Button
              Positioned(
                      bottom: 12,
                      left: 10,
                      child: GestureDetector(
                    
                        // Détecter le clic sur le bouton Book Now
                        onTap: () {
                    
                          // Afficher une boîte de dialogue
                          // pour demander à l'utilisateur de se connecter
                          showDialog(
                            context: context,
                            builder: (dialogContext) {
                              return AlertDialog(
                                title: const Text('Authentication required'),
                    
                                content: const Text(
                                  'Please log in or create an account '
                                  'before booking a parking spot.',
                                ),
                    
                                actions: [
                    
                                  // Bouton Sign In
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                    
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const SigninScreen(),
                                        ),
                                      );
                                    },
                                    child: const Text('Log In'),
                                  ),
                    
                                  // Bouton Sign Up
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                    
                                     Navigator.push(
                                       context,
                                       MaterialPageRoute(
                                         builder: (context) => SignupScreen(
                                           selectedParking: selectedParking,
                                         ),
                                       ),
);
                                    },
                                    child: const Text('Sign Up'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                    
                        // Design du bouton
                        child: Container(
                          width: 170,
                          height: 35,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5100F5),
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
                    
                              const SizedBox(width: 10),
                    
                              const Text(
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