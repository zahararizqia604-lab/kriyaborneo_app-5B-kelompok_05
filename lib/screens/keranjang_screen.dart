import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'pesanan_saya_screen.dart';

class HalamanKeranjang extends StatefulWidget {
  final Map<String, int> keranjang;

  const HalamanKeranjang({super.key, required this.keranjang});

  @override
  State<HalamanKeranjang> createState() => _HalamanKeranjangState();
}

class _HalamanKeranjangState extends State<HalamanKeranjang> {
  late final TextEditingController _namaPenerimaCtrl;
  final TextEditingController _waCtrl = TextEditingController();
  final TextEditingController _alamatCtrl = TextEditingController();
  final TextEditingController _voucherCtrl = TextEditingController();
  final TextEditingController _catatanCtrl = TextEditingController();

  String _kurirTerpilih = 'Kurir Lokal Banjarmasin';
  String _metodeBayar = 'Transfer Bank';
  bool _voucherAktif = false;

  final Map<String, int> _opsiKurir = const {
    'Kurir Lokal Banjarmasin': 10000,
    'Ekspedisi Reguler (Kalsel & Nasional)': 20000,
    'Ambil di Toko (Gratis)': 0,
  };

  @override
  void initState() {
    super.initState();
    _namaPenerimaCtrl = TextEditingController(
      text: currentUser?.nama ?? 'Pelanggan Kriya Borneo',
    );
  }

  @override
  void dispose() {
    _namaPenerimaCtrl.dispose();
    _waCtrl.dispose();
    _alamatCtrl.dispose();
    _voucherCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  List<Produk> get _produkDiKeranjang {
    return daftarProduk
        .where((p) => (widget.keranjang[p.id] ?? 0) > 0)
        .toList();
  }

  int get _subtotalProduk {
    int total = 0;
    for (final p in _produkDiKeranjang) {
      total += p.harga * (widget.keranjang[p.id] ?? 0);
    }
    return total;
  }

  int get _diskonVoucher {
    if (!_voucherAktif) return 0;
    return (_subtotalProduk * 0.1).round();
  }

  int get _ongkir => _opsiKurir[_kurirTerpilih] ?? 0;

  int get _totalAkhir {
    final hasil = _subtotalProduk - _diskonVoucher + _ongkir;
    return hasil < 0 ? 0 : hasil;
  }

  void _cekVoucher() {
    final kode = _voucherCtrl.text.trim().toUpperCase();
    if (kode == 'BORNEO10') {
      setState(() => _voucherAktif = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kode BORNEO10 berhasil dipakai! Diskon 10%.'),
          backgroundColor: Color(0xFF064E3B),
        ),
      );
    } else {
      setState(() => _voucherAktif = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Kode voucher tidak valid. Coba: BORNEO10'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  String _waktuSekarang() {
    final now = DateTime.now();
    final tgl =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final jam =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return '$tgl $jam';
  }

  void _buatPesanan() {
    final namaPenerima = _namaPenerimaCtrl.text.trim();
    final nomorWa = _waCtrl.text.trim();
    final alamat = _alamatCtrl.text.trim();

    if (namaPenerima.isEmpty || nomorWa.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Nama penerima dan nomor WhatsApp wajib diisi!'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    if (_kurirTerpilih != 'Ambil di Toko (Gratis)' && alamat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Alamat lengkap pengiriman wajib diisi!'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final List rincianItems = [];
    for (final produk in _produkDiKeranjang) {
      final qty = widget.keranjang[produk.id] ?? 0;
      if (qty > 0) {
        rincianItems.add({
          'nama': produk.nama,
          'qty': qty,
          'harga': produk.harga,
          'subtotal': produk.harga * qty,
        });
        // Kurangi stok produk saat pesanan dibuat
        produk.stok = (produk.stok - qty).clamp(0, 9999);
      }
    }

    final kodePesanan =
        'ORD-${(daftarPesananOnline.length + 1).toString().padLeft(3, '0')}';
    final statusAwal = _metodeBayar == 'COD (Bayar di Tempat)'
        ? 'Sedang Dikemas'
        : 'Menunggu Konfirmasi Pembayaran';

    final pesananBaru = PesananOnline(
      kode: kodePesanan,
      pelanggan: namaPenerima,
      usernamePelanggan: currentUser?.username ?? 'pelanggan',
      nomorWa: nomorWa,
      alamat: _kurirTerpilih == 'Ambil di Toko (Gratis)'
          ? 'Ambil di Galeri Kriya Borneo Banjarmasin'
          : alamat,
      kurir: _kurirTerpilih,
      ongkir: _ongkir,
      metode: _metodeBayar,
      catatan: _catatanCtrl.text.trim(),
      items: rincianItems,
      subtotalProduk: _subtotalProduk,
      diskon: _diskonVoucher,
      total: _totalAkhir,
      waktu: _waktuSekarang(),
      status: statusAwal,
    );

    // Masukkan ke daftar pesanan online (belum masuk ke omzet sebelum pelanggan ACC selesai)
    daftarPesananOnline.add(pesananBaru);

    setState(() {
      widget.keranjang.clear();
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Column(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF064E3B),
              size: 48,
            ),
            const SizedBox(height: 8),
            const Text(
              'Pesanan Berhasil Dibuat!',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              kodePesanan,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB45309),
              ),
            ),
          ],
        ),
        content: Text(
          _metodeBayar == 'COD (Bayar di Tempat)'
              ? 'Pesanan COD Anda diteruskan ke Admin untuk diproses & dikirim. Setelah paket tiba, silakan tekan ACC Pesanan Selesai.'
              : 'Silakan selesaikan pembayaran via $_metodeBayar. Admin akan meng-ACC pembayaran & pengiriman Anda, lalu Anda bisa meng-ACC pesanan selesai saat paket tiba.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              Navigator.pop(context);
            },
            child: const Text('Kembali ke Katalog'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(dialogCtx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const HalamanPesananSaya(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF064E3B),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.local_shipping_outlined, size: 18),
            label: const Text('Lihat Status Pesanan'),
          ),
        ],
      ),
    );
  }

  Widget _buatKotakInstruksiBayar() {
    if (_metodeBayar == 'Transfer Bank') {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD4AF37)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tujuan Pembayaran Transfer Bank:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: Color(0xFF064E3B),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bank Kalsel • 001.00.01.12345-6',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      'a.n. Galeri Kriya Borneo',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                      const ClipboardData(text: '0010001123456'),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nomor rekening berhasil disalin!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 14),
                  label: const Text('Salin', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Setelah membuat pesanan, pembayaran akan diverifikasi & di-ACC oleh Admin.',
              style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
            ),
          ],
        ),
      );
    }

    if (_metodeBayar == 'QRIS') {
      return Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD4AF37)),
        ),
        child: Column(
          children: [
            const Text(
              'Scan QRIS Galeri Kriya Borneo',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF064E3B),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.qr_code_2_rounded,
                    size: 110,
                    color: Color(0xFF064E3B),
                  ),
                  Text(
                    'Total Tagihan: ${formatRupiah(_totalAkhir)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFFB45309),
                    ),
                  ),
                  const Text(
                    'NMID: ID102030405060',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Admin akan meng-ACC pembayaran QRIS Anda setelah transaksi masuk.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.payments_outlined, color: Colors.teal.shade800),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Siapkan uang tunai pas sebesar ${formatRupiah(_totalAkhir)} saat kurir mengantar paket ke alamat Anda.',
              style: TextStyle(fontSize: 12, color: Colors.teal.shade900),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu putih standar (tanpa margin bawaan, jarak diatur oleh pembungkus)
  Widget _kartu({required Widget child}) {
    return Card(
      margin: EdgeInsets.zero,
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(padding: const EdgeInsets.all(14), child: child),
    );
  }

  // Membungkus tiap kartu: masuk bertahap + terangkat saat disorot mouse
  Widget _animasiKartu(int urutan, Widget kartu) {
    return _MasukBertahap(
      delay: Duration(milliseconds: 90 * urutan),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _KartuHover(child: kartu),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _produkDiKeranjang;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          const Positioned.fill(child: _LatarHalamanHangat()),
          Column(
            children: [
              // Header beranimasi: tombol kembali + judul
              _HeaderAnimasi(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 16, 14),
                    child: SizedBox(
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
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Checkout Pesanan',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 20,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                Text(
                                  items.isEmpty
                                      ? 'Keranjang masih kosong'
                                      : '${items.length} produk di keranjang',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const _MelayangHalus(
                            amplitudo: 3,
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              color: Color(0xFFE8D49A),
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _MelayangHalus(
                              amplitudo: 8,
                              child: Icon(
                                Icons.shopping_bag_outlined,
                                size: 70,
                                color: Colors.grey.shade400,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Keranjang belanja masih kosong.',
                              style: TextStyle(fontSize: 15, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 800),
                          child: ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              // 1. Daftar Produk
                              _animasiKartu(
                                0,
                                _kartu(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Produk Dipesan',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF064E3B),
                                        ),
                                      ),
                                      const Divider(height: 18),
                                      ...items.map((produk) {
                                        final qty =
                                            widget.keranjang[produk.id] ?? 0;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Row(
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.asset(
                                                  produk.gambar,
                                                  width: 50,
                                                  height: 50,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      Container(
                                                        width: 50,
                                                        height: 50,
                                                        color: Colors
                                                            .grey
                                                            .shade200,
                                                        child: const Icon(
                                                          Icons.image,
                                                        ),
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      produk.nama,
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                    Text(
                                                      formatRupiah(
                                                        produk.harga,
                                                      ),
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Color(
                                                          0xFFB45309,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons
                                                          .remove_circle_outline,
                                                      size: 20,
                                                    ),
                                                    onPressed: () {
                                                      setState(() {
                                                        if (qty <= 1) {
                                                          widget.keranjang
                                                              .remove(
                                                                produk.id,
                                                              );
                                                        } else {
                                                          widget.keranjang[produk
                                                                  .id] =
                                                              qty - 1;
                                                        }
                                                      });
                                                    },
                                                  ),
                                                  Text(
                                                    '$qty',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.add_circle_outline,
                                                      size: 20,
                                                    ),
                                                    onPressed:
                                                        qty >= produk.stok
                                                        ? null
                                                        : () {
                                                            setState(() {
                                                              widget.keranjang[produk
                                                                      .id] =
                                                                  qty + 1;
                                                            });
                                                          },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),

                              // 2. Data Penerima & Pengiriman
                              _animasiKartu(
                                1,
                                _kartu(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Data Penerima & Pengiriman',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF064E3B),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: _namaPenerimaCtrl,
                                        decoration: InputDecoration(
                                          labelText: 'Nama Penerima',
                                          prefixIcon: const Icon(
                                            Icons.person_outline,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          isDense: true,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      TextField(
                                        controller: _waCtrl,
                                        keyboardType: TextInputType.phone,
                                        decoration: InputDecoration(
                                          labelText: 'Nomor WhatsApp Aktif',
                                          hintText: 'Contoh: 081234567890',
                                          prefixIcon: const Icon(
                                            Icons.phone_outlined,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          isDense: true,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      DropdownButtonFormField<String>(
                                        initialValue: _kurirTerpilih,
                                        decoration: InputDecoration(
                                          labelText: 'Opsi Pengiriman',
                                          prefixIcon: const Icon(
                                            Icons.local_shipping_outlined,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          isDense: true,
                                        ),
                                        items: _opsiKurir.entries.map((entry) {
                                          final labelOngkir = entry.value == 0
                                              ? 'Gratis'
                                              : formatRupiah(entry.value);
                                          return DropdownMenuItem(
                                            value: entry.key,
                                            child: Text(
                                              '${entry.key} ($labelOngkir)',
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(
                                              () => _kurirTerpilih = val,
                                            );
                                          }
                                        },
                                      ),
                                      if (_kurirTerpilih !=
                                          'Ambil di Toko (Gratis)') ...[
                                        const SizedBox(height: 10),
                                        TextField(
                                          controller: _alamatCtrl,
                                          maxLines: 2,
                                          decoration: InputDecoration(
                                            labelText:
                                                'Alamat Lengkap Pengiriman',
                                            hintText:
                                                'Nama jalan, nomor rumah, kelurahan, kota...',
                                            prefixIcon: const Icon(
                                              Icons.location_on_outlined,
                                            ),
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            isDense: true,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 10),
                                      TextField(
                                        controller: _catatanCtrl,
                                        decoration: InputDecoration(
                                          labelText:
                                              'Catatan untuk Penjual (Opsional)',
                                          prefixIcon: const Icon(
                                            Icons.note_alt_outlined,
                                          ),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          isDense: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // 3. Metode Pembayaran & Voucher
                              _animasiKartu(
                                2,
                                _kartu(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Metode Pembayaran',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                          color: Color(0xFF064E3B),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children:
                                            [
                                              'Transfer Bank',
                                              'QRIS',
                                              'COD (Bayar di Tempat)',
                                            ].map((metode) {
                                              final aktif =
                                                  _metodeBayar == metode;
                                              return ChoiceChip(
                                                label: Text(metode),
                                                selected: aktif,
                                                onSelected: (_) {
                                                  setState(
                                                    () =>
                                                        _metodeBayar = metode,
                                                  );
                                                },
                                                selectedColor: const Color(
                                                  0xFF064E3B,
                                                ),
                                                labelStyle: TextStyle(
                                                  color: aktif
                                                      ? Colors.white
                                                      : Colors.black87,
                                                  fontWeight: aktif
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              );
                                            }).toList(),
                                      ),
                                      AnimatedSize(
                                        duration: const Duration(
                                          milliseconds: 280,
                                        ),
                                        curve: Curves.easeInOut,
                                        alignment: Alignment.topCenter,
                                        child: _buatKotakInstruksiBayar(),
                                      ),
                                      const Divider(height: 22),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _voucherCtrl,
                                              decoration: InputDecoration(
                                                hintText:
                                                    'Kode Voucher (BORNEO10)',
                                                prefixIcon: const Icon(
                                                  Icons.local_offer_outlined,
                                                ),
                                                border: OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        10,
                                                      ),
                                                ),
                                                isDense: true,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton(
                                            onPressed: _cekVoucher,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFFD4AF37,
                                              ),
                                              foregroundColor: Colors.black,
                                            ),
                                            child: const Text(
                                              'Pakai',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // 4. Rincian Pembayaran & Tombol Buat Pesanan
                              _animasiKartu(
                                3,
                                _kartu(
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Subtotal Produk'),
                                          Text(formatRupiah(_subtotalProduk)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Ongkos Kirim'),
                                          Text(
                                            _ongkir == 0
                                                ? 'Gratis'
                                                : formatRupiah(_ongkir),
                                          ),
                                        ],
                                      ),
                                      if (_diskonVoucher > 0) ...[
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Diskon Voucher (10%)',
                                              style: TextStyle(
                                                color: Colors.green,
                                              ),
                                            ),
                                            Text(
                                              '- ${formatRupiah(_diskonVoucher)}',
                                              style: const TextStyle(
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                      const Divider(height: 18),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text(
                                            'Total Pembayaran',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          Text(
                                            formatRupiah(_totalAkhir),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 17,
                                              color: Color(0xFF064E3B),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton.icon(
                                          onPressed: _buatPesanan,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFF064E3B,
                                            ),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          icon: const Icon(
                                            Icons.shopping_bag_outlined,
                                          ),
                                          label: const Text(
                                            'Buat Pesanan',
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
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
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.10),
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
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF064E3B,
              ).withValues(alpha: _hover ? 0.16 : 0.06),
              blurRadius: _hover ? 18 : 10,
              offset: Offset(0, _hover ? 8 : 4),
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Ikon melayang naik-turun pelan.
class _MelayangHalus extends StatefulWidget {
  const _MelayangHalus({required this.child, this.amplitudo = 8});
  final Widget child;
  final double amplitudo;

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
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -widget.amplitudo * curve.value),
        child: child,
      ),
    );
  }
}
