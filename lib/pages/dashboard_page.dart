
import 'package:flutter/material.dart';
import 'pemasukan_page.dart';
import '../services/transaction_storage.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback? onOpenLaporan;
  final VoidCallback? onOpenTransaksi;

  const DashboardPage({
    super.key,
    this.onOpenLaporan,
    this.onOpenTransaksi,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final Color primary = const Color(0xFF008A98);
  final Color darkText = const Color(0xFF164D53);
  final Color background = const Color(0xFFF4F8F7);

  double totalSaldo = 0;
  double totalPemasukan = 0;
  double totalPengeluaran = 0;

  bool sedangMemuat = true;

  @override
  void initState() {
    super.initState();

    muatRingkasan();

    TransactionStorage.transactionsChanged.addListener(
      perbaruiDashboard,
    );
  }

  void perbaruiDashboard() {
    muatRingkasan();
  }

  Future<void> muatRingkasan() async {
    try {
      final transaksi =
          await TransactionStorage.getTransactions();

      double pemasukan = 0;
      double pengeluaran = 0;

      for (final item in transaksi) {
        final nominal =
            (item['nominal'] as num).toDouble();

        if (item['jenis'] == 'Pemasukan') {
          pemasukan += nominal;
        } else if (item['jenis'] == 'Pengeluaran') {
          pengeluaran += nominal;
        }
      }

      if (!mounted) return;

      setState(() {
        totalPemasukan = pemasukan;
        totalPengeluaran = pengeluaran;
        totalSaldo = pemasukan - pengeluaran;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat saldo: $e'),
        ),
      );
    }
  }

  String rupiah(num angka) {
    return 'Rp ${angka.toInt().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )}';
  }

  Future<void> bukaPemasukan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PemasukanPage(),
      ),
    );

    if (!mounted) return;

    await muatRingkasan();
  }

  @override
  void dispose() {
    TransactionStorage.transactionsChanged.removeListener(
      perbaruiDashboard,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: muatRingkasan,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KasMobi',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                        const Text(
                          'Pencatatan keuangan harian',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: muatRingkasan,
                      icon: const Icon(
                        Icons.notifications_none,
                        color: Color(0xFF164D53),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // SAPAAN
                Text(
                  'Halo, selamat datang!',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Yuk, catat dan kelola keuanganmu hari ini.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 25),

                // KARTU SALDO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF007F8D),
                        Color(0xFF00A99D),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Total saldo',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.visibility_outlined,
                            color: Colors.white,
                            size: 17,
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      Text(
                        sedangMemuat
                            ? 'Memuat...'
                            : rupiah(totalSaldo),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Saldo saat ini',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),

                      const SizedBox(height: 17),

                      Row(
                        children: [
                          Expanded(
                            child: _summary(
                              Icons.south_west,
                              'Pemasukan',
                              sedangMemuat
                                  ? 'Memuat...'
                                  : rupiah(totalPemasukan),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: _summary(
                              Icons.north_east,
                              'Pengeluaran',
                              sedangMemuat
                                  ? 'Memuat...'
                                  : rupiah(totalPengeluaran),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // TOMBOL AKSI
                Row(
                  children: [
                    Expanded(
                      child: _actionButton(
                        Icons.add,
                        'Tambah transaksi',
                        primary,
                        Colors.white,
                        bukaPemasukan,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _actionButton(
                        Icons.bar_chart,
                        'Laporan',
                        Colors.white,
                        primary,
                        () {
                          widget.onOpenLaporan?.call();
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // INFORMASI TAMBAHAN
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDF5EC),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.lightbulb_outline,
                          color: Color(0xFF24A879),
                        ),
                      ),

                      const SizedBox(width: 12),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kelola keuangan dengan mudah',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF164D53),
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'Catat setiap pemasukan dan pengeluaran agar keuanganmu lebih teratur.',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // RINGKASAN PEMASUKAN DAN PENGELUARAN
  Widget _summary(
    IconData icon,
    String title,
    String amount,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // TOMBOL AKSI
  Widget _actionButton(
    IconData icon,
    String title,
    Color bg,
    Color fg,
    VoidCallback onPressed,
  ) {
    return SizedBox(
      height: 43,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(
          title,
          style: const TextStyle(fontSize: 10),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
