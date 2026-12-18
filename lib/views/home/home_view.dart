import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../controllers/income_controller.dart';

import '../transactions/add_income_view.dart';
import '../../controllers/auth_controller.dart';
import '../transactions/add_expense_view.dart';
import '../../controllers/expense_controller.dart';
import '../../widgets/app_colors.dart';
import '../../widgets/monely_text.dart';
import '../profile/profile_view.dart';
import '../transactions/history_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final IncomeController incomeController;
  late final ExpenseController expenseController;

  DateTime selectedMonth = DateTime.now();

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

  Future<void> _pickMonthYear() async {
    int tempMonth = selectedMonth.month;
    int tempYear = selectedMonth.year;

    final currentYear = DateTime.now().year;

    final result = await showDialog<DateTime>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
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
                      fontSize: 14,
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
                            fontSize: 14,
                            color: tempYear == year
                                ? Colors.white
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
                      fontSize: 14,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(12, (index) {
                        return ChoiceChip(
                          label: MonelyText(
                            text: monthNames[index],
                            fontSize: 14,
                            color: tempMonth == index + 1
                                ? Colors.white
                                : AppColors.deepPine,
                          ),
                          selected: tempMonth == index + 1,
                          selectedColor: AppColors.forestMoss,
                          onSelected: (_) {
                            setDialogState(() {
                              tempMonth = index + 1;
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
                    foregroundColor: Colors.white,
                  ),
                  child: const MonelyText(
                    text: 'Terapkan',
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedMonth = result;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    incomeController = Get.find<IncomeController>();
    expenseController = Get.find<ExpenseController>();

    incomeController.fetchIncomes();
    expenseController.fetchExpenses();
  }

  String formatRupiah(int amount) {
    final formatted = amount.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  //FORMAT ANGKA GRAFIK
  String formatChartAmount(double value) {
    String compact(double number) {
      return number
          .toStringAsFixed(1)
          .replaceFirst(RegExp(r'\.0$'), '')
          .replaceAll('.', ',');
    }

    if (value >= 1000000000) {
      return '${compact(value / 1000000000)} M';
    }

    if (value >= 1000000) {
      return '${compact(value / 1000000)} jt';
    }

    if (value >= 1000) {
      return '${compact(value / 1000)} rb';
    }

    return value.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.snow,
      body: SafeArea(
        child: Obx(() {
          final currentUser = authController.user.value;
          final email = currentUser?.email ?? '';

          final userName =
              currentUser?.displayName ??
              (email.isNotEmpty ? email.split('@').first : 'Pengguna');

          final totalIncome = incomeController.incomes.fold<int>(
            0,
            (total, income) => total + income.amount,
          );
          final int totalExpenses = expenseController.totalExpenses;
          final int totalBalance = totalIncome - totalExpenses;
          final int todayExpenses = expenseController.todayExpenses;

          final monthlyIncomes = incomeController.incomes.where((income) {
            return income.date.year == selectedMonth.year &&
                income.date.month == selectedMonth.month;
          }).toList();

          final Map<int, double> dailyIncome = {};

          for (final income in monthlyIncomes) {
            final day = income.date.day;

            dailyIncome[day] = (dailyIncome[day] ?? 0) + income.amount;
          }

          final monthlyExpenses = expenseController.expenses.where((expense) {
            return expense.date.year == selectedMonth.year &&
                expense.date.month == selectedMonth.month;
          }).toList();

          final Map<int, double> dailyExpense = {};

          for (final expense in monthlyExpenses) {
            final day = expense.date.day;

            dailyExpense[day] = (dailyExpense[day] ?? 0) + expense.amount;
          }

          final largestDailyIncome = dailyIncome.values.isEmpty
              ? 0.0
              : dailyIncome.values.reduce((a, b) => a > b ? a : b);

          final largestDailyExpense = dailyExpense.values.isEmpty
              ? 0.0
              : dailyExpense.values.reduce((a, b) => a > b ? a : b);

          final largestDailyAmount = largestDailyIncome > largestDailyExpense
              ? largestDailyIncome
              : largestDailyExpense;

          final chartMaxY = largestDailyAmount <= 0
              ? 100.0
              : largestDailyAmount * 1.2;

          final chartInterval = chartMaxY / 4;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER DAN NAMA PENGGUNA
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Get.to(() => const ProfileView());
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const MonelyText(
                              text: 'Halo,',
                              color: AppColors.forestMoss,
                              fontSize: 15,
                            ),
                            const SizedBox(height: 4),
                            MonelyText(
                              text: '$userName 👋',
                              color: AppColors.deepPine,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            const MonelyText(
                              text: 'Bagaimana keuanganmu hari ini?',
                              color: AppColors.forestMoss,
                              fontSize: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Get.to(() => const ProfileView());
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppColors.linen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: AppColors.deepPine,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // RINGKASAN KEUANGAN
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.deepPine,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const MonelyText(
                        text: 'TOTAL SALDO',
                        color: AppColors.linen,
                        fontSize: 12,
                        letterSpacing: 1.2,
                      ),
                      const SizedBox(height: 10),
                      MonelyText(
                        text: formatRupiah(totalBalance),
                        color: AppColors.snow,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                      const SizedBox(height: 22),
                      const Divider(color: AppColors.forestMoss),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _summaryItem(
                              icon: Icons.arrow_downward,
                              title: 'Pemasukan',
                              amount: formatRupiah(totalIncome),
                              iconColor: AppColors.sageMist,
                            ),
                          ),
                          Expanded(
                            child: _summaryItem(
                              icon: Icons.arrow_upward,
                              title: 'Pengeluaran',
                              amount: formatRupiah(totalExpenses),
                              iconColor: AppColors.warmStone,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // PENGELUARAN HARI INI
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.linen,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.snow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: AppColors.forestMoss,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const MonelyText(
                              text: 'Pengeluaran Hari Ini',
                              color: AppColors.forestMoss,
                              fontSize: 13,
                            ),
                            const SizedBox(height: 5),
                            MonelyText(
                              text: formatRupiah(todayExpenses),
                              color: AppColors.deepPine,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // DIAGRAM KEUANGAN
                const MonelyText(
                  text: 'Statistik Keuangan',
                  color: AppColors.deepPine,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 5),
                const MonelyText(
                  text: 'Ringkasan pemasukan dan pengeluaran bulanan',
                  color: AppColors.forestMoss,
                  fontSize: 12,
                ),
                const SizedBox(height: 14),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // PILIH BULAN
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MonelyText(
                            text:
                                '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
                            color: AppColors.deepPine,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                          IconButton(
                            onPressed: _pickMonthYear,
                            icon: const Icon(
                              Icons.calendar_month,
                              color: AppColors.forestMoss,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // KETERANGAN GRAFIK
                      Row(
                        children: [
                          _legendItem(AppColors.forestMoss, 'Pemasukan'),
                          const SizedBox(width: 20),
                          _legendItem(AppColors.warmStone, 'Pengeluaran'),
                        ],
                      ),

                      const SizedBox(height: 20),

                      
                      // GRAFIK BATANG
                      SizedBox(
                        height: 230,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: 31 * 32.0,
                            height: 230,
                            child: BarChart(
                              BarChartData(
                                maxY: chartMaxY,
                                minY: 0,
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: chartInterval,
                                  getDrawingHorizontalLine: (value) {
                                    return FlLine(
                                      color: AppColors.linen,
                                      strokeWidth: 1,
                                    );
                                  },
                                ),
                                borderData: FlBorderData(show: false),
                                alignment: BarChartAlignment.spaceAround,
                                groupsSpace: 12,
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 48,
                                      interval: chartInterval,
                                      getTitlesWidget: (value, meta) {
                                        return MonelyText(
                                          text: formatChartAmount(value),
                                          color: AppColors.forestMoss,
                                          fontSize: 10,
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 28,
                                      interval: 5,
                                      getTitlesWidget: (value, meta) {
                                        return MonelyText(
                                          text: value.toInt().toString(),
                                          color: AppColors.forestMoss,
                                          fontSize: 10,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: List.generate(31, (index) {
                                  final day = index + 1;
                                  final income = dailyIncome[day] ?? 0.0;
                                  final expense = dailyExpense[day] ?? 0.0;

                                  return BarChartGroupData(
                                    x: day,
                                    barsSpace: 3,
                                    barRods: [
                                      BarChartRodData(
                                        toY: income,
                                        color: AppColors.forestMoss,
                                        width: 5,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      BarChartRodData(
                                        toY: expense,
                                        color: AppColors.warmStone,
                                        width: 5,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TOMBOL RIWAYAT
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Get.to(
                              () => HistoryView(initialMonth: selectedMonth),
                            );
                          },
                          icon: const Icon(Icons.history),
                          label: const MonelyText(
                            text: 'Lihat Riwayat Transaksi',
                            fontSize: 14,
                            color: Colors.white,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.forestMoss,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // TOMBOL TAMBAH TRANSAKSI
                const MonelyText(
                  text: 'Catat Transaksi',
                  color: AppColors.deepPine,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _transactionButton(
                        title: 'Pemasukan',
                        subtitle: 'Tambah pemasukan',
                        icon: Icons.add_circle_outline,
                        color: AppColors.forestMoss,
                        onTap: () {
                          Get.to(() => const AddIncomeView());
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _transactionButton(
                        title: 'Pengeluaran',
                        subtitle: 'Tambah pengeluaran',
                        icon: Icons.remove_circle_outline,
                        color: AppColors.warmStone,
                        onTap: () {
                          Get.to(() => const AddExpenseView());
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  // WIDGET RINGKASAN
  static Widget _summaryItem({
    required IconData icon,
    required String title,
    required String amount,
    required Color iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 19),
            const SizedBox(width: 6),
            Flexible(
              child: MonelyText(
                text: title,
                color: AppColors.linen,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        MonelyText(
          text: amount,
          color: AppColors.snow,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }

  // WIDGET KETERANGAN DIAGRAM
  static Widget _legendItem(Color color, String title) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        MonelyText(text: title, color: AppColors.deepPine, fontSize: 12),
      ],
    );
  }

  // WIDGET TOMBOL TRANSAKSI
  static Widget _transactionButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 15),
            MonelyText(
              text: title,
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            const SizedBox(height: 5),
            MonelyText(text: subtitle, color: Colors.white, fontSize: 10),
          ],
        ),
      ),
    );
  }
}
