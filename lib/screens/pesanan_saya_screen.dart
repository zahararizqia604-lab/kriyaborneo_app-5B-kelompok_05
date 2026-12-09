import 'package:flutter/material.dart';

import '../models/produk_model.dart';
import '../models/user_model.dart';
import 'riwayat_screen.dart';

class HalamanPesananSaya extends StatelessWidget {
  const HalamanPesananSaya({super.key});

  // Transaksi milik pelanggan yang sedang login, terbaru di atas.
  // CATATAN: disaring memakai nama pelanggan. Jika di keranjang_screen.dart
  // kunci 'pelanggan' berisi username, ganti `currentUser?.nama` di bawah
  // menjadi `currentUser?.username`.
  List<TransaksiMap> get _pesananSaya {
    final nama = currentUser?.nama;
    return daftarRiwayatTransaksi
        .where((trx) => trx['pelanggan'] == nama)
        .toList()
        .reversed
        .toList();
  }

  void _tampilkanDetail(BuildContext context, TransaksiMap trx) {
    final List<TransaksiMap> items = List<TransaksiMap>.from(trx['items']);
    final int diskon = (trx['diskon'] ?? 0) as int;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Column(
          children: [
            const Icon(Icons.receipt_long, color: Color(0xFF064E3B), size: 40),
            const SizedBox(height: 6),
            Text(
              '${trx['kode']}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              '${trx['waktu']}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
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
                'Metode : ${trx['metode']}',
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
              if (diskon > 0)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Diskon Voucher',
                      style: TextStyle(fontSize: 12, color: Colors.green),
                    ),
                    Text(
                      '- ${formatRupiah(diskon)}',
                      style: const TextStyle(fontSize: 12, color: Colors.green),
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
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pesanan = _pesananSaya;
    int totalBelanja = 0;
    for (final trx in pesanan) {
      totalBelanja += trx['total'] as int;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF064E3B),
            child: Row(
              children: [
                Expanded(
                  child: _kartuRingkasan(
                    'Total Pesanan',
                    '${pesanan.length} Nota',
                    const Color(0xFFB45309),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _kartuRingkasan(
                    'Total Belanja',
                    formatRupiah(totalBelanja),
                    const Color(0xFF064E3B),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: pesanan.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Belum ada pesanan.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: pesanan.length,
                    itemBuilder: (context, index) {
                      final trx = pesanan[index];
                      final List items = trx['items'] as List;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () => _tampilkanDetail(context, trx),
                          leading: CircleAvatar(
                            backgroundColor: const Color(
                              0xFF064E3B,
                            ).withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.receipt,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                          title: Text(
                            '${trx['kode']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${items.length} jenis produk • ${trx['waktu']}',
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _kartuRingkasan(String judul, String nilai, Color warnaNilai) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              nilai,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: warnaNilai,
              ),
            ),
          ],
        ),
      ),
    );
  }
}