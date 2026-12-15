
import 'dart:math' as math;
import 'package:flutter/material.dart';

class HalamanTentang extends StatelessWidget {
  const HalamanTentang({super.key});

  @override
  Widget build(BuildContext context) {
    const anggotaKelompok = [
      {'nama': 'Rizqia Zahara', 'nim': 'E030424066'},
      {'nama': 'Nazwa Astrid NS', 'nim': 'E030424057'},
      {'nama': 'Rasyifa Alicia Puteri', 'nim': 'E030424089'},
      {'nama': 'Azkia Ainu Zulfa', 'nim': 'E030424044'},
    ];

    const hijau = Color(0xFF064E3B);
    const emas = Color(0xFFD4AF37);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F0E6),

      appBar: AppBar(
        title: const Text(
          'Tentang Kriya Borneo',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
            letterSpacing: 0.3,
          ),
        ),
        centerTitle: true,
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        elevation: 0,

        // Animasi header sama seperti halaman katalog
        flexibleSpace: const _AnimatedKriyaHeaderBackground(),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            // Kartu Profil UMKM
            Card(
              color: const Color(0xFFFFFDF7),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/logo_borneo.png',
                      width: 90,
                      height: 90,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.storefront_rounded,
                        size: 70,
                        color: hijau,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Galeri Kriya Borneo',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: hijau,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      'Pusat Sasirangan & Kerajinan Tangan Kalimantan Selatan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),

                    const Divider(height: 28),

                    const Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFFB45309),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Jl. Kampung Sasirangan, Seberang Mesjid, Banjarmasin',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    const Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: Color(0xFFB45309),
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Buka Setiap Hari: 09.00 – 21.00 WITA',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Kriya Borneo menghadirkan karya autentik pengrajin lokal Kalimantan Selatan, mulai dari kain sasirangan pewarna alam, anyaman purun Hulu Sungai, kopiah jangang Margasari, hingga perhiasan batu kecubung Martapura.',
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Kartu Tim Pengembang
            Card(
              color: const Color(0xFFFFFDF7),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.groups_rounded,
                          color: hijau,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tim Pengembang (Kelompok 05 - 5B)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: hijau,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 20),

                    ...anggotaKelompok.map((anggota) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,

                        leading: CircleAvatar(
                          backgroundColor: hijau.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.person,
                            color: hijau,
                          ),
                        ),

                        title: Text(
                          anggota['nama']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),

                        subtitle: Text(
                          anggota['nim']!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ======================================================
// ANIMASI HEADER KRIYA BORNEO
// Sama dengan animasi header halaman katalog
// ======================================================

class _AnimatedKriyaHeaderBackground extends StatefulWidget {
  const _AnimatedKriyaHeaderBackground();

  @override
  State<_AnimatedKriyaHeaderBackground> createState() =>
      _AnimatedKriyaHeaderBackgroundState();
}

class _AnimatedKriyaHeaderBackgroundState
    extends State<_AnimatedKriyaHeaderBackground>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOutSine.transform(
          _controller.value,
        );

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 0.7, -1),
              end: Alignment(1 - t * 0.7, 1),
              colors: const [
                Color(0xFF063C30),
                Color(0xFF08765A),
                Color(0xFF0B5945),
                Color(0xFF063C30),
              ],
              stops: [
                0,
                0.32 + t * 0.12,
                0.72,
                1,
              ],
            ),
          ),
          child: CustomPaint(
            painter: _HeaderOrnamenPainter(progress: t),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}


// ======================================================
// ORNAMEN EMAS BERGERAK
// ======================================================

class _HeaderOrnamenPainter extends CustomPainter {
  const _HeaderOrnamenPainter({
    required this.progress,
  });

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {

    final gold = Paint()
      ..color = const Color(0xFFD9BC70).withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final glow = Paint()
      ..color = const Color(0xFFE8D49A).withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        22,
      );

    canvas.drawCircle(
      Offset(
        size.width * (0.78 + progress * 0.04),
        size.height * 0.05,
      ),
      72,
      glow,
    );

    // Garis lengkung seperti ornamen anyaman
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.56 + i * 0.085) +
          math.sin(progress * math.pi * 2 + i) * 8;

      final path = Path()
        ..moveTo(x, size.height * 0.05)
        ..quadraticBezierTo(
          x - 22,
          size.height * 0.48,
          x + 4,
          size.height * 0.96,
        );

      canvas.drawPath(path, gold);
    }

    // Partikel emas
    final dot = Paint()
      ..color = const Color(0xFFE8D49A).withValues(alpha: 0.30);

    for (var i = 0; i < 14; i++) {
      final x = (i * 97.0 + progress * 34) %
          (size.width + 10);

      final y = 8 + (i * 19.0) % (size.height - 8);

      canvas.drawCircle(
        Offset(x, y),
        i.isEven ? 1.3 : 0.8,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _HeaderOrnamenPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress;
  }
}
