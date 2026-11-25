import 'package:flutter/material.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'login_screen.dart';
import 'riwayat_screen.dart';

class HalamanAdminDashboard extends StatefulWidget {
  const HalamanAdminDashboard({super.key});

  @override
  State<HalamanAdminDashboard> createState() => _HalamanAdminDashboardState();
}

class _HalamanAdminDashboardState extends State<HalamanAdminDashboard> {
  int get _totalOmzet {
    int total = 0;
    for (final trx in daftarRiwayatTransaksi) {
      total += (trx['total'] as int);
    }
    return total;
  }

  void _logout() {
    currentUser = null;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HalamanLogin()),
    );
  }

  void _tampilkanFormTambahProduk() {
    final namaCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final stokCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();
    String kategori = 'Kain & Fashion';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tambah Produk Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Produk'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: kategori,
                decoration: const InputDecoration(labelText: 'Kategori'),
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
              const SizedBox(height: 8),
              TextField(
                controller: hargaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga (Rp)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stokCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok Awal'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: deskripsiCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
            ],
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

              if (nama.isEmpty || harga <= 0) return;

              setState(() {
                daftarProduk.add(
                  Produk(
                    id: 'KB0${daftarProduk.length + 1}',
                    nama: nama,
                    kategori: kategori,
                    harga: harga,
                    stok: stok,
                    gambar: 'assets/images/sasirangan_alam.png',
                    deskripsi: deskripsiCtrl.text.trim().isEmpty
                        ? 'Produk kerajinan khas Kalimantan Selatan.'
                        : deskripsiCtrl.text.trim(),
                  ),
                );
              });

              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF064E3B),
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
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
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Rekap Omzet & Transaksi',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HalamanRiwayat(),
                ),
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
        onPressed: _tampilkanFormTambahProduk,
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: Column(
        children: [
          // Ringkasan Bisnis untuk Admin
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF064E3B),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Omzet',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatRupiah(_totalOmzet),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Produk',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${daftarProduk.length} Item',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Daftar Kelola Stok Produk
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: daftarProduk.length,
              itemBuilder: (context, index) {
                final produk = daftarProduk[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: Colors.white,
                  child: ListTile(
                    title: Text(
                      produk.nama,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      '${formatRupiah(produk.harga)} • Stok: ${produk.stok} pcs',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          color: Colors.orange.shade800,
                          onPressed: () {
                            if (produk.stok > 0) {
                              setState(() => produk.stok--);
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          color: const Color(0xFF064E3B),
                          onPressed: () {
                            setState(() => produk.stok++);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.red.shade700,
                          onPressed: () {
                            setState(() => daftarProduk.removeAt(index));
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}