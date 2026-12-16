import 'dart:math' as math;

import 'package:flutter/material.dart';

class HalamanTentang extends StatelessWidget {
  const HalamanTentang({super.key});

  static const Color _hijau = Color(0xFF064E3B);
  static const Color _emas = Color(0xFFD4AF37);
  static const Color _oranye = Color(0xFFB45309);

  static const List<Map<String, String>> _anggotaKelompok = [
    {'nama': 'Rizqia Zahara', 'nim': 'E030424066'},
    {'nama': 'Nazwa Astrid NS', 'nim': 'E030424057'},
    {'nama': 'Rasyifa Alicia Puteri', 'nim': 'E030424089'},
    {'nama': 'Azkia Ainu Zulfa', 'nim': 'E030424044'},
  ];

  static const List<_DataKeunggulan> _keunggulan = [
    _DataKeunggulan(
      Icons.verified_outlined,
      'Karya Autentik',
      'Dibuat langsung oleh pengrajin lokal Kalimantan Selatan.',
    ),
    _DataKeunggulan(
      Icons.handshake_outlined,
      'Dukung Pengrajin',
      'Setiap pembelian ikut menghidupi pengrajin di sekitar kita.',
    ),
    _DataKeunggulan(
      Icons.temple_buddhist_outlined,
      'Warisan Budaya',
      'Menjaga tradisi Banua agar terus hidup dan dikenal luas.',
    ),
    _DataKeunggulan(
      Icons.shopping_bag_outlined,
      'Belanja Mudah',
      'Pesan online, pilih pembayaran dan pengiriman sesuai kebutuhan.',
    ),
  ];

  // Mengambil inisial dari dua kata pertama nama
  static String _inisial(String nama) {
    final kata = nama.trim().split(RegExp(r'\s+'));
    if (kata.isEmpty) return '?';
    if (kata.length == 1) return kata.first[0].toUpperCase();
    return (kata[0][0] + kata[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0E6),
      body: Stack(
        children: [
          const Positioned.fill(child: _LatarHalamanHangat()),
          Column(
            children: [
              // ===== Header beranimasi =====
              _HeaderAnimasi(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
                    child: SizedBox(
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back),
                              color: Colors.white,
                              tooltip: 'Kembali',
                              onPressed: () => Navigator.maybePop(context),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 56),
                            child: Text(
                              'Tentang Kriya Borneo',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ===== Isi halaman =====
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        children: [
                          _MasukBertahap(
                            delay: const Duration(milliseconds: 100),
                            child: _KartuHover(child: _buatKartuProfil()),
                          ),
                          const SizedBox(height: 18),
                          _MasukBertahap(
                            delay: const Duration(milliseconds: 250),
                            child: _KartuHover(child: _buatKartuInfo()),
                          ),
                          const SizedBox(height: 18),
                          _MasukBertahap(
                            delay: const Duration(milliseconds: 400),
                            child: _buatKartuKeunggulan(),
                          ),
                          const SizedBox(height: 18),
                          _MasukBertahap(
                            delay: const Duration(milliseconds: 550),
                            child: _buatKartuTim(),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'KRIYA BORNEO • WARISAN BUDAYA KALIMANTAN',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 9,
                              letterSpacing: 1.3,
                              color: _hijau.withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // Kartu putih standar
  // ---------------------------------------------------------
  Widget _kartuPutih({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _emas.withValues(alpha: 0.22)),
      ),
      child: child,
    );
  }

  Widget _judulSeksi(IconData ikon, String teks) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _hijau.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(ikon, color: _hijau, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: _hijau,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // 1. Profil toko + deskripsi perkenalan
  // ---------------------------------------------------------
  Widget _buatKartuProfil() {
    return _kartuPutih(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
      child: Column(
        children: [
          _MelayangHalus(
            amplitudo: 5,
            child: Container(
              width: 118,
              height: 118,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: _emas.withValues(alpha: 0.7),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _emas.withValues(alpha: 0.25),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/logo_borneo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.storefront_rounded,
                  size: 60,
                  color: _hijau,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Galeri Kriya Borneo',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _hijau,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pusat Sasirangan & Kerajinan Tangan Kalimantan Selatan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: _emas.withValues(alpha: 0.35),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(width: 8, height: 8, color: _emas),
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: _emas.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Galeri Kriya Borneo adalah rumah bagi karya autentik para pengrajin lokal Kalimantan Selatan. '
            'Kami hadir untuk mempertemukan pengrajin dengan para pencinta budaya melalui beragam kerajinan khas Banua '
            'yang dibuat dengan tangan dan sepenuh hati.\n\n'
            'Setiap karya membawa cerita dan warisan leluhur. Dengan berbelanja di sini, Anda ikut menjaga tradisi '
            'tetap hidup sekaligus mendukung keberlangsungan para pengrajin. Kini seluruh koleksi dapat dipesan '
            'dengan mudah secara online, dari memilih produk hingga sampai di rumah Anda.',
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.65,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 2. Alamat & jam buka
  // ---------------------------------------------------------
  Widget _buatKartuInfo() {
    return _kartuPutih(
      child: LayoutBuilder(
        builder: (context, c) {
          final lebar = c.maxWidth >= 560;
          final alamat = _TileInfo(
            ikon: Icons.location_on_outlined,
            label: 'Alamat Galeri',
            isi: 'Jl. Kampung Sasirangan, Seberang Mesjid, Banjarmasin',
          );
          final jam = _TileInfo(
            ikon: Icons.access_time_rounded,
            label: 'Jam Buka',
            isi: 'Setiap Hari: 09.00 – 21.00 WITA',
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _judulSeksi(Icons.storefront_outlined, 'Kunjungi Galeri Kami'),
              const SizedBox(height: 14),
              if (lebar)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: alamat),
                      const SizedBox(width: 12),
                      Expanded(child: jam),
                    ],
                  ),
                )
              else ...[alamat, const SizedBox(height: 10), jam],
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------
  // 3. Keunggulan / nilai toko
  // ---------------------------------------------------------
  Widget _buatKartuKeunggulan() {
    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulSeksi(Icons.auto_awesome_outlined, 'Mengapa Kriya Borneo'),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final kolom = c.maxWidth >= 760 ? 4 : (c.maxWidth >= 380 ? 2 : 1);
              const jarak = 12.0;
              final lebarItem = (c.maxWidth - jarak * (kolom - 1)) / kolom;
              return Wrap(
                spacing: jarak,
                runSpacing: jarak,
                children: List.generate(_keunggulan.length, (i) {
                  return SizedBox(
                    width: lebarItem,
                    child: _MasukBertahap(
                      delay: Duration(milliseconds: 650 + 90 * i),
                      child: _TileKeunggulan(data: _keunggulan[i]),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // 4. Tim pengembang
  // ---------------------------------------------------------
  Widget _buatKartuTim() {
    return _kartuPutih(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _judulSeksi(
            Icons.groups_rounded,
            'Tim Pengembang (Kelompok 05 - 5B)',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final kolom = c.maxWidth >= 700 ? 4 : (c.maxWidth >= 380 ? 2 : 1);
              const jarak = 12.0;
              final lebarItem = (c.maxWidth - jarak * (kolom - 1)) / kolom;
              return Wrap(
                spacing: jarak,
                runSpacing: jarak,
                children: List.generate(_anggotaKelompok.length, (i) {
                  final a = _anggotaKelompok[i];
                  return SizedBox(
                    width: lebarItem,
                    child: _MasukBertahap(
                      delay: Duration(milliseconds: 750 + 110 * i),
                      child: _KartuAnggota(
                        nama: a['nama']!,
                        nim: a['nim']!,
                        inisial: _inisial(a['nama']!),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ====================  KOMPONEN KARTU  ======================
// ============================================================

class _DataKeunggulan {
  final IconData ikon;
  final String judul;
  final String isi;
  const _DataKeunggulan(this.ikon, this.judul, this.isi);
}

/// Tile informasi (alamat / jam buka) dengan ikon bulat emas.
class _TileInfo extends StatelessWidget {
  const _TileInfo({
    required this.ikon,
    required this.label,
    required this.isi,
  });

  final IconData ikon;
  final String label;
  final String isi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF064E3B).withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(ikon, color: const Color(0xFFB45309), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isi,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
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

/// Tile keunggulan toko: terangkat sedikit saat disorot mouse.
class _TileKeunggulan extends StatefulWidget {
  const _TileKeunggulan({required this.data});
  final _DataKeunggulan data;

  @override
  State<_TileKeunggulan> createState() => _TileKeunggulanState();
}

class _TileKeunggulanState extends State<_TileKeunggulan> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _hover ? const Color(0xFFFFF8E1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hover
                ? const Color(0xFFD4AF37).withValues(alpha: 0.7)
                : const Color(0xFF064E3B).withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF064E3B,
              ).withValues(alpha: _hover ? 0.14 : 0.04),
              blurRadius: _hover ? 16 : 8,
              offset: Offset(0, _hover ? 8 : 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF064E3B), Color(0xFF0B6B52)],
                ),
              ),
              child: Icon(d.ikon, color: const Color(0xFFE8D49A), size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              d.judul,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: Color(0xFF064E3B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              d.isi,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu anggota tim: avatar berinisial dengan cincin emas, nama, dan NIM.
class _KartuAnggota extends StatefulWidget {
  const _KartuAnggota({
    required this.nama,
    required this.nim,
    required this.inisial,
  });

  final String nama;
  final String nim;
  final String inisial;

  @override
  State<_KartuAnggota> createState() => _KartuAnggotaState();
}

class _KartuAnggotaState extends State<_KartuAnggota> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hover ? -6 : 0, 0),
        padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _hover ? const Color(0xFFFFF8E1) : Colors.white,
              const Color(0xFFFFFDF7),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _hover
                ? const Color(0xFFD4AF37).withValues(alpha: 0.75)
                : const Color(0xFF064E3B).withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF064E3B,
              ).withValues(alpha: _hover ? 0.18 : 0.05),
              blurRadius: _hover ? 22 : 10,
              offset: Offset(0, _hover ? 12 : 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Avatar: cincin emas + lingkaran hijau berinisial
            AnimatedScale(
              scale: _hover ? 1.08 : 1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: Container(
                width: 74,
                height: 74,
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE8D49A), Color(0xFFD4AF37)],
                  ),
                ),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF064E3B), Color(0xFF0B6B52)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.inisial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.nama,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF064E3B).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.nim,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF064E3B),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ====================  KODE ANIMASI  ========================
// ============================================================

/// Header hijau dengan gradasi yang bergerak pelan + ornamen emas,
/// sama gayanya dengan header di halaman katalog.
class _HeaderAnimasi extends StatefulWidget {
  const _HeaderAnimasi({required this.child});
  final Widget child;

  @override
  State<_HeaderAnimasi> createState() => _HeaderAnimasiState();
}

class _HeaderAnimasiState extends State<_HeaderAnimasi>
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
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = Curves.easeInOutSine.transform(_controller.value);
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
                        stops: [0, 0.32 + t * 0.12, 0.72, 1],
                      ),
                    ),
                    child: CustomPaint(
                      painter: _HeaderOrnamenPainter(progress: t),
                      child: const SizedBox.expand(),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(width: double.infinity, child: widget.child),
        ],
      ),
    );
  }
}

class _HeaderOrnamenPainter extends CustomPainter {
  const _HeaderOrnamenPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()
      ..color = const Color(0xFFD9BC70).withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final glow = Paint()
      ..color = const Color(0xFFE8D49A).withValues(alpha: 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawCircle(
      Offset(size.width * (0.78 + progress * 0.04), size.height * 0.05),
      72,
      glow,
    );
    for (var i = 0; i < 5; i++) {
      final x =
          size.width * (0.56 + i * 0.085) +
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
    final dot = Paint()
      ..color = const Color(0xFFE8D49A).withValues(alpha: 0.30);
    for (var i = 0; i < 14; i++) {
      final x = (i * 97.0 + progress * 34) % (size.width + 10);
      final y = 8 + (i * 19.0) % (size.height - 8);
      canvas.drawCircle(Offset(x, y), i.isEven ? 1.3 : 0.8, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _HeaderOrnamenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Latar halaman hangat (ivory-sage) dengan ornamen anyaman tipis,
/// sama dengan latar katalog.
class _LatarHalamanHangat extends StatelessWidget {
  const _LatarHalamanHangat();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F1E5),
            Color(0xFFEAF0E7),
            Color(0xFFF8F5EC),
            Color(0xFFE8EEE5),
          ],
          stops: [0, 0.38, 0.72, 1],
        ),
      ),
      child: CustomPaint(
        painter: _OrnamenLatarPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _OrnamenLatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42);
    glow.color = const Color(0xFFB7C8A5).withValues(alpha: 0.17);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.18), 115, glow);
    glow.color = const Color(0xFFD7BD79).withValues(alpha: 0.13);
    canvas.drawCircle(Offset(size.width * 0.94, size.height * 0.68), 145, glow);

    final motif = Paint()
      ..color = const Color(0xFF52745A).withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 42.0;
    for (double y = 18; y < size.height + step; y += step) {
      for (double x = 18; x < size.width + step; x += step) {
        final path = Path()
          ..moveTo(x, y - 7)
          ..lineTo(x + 7, y)
          ..lineTo(x, y + 7)
          ..lineTo(x - 7, y)
          ..close();
        canvas.drawPath(path, motif);
      }
    }

    final speck = Paint()
      ..color = const Color(0xFFB79A54).withValues(alpha: 0.16);
    for (var i = 0; i < 34; i++) {
      final x = (i * 113.0 + 23) % (size.width + 1);
      final y = (i * 71.0 + 31) % (size.height + 1);
      canvas.drawCircle(Offset(x, y), i % 3 == 0 ? 1.4 : 0.8, speck);
    }
  }

  @override
  bool shouldRepaint(covariant _OrnamenLatarPainter oldDelegate) => false;
}

/// Masuk bertahap: fade + geser naik, dengan jeda per item.
class _MasukBertahap extends StatefulWidget {
  const _MasukBertahap({required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<_MasukBertahap> createState() => _MasukBertahapState();
}

class _MasukBertahapState extends State<_MasukBertahap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Kartu terangkat sedikit + bayangan hijau saat disorot mouse.
class _KartuHover extends StatefulWidget {
  const _KartuHover({required this.child});
  final Widget child;

  @override
  State<_KartuHover> createState() => _KartuHoverState();
}

class _KartuHoverState extends State<_KartuHover> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hover ? -3 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF064E3B,
              ).withValues(alpha: _hover ? 0.16 : 0.07),
              blurRadius: _hover ? 22 : 12,
              offset: Offset(0, _hover ? 10 : 5),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Melayang naik-turun pelan (untuk logo).
class _MelayangHalus extends StatefulWidget {
  const _MelayangHalus({required this.child, this.amplitudo = 6});
  final Widget child;
  final double amplitudo;

  @override
  State<_MelayangHalus> createState() => _MelayangHalusState();
}

class _MelayangHalusState extends State<_MelayangHalus>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -widget.amplitudo * curve.value),
        child: child,
      ),
    );
  }
}
