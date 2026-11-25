import 'package:flutter/material.dart';
import '../models/produk_model.dart';

typedef TransaksiMap = Map<String, dynamic>;

// Menyimpan daftar riwayat transaksi selama aplikasi berjalan
final List<TransaksiMap> daftarRiwayatTransaksi = [];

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
    final List<TransaksiMap> items = List<TransaksiMap>.from(trx['items']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Column(
          children: [
            const Icon(Icons.receipt_long, color: Color(0xFF064E3B), size: 40),
            const SizedBox(height: 6),
            Text(
              trx['kode'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              trx['waktu'],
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
              Text('Pelanggan : ${trx['pelanggan']}',
                  style: const TextStyle(fontSize: 12)),
              Text('Metode    : ${trx['metode']}',
                  style: const TextStyle(fontSize: 12)),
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
                            fontSize: 12, fontWeight: FontWeight.w600),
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
                    const Text('Diskon Voucher',
                        style: TextStyle(fontSize: 12, color: Colors.green)),
                    Text(
                      '- ${formatRupiah(trx['diskon'] as int)}',
                      style: const TextStyle(fontSize: 12, color: Colors.green),
                    ),
                  ],
                ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Bayar',
                      style: TextStyle(fontWeight: FontWeight.bold)),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Riwayat & Rekap Omzet'),
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Kartu Ringkasan Omzet & Jumlah Transaksi
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF064E3B),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Omzet Hari Ini',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatRupiah(_totalOmzet),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jumlah Transaksi',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${daftarRiwayatTransaksi.length} Nota',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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

          // Daftar Riwayat Nota
          Expanded(
            child: daftarRiwayatTransaksi.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_toggle_off,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        const Text(
                          'Belum ada transaksi tercatat.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: daftarRiwayatTransaksi.length,
                    itemBuilder: (context, index) {
                      // Urutkan dari transaksi terbaru
                      final trx = daftarRiwayatTransaksi[
                          daftarRiwayatTransaksi.length - 1 - index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          onTap: () => _tampilkanDetailNota(trx),
                          leading: CircleAvatar(
                            backgroundColor:
                                const Color(0xFF064E3B).withValues(alpha: 0.1),
                            child: const Icon(Icons.receipt,
                                color: Color(0xFF064E3B)),
                          ),
                          title: Text(
                            '${trx['kode']} • ${trx['pelanggan']}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}