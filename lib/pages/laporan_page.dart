
import 'package:flutter/material.dart';
import '../services/transaction_storage.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  final Color primaryColor = const Color(0xFF008A98);
  final Color textColor = const Color(0xFF164D53);
  final Color backgroundColor = const Color(0xFFF4F8F7);

  String selectedPeriod = 'Minggu ini';

  double totalPemasukan = 0;
  double totalPengeluaran = 0;
  double totalSaldo = 0;

  List<Map<String, dynamic>> transactions = [];

  bool sedangMemuat = true;

  @override
  void initState() {
    super.initState();

    muatLaporan();

    TransactionStorage.transactionsChanged.addListener(
      perbaruiLaporan,
    );
  }

  void perbaruiLaporan() {
    muatLaporan();
  }

  @override
  void dispose() {
    TransactionStorage.transactionsChanged.removeListener(
      perbaruiLaporan,
    );
    super.dispose();
  }

  Future<void> muatLaporan() async {
    final data = await TransactionStorage.getTransactions();

    double masuk = 0;
    double keluar = 0;

    for (final item in data) {
      final nominal = (item['nominal'] as num).toDouble();

      if (item['jenis'] == 'Pemasukan') {
        masuk += nominal;
      } else if (item['jenis'] == 'Pengeluaran') {
        keluar += nominal;
      }
    }

    if (!mounted) return;

    setState(() {
      transactions = data;
      totalPemasukan = masuk;
      totalPengeluaran = keluar;
      totalSaldo = masuk - keluar;
      sedangMemuat = false;
    });
  }

  String formatRupiah(double angka) {
    final nilai = angka.toInt().toString();

    final hasil = nilai.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp $hasil';
  }

  List<Map<String, dynamic>> get transaksiPeriode {
    final sekarang = DateTime.now();

    return transactions.where((item) {
      final tanggal = DateTime.tryParse(
        item['tanggal']?.toString() ?? '',
      );

      if (tanggal == null) return false;

      if (selectedPeriod == 'Minggu ini') {
        final awalMinggu = DateTime(
          sekarang.year,
          sekarang.month,
          sekarang.day,
        ).subtract(Duration(days: sekarang.weekday - 1));

        final akhirMinggu = awalMinggu.add(
          const Duration(days: 7),
        );

        return !tanggal.isBefore(awalMinggu) &&
            tanggal.isBefore(akhirMinggu);
      }

      return tanggal.year == sekarang.year &&
          tanggal.month == sekarang.month;
    }).toList();
  }

  double totalPeriode(String jenis) {
    double total = 0;

    for (final item in transaksiPeriode) {
      if (item['jenis'] == jenis) {
        total += (item['nominal'] as num).toDouble();
      }
    }

    return total;
  }

  List<Map<String, dynamic>> get dataGrafik {
    final sekarang = DateTime.now();

    if (selectedPeriod == 'Minggu ini') {
      final awalMinggu = DateTime(
        sekarang.year,
        sekarang.month,
        sekarang.day,
      ).subtract(Duration(days: sekarang.weekday - 1));

      return List.generate(7, (index) {
        final tanggal = awalMinggu.add(Duration(days: index));

        return _dataTanggal(
          tanggal,
          ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'][index],
        );
      });
    }

    final jumlahHari = DateTime(
      sekarang.year,
      sekarang.month + 1,
      0,
    ).day;

    return List.generate(jumlahHari, (index) {
      final tanggal = DateTime(
        sekarang.year,
        sekarang.month,
        index + 1,
      );

      return _dataTanggal(tanggal, '${index + 1}');
    });
  }

  Map<String, dynamic> _dataTanggal(
    DateTime tanggal,
    String label,
  ) {
    double masuk = 0;
    double keluar = 0;

    for (final item in transactions) {
      final tanggalTransaksi = DateTime.tryParse(
        item['tanggal']?.toString() ?? '',
      );

      if (tanggalTransaksi == null) continue;

      if (tanggalTransaksi.year == tanggal.year &&
          tanggalTransaksi.month == tanggal.month &&
          tanggalTransaksi.day == tanggal.day) {
        final nominal = (item['nominal'] as num).toDouble();

        if (item['jenis'] == 'Pemasukan') {
          masuk += nominal;
        } else if (item['jenis'] == 'Pengeluaran') {
          keluar += nominal;
        }
      }
    }

    return {
      'hari': label,
      'masuk': masuk,
      'keluar': keluar,
    };
  }

  // Mengelompokkan pengeluaran berdasarkan kategori.
  List<Map<String, dynamic>> get categories {
    final Map<String, double> hasil = {};

    for (final item in transaksiPeriode) {
      if (item['jenis'] == 'Pengeluaran') {
        final nama = item['kategori']?.toString() ?? 'Lainnya';
        final nominal = (item['nominal'] as num).toDouble();

        hasil[nama] = (hasil[nama] ?? 0) + nominal;
      }
    }

    final daftar = hasil.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final warna = [
      const Color(0xFF008A98),
      const Color(0xFF45B7A5),
      const Color(0xFFFFB74D),
      const Color(0xFF8E9AAF),
    ];

    final maksimum = daftar.isEmpty ? 1.0 : daftar.first.value;

    return List.generate(daftar.length, (index) {
      return {
        'nama': daftar[index].key,
        'jumlah': formatRupiah(daftar[index].value),
        'persen': daftar[index].value / maksimum,
        'warna': warna[index % warna.length],
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: sedangMemuat
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : RefreshIndicator(
                onRefresh: muatLaporan,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),

                      const SizedBox(height: 25),

                      Text(
                        'Laporan keuangan',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 5),

                      const Text(
                        'Laporan pemasukan dan pengeluaran pribadi.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 20),

                      _buildBalanceCard(),

                      const SizedBox(height: 18),

                      Row(
                        children: [
                          Expanded(
                            child: _buildSummaryCard(
                              'Total pemasukan',
                              formatRupiah(totalPemasukan),
                              Icons.arrow_downward,
                              const Color(0xFF159D83),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSummaryCard(
                              'Total pengeluaran',
                              formatRupiah(totalPengeluaran),
                              Icons.arrow_upward,
                              const Color(0xFFE57373),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      _buildChartCard(),

                      const SizedBox(height: 25),

                      _buildCategoryCard(),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          height: 45,
          width: 45,
          decoration: BoxDecoration(
            color: primaryColor,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.account_balance_wallet_outlined,
            color: Colors.white,
            size: 25,
          ),
        ),

        const SizedBox(width: 12),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KasMobi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const Text(
              'Pencatatan keuangan harian',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF007D91),
            Color(0xFF18A98E),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total saldo bersih',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            formatRupiah(totalSaldo),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Saldo saat ini',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    final data = dataGrafik;

    double maksimum = 0;

    for (final item in data) {
      final masuk = (item['masuk'] as num).toDouble();
      final keluar = (item['keluar'] as num).toDouble();

      if (masuk > maksimum) maksimum = masuk;
      if (keluar > maksimum) maksimum = keluar;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Ringkasan keuangan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),

              DropdownButton<String>(
                value: selectedPeriod,
                underline: const SizedBox(),
                style: TextStyle(
                  fontSize: 11,
                  color: textColor,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Minggu ini',
                    child: Text('Minggu ini'),
                  ),
                  DropdownMenuItem(
                    value: 'Bulan ini',
                    child: Text('Bulan ini'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedPeriod = value;
                    });
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              _buildLegend(
                const Color(0xFF008A98),
                'Pemasukan',
              ),
              const SizedBox(width: 18),
              _buildLegend(
                const Color(0xFFFFB74D),
                'Pengeluaran',
              ),
            ],
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 160,
            child: data.every(
              (item) =>
                  (item['masuk'] as num) == 0 &&
                  (item['keluar'] as num) == 0,
            )
                ? const Center(
                    child: Text(
                      'Belum ada data transaksi',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      final item = data[index];

                      final masuk =
                          (item['masuk'] as num).toDouble();

                      final keluar =
                          (item['keluar'] as num).toDouble();

                      double tinggi(double nilai) {
                        if (maksimum == 0) return 0;

                        return (nilai / maksimum * 115)
                            .clamp(0.0, 115.0);
                      }

                      return SizedBox(
                        width: selectedPeriod == 'Minggu ini'
                            ? 38
                            : 35,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SizedBox(
                              height: 125,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 9,
                                    height: tinggi(masuk),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF008A98),
                                      borderRadius:
                                          BorderRadius.circular(5),
                                    ),
                                  ),

                                  const SizedBox(width: 3),

                                  Container(
                                    width: 9,
                                    height: tinggi(keluar),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFB74D),
                                      borderRadius:
                                          BorderRadius.circular(5),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              item['hari'].toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String title) {
    return Row(
      children: [
        Container(
          height: 9,
          width: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 6),

        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard() {
    final daftarKategori = categories;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rincian pengeluaran pribadi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),

          const SizedBox(height: 20),

          if (daftarKategori.isEmpty)
            const Text(
              'Belum ada pengeluaran pada periode ini.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            )
          else
            ...daftarKategori.map((item) {
              final Color color = item['warna'] as Color;

              final double persen =
                  (item['persen'] as num).toDouble();

              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item['nama'].toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        Text(
                          item['jumlah'].toString(),
                          style: TextStyle(
                            fontSize: 11,
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 9),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: persen,
                        minHeight: 8,
                        backgroundColor:
                            const Color(0xFFEDF1F1),
                        valueColor:
                            AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
