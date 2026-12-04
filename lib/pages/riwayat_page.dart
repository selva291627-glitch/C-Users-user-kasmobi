
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../services/transaction_storage.dart';

class RiwayatPage extends StatefulWidget {
  final ValueListenable<int> tabAktif;

  const RiwayatPage({
    super.key,
    required this.tabAktif,
  });

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final TextEditingController searchController =
      TextEditingController();

  String filter = 'Semua';

  List<Map<String, dynamic>> transaksi = [];
  bool sedangMemuat = true;

  @override
  void initState() {
    super.initState();

    muatTransaksi();
    widget.tabAktif.addListener(cekTabAktif);
  }

  void cekTabAktif() {
    if (widget.tabAktif.value == 1) {
      muatTransaksi();
    }
  }

  Future<void> muatTransaksi() async {
    if (mounted) {
      setState(() {
        sedangMemuat = true;
      });
    }

    try {
      final data = await TransactionStorage.getTransactions();

      data.sort((a, b) {
        final tanggalA = DateTime.tryParse(
              a['tanggal']?.toString() ?? '',
            ) ??
            DateTime(2000);

        final tanggalB = DateTime.tryParse(
              b['tanggal']?.toString() ?? '',
            ) ??
            DateTime(2000);

        return tanggalB.compareTo(tanggalA);
      });

      if (!mounted) return;

      setState(() {
        transaksi = data;
        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat transaksi: $e'),
          backgroundColor: Colors.red,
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

  String namaBulan(int bulan) {
    const bulanList = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return bulanList[bulan - 1];
  }

  String formatTanggal(String? nilai) {
    final date = DateTime.tryParse(nilai ?? '');

    if (date == null) {
      return 'Tanggal tidak diketahui';
    }

    return '${date.day} ${namaBulan(date.month)} ${date.year}';
  }

  String formatJam(String? nilai) {
    final date = DateTime.tryParse(nilai ?? '');

    if (date == null) return '--:--';

    final jam = date.hour.toString().padLeft(2, '0');
    final menit = date.minute.toString().padLeft(2, '0');

    return '$jam.$menit';
  }

  List<Map<String, dynamic>> get transaksiTampil {
    return transaksi.where((item) {
      final cocokFilter =
          filter == 'Semua' || item['jenis'] == filter;

      final nama =
          (item['nama'] ?? '').toString().toLowerCase();

      final cocokCari = nama.contains(
        searchController.text.toLowerCase(),
      );

      return cocokFilter && cocokCari;
    }).toList();
  }

  double get totalPemasukan {
    double total = 0;

    for (final item in transaksi) {
      if (item['jenis'] == 'Pemasukan') {
        total += (item['nominal'] as num).toDouble();
      }
    }

    return total;
  }

  double get totalPengeluaran {
    double total = 0;

    for (final item in transaksi) {
      if (item['jenis'] == 'Pengeluaran') {
        total += (item['nominal'] as num).toDouble();
      }
    }

    return total;
  }

  @override
  void dispose() {
    widget.tabAktif.removeListener(cekTabAktif);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final daftarTanggal = transaksiTampil
        .map((item) =>
            formatTanggal(item['tanggal']?.toString()))
        .toSet()
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F8),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: muatTransaksi,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF008C98),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KasMobi',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF008C98),
                          ),
                        ),
                        Text(
                          'Pencatatan keuangan harian',
                          style: TextStyle(
                            fontSize: 9,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: muatTransaksi,
                    icon: const Icon(
                      Icons.refresh,
                      color: Color(0xFF24434A),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              const Text(
                'Riwayat transaksi',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173D43),
                ),
              ),

              const SizedBox(height: 3),

              const Text(
                'Lihat semua pemasukan dan pengeluaranmu.',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 15),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Total seluruh transaksi',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Color(0xFF008C98),
                          size: 19,
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pemasukan',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                rupiah(totalPemasukan),
                                style: const TextStyle(
                                  color: Color(0xFF009B79),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 35,
                          color: Colors.grey.shade200,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Pengeluaran',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                rupiah(totalPengeluaran),
                                style: const TextStyle(
                                  color: Color(0xFFE84F43),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 13),

              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.search,
                      size: 18,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          hintText: 'Cari nama transaksi',
                          hintStyle: TextStyle(fontSize: 10),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  'Semua',
                  'Pemasukan',
                  'Pengeluaran',
                ].map((item) {
                  final aktif = filter == item;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          filter = item;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 5),
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: aktif
                              ? const Color(0xFF008C98)
                              : Colors.white,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          item,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 9,
                            color: aktif
                                ? Colors.white
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 17),

              if (sedangMemuat)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (transaksiTampil.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(
                    child: Text(
                      'Transaksi tidak ditemukan',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ...daftarTanggal.map((tanggal) {
                  final dataTanggal =
                      transaksiTampil.where((item) {
                    return formatTanggal(
                          item['tanggal']?.toString(),
                        ) ==
                        tanggal;
                  }).toList();

                  return Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tanggal,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF24434A),
                              ),
                            ),
                          ),
                          Text(
                            '${dataTanggal.length} Transaksi',
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      ...dataTanggal.map((item) {
                        final pemasukan =
                            item['jenis'] == 'Pemasukan';

                        final nominal =
                            (item['nominal'] as num).toDouble();

                        return Container(
                          margin: const EdgeInsets.only(
                            bottom: 9,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: pemasukan
                                      ? const Color(0xFFE1F4ED)
                                      : const Color(0xFFFFEBE8),
                                  borderRadius:
                                      BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  pemasukan
                                      ? Icons.south_east
                                      : Icons.north_east,
                                  color: pemasukan
                                      ? const Color(0xFF009B79)
                                      : const Color(0xFFE84F43),
                                  size: 18,
                                ),
                              ),

                              const SizedBox(width: 9),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['nama']?.toString() ?? '-',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${item['kategori'] ?? '-'} • ${item['metode'] ?? '-'}',
                                      style: const TextStyle(
                                        fontSize: 8,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${pemasukan ? '+' : '-'} ${rupiah(nominal)}',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: pemasukan
                                          ? const Color(0xFF009B79)
                                          : const Color(0xFFE84F43),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    formatJam(
                                      item['tanggal']?.toString(),
                                    ),
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 10),
                    ],
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
