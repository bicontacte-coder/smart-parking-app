import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

enum PaymentStatusType { loading, success, failed }

class PaymentStatusScreen extends StatefulWidget {
  final PaymentStatusType type;
  final String title;
  final String subtitle;
  final VoidCallback? onComplete;

  const PaymentStatusScreen({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    this.onComplete,
  });

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    if (widget.type != PaymentStatusType.loading) {
      _timer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        widget.onComplete?.call();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusVisual(),
                  const SizedBox(height: 28),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.88),
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusVisual() {
    switch (widget.type) {
      case PaymentStatusType.loading:
        return Column(
          children: [
            const Icon(
              Icons.local_parking_rounded,
              color: Colors.white,
              size: 90,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, _buildAnimatedDot),
            ),
          ],
        );

      case PaymentStatusType.success:
        return _buildCircleIcon(
          color: Colors.greenAccent,
          icon: Icons.check_rounded,
        );

      case PaymentStatusType.failed:
        return _buildCircleIcon(
          color: Colors.redAccent,
          icon: Icons.close_rounded,
        );
    }
  }

  Widget _buildCircleIcon({
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 5),
      ),
      child: Center(
        child: Icon(
          icon,
          color: color,
          size: 60,
        ),
      ),
    );
  }

  Widget _buildAnimatedDot(int index) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = (_controller.value * 2 * pi) - (index * 0.8);
        final wave = (sin(t) + 1) / 2; // 0 -> 1
        final scale = 0.75 + (wave * 0.25);
        final opacity = 0.35 + (wave * 0.65);

        return Opacity(
          opacity: opacity,
          child: Transform.scale(
            scale: scale,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 6,   // صغار شوية كما بغيتي
              height: 6,  // صغار شوية كما بغيتي
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}