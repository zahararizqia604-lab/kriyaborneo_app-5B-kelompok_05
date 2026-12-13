
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'admin_dashboard_screen.dart';
import 'katalog_screen.dart';
import 'register_screen.dart';

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin>
    with TickerProviderStateMixin {
  final TextEditingController _usernameController =
      TextEditingController();
  final TextEditingController _passwordController =
      TextEditingController();

  bool _sembunyikanPassword = true;

  late AnimationController _backgroundController;
  late AnimationController _contentController;

  late Animation<double> _cardOpacity;
  late Animation<Offset> _cardPosition;
  late Animation<double> _logoScale;

  Offset _mousePosition = const Offset(-1000, -1000);

  static const Color primaryGreen = Color(0xFF174B2A);
  static const Color oliveGreen = Color(0xFF82964D);
  static const Color gold = Color(0xFFC5A34A);
  static const Color ivory = Color(0xFFFFFEFA);

  @override
  void initState() {
    super.initState();

    // Animasi background bergerak.
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    // Animasi kemunculan konten login.
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _logoScale = Tween<double>(
      begin: 0.75,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(
          0,
          0.55,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    _cardOpacity = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(
        0.3,
        1,
        curve: Curves.easeIn,
      ),
    );

    _cardPosition = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(
          0.3,
          1,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _contentController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _backgroundController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _prosesLogin() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Username dan password wajib diisi!',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    UserModel? userCocok;

    for (final user in daftarUser) {
      if (user.username.toLowerCase() ==
              username.toLowerCase() &&
          user.password == password) {
        userCocok = user;
        break;
      }
    }

    if (userCocok == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Username atau password salah!',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    currentUser = userCocok;

    if (userCocok.role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const HalamanAdminDashboard(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HalamanKatalog(),
        ),
      );
    }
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
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      backgroundColor: ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return MouseRegion(
            onHover: _onMouseHover,
            onExit: _onMouseExit,
            child: Stack(
              children: [
                // Background animasi.
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _backgroundController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _LoginBackgroundPainter(
                          progress: _backgroundController.value,
                          mousePosition: _mousePosition,
                        ),
                      );
                    },
                  ),
                ),

                // Ornamen kiri.
                Positioned(
                  left: 25,
                  top: constraints.maxHeight * 0.2,
                  child: _floatingLeaf(45, -0.5),
                ),

                // Ornamen kanan.
                Positioned(
                  right: 25,
                  bottom: constraints.maxHeight * 0.2,
                  child: _floatingLeaf(55, 0.5),
                ),

                // Konten login.
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 430,
                      ),
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          // Logo dengan animasi zoom.
                          ScaleTransition(
                            scale: _logoScale,
                            child: Container(
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: oliveGreen.withOpacity(0.12),
                                    blurRadius: 30,
                                    spreadRadius: 3,
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'assets/images/logo_kriya_borneo.png',
                                width: isMobile ? 155 : 190,
                                height: isMobile ? 155 : 190,
                                fit: BoxFit.contain,
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.storefront_rounded,
                                    size: 120,
                                    color: primaryGreen,
                                  );
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Selamat Datang',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: primaryGreen,
                              letterSpacing: 0.5,
                            ),
                          ),

                          const SizedBox(height: 7),

                          const Text(
                            'Silakan masuk sebagai Admin atau Pelanggan',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF777F72),
                            ),
                          ),

                          const SizedBox(height: 25),

                          // Card login dengan animasi.
                          FadeTransition(
                            opacity: _cardOpacity,
                            child: SlideTransition(
                              position: _cardPosition,
                              child: Card(
                                color: Colors.white,
                                elevation: 8,
                                shadowColor:
                                    primaryGreen.withOpacity(0.10),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(22),
                                  side: BorderSide(
                                    color: gold.withOpacity(0.35),
                                  ),
                                ),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const Text(
                                        'Masuk ke Akun Anda',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight:
                                              FontWeight.bold,
                                          color: primaryGreen,
                                        ),
                                      ),

                                      const SizedBox(height: 22),

                                      // Username.
                                      TextField(
                                        controller:
                                            _usernameController,
                                        decoration:
                                            _inputDecoration(
                                          label: 'Username',
                                          icon:
                                              Icons.person_outline,
                                        ),
                                      ),

                                      const SizedBox(height: 17),

                                      // Password.
                                      TextField(
                                        controller:
                                            _passwordController,
                                        obscureText:
                                            _sembunyikanPassword,
                                        decoration: _inputDecoration(
                                          label: 'Password',
                                          icon: Icons.lock_outline,
                                          suffix: IconButton(
                                            icon: Icon(
                                              _sembunyikanPassword
                                                  ? Icons.visibility_off
                                                  : Icons.visibility,
                                              color: oliveGreen,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _sembunyikanPassword =
                                                    !_sembunyikanPassword;
                                              });
                                            },
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 23),

                                      // Tombol login.
                                      SizedBox(
                                        height: 51,
                                        child: ElevatedButton(
                                          onPressed: _prosesLogin,
                                          style: ElevatedButton
                                              .styleFrom(
                                            backgroundColor:
                                                primaryGreen,
                                            foregroundColor:
                                                Colors.white,
                                            elevation: 3,
                                            shape:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius
                                                      .circular(13),
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment
                                                    .center,
                                            children: [
                                              Icon(
                                                Icons.login_rounded,
                                                size: 20,
                                              ),
                                              SizedBox(width: 9),
                                              Text(
                                                'Masuk (Login)',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 14),

                                      // Pendaftaran.
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Flexible(
                                            child: Text(
                                              'Belum punya akun? ',
                                              style: TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const HalamanRegister(),
                                                ),
                                              );
                                            },
                                            child: const Text(
                                              'Daftar Sekarang',
                                              style: TextStyle(
                                                fontWeight:
                                                    FontWeight.bold,
                                                color: gold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Akun demo.
                          FadeTransition(
                            opacity: _cardOpacity,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: oliveGreen.withOpacity(0.08),
                                borderRadius:
                                    BorderRadius.circular(15),
                                border: Border.all(
                                  color: oliveGreen.withOpacity(0.25),
                                ),
                              ),
                              child: const Column(
                                children: [
                                  Text(
                                    'Akun Demo Pengujian',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: primaryGreen,
                                    ),
                                  ),
                                  SizedBox(height: 7),
                                  Text(
                                    'Admin: admin / admin123\n'
                                    'Pelanggan: pelanggan / 123456',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF596456),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Text(
                            'KRIYA BORNEO • WARISAN BUDAYA KALIMANTAN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 1.1,
                              color: primaryGreen.withOpacity(0.55),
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

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(
        icon,
        color: oliveGreen,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFFFFEFA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: oliveGreen.withOpacity(0.3),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: oliveGreen.withOpacity(0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.7,
        ),
      ),
    );
  }

  Widget _floatingLeaf(double size, double rotation) {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        final movement = math.sin(
          _backgroundController.value * 2 * math.pi,
        );

        return Transform.translate(
          offset: Offset(0, movement * 12),
          child: Transform.rotate(
            angle: rotation + movement * 0.1,
            child: child,
          ),
        );
      },
      child: Icon(
        Icons.eco_rounded,
        size: size,
        color: oliveGreen.withOpacity(0.25),
      ),
    );
  }
}

// Painter background login.
class _LoginBackgroundPainter extends CustomPainter {
  final double progress;
  final Offset mousePosition;

  _LoginBackgroundPainter({
    required this.progress,
    required this.mousePosition,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFEFA),
    );

    // Cahaya background.
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFC5A34A).withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.5),
          radius: size.width * 0.75,
        ),
      );

    canvas.drawRect(
      Offset.zero & size,
      glowPaint,
    );

    // Partikel emas.
    final random = math.Random(42);

    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final originalY = random.nextDouble() * size.height;

      final movement = math.sin(
        progress * 2 * math.pi + i,
      );

      final y = originalY + movement * 14;

      final radius = 1.0 + random.nextDouble() * 2;

      final paint = Paint()
        ..color = const Color(0xFFC5A34A).withOpacity(0.35);

      canvas.drawCircle(
        Offset(x, y),
        radius,
        paint,
      );
    }

    // Cahaya mengikuti kursor.
    if (mousePosition.dx >= 0 &&
        mousePosition.dy >= 0 &&
        mousePosition.dx <= size.width &&
        mousePosition.dy <= size.height) {
      final cursorPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFC5A34A).withOpacity(0.16),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: mousePosition,
            radius: 120,
          ),
        );

      canvas.drawCircle(
        mousePosition,
        120,
        cursorPaint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _LoginBackgroundPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.mousePosition != mousePosition;
  }
}
