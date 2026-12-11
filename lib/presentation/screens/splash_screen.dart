import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashScreen extends StatefulWidget {
  final Widget Function(VoidCallback) nextScreenBuilder;
  const SplashScreen({super.key, required this.nextScreenBuilder});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  late final Widget nextScreen;
  Timer? timer;
  Timer? timeoutTimer;
  bool showSplash = true;
  bool minimumTimePassed = false;
  bool exploreReady = false;

  //----------- Initialisation
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    nextScreen = widget.nextScreenBuilder(onExploreReady);
    timer = Timer(const Duration(seconds: 5), () {
      minimumTimePassed = true;
      checkLoading();
    });
    timeoutTimer = Timer(const Duration(seconds: 40), hideSplash);
  }

  //----------- Fin du chargement Explore
  void onExploreReady() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      exploreReady = true;
      checkLoading();
    });
  }

  //----------- Vérification du chargement
  void checkLoading() {
    if (minimumTimePassed && exploreReady) {
      hideSplash();
    }
  }

  //----------- Fermeture du Splash Screen
  void hideSplash() {
    if (!mounted || !showSplash) return;
    timeoutTimer?.cancel();
    controller.stop();
    setState(() => showSplash = false);
  }

  //----------- Libération des ressources
  @override
  void dispose() {
    timer?.cancel();
    timeoutTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  //----------- Chargement en arrière-plan
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AbsorbPointer(
          absorbing: showSplash,
          child: nextScreen,
        ),
        if (showSplash) buildSplash(context),
      ],
    );
  }

  //----------- Interface Splash Screen
  Widget buildSplash(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              //----------- Animation du logo
              AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      0, -6 * sin(controller.value * 2 * pi),
                    ),
                    child: child,
                  );
                },
                child: SvgPicture.asset(
                  'assets/parking-marker.svg',
                  width: 120,
                  height: 135,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Smart Parking',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              //----------- Animation du chargement
              AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      final opacity = 0.6 + 0.4 *
                          sin(controller.value * 2 * pi - index * 1.2);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: opacity),
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}