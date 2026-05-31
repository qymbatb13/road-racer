import 'package:flutter/material.dart';
import 'dart:async';
import 'main_menu_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _carAnim;
  late Animation<double> _fadeAnim;
  double _progress = 0.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    _carAnim = Tween<double>(begin: -0.2, end: 1.1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0, 0.4)));
    _ctrl.forward();

    _timer = Timer.periodic(const Duration(milliseconds: 30), (t) {
      setState(() {
        _progress = (_progress + 0.018).clamp(0.0, 1.0);
      });
      if (_progress >= 1.0) {
        t.cancel();
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              PageRouteBuilder(
                pageBuilder: (_, a, __) => const MainMenuScreen(),
                transitionsBuilder: (_, anim, __, child) =>
                    FadeTransition(opacity: anim, child: child),
                transitionDuration: const Duration(milliseconds: 600),
              ),
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        children: [
          // Road stripes background
          CustomPaint(
            size: Size(size.width, size.height),
            painter: _RoadBgPainter(),
          ),
          // Content
          FadeTransition(
            opacity: _fadeAnim,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 80),
                  // Logo
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Color(0xFFFF3C3C), Color(0xFFFF9900)],
                    ).createShader(bounds),
                    child: const Text(
                      'ROAD\nRACER',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 0.9,
                        letterSpacing: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'INFINITE DRIVE',
                    style: TextStyle(
                      color: Color(0xFF888899),
                      fontSize: 14,
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          // Car animation
          AnimatedBuilder(
            animation: _carAnim,
            builder: (_, __) {
              return Positioned(
                left: _carAnim.value * size.width,
                bottom: size.height * 0.25,
                child: const Text('🏎️', style: TextStyle(fontSize: 52)),
              );
            },
          ),
          // Progress bar
          Positioned(
            bottom: 80,
            left: 40,
            right: 40,
            child: Column(
              children: [
                Text(
                  '${(_progress * 100).toInt()}%',
                  style: const TextStyle(
                      color: Color(0xFF888899), fontSize: 13, letterSpacing: 2),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: const Color(0xFF222233),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFFFF3C3C)),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0D0D1F);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Vignette
    final gradient = RadialGradient(
      center: Alignment.center,
      radius: 1.2,
      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader =
            gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
