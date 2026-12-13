import 'package:flutter/material.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'keranjang_screen.dart';
import 'login_screen.dart';
import 'pesanan_saya_screen.dart';
import 'riwayat_screen.dart';
import 'tentang_screen.dart';

enum UrutProduk { bawaan, termurah, termahal, namaAZ }

class HalamanKatalog extends StatefulWidget {
  const HalamanKatalog({super.key});

  @override
  State<HalamanKatalog> createState() => _HalamanKatalogState();
}

class _HalamanKatalogState extends State<HalamanKatalog> {
  static const Color _hijau = Color(0xFF064E3B);
  static const Color _emas = Color(0xFFD4AF37);
  static const Color _oranye = Color(0xFFB45309);

  // Stok dianggap "menipis" jika sisa sama dengan atau di bawah angka ini
  static const int _batasStokMenipis = 5;

  String _kataKunci = '';
  String _kategoriTerpilih = 'Semua';
  UrutProduk _urutan = UrutProduk.bawaan;

  late final double _batasHargaMin;
  late final double _batasHargaMax;
  late RangeValues _rentangHarga;

  final List<String> _daftarKategori = [
    'Semua',
    'Favorit',
    'Kain & Fashion',
    'Tas & Anyaman',
    'Aksesoris',
  ];

  // Menyimpan ID produk dan jumlah yang dimasukkan ke keranjang
  final Map<String, int> _keranjang = {};

  @override
  void initState() {
    super.initState();
    // Batas slider dibulatkan ke kelipatan Rp 5.000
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

  // Label stok: "Habis", "Sisa N", atau "Stok: N"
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
    final int jumlahDivisi = ((_batasHargaMax - _batasHargaMin) / 5000)
        .round();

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
        // StatefulBuilder agar ikon hati di dalam sheet ikut berubah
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
                        produk.kategori,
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
                                style: TextStyle(color: Colors.grey.shade600),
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

  // Tombol hati bulat (dipakai di kartu produk dan detail produk)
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

    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                    produk.kategori,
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
                      onPressed: habis ? null : () => _tambahKeKeranjang(produk),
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
    );
  }

  Widget _tampilanKosong() {
    final cariFavorit = _kategoriTerpilih == 'Favorit';
    final belumAdaFavorit = cariFavorit && (currentUser?.favorit.isEmpty ?? true);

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

  @override
  Widget build(BuildContext context) {
    final produkList = _produkTersaring;
    final bool isAdmin = currentUser?.role == 'admin';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _hijau,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kriya Borneo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Halo, ${currentUser?.nama ?? 'Pelanggan'}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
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
                MaterialPageRoute(builder: (context) => const HalamanTentang()),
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
                MaterialPageRoute(builder: (context) => const HalamanLogin()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Bagian Pencarian, Filter Kategori, Urutkan & Filter Harga
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: _hijau,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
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
                    hintText: 'Cari sasirangan, purun, kopiah...',
                    prefixIcon: const Icon(Icons.search, color: _hijau),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _daftarKategori.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final kategori = _daftarKategori[index];
                      final aktif = _kategoriTerpilih == kategori;
                      return ChoiceChip(
                        avatar: kategori == 'Favorit'
                            ? Icon(
                                Icons.favorite,
                                size: 16,
                                color: aktif
                                    ? Colors.red.shade700
                                    : Colors.red.shade200,
                              )
                            : null,
                        label: Text(kategori),
                        selected: aktif,
                        onSelected: (_) {
                          setState(() {
                            _kategoriTerpilih = kategori;
                          });
                        },
                        selectedColor: _emas,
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Dropdown urutkan
                    Expanded(
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                    // Tombol filter harga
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
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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

          // Daftar Grid Produk
          Expanded(
            child: produkList.isEmpty
                ? _tampilanKosong()
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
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
    );
  }
}
