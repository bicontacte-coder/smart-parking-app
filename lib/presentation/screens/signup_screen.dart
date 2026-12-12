import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static const purple = Color(0xFF6500FF);
  static const lavender = Color(0xFFF3E8FC);
  //---------- Controleurs du formulaire
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool isRegistering = false;
  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
//-- Inscription via API
Future<void> handleRegister() async {
  if (isRegistering) return;
  final fullName = fullNameController.text.trim();
  final email = emailController.text.trim();
  final password = passwordController.text;
  final confirmPassword = confirmPasswordController.text;
  if (fullName.isEmpty || email.isEmpty ||
      password.isEmpty || confirmPassword.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please fill in all fields'),
      ),
    );
    return;
  }
  if (password != confirmPassword) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Passwords do not match'),
      ),
    );
    return;
  }
  setState(() => isRegistering = true);
  try {
    await AuthService.register(
      fullName: fullName,
      email: email,
      password: password,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account created successfully. Please log in.'),
      ),
    );
    Navigator.pop(context);
  } catch (error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  } finally {
    if (mounted) {
      setState(() => isRegistering = false);
    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.45, -0.05),
                  end: Alignment(0.94, 0.05),
                  colors: [
                    Color(0xFF712DF5),
                    Color(0xFF8B13D0),
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                    children: [
                      const SizedBox(height: 10),
//--------------------Tite Sign Up
                      const Text(
                        'Sign Up',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                        ),
                      ),

                      const SizedBox(height: 10),
//------------------- Sous-titre 
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Create your Smart Parking account.',
                          style: TextStyle(
                            color: Color(0xA6FFFFFF),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 3),
//------------------- Conteneur du formulaire
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 22,
                        ),
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(35),
                        ),
                        child: Column(
                          children: [
//------------------------- Icone d'inscription
                            SvgPicture.asset(
                            'assets/person-add.svg',
                            width: 55,
                            height: 55,
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Welcome!',
                              style: TextStyle(
                                color: purple,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 15),
//------------------------- Champ du nom complet
                            _field('Full name', 'assets/user-outline.svg',
                                    controller: fullNameController),

                            const SizedBox(height: 15),
//------------------------- Champ du email
                            _field('Email address', 'assets/email-outline.svg',
                                    controller: emailController),

                            const SizedBox(height: 15),
//------------------------- Champ du password
                            _field('Password', 'assets/lock.svg',
                                    password: true, controller: passwordController),
                            

                            const SizedBox(height: 15),
//------------------------- Champ du confirme password
                            _field('Confirm password', 'assets/lock.svg',
                                    password: true, controller: confirmPasswordController),

                            const SizedBox(height: 35),
//------------------------- Bouton Sign Up
                            _button('Sign Up'),

                            const SizedBox(height: 10),
//------------------------- Lien vers Sign In
                            Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                const Text('Already have an account? '),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: const Text(
                                    'Log In',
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
              Positioned(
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
              ),
//*------------------------------------------------
            ],
          ),
        ),
      ),
    );
  }
//--Fonction de création des champs de saisie
    static Widget _field(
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
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }

  Widget _button(String text) {
    return SizedBox(
      width: 182,
      height: 40,
      child: ElevatedButton(
        onPressed: isRegistering ? null : handleRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}