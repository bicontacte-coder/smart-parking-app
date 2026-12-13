import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smart_parking_app/data/services/profile_service.dart';
import 'package:smart_parking_app/data/services/auth_service.dart';
import 'main_navigation_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const Color primaryPurple = Color(0xFF8436B5);
  static const Color iconPurple = Color(0xFF7430A8);
  static const Color iconBlue = Color(0XFF4C00FF);
  static const Color borderColor = Color(0XFFE8DDF0);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Profile data and controllers
  final TextEditingController fullNameController = TextEditingController();

  String email = '';
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    super.dispose();
  }

  // GET /api/profile
  Future<void> fetchProfile() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final profile = await ProfileService.getProfile();

      if (!mounted) return;

      setState(() {
        fullNameController.text = profile['full_name']?.toString() ?? '';
        email = profile['email']?.toString() ?? '';
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  // PATCH /api/profile
  Future<void> updateProfile() async {
    final fullName = fullNameController.text.trim();
    if (fullName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Full name cannot be empty')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final profile = await ProfileService.updateProfile(fullName: fullName);

      if (!mounted) return;

      setState(() {
        fullNameController.text = profile['full_name']?.toString() ?? fullName;
        email = profile['email']?.toString() ?? email;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  // Logout and remmove JWT
  Future<void> logout() async {
    await AuthService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(initialIndex: 3),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-0.45, -0.05),
            end: Alignment(0.94, 0.05),
            colors: [Color(0xFF712DF5), Color(0xFF8B13D0)],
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
              style: TextStyle(fontSize: 32, color: Colors.white),
            ),

            const SizedBox(height: 15),

            // Loading state
            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              )
            // Error state with retry
            else if (errorMessage != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.white,
                        size: 45,
                      ),
                      const SizedBox(height: 15),

                      // Display the exception
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: fetchProfile,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 90),
                  child: Container(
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

                        // Real full name
                        Text(
                          fullNameController.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        // Real email
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w300,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Container(
                          width: double.infinity,
                          height: 210,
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

                                  // Editable full name
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        'assets/person-outline.svg',
                                        width: 28,
                                        height: 28,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: TextField(
                                          controller: fullNameController,
                                          maxLines: 1,
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            isDense: true,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w200,
                                            color: Color(0xFF29213A),
                                          ),
                                        ),
                                      ),

                                      // save button
                                      IconButton(
                                        onPressed: isSaving
                                            ? null
                                            : updateProfile,
                                        icon: isSaving
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : const Icon(
                                                Icons.save_outlined,
                                                color: Color(0xFF4C00FF),
                                              ),
                                      ),
                                    ],
                                  ),

                                  const Divider(
                                    height: 30,
                                    thickness: 0.7,
                                    color: Color(0xFFEDE9F2),
                                  ),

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
                                  // Real email, read-only
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        'assets/email_outline.svg',
                                        width: 28,
                                        height: 28,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w300,
                                          ),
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
                        // Functional log out Button
                        SizedBox(
                          width: 182,
                          height: 40,
                          child: ElevatedButton(
                            onPressed: logout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4C00FF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(35),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Log out",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                SizedBox(width: 10),

                                Icon(Icons.logout, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      //--- Bottom Navigator Bar
      
    );
  }
}

// Original Bottom Navigation
Widget _bottomBar() {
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
          style: TextStyle(color: selected ? Color(0xFF5100F5) : Colors.white),
        ),
      ],
    );
  }
}
