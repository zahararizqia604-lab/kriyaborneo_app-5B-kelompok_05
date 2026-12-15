import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'riwayat_screen.dart';

class PesananOnline {
  final String kode;
  final String pelanggan;
  final String usernamePelanggan;
  final String nomorWa;
  final String alamat;
  final String kurir;
  final int ongkir;
  final String metode;
  final String catatan;
  final List items;
  final int subtotalProduk;
  final int diskon;
  final int total;
  final String waktu;
  String status;

  PesananOnline({
    required this.kode,
    required this.pelanggan,
    required this.usernamePelanggan,
    required this.nomorWa,
    required this.alamat,
    required this.kurir,
    required this.ongkir,
    required this.metode,
    required this.catatan,
    required this.items,
    required this.subtotalProduk,
    required this.diskon,
    required this.total,
    required this.waktu,
    required this.status,
  });
}

// Penyimpanan sementara daftar pesanan online selama aplikasi berjalan
final List<PesananOnline> daftarPesananOnline = [];

// Menghitung jumlah pesanan yang masih berjalan (belum selesai / batal)
int get jumlahPesananAktif {
  final isAdmin = currentUser?.role == 'admin';
  return daftarPesananOnline.where((p) {
    final aktif = p.status != 'Selesai' && p.status != 'Dibatalkan';
    if (!aktif) return false;
    if (isAdmin || currentUser == null) return true;
    return p.usernamePelanggan == currentUser!.username;
  }).length;
}

class HalamanPesananSaya extends StatefulWidget {
  const HalamanPesananSaya({super.key});

  @override
  State<HalamanPesananSaya> createState() => _HalamanPesananSayaState();
}

class _HalamanPesananSayaState extends State<HalamanPesananSaya> {
  String _filterStatus = 'Semua';

  bool get _isAdmin => currentUser?.role == 'admin';

  List<PesananOnline> get _daftarTersaring {
    final milikUser = _isAdmin || currentUser == null
        ? daftarPesananOnline
        : daftarPesananOnline
              .where((p) => p.usernamePelanggan == currentUser!.username)
              .toList();

    final terurut = milikUser.reversed.toList();

    if (_filterStatus == 'Semua') return terurut;
    if (_filterStatus == 'Aktif') {
      return terurut
          .where((p) => p.status != 'Selesai' && p.status != 'Dibatalkan')
          .toList();
    }
    return terurut.where((p) => p.status == _filterStatus).toList();
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Menunggu Konfirmasi Pembayaran':
        return const Color(0xFFB45309);
      case 'Sedang Dikemas':
        return const Color(0xFF0F766E);
      case 'Dalam Pengiriman':
        return const Color(0xFF1D4ED8);
      case 'Selesai':
        return const Color(0xFF064E3B);
      default:
        return Colors.red.shade700;
    }
  }

  IconData _ikonStatus(String status) {
    switch (status) {
      case 'Menunggu Konfirmasi Pembayaran':
        return Icons.payments_outlined;
      case 'Sedang Dikemas':
        return Icons.inventory_2_outlined;
      case 'Dalam Pengiriman':
        return Icons.local_shipping_outlined;
      case 'Selesai':
        return Icons.check_circle_outline;
      default:
        return Icons.cancel_outlined;
    }
  }

  // KHUSUS ADMIN: ACC Konfirmasi Pembayaran
  void _adminAccPembayaran(PesananOnline pesanan) {
    setState(() {
      pesanan.status = 'Sedang Dikemas';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pembayaran ${pesanan.kode} di-ACC. Pesanan siap dikemas.',
        ),
        backgroundColor: const Color(0xFF064E3B),
      ),
    );
  }

  // KHUSUS ADMIN: ACC Pesanan Sudah Dikirim
  void _adminAccPengiriman(PesananOnline pesanan) {
    setState(() {
      pesanan.status = 'Dalam Pengiriman';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Pesanan ${pesanan.kode} di-ACC sudah dikirim ke pelanggan.',
        ),
        backgroundColor: const Color(0xFF1D4ED8),
      ),
    );
  }

  // KHUSUS PELANGGAN: ACC Pesanan Selesai -> Dana masuk ke Omzet
  void _pelangganAccSelesai(PesananOnline pesanan) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF064E3B)),
            SizedBox(width: 8),
            Text(
              'ACC Pesanan Selesai?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Text(
          'Pastikan pesanan ${pesanan.kode} sudah Anda terima dengan baik. Setelah di-ACC selesai, transaksi akan diteruskan ke omzet toko.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                pesanan.status = 'Selesai';
                // Dana baru masuk ke rekap omzet setelah pelanggan ACC selesai
                daftarRiwayatTransaksi.add({
                  'kode': pesanan.kode,
                  'pelanggan': pesanan.pelanggan,
                  'metode': pesanan.metode,
                  'kurir': pesanan.kurir,
                  'ongkir': pesanan.ongkir,
                  'alamat': pesanan.alamat,
                  'diskon': pesanan.diskon,
                  'total': pesanan.total,
                  'waktu': pesanan.waktu,
                  'items': pesanan.items,
                });
              });
              Navigator.pop(dialogCtx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Pesanan ${pesanan.kode} selesai! Dana ${formatRupiah(pesanan.total)} masuk ke omzet.',
                  ),
                  backgroundColor: const Color(0xFF064E3B),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF064E3B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Pesanan Selesai'),
          ),
        ],
      ),
    );
  }

  void _pelangganBatalkanPesanan(PesananOnline pesanan) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Batalkan Pesanan?',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          'Pesanan ${pesanan.kode} akan dibatalkan dan stok produk dikembalikan.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                pesanan.status = 'Dibatalkan';
                // Kembalikan stok produk
                for (final item in pesanan.items) {
                  final idx = daftarProduk.indexWhere(
                    (p) => p.nama == item['nama'],
                  );
                  if (idx >= 0) {
                    daftarProduk[idx].stok += (item['qty'] as int);
                  }
                }
              });
              Navigator.pop(dialogCtx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
  }

  Widget _buatInfoPembayaranPelanggan(PesananOnline pesanan) {
    if (pesanan.metode == 'Transfer Bank') {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD4AF37)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tujuan Transfer: Bank Kalsel (Syariah)',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Color(0xFF064E3B),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '001.00.01.12345-6 • Galeri Kriya Borneo',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(
                      const ClipboardData(text: '0010001123456'),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nomor rekening disalin!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  child: const Row(
                    children: [
                      Icon(Icons.copy, size: 14, color: Color(0xFF064E3B)),
                      SizedBox(width: 4),
                      Text(
                        'Salin',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Menunggu Admin meng-ACC konfirmasi pembayaran Anda.',
              style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD4AF37)),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_2, size: 36, color: Color(0xFF064E3B)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'QRIS Galeri Kriya Borneo (NMID: ID102030405060).\nMenunggu Admin meng-ACC konfirmasi pembayaran Anda.',
              style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buatBagianAksiRole(PesananOnline pesanan) {
    // 1. STATUS: MENUNGGU KONFIRMASI PEMBAYARAN
    if (pesanan.status == 'Menunggu Konfirmasi Pembayaran') {
      if (_isAdmin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Pelanggan memilih pembayaran ${pesanan.metode}. Silakan ACC jika pembayaran sudah diterima.',
                style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _adminAccPembayaran(pesanan),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF064E3B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.verified_outlined, size: 18),
              label: const Text(
                'ACC Konfirmasi Pembayaran',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      } else {
        // Pelanggan TIDAK bisa ACC pembayaran
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buatInfoPembayaranPelanggan(pesanan),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _pelangganBatalkanPesanan(pesanan),
                icon: Icon(Icons.close, size: 16, color: Colors.red.shade700),
                label: Text(
                  'Batalkan Pesanan',
                  style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                ),
              ),
            ),
          ],
        );
      }
    }

    // 2. STATUS: SEDANG DIKEMAS (Menunggu Admin ACC Pengiriman)
    if (pesanan.status == 'Sedang Dikemas') {
      if (_isAdmin) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                pesanan.metode == 'COD (Bayar di Tempat)'
                    ? 'Pesanan COD siap diproses. Tekan ACC jika paket sudah diserahkan ke kurir.'
                    : 'Pembayaran sudah di-ACC. Tekan ACC jika paket sudah dikirim.',
                style: TextStyle(fontSize: 12, color: Colors.teal.shade900),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _adminAccPengiriman(pesanan),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.local_shipping_outlined, size: 18),
              label: const Text(
                'ACC Pesanan Sudah Dikirim',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      } else {
        // Pelanggan TIDAK bisa ACC pengiriman
        return Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(Icons.inventory_2, size: 18, color: Colors.teal.shade800),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pesanan.metode == 'COD (Bayar di Tempat)'
                      ? 'Pesanan COD Anda sedang dikemas dan menunggu Admin mengirim paket.'
                      : 'Pembayaran telah di-ACC Admin. Paket sedang dikemas & menunggu pengiriman.',
                  style: TextStyle(fontSize: 12, color: Colors.teal.shade900),
                ),
              ),
            ],
          ),
        );
      }
    }

    // 3. STATUS: DALAM PENGIRIMAN (Hanya Pelanggan yang bisa ACC Selesai)
    if (pesanan.status == 'Dalam Pengiriman') {
      if (_isAdmin) {
        return Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(Icons.hourglass_top, size: 18, color: Colors.blue.shade800),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Paket sudah dikirim. Dana akan masuk ke Total Omzet setelah Pelanggan meng-ACC pesanan selesai.',
                  style: TextStyle(fontSize: 12, color: Colors.blue.shade900),
                ),
              ),
            ],
          ),
        );
      } else {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Admin telah meng-ACC pengiriman paket Anda (${pesanan.kurir}). Jika paket sudah tiba, silakan ACC pesanan selesai.',
                style: TextStyle(fontSize: 12, color: Colors.blue.shade900),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _pelangganAccSelesai(pesanan),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF064E3B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text(
                'ACC Pesanan Selesai',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      }
    }

    // 4. STATUS: SELESAI
    if (pesanan.status == 'Selesai') {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF064E3B).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, size: 18, color: Color(0xFF064E3B)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _isAdmin
                    ? 'Pesanan telah di-ACC selesai oleh pelanggan. Dana ${formatRupiah(pesanan.total)} sudah masuk ke Total Omzet.'
                    : 'Pesanan selesai. Terima kasih telah berbelanja di Kriya Borneo!',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF064E3B),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buatKartuPesanan(PesananOnline pesanan) {
    final warna = _warnaStatus(pesanan.status);

    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pesanan.kode,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF064E3B),
                      ),
                    ),
                    Text(
                      '${pesanan.pelanggan} • ${pesanan.waktu}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: warna.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_ikonStatus(pesanan.status), size: 14, color: warna),
                      const SizedBox(width: 4),
                      Text(
                        pesanan.status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: warna,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            ...pesanan.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item['nama']} (${item['qty']}x)',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      formatRupiah(item['subtotal'] as int),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 18),
            Text(
              'Kurir: ${pesanan.kurir} (${pesanan.ongkir == 0 ? 'Gratis' : formatRupiah(pesanan.ongkir)})',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Metode Bayar: ${pesanan.metode}',
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Alamat: ${pesanan.alamat} (WA: ${pesanan.nomorWa})',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            if (pesanan.catatan.isNotEmpty)
              Text(
                'Catatan: ${pesanan.catatan}',
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Pembayaran',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  formatRupiah(pesanan.total),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFFB45309),
                  ),
                ),
              ],
            ),
            _buatBagianAksiRole(pesanan),
          ],
        ),
      ),
    );
  }

  Widget _buatTampilanKosong() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _MelayangHalus(
            child: Icon(
              Icons.local_shipping_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _isAdmin
                ? 'Belum ada pesanan pelanggan pada filter ini.'
                : 'Belum ada pesanan pada filter ini.',
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarTampil = _daftarTersaring;
    const opsiFilter = [
      'Semua',
      'Aktif',
      'Menunggu Konfirmasi Pembayaran',
      'Sedang Dikemas',
      'Dalam Pengiriman',
      'Selesai',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          const Positioned.fill(child: _LatarHalamanHangat()),
          Column(
            children: [
              // Header beranimasi: tombol kembali + judul + filter status
              _HeaderAnimasi(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 56,
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back),
                                color: Colors.white,
                                tooltip: 'Kembali',
                                onPressed: () => Navigator.maybePop(context),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _isAdmin
                                      ? 'Kelola & ACC Pesanan'
                                      : 'Pesanan Saya',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: SizedBox(
                            height: 36,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: opsiFilter.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final filter = opsiFilter[index];
                                final aktif = _filterStatus == filter;
                                return ChoiceChip(
                                  label: Text(filter),
                                  selected: aktif,
                                  onSelected: (_) =>
                                      setState(() => _filterStatus = filter),
                                  selectedColor: const Color(0xFFD4AF37),
                                  backgroundColor: const Color(0xFF047857),
                                  labelStyle: TextStyle(
                                    color: aktif ? Colors.black : Colors.white,
                                    fontWeight: aktif
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    fontSize: 12,
                                  ),
                                  side: BorderSide.none,
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: daftarTampil.isEmpty
                    ? _buatTampilanKosong()
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 850),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: daftarTampil.length,
                            itemBuilder: (context, index) {
                              final pesanan = daftarTampil[index];
                              return _MasukBertahap(
                                key: ValueKey(pesanan.kode),
                                delay: Duration(
                                  milliseconds: 70 * index.clamp(0, 8),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _KartuHover(
                                    child: _buatKartuPesanan(pesanan),
                                  ),
                                ),
                              );
                            },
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
  const _MasukBertahap({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<_MasukBertahap> createState() => _MasukBertahapState();
}

class _MasukBertahapState extends State<_MasukBertahap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.12),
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
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF064E3B,
              ).withValues(alpha: _hover ? 0.18 : 0.06),
              blurRadius: _hover ? 20 : 10,
              offset: Offset(0, _hover ? 9 : 4),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Ikon melayang naik-turun pelan (untuk tampilan kosong).
class _MelayangHalus extends StatefulWidget {
  const _MelayangHalus({required this.child});
  final Widget child;

  @override
  State<_MelayangHalus> createState() => _MelayangHalusState();
}

class _MelayangHalusState extends State<_MelayangHalus>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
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
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, -8 * curve.value), child: child),
    );
  }
}
