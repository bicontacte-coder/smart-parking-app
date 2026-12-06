import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color primaryPurple = Color(0xFF8436B5);
  static const Color iconPurple = Color(0xFF7430A8);
  static const Color iconBlue = Color(0XFF4C00FF);
  static const Color borderColor = Color(0XFFE8DDF0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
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

        padding: const EdgeInsets.only(top: 60, left: 10, right: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
//--------- Tite My Profile
            const Text(
              "My Profile",
              style: TextStyle(
                fontSize: 32,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 15),
//--------- Main Container
            Container(
              width: double.infinity,
              height: 553,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE9DEFF), Color(0xFFF0DDF5)],
                ),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/profile_outline.svg',
                    width: 100,
                    height: 100,
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    "Bilal chehaja",
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
                  ),

                  const Text(
                    "Bilalchehaja@gmail.com",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w300),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    height: 200,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                    ),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 36),
                              child: Text(
                                "Full Name",
                                style: TextStyle(fontSize: 16),
                              ),
                            ),

                            const SizedBox(height: 8),
//------------------------- Champ de Full Name 
                            Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/person-outline.svg',
                                  width: 28,
                                  height: 28,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "Bilalchehaja",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w200,
                                    color: Color(0xFF29213A),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Divider(
                          height: 30,
                          thickness: 0.7,
                          color: Color(0xFFEDE9F2),
                        ),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 36),
                              child: Text(
                                "Email address",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF81758F),
                                ),
                              ),
                            ),

                            const SizedBox(height: 8),
//------------------------- Champ de Email addresse
                            Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/email_outline.svg',
                                  width: 28,
                                  height: 28,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  "Bilalchehaja@gmail.com",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w200,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 15),
//--------------- Log out Button
                  Container(
                    width: 182,
                    height: 40,
                    padding: EdgeInsets.all(5),

                    decoration: BoxDecoration(
                      color: Color(0XFF4C00FF),
                      borderRadius: BorderRadius.circular(35),
                    ),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Log out",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(width: 10),

                        SvgPicture.asset(
                          'assets/logout_outline.svg',
                          width: 20,
                          height: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
//--- Bottom Navigator Bar
      bottomNavigationBar: _bottomBar(),
    );
  }

  static Widget _bottomBar() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(35),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem('assets/profile_icon.svg', 'Profile', selected: true),
          _NavItem('assets/history_icon.svg', 'History'),
          _NavItem('assets/booking_icon.svg', 'My Booking'),
          _NavItem('assets/explore_icon.svg', 'Explore'),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;

  const _NavItem(this.icon, this.label, {this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 55,
          height: 30,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF5100F5) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: SvgPicture.asset(icon, width: 24, height: 24)),
        ),
        Text(
          label,
          style: TextStyle(
            color: selected ? Color(0xFF5100F5) : Colors.white,
          ),
        ),
      ],
    );
  }
}
