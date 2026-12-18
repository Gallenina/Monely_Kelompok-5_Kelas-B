import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/income_controller.dart';
import '../../controllers/expense_controller.dart';
import '../../widgets/app_colors.dart';
import '../../widgets/monely_text.dart';
import '../../models/income_model.dart';
import '../../models/expense_model.dart';
import '../../widgets/edit_transaction_dialog.dart';
import '../../widgets/success_dialog.dart';
import '../../widgets/delete_transaction_dialog.dart';
import '../../services/csv_export_service.dart';

class HistoryView extends StatefulWidget {
  final DateTime? initialMonth;

  const HistoryView({super.key, this.initialMonth});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  final IncomeController incomeController = Get.find<IncomeController>();

  final ExpenseController expenseController = Get.find<ExpenseController>();

  late DateTime selectedMonth;

  String selectedFilter = 'Semua';
  String selectedCategory = 'Semua Kategori';
  bool isExporting = false;

  // KATEGORI PEMASUKAN
  static const List<String> incomeCategories = [
    'Gaji',
    'Bonus',
    'Hadiah',
    'Beasiswa',
    'Penjualan',
    'Investasi',
    'Lainnya',
  ];

  // KATEGORI PENGELUARAN
  static const List<String> expenseCategories = [
    'Makanan & Minuman',
    'Transportasi',
    'Belanja',
    'Pendidikan',
    'Tagihan',
    'Kesehatan',
    'Hiburan',
    'Lainnya',
  ];

  // PILIHAN KATEGORI BERDASARKAN JENIS TRANSAKSI
  List<String> get categoryOptions {
    if (selectedFilter == 'Pemasukan') {
      return ['Semua Kategori', ...incomeCategories];
    }

    if (selectedFilter == 'Pengeluaran') {
      return ['Semua Kategori', ...expenseCategories];
    }

    return [
      'Semua Kategori',
      ...incomeCategories.where((category) => category != 'Lainnya'),
      ...expenseCategories.where((category) => category != 'Lainnya'),
      'Lainnya',
    ];
  }

  static const List<String> monthNames = [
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

  final List<String> filters = ['Semua', 'Pemasukan', 'Pengeluaran'];

  @override
  void initState() {
    super.initState();
    selectedMonth = widget.initialMonth ?? DateTime.now();
  }

  // FORMAT RUPIAH
  String formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  // FORMAT TANGGAL
  String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // MEMILIH BULAN DAN TAHUN
  Future<void> pickMonthYear() async {
    int tempMonth = selectedMonth.month;
    int tempYear = selectedMonth.year;

    final currentYear = DateTime.now().year;

    final result = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.snow,
              scrollable: true,
              title: const MonelyText(
                text: 'Pilih Periode',
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const MonelyText(
                      text: 'Tahun',
                      fontWeight: FontWeight.bold,
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(21, (index) {
                        final year = currentYear - 10 + index;

                        return ChoiceChip(
                          label: MonelyText(
                            text: '$year',
                            fontSize: 13,
                            color: tempYear == year
                                ? AppColors.snow
                                : AppColors.deepPine,
                          ),
                          selected: tempYear == year,
                          selectedColor: AppColors.forestMoss,
                          onSelected: (_) {
                            setDialogState(() {
                              tempYear = year;
                            });
                          },
                        );
                      }),
                    ),

                    const SizedBox(height: 20),

                    const MonelyText(
                      text: 'Bulan',
                      fontWeight: FontWeight.bold,
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(12, (index) {
                        final month = index + 1;

                        return ChoiceChip(
                          label: MonelyText(
                            text: monthNames[index],
                            fontSize: 13,
                            color: tempMonth == month
                                ? AppColors.snow
                                : AppColors.deepPine,
                          ),
                          selected: tempMonth == month,
                          selectedColor: AppColors.forestMoss,
                          onSelected: (_) {
                            setDialogState(() {
                              tempMonth = month;
                            });
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const MonelyText(
                    text: 'Batal',
                    fontSize: 14,
                    color: AppColors.forestMoss,
                  ),
                ),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, DateTime(tempYear, tempMonth));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.forestMoss,
                    foregroundColor: AppColors.snow,
                  ),
                  child: const MonelyText(
                    text: 'Terapkan',
                    fontSize: 14,
                    color: AppColors.snow,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && mounted) {
      setState(() {
        selectedMonth = result;
      });
    }
  }

  // EDIT TRANSAKSI
  Future<void> editTransaction(_HistoryTransaction transaction) async {
    if (transaction.id == null) {
      Get.snackbar('Gagal', 'ID transaksi tidak ditemukan.');
      return;
    }

    final result = await showDialog<EditTransactionResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return EditTransactionDialog(
          isIncome: transaction.isIncome,
          amount: transaction.amount,
          category: transaction.category,
          date: transaction.date,
          note: transaction.note,
        );
      },
    );

    if (result == null || !mounted) return;

    bool success;

    if (transaction.isIncome) {
      // UPDATE PEMASUKAN
      final income = IncomeModel(
        id: transaction.id,
        userId: transaction.userId,
        amount: result.amount,
        category: result.category,
        date: result.date,
        note: result.note,
      );

      success = await incomeController.editIncome(income);
    } else {
      // UPDATE PENGELUARAN
      final expense = ExpenseModel(
        id: transaction.id,
        userId: transaction.userId,
        amount: result.amount,
        category: result.category,
        date: result.date,
        note: result.note,
      );

      success = await expenseController.editExpense(expense);
    }

    if (success && mounted) {
      await SuccessDialog.show(
        context,
        message: transaction.isIncome
            ? 'Pemasukan berhasil diperbarui.'
            : 'Pengeluaran berhasil diperbarui.',
      );
    }
  }

  // HAPUS TRANSAKSI
  Future<void> deleteTransaction(_HistoryTransaction transaction) async {
    final id = transaction.id;

    final currentUserId = transaction.isIncome
        ? incomeController.currentUserId
        : expenseController.currentUserId;

    if (id == null ||
        currentUserId == null ||
        transaction.userId != currentUserId) {
      Get.snackbar('Gagal', 'Akses transaksi tidak valid.');
      return;
    }

    // MENAMPILKAN KONFIRMASI HAPUS
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return DeleteTransactionDialog(
          type: transaction.isIncome ? 'Pemasukan' : 'Pengeluaran',
          category: transaction.category,
          amount: formatRupiah(transaction.amount),
          date: formatDate(transaction.date),
        );
      },
    );

    // BATAL MENGHAPUS
    if (confirmed != true || !mounted) return;

    // MEMASTIKAN PENGGUNA TIDAK BERGANTI
    final activeUserId = transaction.isIncome
        ? incomeController.currentUserId
        : expenseController.currentUserId;

    if (activeUserId != transaction.userId) {
      Get.snackbar('Gagal', 'Akses transaksi tidak valid.');
      return;
    }

    // PROSES PENGHAPUSAN
    bool success;

    if (transaction.isIncome) {
      success = await incomeController.removeIncome(id);
    } else {
      success = await expenseController.removeExpense(id);
    }

    // POP-UP BERHASIL
    if (success && mounted) {
      await SuccessDialog.show(
        context,
        message: transaction.isIncome
            ? 'Pemasukan berhasil dihapus.'
            : 'Pengeluaran berhasil dihapus.',
      );
    }
  }

  // EXPORT CSV
  Future<void> exportCsv(List<_HistoryTransaction> transactions) async {
    if (isExporting) return;

    if (transactions.isEmpty) {
      Get.snackbar('Informasi', 'Tidak ada transaksi untuk diekspor.');
      return;
    }

    setState(() {
      isExporting = true;
    });

    try {
      // NAMA FILE BERDASARKAN FILTER
      final month = monthNames[selectedMonth.month - 1];

      final fileName = 'Monely_${month}_${selectedMonth.year}_$selectedFilter';

      // HEADER CSV
      final List<List<Object?>> rows = [
        ['Tanggal', 'Jenis', 'Kategori', 'Nominal', 'Catatan'],
      ];

      // DATA TRANSAKSI
      for (final transaction in transactions) {
        rows.add([
          formatDate(transaction.date),
          transaction.isIncome ? 'Pemasukan' : 'Pengeluaran',
          transaction.category,
          transaction.amount,
          transaction.note,
        ]);
      }

      // PROSES EXPORT
      final success = await CsvExportService.exportTransactions(
        fileName: fileName,
        rows: rows,
      );

      if (success && mounted) {
        await SuccessDialog.show(
          context,
          message: 'File CSV berhasil diekspor.',
        );
      }
    } catch (e) {
      Get.snackbar('Gagal', 'File CSV gagal diekspor: $e');
    } finally {
      if (mounted) {
        setState(() {
          isExporting = false;
        });
      }
    }
  }

  // REFRESH DATA TRANSAKSI
  Future<void> refreshTransactions() async {
    await Future.wait([
      incomeController.fetchIncomes(),
      expenseController.fetchExpenses(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.snow,

      appBar: AppBar(
        backgroundColor: AppColors.snow,
        foregroundColor: AppColors.deepPine,
        elevation: 0,
        centerTitle: true,
        title: const MonelyText(
          text: 'Riwayat Transaksi',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),

      body: Obx(() {
        // PEMASUKAN BERDASARKAN PERIODE
        final monthlyIncomes = incomeController.incomes.where((income) {
          return income.date.year == selectedMonth.year &&
              income.date.month == selectedMonth.month;
        }).toList();

        // PENGELUARAN BERDASARKAN PERIODE
        final monthlyExpenses = expenseController.expenses.where((expense) {
          return expense.date.year == selectedMonth.year &&
              expense.date.month == selectedMonth.month;
        }).toList();

        // TOTAL PEMASUKAN BULANAN
        final totalIncome = monthlyIncomes.fold<int>(
          0,
          (total, income) => total + income.amount,
        );

        // TOTAL PENGELUARAN BULANAN
        final totalExpense = monthlyExpenses.fold<int>(
          0,
          (total, expense) => total + expense.amount,
        );

        // MENGGABUNGKAN PEMASUKAN DAN PENGELUARAN
        final List<_HistoryTransaction> transactions = [
          ...monthlyIncomes.map(
            (income) => _HistoryTransaction(
              id: income.id,
              userId: income.userId,
              amount: income.amount,
              category: income.category,
              date: income.date,
              note: income.note,
              isIncome: true,
            ),
          ),

          ...monthlyExpenses.map(
            (expense) => _HistoryTransaction(
              id: expense.id,
              userId: expense.userId,
              amount: expense.amount,
              category: expense.category,
              date: expense.date,
              note: expense.note,
              isIncome: false,
            ),
          ),
        ];

        // MENGURUTKAN TRANSAKSI TERBARU
        transactions.sort((a, b) => b.date.compareTo(a.date));

        // FILTER JENIS DAN KATEGORI TRANSAKSI
        final filteredTransactions = transactions.where((transaction) {
          final matchesType =
              selectedFilter == 'Semua' ||
              (selectedFilter == 'Pemasukan' && transaction.isIncome) ||
              (selectedFilter == 'Pengeluaran' && !transaction.isIncome);

          final matchesCategory =
              selectedCategory == 'Semua Kategori' ||
              transaction.category == selectedCategory;

          return matchesType && matchesCategory;
        }).toList();

        final isLoading =
            incomeController.isLoading.value ||
            expenseController.isLoading.value;

        return RefreshIndicator(
          color: AppColors.forestMoss,
          onRefresh: refreshTransactions,

          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PILIH PERIODE
                InkWell(
                  onTap: pickMonthYear,
                  borderRadius: BorderRadius.circular(14),

                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.linen,
                      borderRadius: BorderRadius.circular(14),
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: AppColors.forestMoss,
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: MonelyText(
                            text:
                                '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.forestMoss,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // RINGKASAN BULANAN
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        title: 'Total Pemasukan',
                        amount: totalIncome,
                        icon: Icons.arrow_downward,
                        backgroundColor: AppColors.forestMoss,
                        foregroundColor: AppColors.snow,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _summaryCard(
                        title: 'Total Pengeluaran',
                        amount: totalExpense,
                        icon: Icons.arrow_upward,
                        backgroundColor: AppColors.warmStone,
                        foregroundColor: AppColors.deepPine,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // FILTER TRANSAKSI
                const MonelyText(
                  text: 'Jenis Transaksi',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filters.map((filter) {
                    final isSelected = selectedFilter == filter;

                    return ChoiceChip(
                      label: MonelyText(
                        text: filter,
                        fontSize: 12,
                        color: isSelected ? AppColors.snow : AppColors.deepPine,
                        fontWeight: FontWeight.w600,
                      ),
                      selected: isSelected,
                      selectedColor: AppColors.forestMoss,
                      backgroundColor: AppColors.linen,
                      showCheckmark: false,
                      onSelected: (_) {
                        if (selectedFilter == filter) return;

                        setState(() {
                          selectedFilter = filter;
                          selectedCategory = 'Semua Kategori';
                        });
                      },
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                // FILTER KATEGORI
                const MonelyText(
                  text: 'Kategori',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),

                const SizedBox(height: 12),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.linen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCategory,
                      isExpanded: true,
                      dropdownColor: AppColors.snow,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.forestMoss,
                      ),
                      items: categoryOptions.map((category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: MonelyText(
                            text: category,
                            fontSize: 14,
                            color: AppColors.deepPine,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // DAFTAR TRANSAKSI
                Row(
                  children: [
                    const Expanded(
                      child: MonelyText(
                        text: 'Daftar Transaksi',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    MonelyText(
                      text: '${filteredTransactions.length} transaksi',
                      fontSize: 12,
                      color: AppColors.forestMoss,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.forestMoss,
                      ),
                    ),
                  )
                else if (filteredTransactions.isEmpty)
                  _emptyState()
                else
                  _transactionTable(filteredTransactions),

                const SizedBox(height: 25),

                // TOMBOL EXPORT CSV
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed:
                        isExporting || isLoading || filteredTransactions.isEmpty
                        ? null
                        : () => exportCsv(filteredTransactions),

                    icon: isExporting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.snow,
                            ),
                          )
                        : const Icon(Icons.download),

                    label: MonelyText(
                      text: isExporting ? 'Mengekspor...' : 'Export CSV',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.snow,
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepPine,
                      foregroundColor: AppColors.snow,
                      disabledBackgroundColor: AppColors.forestMoss.withValues(
                        alpha: 0.5,
                      ),
                      disabledForegroundColor: AppColors.snow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
    );
  }

  // WIDGET RINGKASAN TRANSAKSI
  Widget _summaryCard({
    required String title,
    required int amount,
    required IconData icon,
    required Color backgroundColor,
    required Color foregroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foregroundColor, size: 24),

          const SizedBox(height: 10),

          MonelyText(text: title, fontSize: 12, color: foregroundColor),

          const SizedBox(height: 8),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MonelyText(
              text: formatRupiah(amount),
              fontSize: 18,
              color: foregroundColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET TABEL TRANSAKSI
  Widget _transactionTable(List<_HistoryTransaction> transactions) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),

              child: DataTable(
                dividerThickness: 0,
                border: const TableBorder(
                  horizontalInside: BorderSide.none,
                  verticalInside: BorderSide.none,
                ),
                columnSpacing: 20,
                horizontalMargin: 16,

                headingRowColor: WidgetStatePropertyAll(
                  AppColors.linen.withValues(alpha: 0.5),
                ),

                columns: const [
                  DataColumn(
                    label: MonelyText(
                      text: 'Tanggal',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  DataColumn(
                    label: MonelyText(
                      text: 'Kategori',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  DataColumn(
                    numeric: true,
                    label: MonelyText(
                      text: 'Nominal',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  DataColumn(
                    label: MonelyText(
                      text: 'Aksi',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],

                rows: transactions.map((transaction) {
                  return DataRow(
                    cells: [
                      DataCell(
                        MonelyText(
                          text: formatDate(transaction.date),
                          fontSize: 12,
                        ),
                      ),

                      DataCell(
                        MonelyText(text: transaction.category, fontSize: 12),
                      ),

                      DataCell(
                        MonelyText(
                          text: transaction.isIncome
                              ? '+${formatRupiah(transaction.amount)}'
                              : '-${formatRupiah(transaction.amount)}',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: transaction.isIncome
                              ? AppColors.forestMoss
                              : AppColors.deepPine,
                        ),
                      ),

                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // TOMBOL EDIT
                            IconButton(
                              tooltip: 'Edit transaksi',
                              onPressed: () => editTransaction(transaction),
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: AppColors.forestMoss,
                              ),
                            ),

                            // TOMBOL HAPUS
                            IconButton(
                              tooltip: 'Hapus transaksi',
                              onPressed: () => deleteTransaction(transaction),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: AppColors.softRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }

  // TAMPILAN JIKA TRANSAKSI KOSONG
  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            color: AppColors.sageMist,
            size: 55,
          ),

          SizedBox(height: 16),

          MonelyText(
            text: 'Belum Ada Transaksi',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 8),

          MonelyText(
            text: 'Tidak ada transaksi pada periode dan jenis yang dipilih.',
            fontSize: 12,
            color: AppColors.forestMoss,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// STRUKTUR DATA GABUNGAN UNTUK RIWAYAT
class _HistoryTransaction {
  final String? id;
  final String userId;
  final int amount;
  final String category;
  final DateTime date;
  final String note;
  final bool isIncome;

  const _HistoryTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
    required this.isIncome,
  });
}
