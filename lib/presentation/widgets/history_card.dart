import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:smart_parking_app/domain/entities/history_item.dart';

class HistoryCard extends StatelessWidget {
  final HistoryItem item;

  const HistoryCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = item.status == "Completed";
    final Color statusColor = isCompleted
        ? const Color(0xFF16A34A)
        : const Color(0xFFFF0004);

    final String pointIcon =
        'assets/point_outline_${isCompleted ? "green" : "red"}.svg';

    final String date =
        '${item.date.day.toString().padLeft(2, '0')}/${item.date.month.toString().padLeft(2, '0')}/${item.date.year}';
    return Container(
      width: double.infinity,
      height: 131,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(35),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: Image.asset(
              item.booking.parking.image,
              width: 172,
              height: 97,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.booking.parking.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8),

                Row(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 16),
                      child: Text(
                        '${item.booking.totalPrice} DH',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF712DF5),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      item.booking.spot,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF712DF5),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      '${item.booking.duration ~/ 60} h ${item.booking.duration % 60} m',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF712DF5),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),

                Row(
                  children: [
                    SvgPicture.asset(pointIcon),

                    Text(
                      item.status,
                      style: TextStyle(fontSize: 14, color: statusColor),
                    ),

                    SizedBox(width: 8),

                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF712DF5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
