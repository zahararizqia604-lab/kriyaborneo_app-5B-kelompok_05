
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'keranjang_screen.dart';
import 'login_screen.dart';
import 'pesanan_saya_screen.dart';
import 'riwayat_screen.dart';
import 'tentang_screen.dart';

enum UrutProduk { bawaan, termurah, termahal, namaAZ }

class _ItemKategori {
  final String nilai;
  final String label;
  final IconData ikon;

  const _ItemKategori(this.nilai, this.label, this.ikon);
}

class HalamanKatalog extends StatefulWidget {
  const HalamanKatalog({super.key});

  @override
  State<HalamanKatalog> createState() => _HalamanKatalogState();
}

class _HalamanKatalogState extends State<HalamanKatalog> {
  static const Color _hijau = Color(0xFF064E3B);
  static const Color _emas = Color(0xFFD4AF37);
  static const Color _oranye = Color(0xFFB45309);

  static const int _batasStokMenipis = 5;

  String _kataKunci = '';
  String _kategoriTerpilih = 'Semua';
  UrutProduk _urutan = UrutProduk.bawaan;

  late final double _batasHargaMin;
  late final double _batasHargaMax;
  late RangeValues _rentangHarga;

  static const List<_ItemKategori> _itemKategori = [
    _ItemKategori('Semua', 'Semua', Icons.apps_rounded),
    _ItemKategori('Favorit', 'Favorit', Icons.favorite_rounded),
    _ItemKategori('Kain & Fashion', 'Kain & Fashion', Icons.checkroom_rounded),
    _ItemKategori('Tas & Anyaman', 'Anyaman', Icons.shopping_basket_rounded),
    _ItemKategori('Aksesoris', 'Aksesoris', Icons.diamond_outlined),
  ];

  final Map<String, int> _keranjang = {};

  @override
  void initState() {
    super.initState();

    final hargaList = daftarProduk.map((p) => p.harga).toList();
    int terkecil = hargaList.first;
    int terbesar = hargaList.first;

    for (final h in hargaList) {
      if (h < terkecil) terkecil = h;
      if (h > terbesar) terbesar = h;
    }

    _batasHargaMin = ((terkecil ~/ 5000) * 5000).toDouble();
    _batasHargaMax = (((terbesar + 4999) ~/ 5000) * 5000).toDouble();
    _rentangHarga = RangeValues(_batasHargaMin, _batasHargaMax);
  }

  int get _totalItemKeranjang {
    int total = 0;
    for (final jumlah in _keranjang.values) {
      total += jumlah;
    }
    return total;
  }

  bool get _filterHargaAktif =>
      _rentangHarga.start > _batasHargaMin ||
      _rentangHarga.end < _batasHargaMax;

  bool get _adaFilterAktif =>
      _kataKunci.isNotEmpty ||
      _kategoriTerpilih != 'Semua' ||
      _filterHargaAktif;

  bool _isFavorit(Produk produk) =>
      currentUser?.favorit.contains(produk.id) ?? false;

  List<Produk> get _produkTersaring {
    final hasil = daftarProduk.where((produk) {
      final bool cocokKategori;

      if (_kategoriTerpilih == 'Semua') {
        cocokKategori = true;
      } else if (_kategoriTerpilih == 'Favorit') {
        cocokKategori = _isFavorit(produk);
      } else if (_kategoriTerpilih == 'Kain & Fashion') {
        // Produk dengan kategori Fashion juga masuk Kain & Fashion.
        cocokKategori = produk.kategori == 'Kain & Fashion' ||
            produk.kategori == 'Fashion';
      } else {
        cocokKategori = produk.kategori == _kategoriTerpilih;
      }

      final cocokNama = produk.nama.toLowerCase().contains(
        _kataKunci.toLowerCase(),
      );

      final cocokHarga =
          produk.harga >= _rentangHarga.start &&
          produk.harga <= _rentangHarga.end;

      return cocokKategori && cocokNama && cocokHarga;
    }).toList();

    switch (_urutan) {
      case UrutProduk.termurah:
        hasil.sort((a, b) => a.harga.compareTo(b.harga));
        break;
      case UrutProduk.termahal:
        hasil.sort((a, b) => b.harga.compareTo(a.harga));
        break;
      case UrutProduk.namaAZ:
        hasil.sort(
          (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()),
        );
        break;
      case UrutProduk.bawaan:
        break;
    }

    return hasil;
  }

  // Fashion ditampilkan sebagai Kain & Fashion.
  // Tas & Anyaman ditampilkan sebagai Anyaman.
  String _tampilKategori(String kategori) {
    if (kategori == 'Fashion') return 'Kain & Fashion';
    if (kategori == 'Tas & Anyaman') return 'Anyaman';
    return kategori;
  }

  String _labelUrutan(UrutProduk urutan) {
    switch (urutan) {
      case UrutProduk.bawaan:
        return 'Urutan Bawaan';
      case UrutProduk.termurah:
        return 'Harga Termurah';
      case UrutProduk.termahal:
        return 'Harga Termahal';
      case UrutProduk.namaAZ:
        return 'Nama A-Z';
    }
  }

  void _resetFilter() {
    setState(() {
      _kataKunci = '';
      _kategoriTerpilih = 'Semua';
      _rentangHarga = RangeValues(_batasHargaMin, _batasHargaMax);
      _urutan = UrutProduk.bawaan;
    });
  }

  void _toggleFavorit(Produk produk) {
    final user = currentUser;
    if (user == null) return;

    final sudahFavorit = user.favorit.contains(produk.id);

    setState(() {
      if (sudahFavorit) {
        user.favorit.remove(produk.id);
      } else {
        user.favorit.add(produk.id);
      }
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sudahFavorit
              ? '${produk.nama} dihapus dari favorit'
              : '${produk.nama} ditambahkan ke favorit',
        ),
        backgroundColor: _hijau,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _tambahKeKeranjang(Produk produk) {
    if (produk.stok <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${produk.nama} sedang habis'),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final jumlahSaatIni = _keranjang[produk.id] ?? 0;

    if (jumlahSaatIni >= produk.stok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Stok ${produk.nama} sudah maksimal (${produk.stok})'),
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _keranjang[produk.id] = jumlahSaatIni + 1;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${produk.nama} ditambahkan ke keranjang'),
        backgroundColor: _hijau,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Widget _labelStok(Produk produk, {double fontSize = 11}) {
    if (produk.stok <= 0) {
      return Text(
        'Stok habis',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.red.shade700,
        ),
      );
    }

    if (produk.stok <= _batasStokMenipis) {
      return Text(
        'Sisa ${produk.stok}',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.orange.shade800,
        ),
      );
    }

    return Text(
      'Stok: ${produk.stok}',
      style: TextStyle(fontSize: fontSize, color: Colors.grey.shade600),
    );
  }

  void _tampilkanFilterHarga() {
    RangeValues sementara = _rentangHarga;

    final int jumlahDivisi =
        ((_batasHargaMax - _batasHargaMin) / 5000).round();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const Text(
                    'Filter Rentang Harga',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatRupiah(sementara.start.round()),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _oranye,
                        ),
                      ),
                      Text(
                        formatRupiah(sementara.end.round()),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _oranye,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: sementara,
                    min: _batasHargaMin,
                    max: _batasHargaMax,
                    divisions: jumlahDivisi > 0 ? jumlahDivisi : null,
                    activeColor: _hijau,
                    onChanged: (nilai) {
                      setSheetState(() => sementara = nilai);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setSheetState(() {
                              sementara = RangeValues(
                                _batasHargaMin,
                                _batasHargaMax,
                              );
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _hijau,
                            side: const BorderSide(color: _hijau),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() => _rentangHarga = sementara);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _hijau,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _tampilkanDetailProduk(Produk produk) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final habis = produk.stok <= 0;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            produk.gambar,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 200,
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.image_not_supported,
                                size: 50,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: _tombolHati(
                            produk,
                            onTap: () {
                              _toggleFavorit(produk);
                              setSheetState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _hijau.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _tampilKategori(produk.kategori),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _hijau,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      produk.nama,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatRupiah(produk.harga),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _oranye,
                          ),
                        ),
                        habis
                            ? _labelStok(produk, fontSize: 14)
                            : produk.stok <= _batasStokMenipis
                                ? _labelStok(produk, fontSize: 14)
                                : Text(
                                    'Tersedia: ${produk.stok} pcs',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      produk.deskripsi,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: habis
                            ? null
                            : () {
                                Navigator.pop(context);
                                _tambahKeKeranjang(produk);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _hijau,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey.shade600,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          habis
                              ? Icons.remove_shopping_cart_outlined
                              : Icons.add_shopping_cart,
                        ),
                        label: Text(
                          habis ? 'Stok Habis' : 'Tambah ke Keranjang',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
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

  Widget _tombolHati(Produk produk, {required VoidCallback onTap}) {
    final favorit = _isFavorit(produk);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 4,
            ),
          ],
        ),
        child: Icon(
          favorit ? Icons.favorite : Icons.favorite_border,
          size: 20,
          color: favorit ? Colors.red.shade600 : Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _kartuProduk(Produk produk) {
    final habis = produk.stok <= 0;

    return _KartuProdukMengambang(
      key: ValueKey(produk.id),
      phase: (produk.id.hashCode.abs() % 100) / 100,
      child: Card(
        elevation: 3,
        color: const Color(0xFFFFFDF7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _tampilkanDetailProduk(produk),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      produk.gambar,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    if (habis)
                      Container(
                        color: Colors.black.withValues(alpha: 0.5),
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade700,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'HABIS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: _tombolHati(
                        produk,
                        onTap: () => _toggleFavorit(produk),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _tampilKategori(produk.kategori),
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.teal.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      produk.nama,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatRupiah(produk.harga),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: _oranye,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _labelStok(produk),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: ElevatedButton(
                        onPressed: habis
                            ? null
                            : () => _tambahKeKeranjang(produk),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _hijau,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey.shade300,
                          disabledForegroundColor: Colors.grey.shade600,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          habis ? 'Habis' : '+ Keranjang',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tampilanKosong() {
    final cariFavorit = _kategoriTerpilih == 'Favorit';
    final belumAdaFavorit =
        cariFavorit && (currentUser?.favorit.isEmpty ?? true);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              belumAdaFavorit ? Icons.favorite_border : Icons.search_off,
              size: 56,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 10),
            Text(
              belumAdaFavorit
                  ? 'Belum ada produk favorit.\nTekan ikon hati pada produk untuk menyimpannya.'
                  : 'Produk tidak ditemukan.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
            if (_adaFilterAktif) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _resetFilter,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset Filter'),
                style: TextButton.styleFrom(foregroundColor: _hijau),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buatDockKategori() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Container(
              height: 66,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF073F32), Color(0xFF08765A)],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: _emas.withValues(alpha: 0.35)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: _itemKategori.map((item) {
                  return Expanded(
                    child: _ItemDock(
                      item: item,
                      aktif: _kategoriTerpilih == item.nilai,
                      onTap: () {
                        setState(() => _kategoriTerpilih = item.nilai);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produkList = _produkTersaring;
    final bool isAdmin = currentUser?.role == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF3F0E6),
      extendBody: true,
      bottomNavigationBar: _buatDockKategori(),
      appBar: AppBar(
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 74,
        flexibleSpace: const _AnimatedKriyaHeaderBackground(),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 46,
              height: 46,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _emas.withValues(alpha: 0.8),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/logo_kriya_borneo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.eco, color: _hijau, size: 28),
              ),
            ),
          ),
        ),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Kriya Borneo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'Halo, ${currentUser?.nama ?? 'Pelanggan'}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
              const SizedBox(height: 2),
              const Text(
                'WARISAN • KREATIVITAS • BORNEO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 8,
                  letterSpacing: 1.35,
                  color: Color(0xFFE8D49A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: 'Riwayat Transaksi & Omzet',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HalamanRiwayat(),
                  ),
                );
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.receipt_long_outlined),
              tooltip: 'Pesanan Saya',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HalamanPesananSaya(),
                  ),
                );
              },
            ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.local_shipping_outlined),
                tooltip: 'Pesanan Saya & Lacak Paket',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HalamanPesananSaya(),
                    ),
                  );
                  setState(() {});
                },
              ),
              if (jumlahPesananAktif > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFD4AF37),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$jumlahPesananAktif',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang UMKM & Tim',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HalamanTentang(),
                ),
              );
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                tooltip: 'Keranjang Belanja',
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          HalamanKeranjang(keranjang: _keranjang),
                    ),
                  );
                  setState(() {});
                },
              ),
              if (_totalItemKeranjang > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: _emas,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_totalItemKeranjang',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar (Logout)',
            onPressed: () {
              currentUser = null;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const HalamanLogin(),
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: _LatarGaleriProduk()),
          Positioned.fill(
            child: _JejakAnginKursor(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF073F32),
                          Color(0xFF08765A),
                          Color(0xFF064E3B),
                        ],
                        stops: [0.0, 0.52, 1.0],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF064E3B).withValues(alpha: 0.18),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          onChanged: (nilai) {
                            setState(() {
                              _kataKunci = nilai;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Cari produk...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: _hijau,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 0,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF047857),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<UrutProduk>(
                                    value: _urutan,
                                    isExpanded: true,
                                    dropdownColor: const Color(0xFF047857),
                                    iconEnabledColor: Colors.white,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                    items: UrutProduk.values
                                        .map(
                                          (u) => DropdownMenuItem(
                                            value: u,
                                            child: Text(_labelUrutan(u)),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (nilai) {
                                      if (nilai == null) return;
                                      setState(() => _urutan = nilai);
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 36,
                              child: ElevatedButton.icon(
                                onPressed: _tampilkanFilterHarga,
                                icon: const Icon(Icons.tune, size: 16),
                                label: Text(
                                  _filterHargaAktif ? 'Harga •' : 'Harga',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _filterHargaAktif
                                      ? _emas
                                      : const Color(0xFF047857),
                                  foregroundColor: _filterHargaAktif
                                      ? Colors.black
                                      : Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: produkList.isEmpty
                        ? _tampilanKosong()
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              16,
                              16,
                              100,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 240,
                              childAspectRatio: 0.66,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: produkList.length,
                            itemBuilder: (context, index) =>
                                _kartuProduk(produkList[index]),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemDock extends StatelessWidget {
  const _ItemDock({
    required this.item,
    required this.aktif,
    required this.onTap,
  });

  final _ItemKategori item;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final favorit = item.nilai == 'Favorit';

    final warnaIkon = aktif
        ? (favorit ? Colors.red.shade700 : Colors.black87)
        : (favorit ? Colors.red.shade200 : Colors.white70);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: aktif ? const Color(0xFFD4AF37) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: aktif
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: aktif ? 1.18 : 1,
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutBack,
                child: Icon(item.ikon, size: 22, color: warnaIkon),
              ),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
                    color: aktif ? Colors.black87 : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuProdukMengambang extends StatefulWidget {
  const _KartuProdukMengambang({
    super.key,
    required this.child,
    required this.phase,
  });

  final Widget child;
  final double phase;

  @override
  State<_KartuProdukMengambang> createState() =>
      _KartuProdukMengambangState();
}

class _KartuProdukMengambangState extends State<_KartuProdukMengambang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4600),
    )
      ..value = widget.phase
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant _KartuProdukMengambang oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.phase != widget.phase) {
      _controller.value = widget.phase;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final gelombang = math.sin(
            (_controller.value * math.pi * 2) +
                (widget.phase * math.pi * 2),
          );

          final gerakY = _isHovered ? -5.0 : gelombang * 4.0;

          return Transform.translate(
            offset: Offset(0, gerakY),
            child: AnimatedScale(
              scale: _isHovered ? 1.025 : 1,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF064E3B).withValues(
                        alpha: _isHovered ? 0.18 : 0.07,
                      ),
                      blurRadius: _isHovered ? 20 : 10,
                      spreadRadius: _isHovered ? 1 : 0,
                      offset: Offset(0, _isHovered ? 9 : 4),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}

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

    final dot = Paint()
      ..color = const Color(0xFFE8D49A).withValues(alpha: 0.30);

    for (var i = 0; i < 14; i++) {
      final x = (i * 97.0 + progress * 34) % (size.width + 10);
      final y = 8 + (i * 19.0) % (size.height - 8);

      canvas.drawCircle(
        Offset(x, y),
        i.isEven ? 1.3 : 0.8,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HeaderOrnamenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _LatarGaleriProduk extends StatelessWidget {
  const _LatarGaleriProduk();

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
        painter: _OrnamenGaleriPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _OrnamenGaleriPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42);

    glow.color = const Color(0xFFB7C8A5).withValues(alpha: 0.17);
    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.18),
      115,
      glow,
    );

    glow.color = const Color(0xFFD7BD79).withValues(alpha: 0.13);
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.68),
      145,
      glow,
    );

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

      canvas.drawCircle(
        Offset(x, y),
        i % 3 == 0 ? 1.4 : 0.8,
        speck,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrnamenGaleriPainter oldDelegate) => false;
}

class _JejakAnginKursor extends StatefulWidget {
  const _JejakAnginKursor({required this.child});

  final Widget child;

  @override
  State<_JejakAnginKursor> createState() => _JejakAnginKursorState();
}

class _JejakAnginKursorState extends State<_JejakAnginKursor>
    with SingleTickerProviderStateMixin {
  final List<Offset> _points = [];
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..addListener(() {
        if (mounted) setState(() {});
      });

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(_points.clear);
      }
    });
  }

  void _ikutiKursor(PointerEvent event) {
    final point = event.localPosition;

    if (_points.isNotEmpty && (point - _points.last).distance < 2.5) {
      return;
    }

    setState(() {
      _points.add(point);
      if (_points.length > 24) _points.removeAt(0);
    });

    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _ikutiKursor,
      onExit: (_) {
        if (_points.isNotEmpty) _controller.forward(from: 0);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: CustomPaint(
              painter: _WindTrailPainter(
                points: List<Offset>.of(_points),
                fade: 1 - Curves.easeOut.transform(_controller.value),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WindTrailPainter extends CustomPainter {
  const _WindTrailPainter({
    required this.points,
    required this.fade,
  });

  final List<Offset> points;
  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2 || fade <= 0) return;

    final path = Path()..moveTo(points.first.dx, points.first.dy);

    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final mid = Offset(
        (a.dx + b.dx) / 2,
        (a.dy + b.dy) / 2,
      );

      path.quadraticBezierTo(a.dx, a.dy, mid.dx, mid.dy);
    }

    final softLine = Paint()
      ..color = const Color(0xFFD5B66B).withValues(alpha: 0.12 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawPath(path, softLine);

    final line = Paint()
      ..color = const Color(0xFFB89545).withValues(alpha: 0.58 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, line);

    for (var i = 0; i < points.length; i += 2) {
      final progress = (i + 1) / points.length;
      final alpha = progress * 0.62 * fade;
      final radius = 0.7 + progress * 1.15;

      final particle = Paint()
        ..color = const Color(0xFFE0C477).withValues(alpha: alpha);

      canvas.drawCircle(points[i], radius, particle);

      if (i % 4 == 0) {
        canvas.drawCircle(
          points[i] + const Offset(3, -3),
          0.65,
          Paint()..color = Colors.white.withValues(alpha: alpha * 0.8),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WindTrailPainter oldDelegate) =>
      oldDelegate.fade != fade || oldDelegate.points != points;
}
