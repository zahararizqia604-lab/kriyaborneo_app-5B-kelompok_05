
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../models/produk_model.dart';

typedef TransaksiMap = Map<String, dynamic>;

// Menyimpan daftar riwayat transaksi selama aplikasi berjalan
final List<TransaksiMap> daftarRiwayatTransaksi = [];

// ============================================================
// HALAMAN RIWAYAT & REKAP OMZET
// ============================================================

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});

  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
  int get _totalOmzet {
    int total = 0;
    for (final trx in daftarRiwayatTransaksi) {
      total += (trx['total'] as int);
    }
    return total;
  }

  void _tampilkanDetailNota(TransaksiMap trx) {
    final List<TransaksiMap> items =
        List<TransaksiMap>.from(trx['items']);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Column(
          children: [
            const Icon(
              Icons.receipt_long,
              color: Color(0xFF064E3B),
              size: 40,
            ),
            const SizedBox(height: 6),
            Text(
              trx['kode'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              trx['waktu'],
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(),
              Text(
                'Pelanggan : ${trx['pelanggan']}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Metode    : ${trx['metode']}',
                style: const TextStyle(fontSize: 12),
              ),
              const Divider(),
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item['nama']} (${item['qty']}x)',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Text(
                        formatRupiah(item['subtotal'] as int),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(),
              if ((trx['diskon'] ?? 0) > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Diskon Voucher',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                      ),
                    ),
                    Text(
                      '- ${formatRupiah(trx['diskon'] as int)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Bayar',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatRupiah(trx['total'] as int),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buatKartuRingkasan({
    required String judul,
    required String nilai,
    required IconData ikon,
    required Color warna,
  }) {
    return Expanded(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 15 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Card(
          margin: EdgeInsets.zero,
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: warna.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: _IkonMelayang(
                    child: Icon(ikon, color: warna, size: 21),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nilai,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: warna,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buatKartuTransaksi(TransaksiMap trx, int index) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(trx['kode']),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + (index * 70)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
      child: _KartuHover(
        child: Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: Colors.white,
          elevation: 1.5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            onTap: () => _tampilkanDetailNota(trx),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 5,
            ),
            leading: CircleAvatar(
              backgroundColor:
                  const Color(0xFF064E3B).withValues(alpha: 0.1),
              child: const Icon(
                Icons.receipt,
                color: Color(0xFF064E3B),
              ),
            ),
            title: Text(
              '${trx['kode']} • ${trx['pelanggan']}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            subtitle: Text(
              '${trx['metode']} • ${trx['waktu']}',
              style: const TextStyle(fontSize: 12),
            ),
            trailing: Text(
              formatRupiah(trx['total'] as int),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFB45309),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lebarLayar = MediaQuery.of(context).size.width;
    final isDesktop = lebarLayar >= 650;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F6),
      body: Column(
        children: [
          // HEADER HIJAU BERANIMASI
          _HeaderRiwayatAnimasi(
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                    child: Column(
                      children: [
                        // Judul halaman
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              tooltip: 'Kembali',
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Riwayat & Rekap Omzet',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Pantau transaksi dan pendapatan toko',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.receipt_long_rounded,
                              color: Color(0xFFD4AF37),
                              size: 27,
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Kartu ringkasan omzet dan transaksi
                        Row(
                          children: [
                            _buatKartuRingkasan(
                              judul: 'Total Omzet',
                              nilai: formatRupiah(_totalOmzet),
                              ikon: Icons.payments_rounded,
                              warna: const Color(0xFF064E3B),
                            ),
                            const SizedBox(width: 9),
                            _buatKartuRingkasan(
                              judul: 'Total Transaksi',
                              nilai:
                                  '${daftarRiwayatTransaksi.length} Nota',
                              ikon: Icons.receipt_long_rounded,
                              warna: const Color(0xFFB45309),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // DAFTAR RIWAYAT TRANSAKSI
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: daftarRiwayatTransaksi.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.history_toggle_off,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Belum ada transaksi tercatat.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          16,
                          16,
                          24,
                        ),
                        itemCount: daftarRiwayatTransaksi.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: 12,
                                left: 2,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.history_rounded,
                                    color: Color(0xFF064E3B),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'Daftar Riwayat Transaksi '
                                    '(${daftarRiwayatTransaksi.length})',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF064E3B),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          // Urutkan dari transaksi terbaru
                          final trx = daftarRiwayatTransaksi[
                              daftarRiwayatTransaksi.length - index];

                          return _buatKartuTransaksi(trx, index);
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HEADER HIJAU BERANIMASI - MENYERUPAI DASHBOARD ADMIN
// ============================================================

class _PartikelHeader {
  final double x;
  final double radius;
  final double phase;
  final double alpha;
  final int kecepatan;
  final bool emas;

  const _PartikelHeader(
    this.x,
    this.radius,
    this.phase,
    this.alpha,
    this.kecepatan,
    this.emas,
  );
}

final List<_PartikelHeader> _partikelHeader = () {
  final random = math.Random(7);

  return List.generate(
    32,
    (_) => _PartikelHeader(
      random.nextDouble(),
      1.2 + random.nextDouble() * 2.6,
      random.nextDouble(),
      0.25 + random.nextDouble() * 0.45,
      1 + random.nextInt(3),
      random.nextDouble() < 0.35,
    ),
  );
}();

void _gambarGlow(
  Canvas canvas,
  Offset posisi,
  double radius,
  Color warna,
  double alpha,
) {
  canvas.drawCircle(
    posisi,
    radius,
    Paint()
      ..shader = RadialGradient(
        colors: [
          warna.withValues(alpha: alpha),
          warna.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromCircle(center: posisi, radius: radius),
      ),
  );
}

class _HeaderRiwayatAnimasi extends StatefulWidget {
  final Widget child;

  const _HeaderRiwayatAnimasi({
    required this.child,
  });

  @override
  State<_HeaderRiwayatAnimasi> createState() =>
      _HeaderRiwayatAnimasiState();
}

class _HeaderRiwayatAnimasiState
    extends State<_HeaderRiwayatAnimasi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _HeaderRiwayatPainter(_controller),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _HeaderRiwayatPainter extends CustomPainter {
  final Animation<double> animasi;

  _HeaderRiwayatPainter(this.animasi) : super(repaint: animasi);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animasi.value;
    final a = t * 2 * math.pi;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment(-1, -1 + 0.5 * math.sin(a)),
          end: Alignment(1, 1 - 0.5 * math.cos(a)),
          colors: const [
            Color(0xFF053F30),
            Color(0xFF0B6B52),
            Color(0xFF064E3B),
          ],
        ).createShader(rect),
    );

    _gambarGlow(
      canvas,
      Offset(
        size.width * (0.2 + 0.12 * math.sin(a)),
        size.height * (0.35 + 0.2 * math.cos(a)),
      ),
      170,
      const Color(0xFFD4AF37),
      0.16,
    );

    _gambarGlow(
      canvas,
      Offset(
        size.width * (0.8 + 0.1 * math.cos(a)),
        size.height * (0.6 + 0.25 * math.sin(a)),
      ),
      220,
      const Color(0xFF34D399),
      0.14,
    );

    for (final p in _partikelHeader) {
      final progress = (t * p.kecepatan + p.phase) % 1.0;
      final y = size.height * (1.05 - 1.1 * progress);
      final x = p.x * size.width +
          math.sin(
                (t * p.kecepatan + p.phase) * 2 * math.pi,
              ) *
              10;

      final alpha =
          (math.sin(progress * math.pi) * p.alpha).clamp(0.0, 1.0);

      canvas.drawCircle(
        Offset(x, y),
        p.radius,
        Paint()
          ..color = (p.emas
                  ? const Color(0xFFD4AF37)
                  : Colors.white)
              .withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeaderRiwayatPainter oldDelegate) {
    return false;
  }
}

// ============================================================
// ANIMASI IKON MELAYANG
// ============================================================

class _IkonMelayang extends StatefulWidget {
  final Widget child;

  const _IkonMelayang({
    required this.child,
  });

  @override
  State<_IkonMelayang> createState() => _IkonMelayangState();
}

class _IkonMelayangState extends State<_IkonMelayang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            -3 * Curves.easeInOut.transform(_controller.value),
          ),
          child: child,
        );
      },
    );
  }
}

// ============================================================
// ANIMASI HOVER KARTU
// ============================================================

class _KartuHover extends StatefulWidget {
  final Widget child;

  const _KartuHover({
    required this.child,
  });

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
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(
          0,
          _hover ? -4 : 0,
          0,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: const Color(0xFF064E3B)
                        .withValues(alpha: 0.18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : const [],
        ),
        child: widget.child,
      ),
    );
  }
}
