import 'package:flutter/material.dart';
import 'package:smart_parking_app/presentation/screens/history_screen.dart';
import 'package:smart_parking_app/presentation/screens/profile_screen.dart';

import 'presentation/screens/explore_screen.dart';
import 'presentation/screens/booking_screen.dart';
import 'presentation/screens/select_parking_spot_screen.dart';
import 'presentation/screens/payment_screen.dart';
import 'presentation/screens/signin_screen.dart';

void main() {
      runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SigninScreen(),
      ));
}
