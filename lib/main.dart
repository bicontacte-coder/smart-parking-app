import 'package:flutter/material.dart';
import 'data/services/api.services.dart';
import 'presentation/screens/signin_screen.dart';
import 'presentation/screens/main_navigation_screen.dart';
import 'presentation/screens/splash_screen.dart';

void main() {
  final navigatorKey = GlobalKey<NavigatorState>();

  ApiService.onSessionExpired = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SigninScreen()),
      (_) => false,
    );
  };
  runApp(
    MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      home: SplashScreen(
        nextScreenBuilder: (onReady) => MainNavigationScreen(
          initialIndex: 3,
          onReady: onReady,
        ),
      ),
    ),
  );
}