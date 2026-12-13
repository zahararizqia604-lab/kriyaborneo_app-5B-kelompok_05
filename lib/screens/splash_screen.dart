
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _ambientController;
  late AnimationController _introController;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textOffset;
  late Animation<double> _buttonOpacity;
  late Animation<Offset> _buttonOffset;

  Offset _mousePosition = const Offset(-1000, -1000);

  static const Color primaryGreen = Color(0xFF174B2A);
  static const Color oliveGreen = Color(0xFF82964D);
  static const Color gold = Color(0xFFC5A34A);
  static const Color backgroundColor = Color(0xFFFFFEFA);

  @override
  void initState() {
    super.initState();

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _logoScale = Tween<double>(
      begin: 0.55,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(
          0.0,
          0.42,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(
        0.0,
        0.28,
        curve: Curves.easeIn,
      ),
    );

    _textOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(
        0.28,
        0.65,
        curve: Curves.easeIn,
      ),
    );

    _textOffset = Tween<Offset>(
      begin: const Offset(0, 0.45),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(
          0.28,
          0.68,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _buttonOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(
        0.76,
        1.0,
        curve: Curves.easeIn,
      ),
    );

    _buttonOffset = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(
          0.76,
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _introController.forward();
  }

  void _masukLogin() {
    if (!_introController.isCompleted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const HalamanLogin(),
      ),
    );
  }

  void _onMouseHover(PointerEvent event) {
    setState(() {
      _mousePosition = event.localPosition;
    });
  }

  void _onMouseExit(PointerEvent event) {
    setState(() {
      _mousePosition = const Offset(-1000, -1000);
    });
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final logoSize = isMobile ? 185.0 : 245.0;

          return MouseRegion(
            onHover: _onMouseHover,
            onExit: _onMouseExit,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _ambientController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _ParticleBackgroundPainter(
                          progress: _ambientController.value,
                          mousePosition: _mousePosition,
                        ),
                      );
                    },
                  ),
                ),

                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 13 : 28),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: gold.withOpacity(0.25),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  left: isMobile ? 20 : 75,
                  top: constraints.maxHeight * 0.18,
                  child: _buildFloatingLeaf(
                    size: isMobile ? 35 : 65,
                    rotation: -0.5,
                    delay: 0,
                  ),
                ),

                Positioned(
                  right: isMobile ? 20 : 75,
                  bottom: constraints.maxHeight * 0.18,
                  child: _buildFloatingLeaf(
                    size: isMobile ? 40 : 70,
                    rotation: 0.5,
                    delay: 2,
                  ),
                ),

                Positioned(
                  right: isMobile ? 38 : 150,
                  top: constraints.maxHeight * 0.20,
                  child: _buildSparkle(),
                ),

                Positioned(
                  left: isMobile ? 38 : 150,
                  bottom: constraints.maxHeight * 0.20,
                  child: _buildSparkle(),
                ),

                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 35,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 650,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FadeTransition(
                            opacity: _textOpacity,
                            child: Text(
                              'WELCOME TO',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: gold,
                                fontSize: isMobile ? 10 : 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 5,
                              ),
                            ),
                          ),

                          const SizedBox(height: 17),

                          FadeTransition(
                            opacity: _logoOpacity,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: Container(
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: oliveGreen.withOpacity(0.14),
                                      blurRadius: 45,
                                      spreadRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  'assets/images/logo_borneo.png',
                                  width: logoSize,
                                  height: logoSize,
                                  fit: BoxFit.contain,
                                  errorBuilder: (
                                    context,
                                    error,
                                    stackTrace,
                                  ) {
                                    return const Icon(
                                      Icons.storefront_rounded,
                                      size: 130,
                                      color: primaryGreen,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          FadeTransition(
                            opacity: _textOpacity,
                            child: SlideTransition(
                              position: _textOffset,
                              child: Column(
                                children: [
                                  Text(
                                    'KRIYA BORNEO',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.cinzel(
                                      fontSize: isMobile ? 25 : 36,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: isMobile ? 3 : 5,
                                      color: primaryGreen,
                                    ),
                                  ),

                                  const SizedBox(height: 15),

                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: isMobile ? 35 : 55,
                                        height: 1,
                                        color: gold.withOpacity(0.6),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        child: Icon(
                                          Icons.eco_rounded,
                                          size: 17,
                                          color: oliveGreen,
                                        ),
                                      ),
                                      Container(
                                        width: isMobile ? 35 : 55,
                                        height: 1,
                                        color: gold.withOpacity(0.6),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  Text(
                                    'Galeri Kriya & Sasirangan Khas Kalsel',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: isMobile ? 12 : 16,
                                      color: primaryGreen.withOpacity(0.8),
                                      letterSpacing: 0.7,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  Text(
                                    'Melestarikan keindahan budaya melalui karya.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: isMobile ? 10 : 12,
                                      color: primaryGreen.withOpacity(0.55),
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 38),

                          FadeTransition(
                            opacity: _buttonOpacity,
                            child: SlideTransition(
                              position: _buttonOffset,
                              child: AnimatedBuilder(
                                animation: _introController,
                                builder: (context, child) {
                                  final isReady =
                                      _introController.isCompleted;

                                  return IgnorePointer(
                                    ignoring: !isReady,
                                    child: child,
                                  );
                                },
                                child: SizedBox(
                                  width: isMobile ? 205 : 235,
                                  height: 49,
                                  child: ElevatedButton(
                                    onPressed: _masukLogin,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryGreen,
                                      foregroundColor: Colors.white,
                                      elevation: 5,
                                      shadowColor:
                                          primaryGreen.withOpacity(0.25),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(30),
                                        side: const BorderSide(
                                          color: gold,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Text(
                                          'Mulai Jelajahi',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 17,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          FadeTransition(
                            opacity: _buttonOpacity,
                            child: Text(
                              'DISCOVER THE BEAUTY OF BORNEO',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isMobile ? 8 : 10,
                                color: primaryGreen.withOpacity(0.45),
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFloatingLeaf({
    required double size,
    required double rotation,
    required double delay,
  }) {
    return AnimatedBuilder(
      animation: _ambientController,
      builder: (context, child) {
        final movement = math.sin(
          (_ambientController.value * 2 * math.pi) + delay,
        );

        return Transform.translate(
          offset: Offset(0, movement * 13),
          child: Transform.rotate(
            angle: rotation + (movement * 0.12),
            child: child,
          ),
        );
      },
      child: Icon(
        Icons.eco_rounded,
        size: size,
        color: oliveGreen.withOpacity(0.30),
      ),
    );
  }

  Widget _buildSparkle() {
    return AnimatedBuilder(
      animation: _ambientController,
      builder: (context, child) {
        final opacity = 0.2 +
            (0.7 *
                ((math.sin(
                          _ambientController.value * 2 * math.pi,
                        ) +
                        1) /
                    2));

        return Opacity(
          opacity: opacity,
          child: child,
        );
      },
      child: const Icon(
        Icons.auto_awesome,
        color: gold,
        size: 20,
      ),
    );
  }
}

class _ParticleBackgroundPainter extends CustomPainter {
  final double progress;
  final Offset mousePosition;

  _ParticleBackgroundPainter({
    required this.progress,
    required this.mousePosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..color = const Color(0xFFFFFEFA);

    canvas.drawRect(
      Offset.zero & size,
      backgroundPaint,
    );

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFC5A34A).withOpacity(0.10),
          const Color(0xFFFFFFFF).withOpacity(0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.5),
          radius: size.width * 0.7,
        ),
      );

    canvas.drawRect(
      Offset.zero & size,
      glowPaint,
    );

    final random = math.Random(42);

    for (int i = 0; i < 48; i++) {
      final x = random.nextDouble() * size.width;
      final originalY = random.nextDouble() * size.height;

      final movement = math.sin(
        (progress * 2 * math.pi) + i,
      );

      final y = originalY + movement * 15;
      final radius = 1.2 + random.nextDouble() * 2.2;

      final particlePaint = Paint()
        ..color = const Color(0xFFC5A34A).withOpacity(
          0.18 + (random.nextDouble() * 0.38),
        );

      canvas.drawCircle(
        Offset(x, y),
        radius,
        particlePaint,
      );
    }

    if (mousePosition.dx >= 0 &&
        mousePosition.dy >= 0 &&
        mousePosition.dx <= size.width &&
        mousePosition.dy <= size.height) {
      final cursorGlow = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFC5A34A).withOpacity(0.18),
            const Color(0xFF82964D).withOpacity(0.05),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: mousePosition,
            radius: 125,
          ),
        );

      canvas.drawCircle(
        mousePosition,
        125,
        cursorGlow,
      );

      for (int i = 0; i < 8; i++) {
        final angle = (i / 8) * 2 * math.pi +
            (progress * 2 * math.pi);

        final orbitX =
            mousePosition.dx + math.cos(angle) * 28;
        final orbitY =
            mousePosition.dy + math.sin(angle) * 28;

        final cursorParticlePaint = Paint()
          ..color = const Color(0xFFC5A34A).withOpacity(0.65);

        canvas.drawCircle(
          Offset(orbitX, orbitY),
          2,
          cursorParticlePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant _ParticleBackgroundPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.mousePosition != mousePosition;
  }
}
