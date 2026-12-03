import 'package:flutter/material.dart';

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
            colors: [Color(0xFFA66AF0), Color(0xFFB34ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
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

                      const Text(
                        'Log In',
                        style: TextStyle(color: Colors.white, fontSize: 34),
                      ),

                      const SizedBox(height: 25),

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

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.account_circle_outlined,
                              color: purple,
                              size: 55,
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Welcome back!',
                              style: TextStyle(
                                color: purple,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 30),

                            _field('Email address', Icons.mail_outline),

                            const SizedBox(height: 25),

                            _field(
                              'Password',
                              Icons.lock_outline,
                              password: true,
                            ),

                            const SizedBox(height: 30),

                            SizedBox(
                              width: 200,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () {},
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

              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _field(String hint, IconData icon, {bool password = false}) {
    return TextField(
      obscureText: password,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFFA66AF0)),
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

  static Widget _bottomBar() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(35),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(Icons.person_outline, 'Profile'),
          _NavItem(Icons.history, 'History'),
          _NavItem(Icons.confirmation_number_outlined, 'My Booking'),
          _NavItem(Icons.location_on_outlined, 'Explore'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _NavItem(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 23),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10)),
      ],
    );
  }
}
