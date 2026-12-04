import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smart_parking_app/domain/entities/booking.dart';
import 'package:smart_parking_app/domain/entities/parking.dart';
import 'package:smart_parking_app/domain/entities/history_item.dart';
import 'package:smart_parking_app/presentation/widgets/history_card.dart';

class HistoryScreen extends StatelessWidget {
  HistoryScreen({super.key});

  late final Parking parking = Parking(
    name: "Parking de la Gare",
    address: "Boulevard Zerktouni, Oujda",
    latitude: 34.6814,
    longitude: -1.9086,
    price: 5,
    availableSpots: 8,
    rating: 3.8,
    image: 'assets/parking-gare.png',
  );

  late final List<HistoryItem> historyItems = [
    HistoryItem(
      booking: Booking(
        parking: parking,
        spot: 'B03',
        duration: 200,
        totalPrice: 10,
      ),
      date: DateTime(2026, 12, 25),
      status: 'Completed',
    ),

    HistoryItem(
      booking: Booking(
        parking: parking,
        spot: 'C05',
        duration: 200,
        totalPrice: 10,
      ),
      date: DateTime(2026, 12, 24),
      status: "Cancelled",
    ),

    HistoryItem(
      booking: Booking(
        parking: parking,
        spot: 'B04',
        duration: 200,
        totalPrice: 10,
      ),
      date: DateTime(2026, 12, 25),
      status: 'Completed',
    ),

    HistoryItem(
      booking: Booking(
        parking: parking,
        spot: 'C06',
        duration: 200,
        totalPrice: 10,
      ),
      date: DateTime(2026, 12, 24),
      status: "Cancelled",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9B5DE5), Color(0xFFB45AD6)],
          ),
        ),

        padding: const EdgeInsets.only(top: 60, left: 10, right: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  'assets/history_icon.svg',
                  width: 30,
                  height: 30,
                ),
                const Text(
                  "History",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w400,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Expanded(
              child: ListView.separated(
                itemCount: historyItems.length,
                separatorBuilder: (context, index) {
                  return const SizedBox(height: 25);
                },
                itemBuilder: (context, index) {
                  return HistoryCard(item: historyItems[index]);
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _bottomBar(),
    );
  }

  static Widget _bottomBar() {
    return Container(
      margin: const EdgeInsets.all(12),
      height: 75,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(35),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem('assets/profile_icon.svg', 'Profile'),
          _NavItem('assets/history_icon.svg', 'History', selected: true),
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
    print('Building NavItem $label');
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
            fontSize: 12,
          ),
        ),
        // Icon(
        //   Icons.circle,
        //   size: 24,
        //   color: selected ? Color(0xFF5100F5) : Colors.white,
        // ),
        // Text(
        //   label,
        //   style: TextStyle(
        //     color: selected ? Color(0xFF5100F5) : Colors.white,
        //     fontSize: 12,
        //   ),
        // ),
      ],
    );
    // Container(
    //   color: Colors.red,
    //   padding: const EdgeInsets.all(5),
    //   child: Text(label, style: TextStyle(color: Colors.black, fontSize: 14)),
    // );
  }
}
