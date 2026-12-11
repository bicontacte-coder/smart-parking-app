
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// Import des quatre pages principales
import 'explore_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'booking_screen.dart';


class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {

  // Index de la page sélectionnée
  // 3 = Explore (page affichée au démarrage)
  int selectedIndex = 3;

  // Liste des pages de l'application
  // Chaque index correspond à un élément de la barre de navigation
  final List<Widget> pages = [
    const ProfileScreen(), // Index 0
    HistoryScreen(),       // Index 1
    const BookingScreen(), // Index 2
    const ExploreScreen(), // Index 3
  ];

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
        children: pages,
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
              onTap: () {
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
