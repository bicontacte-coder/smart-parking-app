import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'signup_screen.dart';
import 'main_navigation_screen.dart';


class SigninScreen extends StatelessWidget {
  const SigninScreen({super.key});

  static const purple = Color(0xFF6500FF);
  static const lavender = Color(0xFFF3E8FC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.45, -0.05),
            end: Alignment(0.94, 0.05),
            colors: [Color(0xFF712DF5), Color(0xFF8B13D0)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const SizedBox(height: 35),
                      //--------------------Tite Log In
                      const Text(
                        'Log In',
                        style: TextStyle(color: Colors.white, fontSize: 32),
                      ),

                      const SizedBox(height: 25),
                      //------------------- Sous-titre
                      const Text(
                        'Log in to your Smart Parking account.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xA6FFFFFF),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),
                      //------------------- Conteneur du formulaire
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              'assets/user-circle.svg',
                              width: 55,
                              height: 55,
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Welcome back!',
                              style: TextStyle(
                                color: purple,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 30),
                            //------------------------- Champ de l'adresse email
                            _field('Email address', 'assets/email-outline.svg'),

                            const SizedBox(height: 25),
                            //------------------------- Champ du mot de passe
                            _field(
                              'Password',
                              'assets/lock.svg',
                              password: true,
                            ),

                            const SizedBox(height: 30),
                            //------------------------- Bouton Log in
                            SizedBox(
                              width: 182,
                              height: 40,
                              child: ElevatedButton(
                                //----- Vers Explore page (Home page )
                                onPressed: () {
                                   Navigator.pushReplacement(
                                   context,
                                    MaterialPageRoute(
                                    builder: (context) => const MainNavigationScreen(),
                                 ),
                               );
                               //----------------
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: purple,
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                ),
                                child: const Text(
                                  'Log In',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),
                            //------------------------- Lien vers Sign Up
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text("Don't have an account?"),
                                TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const SignupScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      color: purple,
                                      fontWeight: FontWeight.bold,
                                    ),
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

              //*--------------- Bottom Navigator Bar -----------
           /*   Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Container(
                  margin: EdgeInsets.only(bottom: 12),
                  height: 65,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(35),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      //--------------------- Profil Button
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
                                'assets/profile_icon.svg',
                                width: 24,
                                height: 24,
                              ),
                            ),
                          ),
                          Text(
                            'Profile',
                            style: TextStyle(color: Color(0xFF5100F5)),
                          ),
                        ],
                      ),
                      //--------------------- History Button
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
                      //--------------------- My Booking Button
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
                      //--------------------- Explore Button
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
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),*/
              //*------------------------------------------------ 
              
            ],
          ),
        ),
      ),
    );
  }

  static Widget _field(String hint, String icon, {bool password = false}) {
    return TextField(
      obscureText: password,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: SvgPicture.asset(
            icon,
            colorFilter: const ColorFilter.mode(
              Color(0xFFA66AE1),
              BlendMode.srcIn,
            ),
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(35),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
      ),
    );
  }
}
