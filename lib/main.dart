import 'package:flutter/material.dart';
import 'presentation/screens/main_navigation_screen.dart';
import 'presentation/screens/splash_screen.dart';

void main() {
  runApp(
    MaterialApp(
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