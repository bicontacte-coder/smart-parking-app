
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SigninScreen extends StatelessWidget {
  const SigninScreen({super.key});

  // Couleurs principales
  static const lavender = Color(0xFFF3E8FC);
  static const purple = Color(0xFF6500FF);

  // Fonction pour créer les champs Email et Password
  static Widget _field(
    String hint,
    String iconPath, {
    bool password = false,
  }) {
    return TextField(
      // Cacher le texte pour le mot de passe
      obscureText: password,

      decoration: InputDecoration(
        // Texte indicatif du champ
        hintText: hint,

        // Ajouter une icône SVG à gauche du champ
        prefixIcon: Padding(
          padding: const EdgeInsets.all(14),
          child: SvgPicture.asset(
            iconPath,
            width: 22,
            height: 22,
            colorFilter: const ColorFilter.mode(
              Color(0xFFA66AF0),
              BlendMode.srcIn,
            ),
          ),
        ),

        // Couleur de fond du champ
        filled: true,
        fillColor: Colors.white,

        // Personnalisation des bordures
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(35),
          borderSide: BorderSide.none,
        ),

        // Espacement intérieur
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
      ),
    );
  }

  // Fonction pour créer la barre de navigation
  static Widget _bottomBar() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 10),

      // Décoration de la barre de navigation
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(35),
      ),

      // Les quatre éléments de navigation
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem('assets/profile_icon.svg', 'Profile'),
          _NavItem('assets/history_icon.svg', 'History'),
          _NavItem('assets/booking_icon.svg', 'My Booking'),
          _NavItem('assets/explore_icon.svg', 'Explore'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fond dégradé de l'écran
      body: Container(
        width: double.infinity,
        height: double.infinity,

        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFA66AF0),
              Color(0xFFB34ED8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [

              // Partie principale avec défilement
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    children: [
                      const SizedBox(height: 35),

                      // Titre principal
                      const Text(
                        'Log In',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                        ),
                      ),

                      const SizedBox(height: 25),

                      // Description de la page
                      const Text(
                        'Log in to your Smart Parking account.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Conteneur principal du formulaire
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),

                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(35),
                        ),

                        child: Column(
                          children: [
                            // Icône du compte utilisateur
                            SvgPicture.asset(
                              'assets/account.svg',
                              width: 55,
                              height: 55,
                            ),

                            const SizedBox(height: 12),

                            // Message de bienvenue
                            const Text(
                              'Welcome back!',
                              style: TextStyle(
                                color: purple,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Champ Email
                            _field(
                              'Email address',
                              'assets/email.svg',
                            ),

                            const SizedBox(height: 25),

                            // Champ Password
                            _field(
                              'Password',
                              'assets/password.svg',
                              password: true,
                            ),

                            const SizedBox(height: 30),

                            // Bouton de connexion
                            SizedBox(
                              width: 200,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},

                                // Style du bouton
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purple,
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                ),

                                child: const Text(
                                  'Log In',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),

                            // Lien pour créer un nouveau compte
                            const Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                Text("Don't have an account? "),

                                Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    color: purple,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Barre de navigation fixe en bas
              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget pour chaque élément de navigation
class _NavItem extends StatelessWidget {
  const _NavItem(this.iconPath, this.label);

  // Chemin de l'icône SVG et nom de la page
  final String iconPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Afficher l'icône SVG
        SvgPicture.asset(
          iconPath,
          width: 23,
          height: 23,
          colorFilter: const ColorFilter.mode(
            Colors.white,
            BlendMode.srcIn,
          ),
        ),

        const SizedBox(height: 4),

        // Nom de l'élément de navigation
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
