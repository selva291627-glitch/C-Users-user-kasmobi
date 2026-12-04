
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TransactionStorage {
  static const String _storageKey = 'kas_mobi_transactions';

  // Pemberitahuan jika data transaksi berubah
  static final ValueNotifier<int> transactionsChanged =
      ValueNotifier<int>(0);

  static Future<List<Map<String, dynamic>>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_storageKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    final List decodedData = jsonDecode(data);

    return decodedData.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();
  }

  static Future<void> addTransaction({
    required String nama,
    required String kategori,
    required double nominal,
    required String jenis,
    required String metode,
    String catatan = '',
    DateTime? tanggal,
  }) async {
    final transactions = await getTransactions();

    final newTransaction = {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'nama': nama,
      'kategori': kategori,
      'nominal': nominal,
      'jenis': jenis,
      'metode': metode,
      'catatan': catatan,
      'tanggal': (tanggal ?? DateTime.now()).toIso8601String(),
    };

    transactions.add(newTransaction);

    await updateTransactions(transactions);
  }

  static Future<void> updateTransactions(
    List<Map<String, dynamic>> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _storageKey,
      jsonEncode(transactions),
    );

    // Beritahu halaman lain bahwa transaksi berubah
    transactionsChanged.value++;
  }

  static Future<void> deleteTransaction(String id) async {
    final transactions = await getTransactions();

    transactions.removeWhere((item) => item['id'] == id);

    await updateTransactions(transactions);
  }

  static Future<double> getTotalPemasukan() async {
    final transactions = await getTransactions();

    double total = 0;

    for (final item in transactions) {
      if (item['jenis'] == 'Pemasukan') {
        total += (item['nominal'] as num).toDouble();
      }
    }

    return total;
  }

  static Future<double> getTotalPengeluaran() async {
    final transactions = await getTransactions();

    double total = 0;

    for (final item in transactions) {
      if (item['jenis'] == 'Pengeluaran') {
        total += (item['nominal'] as num).toDouble();
      }
    }

    return total;
  }

  static Future<double> getSaldo() async {
    final pemasukan = await getTotalPemasukan();
    final pengeluaran = await getTotalPengeluaran();

    return pemasukan - pengeluaran;
  }
}
