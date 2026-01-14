import 'dart:async';
import 'dart:math' as math;

import 'package:cityguide/screens/adminDashboard.dart';
import 'package:cityguide/screens/dashboard.dart';
import 'package:cityguide/screens/login.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _CityGuideSplashScreenState();
}

class _CityGuideSplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _loadingController;
  late AnimationController _floatingController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _loadingAnimation;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _loadingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _floatingController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );

    // Animations
    _fadeAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _loadingAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _loadingController, curve: Curves.easeInOut),
    );
    _floatingAnimation = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.easeInOut),
    );

    // Start animations
    _startAnimations();

    // Navigate after 3 seconds
    Timer(const Duration(seconds: 3), _checkLoginStatus);
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _fadeController.forward();
    _scaleController.forward();

    await Future.delayed(const Duration(milliseconds: 500));
    _loadingController.repeat();
    _floatingController.repeat(reverse: true);
  }

  Future<void> _checkLoginStatus() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (user != null) {
      try {
        var doc = await FirebaseFirestore.instance
            .collection('Users')
            .doc(user.uid)
            .get();

        if (doc.exists && doc.data() != null) {
          int role = doc['role'] ?? 1;
          if (role == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminDashboard()),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Dashboard()),
            );
          }
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Login()),
          );
        }
      } catch (e) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Login()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _loadingController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFF), Color(0xFFE8F2FF)],
          ),
        ),
        child: Stack(
          children: [
            _buildFloatingShapes(),
            _buildCitySkyline(),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogo(),
                  const SizedBox(height: 80),
                  _buildLoadingIndicator(),
                ],
              ),
            ),
            _buildVersionInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingShapes() {
    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -50 + (_floatingAnimation.value * 20),
              right: -50,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4A90E2).withOpacity(0.1),
                      const Color(0xFF7BB3F0).withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -30 - (_floatingAnimation.value * 15),
              left: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4A90E2).withOpacity(0.08),
                      const Color(0xFF7BB3F0).withOpacity(0.03),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCitySkyline() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 120,
      child: CustomPaint(painter: CitySkylinePainter(), size: Size.infinite),
    );
  }

  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: Column(
                  children: [
                    Container(
                      width: 200,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF4A90E2).withOpacity(0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                    RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF2C3E50),
                          letterSpacing: -1,
                          height: 1.1,
                        ),
                        children: [
                          TextSpan(
                            text: 'City',
                            style: TextStyle(
                              color: Color(0xFF4A90E2),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(text: 'Guide'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'EXPLORE • DISCOVER • NAVIGATE',
                      style: TextStyle(
                        fontSize: 13,
                        color: const Color(0xFF7F8C8D).withOpacity(0.8),
                        fontWeight: FontWeight.w300,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return AnimatedBuilder(
      animation: _loadingAnimation,
      builder: (context, child) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                final delay = index * 0.3;
                final animValue = (_loadingAnimation.value + delay) % 1.0;
                final scale = 1.0 + (math.sin(animValue * 2 * math.pi) * 0.5);

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4A90E2),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            Container(
              width: 120,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFF4A90E2).withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _loadingAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4A90E2), Color(0xFF7BB3F0)],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVersionInfo() {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeAnimation.value * 0.6,
            child: Text(
              'Version 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: const Color(0xFF7F8C8D).withOpacity(0.6),
                fontWeight: FontWeight.w300,
              ),
            ),
          );
        },
      ),
    );
  }
}

// Skyline painter
class CitySkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A90E2).withOpacity(0.06)
      ..style = PaintingStyle.fill;

    final path = Path();
    final buildings = [
      {'x': 0.0, 'width': 0.15, 'height': 0.4},
      {'x': 0.15, 'width': 0.08, 'height': 0.6},
      {'x': 0.23, 'width': 0.12, 'height': 0.3},
      {'x': 0.35, 'width': 0.1, 'height': 0.7},
      {'x': 0.45, 'width': 0.15, 'height': 0.5},
      {'x': 0.6, 'width': 0.08, 'height': 0.4},
      {'x': 0.68, 'width': 0.12, 'height': 0.8},
      {'x': 0.8, 'width': 0.2, 'height': 0.35},
    ];

    path.moveTo(0, size.height);
    for (final building in buildings) {
      final x = building['x']! * size.width;
      final width = building['width']! * size.width;
      final height = building['height']! * size.height;

      path.lineTo(x, size.height - height);
      path.lineTo(x + width, size.height - height);
      path.lineTo(x + width, size.height);
    }
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
