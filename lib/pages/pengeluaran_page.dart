
import 'package:flutter/material.dart';
import 'pemasukan_page.dart';
import '../services/transaction_storage.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});

  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  final Color primary = const Color(0xFF008A98);
  final Color darkText = const Color(0xFF164D53);

  final TextEditingController nominalController =
      TextEditingController();

  final TextEditingController namaController =
      TextEditingController();

  final TextEditingController catatanController =
      TextEditingController();

  DateTime tanggal = DateTime.now();

  String kategori = 'Makanan';
  String metode = 'Transfer';

  bool sedangMenyimpan = false;

  @override
  void dispose() {
    nominalController.dispose();
    namaController.dispose();
    catatanController.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final DateTime? hasil = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (hasil != null) {
      setState(() {
        tanggal = hasil;
      });
    }
  }

  String formatTanggal(DateTime date) {
    return '${date.day} ${_namaBulan(date.month)} ${date.year}';
  }

  String _namaBulan(int bulan) {
    const namaBulan = [
      'Januari', 'Februari', 'Maret', 'April',
      'Mei', 'Juni', 'Juli', 'Agustus',
      'September', 'Oktober', 'November', 'Desember'
    ];
    return namaBulan[bulan - 1];
  }

  Future<void> simpanTransaksi() async {
    if (namaController.text.trim().isEmpty ||
        nominalController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama pengeluaran dan nominal harus diisi'),
        ),
      );
      return;
    }

    final String nominalText = nominalController.text
        .replaceAll('.', '')
        .replaceAll(',', '')
        .replaceAll(' ', '');

    final double? nominal = double.tryParse(nominalText);

    if (nominal == null || nominal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nominal yang valid'),
        ),
      );
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      await TransactionStorage.addTransaction(
        nama: namaController.text.trim(),
        kategori: kategori,
        nominal: nominal,
        jenis: 'Pengeluaran',
        metode: metode,
        catatan: catatanController.text.trim(),
        tanggal: tanggal,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengeluaran berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pengeluaran: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  Widget judul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: darkText,
        ),
      ),
    );
  }

  Widget input({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget dropdown({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          iconSize: 18,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF164D53),
          ),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios, size: 17),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    color: primary,
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'KasMobi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primary,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),

              const SizedBox(height: 15),

              Text(
                'Catat pengeluaran',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),

              const Text(
                'Catat uang yang kamu keluarkan.',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const PemasukanPage(),
                          ),
                        );
                      },
                      child: const Text('↘ Pemasukan'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFE8E4),
                        foregroundColor: const Color(0xFFE87565),
                        elevation: 0,
                      ),
                      child: const Text('↗ Pengeluaran'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEE9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nominal pengeluaran',
                      style: TextStyle(
                        color: Color(0xFFE87565),
                        fontSize: 10,
                      ),
                    ),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixText: 'Rp ',
                        hintText: '125.000',
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          fontSize: 21,
                          color: Colors.grey,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE87565),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              judul('Nama pengeluaran'),
              input(
                controller: namaController,
                hint: 'Contoh: Belanja kebutuhan harian',
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        judul('Tanggal'),
                        InkWell(
                          onTap: pilihTanggal,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    formatTanggal(tanggal),
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                                const Icon(
                                  Icons.calendar_month,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        judul('Kategori'),
                        dropdown(
                          value: kategori,
                          items: [
                            'Makanan',
                            'Transportasi',
                            'Belanja',
                            'Tagihan',
                            'Pendidikan',
                            'Kesehatan',
                            'Hiburan',
                            'Lainnya',
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                kategori = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              judul('Metode pembayaran'),
              dropdown(
                value: metode,
                items: [
                  'Tunai',
                  'Transfer',
                  'E-Wallet',
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      metode = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 14),

              judul('Catatan (Opsional)'),
              TextField(
                controller: catatanController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Tambahkan keterangan...',
                  hintStyle: const TextStyle(fontSize: 10),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: sedangMenyimpan
                      ? null
                      : simpanTransaksi,
                  icon: const Icon(Icons.check, size: 17),
                  label: Text(
                    sedangMenyimpan
                        ? 'Menyimpan...'
                        : 'Simpan pengeluaran',
                    style: const TextStyle(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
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
