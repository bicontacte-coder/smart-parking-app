import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smart_parking_app/data/services/api.services.dart';
import 'package:smart_parking_app/domain/entities/booking.dart';
import 'package:smart_parking_app/domain/entities/parking.dart';
import 'package:smart_parking_app/domain/entities/history_item.dart';
import 'package:smart_parking_app/presentation/widgets/history_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryItem> historyItems = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  // Fetch authenticated user's booking history.
  Future<void> fetchHistory() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await ApiService.get(
        '/bookings/history',
        authenticated: true,
      );

      final List<dynamic> bookings = response['data'] ?? [];

      final List<HistoryItem> loadedItems = bookings.map((item) {
        final bookingData = Map<String, dynamic>.from(item);

        // Convert backend status to display status.
        final String backendstatus = (bookingData['status'] ?? '').toString();

        final String displayStatus = switch (backendstatus) {
          'COMPLETED' => 'completed',
          'CANCELLED' => 'cancelled',
          'CONFIRMED' => 'confirmed',
          _ => backendstatus,
        };

        // Use  start_time xhen available, otherwise created_at.
        final String? dateValue =
            bookingData['start_time']?.toString() ??
            bookingData['created_at']?.toString();

        final DateTime bookingDate = dateValue != null
            ? DateTime.parse(dateValue).toLocal()
            : DateTime.now();

        // Build Parking from the fields returned by history API.
        final Parking parking = Parking(
          id: bookingData['parking_id']?.toString(),
          name: bookingData['parking_name']?.toString() ?? 'unknown Parking',
          address: bookingData['parking_address'],
          latitude: 0,
          longitude: 0,
          price: 0,
          availableSpots: 0,
          rating: 0,
          image: 'assets/parking-gare.png',
        );

        final durationValue = bookingData['duration_minutes'];
        final priceValue = bookingData['total_price'];

        // Build Booking using real APi values.
        final Booking booking = Booking(
          parking: parking,
          spot: bookingData['spot_number']?.toString() ?? "N/A",
          duration: durationValue is num
              ? durationValue.toInt()
              : int.tryParse(durationValue?.toString() ?? '') ?? 0,

          totalPrice: priceValue is num
              ? priceValue.toDouble()
              : double.tryParse(priceValue?.toString() ?? '') ?? 0,
        );

        return HistoryItem(
          booking: booking,
          date: bookingDate,
          status: displayStatus,
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        historyItems = loadedItems;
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
            // History title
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

            // Loading state.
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
                        onPressed: fetchHistory,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            // Empty state.
            else if (historyItems.isEmpty)
              const Expanded(
                child: Center(
                  child: Text(
                    'No booking history yer.',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchHistory,
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 90),
                    itemCount: historyItems.length,
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 25);
                    },
                    itemBuilder: (context, index) {
                      return HistoryCard(item: historyItems[index]);
                    },
                  ),
                ),
              ),
          ],
        ),
      ),

      // Bottom Navigation: unchanged.
      bottomNavigationBar: _bottomBar(),
    );
  }
}

// Original Bottom Navigation: unchanged
Widget _bottomBar() {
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

// Original navigation item.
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
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
