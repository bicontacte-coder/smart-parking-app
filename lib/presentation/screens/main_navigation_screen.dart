
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Import des quatre pages principales
import 'explore_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'booking_screen.dart';
import '../../data/services/api.services.dart';
import 'signin_screen.dart';


class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  final VoidCallback? onReady;
  const MainNavigationScreen({
    super.key,
    this.initialIndex = 3,
    this.onReady,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {

  // Index de la page sélectionnée
  // 3 = Explore (page affichée au démarrage)
  late int selectedIndex = widget.initialIndex;
  // Chemins des icônes SVG
  final List<String> icons = [
    'assets/profile_icon.svg',
    'assets/history_icon.svg',
    'assets/booking_icon.svg',
    'assets/explore_icon.svg',
  ];

  // Noms affichés sous les icônes
  final List<String> labels = [
    'Profile',
    'History',
    'My Booking',
    'Explore',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Permet au contenu de s'étendre derrière certaines zones transparentes
      extendBody: true,
      // Affiche la page correspondant à selectedIndex
      // IndexedStack conserve l'état des pages lorsqu'on change d'onglet
      body: IndexedStack(
          index: selectedIndex,
          children: [
            selectedIndex == 0
                ? const ProfileScreen()
                : const SizedBox.shrink(),
            selectedIndex == 1
                ? HistoryScreen()
                : const SizedBox.shrink(),
            selectedIndex == 2
                ? const BookingScreen()
                : const SizedBox.shrink(),
            ExploreScreen(onReady: widget.onReady),
          ],
        ),
      // Barre de navigation commune aux quatre pages
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(12),
        height: 65,
        decoration: BoxDecoration(
          color: const Color(0xFFBBA0D8).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(35),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          // Création des quatre éléments de navigation
          children: List.generate(4, (index) {
            // Vérifie si cet élément est sélectionné
            bool selected = selectedIndex == index;
            return GestureDetector(
              // Change la page quand l'utilisateur clique sur un élément
              onTap: () async {
                if (index != 3) {
                  final token = await ApiService.getToken();
                  if (!mounted) return;
                  if (token == null || token.isEmpty) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SigninScreen(),
                      ),
                    );
                    return;
                  }
                }
                if (!mounted) return;
                setState(() {
                  selectedIndex = index;
                });
              },

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  // Conteneur de l'icône
                  Container(
                    width: 55,
                    height: 30,

                    decoration: BoxDecoration(
                      // Couleur différente pour l'élément sélectionné
                      color: selected
                          ? const Color(0xFF5100F5)
                          : Colors.transparent,

                      borderRadius: BorderRadius.circular(10),
                    ),

                    // Affichage de l'icône SVG
                    child: Center(
                      child: SvgPicture.asset(
                        icons[index],
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),

                  // Texte sous l'icône
                  Text(
                    labels[index],
                    style: TextStyle(
                      color: selected
                          ? const Color(0xFF5100F5)
                          : Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
