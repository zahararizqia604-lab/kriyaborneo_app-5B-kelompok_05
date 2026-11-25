import 'package:flutter/material.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'login_screen.dart';
import 'pesanan_saya_screen.dart';
import 'riwayat_screen.dart';

class _OpsiGambar {
  final String label;
  final String path;
  const _OpsiGambar(this.label, this.path);
}

class _StatProduk {
  final String nama;
  int qtyTerjual;
  int totalPendapatan;

  _StatProduk({
    required this.nama,
    required this.qtyTerjual,
    required this.totalPendapatan,
  });
}

class _StatMetode {
  final String metode;
  final int jumlahTransaksi;

  const _StatMetode({required this.metode, required this.jumlahTransaksi});
}

class HalamanAdminDashboard extends StatefulWidget {
  const HalamanAdminDashboard({super.key});

  @override
  State<HalamanAdminDashboard> createState() => _HalamanAdminDashboardState();
}

class _HalamanAdminDashboardState extends State<HalamanAdminDashboard> {
  String _kataKunci = '';
  String _filterAktif = 'Semua';
  bool _tampilkanAnalisis = true;

  final List<String> _opsiFilter = [
    'Semua',
    'Stok Menipis',
    'Kain & Fashion',
    'Tas & Anyaman',
    'Aksesoris',
  ];

  final List<_OpsiGambar> _opsiGambar = const [
    _OpsiGambar('Kain Sasirangan Alam', 'assets/images/sasirangan_alam.png'),
    _OpsiGambar('Tas Purun Sasirangan', 'assets/images/tas_purun.png'),
    _OpsiGambar('Syal Sasirangan Sutera', 'assets/images/syal_sasirangan.png'),
    _OpsiGambar('Kopiah Jangang Margasari', 'assets/images/kopiah_jangang.png'),
    _OpsiGambar('Bros Batu Kecubung', 'assets/images/bros_martapura.png'),
    _OpsiGambar('Dompet Clutch Purun', 'assets/images/dompet_purun.png'),
  ];

  int get _totalOmzet {
    int total = 0;
    for (final trx in daftarRiwayatTransaksi) {
      total += (trx['total'] as int);
    }
    return total;
  }

  int get _jumlahStokMenipis {
    return daftarProduk.where((p) => p.stok < 10).length;
  }

  List<Produk> get _produkTersaring {
    return daftarProduk.where((produk) {
      final cocokNama = produk.nama.toLowerCase().contains(
        _kataKunci.toLowerCase(),
      );
      if (!cocokNama) return false;

      if (_filterAktif == 'Semua') return true;
      if (_filterAktif == 'Stok Menipis') return produk.stok < 10;
      return produk.kategori == _filterAktif;
    }).toList();
  }

  // Menghitung Top 3 Produk Terlaris dari riwayat transaksi
  List<_StatProduk> get _produkTerlaris {
    final List<_StatProduk> rekap = [];

    for (final trx in daftarRiwayatTransaksi) {
      final daftarItem = trx['items'] as List;
      for (final rawItem in daftarItem) {
        final item = rawItem as Map;
        final nama = item['nama'] as String;
        final qty = item['qty'] as int;
        final subtotal = item['subtotal'] as int;

        final indexAda = rekap.indexWhere((e) => e.nama == nama);
        if (indexAda >= 0) {
          rekap[indexAda].qtyTerjual += qty;
          rekap[indexAda].totalPendapatan += subtotal;
        } else {
          rekap.add(
            _StatProduk(nama: nama, qtyTerjual: qty, totalPendapatan: subtotal),
          );
        }
      }
    }

    rekap.sort((a, b) => b.qtyTerjual.compareTo(a.qtyTerjual));
    return rekap.take(3).toList();
  }

  // Menghitung distribusi metode pembayaran pelanggan
  List<_StatMetode> get _statistikMetodeBayar {
    const daftarMetode = ['Transfer Bank', 'QRIS', 'COD (Bayar di Tempat)'];
    final List<_StatMetode> hasil = [];

    for (final metode in daftarMetode) {
      final jumlah = daftarRiwayatTransaksi
          .where((trx) => trx['metode'] == metode)
          .length;
      hasil.add(_StatMetode(metode: metode, jumlahTransaksi: jumlah));
    }

    hasil.sort((a, b) => b.jumlahTransaksi.compareTo(a.jumlahTransaksi));
    return hasil;
  }

  Future<void> _bukaKelolaPesanan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HalamanPesananSaya()),
    );
    setState(() {});
  }

  void _logout() {
    currentUser = null;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HalamanLogin()),
    );
  }

  void _konfirmasiHapusProduk(Produk produk, int indexAsli) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.delete_forever_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Hapus Produk?',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
          ],
        ),
        content: Text(
          'Produk "${produk.nama}" akan dihapus dari katalog toko. Lanjutkan?',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final namaHapus = produk.nama;
              setState(() {
                daftarProduk.removeAt(indexAsli);
              });
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Produk "$namaHapus" berhasil dihapus'),
                  backgroundColor: Colors.red.shade700,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
  }

  void _tampilkanDaftarPengguna() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.people_alt_rounded, color: Color(0xFF064E3B)),
            const SizedBox(width: 8),
            Text(
              'Akun Terdaftar (${daftarUser.length})',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: daftarUser.length,
            separatorBuilder: (_, _) => const Divider(height: 12),
            itemBuilder: (context, index) {
              final user = daftarUser[index];
              final isAdmin = user.role == 'admin';

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: isAdmin
                      ? const Color(0xFF064E3B)
                      : const Color(0xFFD4AF37).withValues(alpha: 0.25),
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person,
                    color: isAdmin ? Colors.white : const Color(0xFF064E3B),
                    size: 20,
                  ),
                ),
                title: Text(
                  user.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '@${user.username}',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isAdmin
                        ? const Color(0xFF064E3B).withValues(alpha: 0.12)
                        : const Color(0xFFB45309).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAdmin ? 'Admin' : 'Pelanggan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isAdmin
                          ? const Color(0xFF064E3B)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ),
              );
            },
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

  void _tampilkanFormProduk({Produk? produkEdit, int? indexEdit}) {
    final isEdit = produkEdit != null && indexEdit != null;
    final namaCtrl = TextEditingController(text: produkEdit?.nama ?? '');
    final hargaCtrl = TextEditingController(
      text: produkEdit != null ? produkEdit.harga.toString() : '',
    );
    final stokCtrl = TextEditingController(
      text: produkEdit != null ? produkEdit.stok.toString() : '',
    );
    final deskripsiCtrl = TextEditingController(
      text: produkEdit?.deskripsi ?? '',
    );

    String kategori = produkEdit?.kategori ?? 'Kain & Fashion';
    String gambarTerpilih =
        produkEdit?.gambar ?? 'assets/images/sasirangan_alam.png';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEdit ? 'Edit Data Produk' : 'Tambah Produk Baru',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Produk',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Kain & Fashion',
                      child: Text('Kain & Fashion'),
                    ),
                    DropdownMenuItem(
                      value: 'Tas & Anyaman',
                      child: Text('Tas & Anyaman'),
                    ),
                    DropdownMenuItem(
                      value: 'Aksesoris',
                      child: Text('Aksesoris'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) kategori = val;
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _opsiGambar.any((g) => g.path == gambarTerpilih)
                      ? gambarTerpilih
                      : _opsiGambar.first.path,
                  decoration: InputDecoration(
                    labelText: 'Foto Produk',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                  items: _opsiGambar.map((item) {
                    return DropdownMenuItem(
                      value: item.path,
                      child: Text(item.label),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) gambarTerpilih = val;
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: hargaCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Harga (Rp)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: stokCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Stok (pcs)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deskripsiCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi Produk',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final nama = namaCtrl.text.trim();
              final harga = int.tryParse(hargaCtrl.text.trim()) ?? 0;
              final stok = int.tryParse(stokCtrl.text.trim()) ?? 0;

              if (nama.isEmpty || harga <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Nama dan harga produk wajib valid!'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
                return;
              }

              final deskripsiFinal = deskripsiCtrl.text.trim().isEmpty
                  ? 'Produk kerajinan khas Kalimantan Selatan.'
                  : deskripsiCtrl.text.trim();

              setState(() {
                if (isEdit) {
                  daftarProduk[indexEdit] = Produk(
                    id: produkEdit.id,
                    nama: nama,
                    kategori: kategori,
                    harga: harga,
                    stok: stok,
                    gambar: gambarTerpilih,
                    deskripsi: deskripsiFinal,
                  );
                } else {
                  daftarProduk.add(
                    Produk(
                      id: 'KB${(daftarProduk.length + 1).toString().padLeft(2, '0')}',
                      nama: nama,
                      kategori: kategori,
                      harga: harga,
                      stok: stok,
                      gambar: gambarTerpilih,
                      deskripsi: deskripsiFinal,
                    ),
                  );
                }
              });

              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isEdit
                        ? 'Produk "$nama" berhasil diperbarui'
                        : 'Produk "$nama" berhasil ditambahkan',
                  ),
                  backgroundColor: const Color(0xFF064E3B),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF064E3B),
              foregroundColor: Colors.white,
            ),
            child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
          ),
        ],
      ),
    );
  }

  Widget _buatKartuKPI({
    required String judul,
    required String nilai,
    required IconData ikon,
    required Color warna,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: Card(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: warna.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(ikon, color: warna, size: 22),
                ),
                const SizedBox(width: 10),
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
                      const SizedBox(height: 3),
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

  // Kartu Akses Cepat ACC Pengiriman & Verifikasi Pembayaran
  Widget _buatBannerKelolaPesanan() {
    final aktif = jumlahPesananAktif;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: aktif > 0 ? const Color(0xFFD4AF37) : Colors.grey.shade200,
          width: aktif > 0 ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _bukaKelolaPesanan,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  color: Color(0xFF064E3B),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Kelola & ACC Pesanan Pelanggan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                        if (aktif > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD4AF37),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$aktif Aktif',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      aktif > 0
                          ? 'Ada $aktif pesanan menunggu ACC pembayaran, pengiriman kurir, atau konfirmasi sampai.'
                          : 'Lihat semua riwayat pengiriman & pesanan yang dibatalkan.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _bukaKelolaPesanan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF064E3B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Buka',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buatPanelAnalisis(bool isDesktop) {
    final topProduk = _produkTerlaris;
    final statMetode = _statistikMetodeBayar;
    final totalTrx = daftarRiwayatTransaksi.length;
    final maxQty = topProduk.isNotEmpty ? topProduk.first.qtyTerjual : 1;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  _tampilkanAnalisis = !_tampilkanAnalisis;
                });
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF064E3B).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.insights_rounded,
                      color: Color(0xFF064E3B),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Analisis Performa Toko',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                        Text(
                          'Produk terlaris & kebiasaan pembayaran pelanggan',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _tampilkanAnalisis
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey.shade700,
                  ),
                ],
              ),
            ),
            if (_tampilkanAnalisis) ...[
              const Divider(height: 20),
              if (totalTrx == 0)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Belum ada data penjualan. Statistik produk terlaris dan metode pembayaran akan muncul otomatis setelah pelanggan melakukan transaksi.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                )
              else if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buatKolomTerlaris(topProduk, maxQty)),
                    const SizedBox(width: 24),
                    Expanded(child: _buatKolomMetode(statMetode, totalTrx)),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buatKolomTerlaris(topProduk, maxQty),
                    const Divider(height: 20),
                    _buatKolomMetode(statMetode, totalTrx),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buatKolomTerlaris(List<_StatProduk> topProduk, int maxQty) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Top 3 Produk Terlaris',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 10),
        ...List.generate(topProduk.length, (i) {
          final item = topProduk[i];
          final rasio = maxQty > 0 ? item.qtyTerjual / maxQty : 0.0;
          final warnaBar = i == 0
              ? const Color(0xFF064E3B)
              : (i == 1 ? const Color(0xFFB45309) : const Color(0xFF0F766E));

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: warnaBar.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${i + 1}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: warnaBar,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${item.qtyTerjual} pcs (${formatRupiah(item.totalPendapatan)})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: warnaBar,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: rasio,
                    minHeight: 7,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(warnaBar),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buatKolomMetode(List<_StatMetode> statMetode, int totalTrx) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Metode Pembayaran Pelanggan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 10),
        ...statMetode.map((item) {
          final rasio = totalTrx > 0 ? item.jumlahTransaksi / totalTrx : 0.0;
          final persen = (rasio * 100).round();
          final warnaMetode = item.metode == 'QRIS'
              ? const Color(0xFF064E3B)
              : (item.metode == 'Transfer Bank'
                    ? const Color(0xFF0F766E)
                    : const Color(0xFFB45309));

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.metode,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${item.jumlahTransaksi} nota ($persen%)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: warnaMetode,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: rasio,
                    minHeight: 7,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation<Color>(warnaMetode),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buatKartuProduk(Produk produk) {
    final indexAsli = daftarProduk.indexOf(produk);
    final stokMenipis = produk.stok < 10;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                produk.gambar,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 58,
                  height: 58,
                  color: Colors.grey.shade200,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          produk.kategori,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                      ),
                      if (stokMenipis)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            produk.stok == 0 ? 'Stok Habis' : 'Stok Menipis',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    produk.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${formatRupiah(produk.harga)}  •  Stok: ${produk.stok} pcs',
                    style: TextStyle(
                      fontSize: 12,
                      color: stokMenipis
                          ? Colors.red.shade700
                          : Colors.grey.shade700,
                      fontWeight: stokMenipis
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  tooltip: 'Kurangi Stok',
                  color: Colors.orange.shade800,
                  onPressed: () {
                    if (produk.stok > 0) {
                      setState(() => produk.stok--);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  tooltip: 'Tambah Stok',
                  color: const Color(0xFF064E3B),
                  onPressed: () {
                    setState(() => produk.stok++);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit Produk',
                  color: Colors.blue.shade700,
                  onPressed: () {
                    _tampilkanFormProduk(
                      produkEdit: produk,
                      indexEdit: indexAsli,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus Produk',
                  color: Colors.red.shade700,
                  onPressed: () => _konfirmasiHapusProduk(produk, indexAsli),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final produkList = _produkTersaring;
    final lebarLayar = MediaQuery.of(context).size.width;
    final isDesktop = lebarLayar >= 800;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dashboard Admin',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Halo, ${currentUser?.nama ?? 'Admin'}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.local_shipping_outlined),
                tooltip: 'Kelola & ACC Pengiriman',
                onPressed: _bukaKelolaPesanan,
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
            icon: const Icon(Icons.people_alt_outlined),
            tooltip: 'Daftar Akun Pengguna',
            onPressed: _tampilkanDaftarPengguna,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Rekap Omzet & Transaksi',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HalamanRiwayat()),
              );
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar (Logout)',
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilkanFormProduk(),
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: Column(
        children: [
          // Header Ringkasan KPI & Pencarian
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF064E3B),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  children: [
                    if (isDesktop)
                      Row(
                        children: [
                          _buatKartuKPI(
                            judul: 'Total Omzet',
                            nilai: formatRupiah(_totalOmzet),
                            ikon: Icons.payments_rounded,
                            warna: const Color(0xFF064E3B),
                          ),
                          const SizedBox(width: 8),
                          _buatKartuKPI(
                            judul: 'Total Transaksi',
                            nilai: '${daftarRiwayatTransaksi.length} Nota',
                            ikon: Icons.receipt_long_rounded,
                            warna: const Color(0xFFB45309),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HalamanRiwayat(),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                          const SizedBox(width: 8),
                          _buatKartuKPI(
                            judul: 'Total Produk',
                            nilai: '${daftarProduk.length} Item',
                            ikon: Icons.inventory_2_rounded,
                            warna: const Color(0xFF0F766E),
                            onTap: () {
                              setState(() => _filterAktif = 'Semua');
                            },
                          ),
                          const SizedBox(width: 8),
                          _buatKartuKPI(
                            judul: 'Stok Menipis (<10)',
                            nilai: '$_jumlahStokMenipis Item',
                            ikon: Icons.warning_amber_rounded,
                            warna: Colors.red.shade700,
                            onTap: () {
                              setState(() => _filterAktif = 'Stok Menipis');
                            },
                          ),
                        ],
                      )
                    else ...[
                      Row(
                        children: [
                          _buatKartuKPI(
                            judul: 'Total Omzet',
                            nilai: formatRupiah(_totalOmzet),
                            ikon: Icons.payments_rounded,
                            warna: const Color(0xFF064E3B),
                          ),
                          const SizedBox(width: 8),
                          _buatKartuKPI(
                            judul: 'Transaksi',
                            nilai: '${daftarRiwayatTransaksi.length} Nota',
                            ikon: Icons.receipt_long_rounded,
                            warna: const Color(0xFFB45309),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HalamanRiwayat(),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buatKartuKPI(
                            judul: 'Total Produk',
                            nilai: '${daftarProduk.length} Item',
                            ikon: Icons.inventory_2_rounded,
                            warna: const Color(0xFF0F766E),
                            onTap: () {
                              setState(() => _filterAktif = 'Semua');
                            },
                          ),
                          const SizedBox(width: 8),
                          _buatKartuKPI(
                            judul: 'Stok Menipis (<10)',
                            nilai: '$_jumlahStokMenipis Item',
                            ikon: Icons.warning_amber_rounded,
                            warna: Colors.red.shade700,
                            onTap: () {
                              setState(() => _filterAktif = 'Stok Menipis');
                            },
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (nilai) {
                        setState(() => _kataKunci = nilai);
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari nama produk di inventaris...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF064E3B),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _opsiFilter.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final filter = _opsiFilter[index];
                          final aktif = _filterAktif == filter;
                          return ChoiceChip(
                            label: Text(filter),
                            selected: aktif,
                            onSelected: (_) {
                              setState(() => _filterAktif = filter);
                            },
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
                  ],
                ),
              ),
            ),
          ),

          // Konten Utama: Pintasan ACC Pesanan + Panel Analisis + Inventaris Produk
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 84),
                  children: [
                    _buatBannerKelolaPesanan(),
                    _buatPanelAnalisis(isDesktop),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10, left: 2),
                      child: Text(
                        'Daftar Inventaris Produk (${produkList.length})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                    ),
                    if (produkList.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 36),
                        child: Center(
                          child: Text(
                            'Tidak ada produk yang sesuai filter.',
                            style: TextStyle(color: Colors.grey, fontSize: 15),
                          ),
                        ),
                      )
                    else
                      ...produkList.map(_buatKartuProduk),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
