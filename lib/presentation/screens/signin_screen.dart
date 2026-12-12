import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smart_parking_app/data/services/auth_service.dart';
import 'main_navigation_screen.dart';
import 'signup_screen.dart';

class SigninScreen extends StatefulWidget {
  const SigninScreen({super.key});

  static const purple = Color(0xFF6500FF);
  static const lavender = Color(0xFFF3E8FC);

  @override
  State<SigninScreen> createState() => _SigninScreenState();
}

class _SigninScreenState extends State<SigninScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Login function connected to backend
  Future<void> handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // Call AuthService and save JWT
      await AuthService.login(email: email, password: password);

      if (!mounted) return;

      // Open History after succesful login
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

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
                          color: SigninScreen.lavender,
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
                                color: SigninScreen.purple,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Connected email controller
                            _field(
                              'Email address',
                              'assets/email-outline.svg',
                              controller: emailController,
                            ),

                            const SizedBox(height: 25),

                            // Connected password controller
                            _field(
                              'Password',
                              'assets/lock.svg',
                              password: true,
                              controller: passwordController,
                            ),

                            const SizedBox(height: 30),
                            //------------------------- Bouton Log in
                            SizedBox(
                              width: 182,
                              height: 40,
                              child: ElevatedButton(
                                // Execute login
                                onPressed: isLoading ? null : handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: SigninScreen.purple,
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                ),

                                // Loading indicator
                                child: isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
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
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                const Text("Don't have an account? "),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const SignupScreen(),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Sign Up',
                                    style: TextStyle(
                                      color: SigninScreen.purple,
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
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      height: 65,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(35),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(4, (index) {
                          final icons = [
                            'assets/profile_icon.svg',
                            'assets/history_icon.svg',
                            'assets/booking_icon.svg',
                            'assets/explore_icon.svg',
                          ];
                          final labels = [
                            'Profile',
                            'History',
                            'My Booking',
                            'Explore',
                          ];
                          final selected = index == 0;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              // Profile
                              if (index == 0) return;
                              // Explore
                              if (index == 3) {
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MainNavigationScreen(
                                      initialIndex: 3,
                                    ),
                                  ),
                                  (route) => false,
                                );
                                return;
                              }
                              // History et My Booking
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please log in to access this page.'),
                                ),
                              );
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 55,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF5100F5)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      icons[index],
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ),
                                Text(
                                  labels[index],
                                  style: TextStyle(
                                    color: selected
                                        ? const Color(0xFF5100F5)
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
//*------------------------------------------------


            ],
          ),
        ),
      ),
    );
  }
}

// added controller parameter
Widget _field(
  String hint,
  String icon, {
  bool password = false,
  required TextEditingController controller,
}) {
  return TextField(
    controller: controller,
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
