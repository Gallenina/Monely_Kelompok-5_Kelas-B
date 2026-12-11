
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../controllers/income_controller.dart';

import '../transactions/add_income_view.dart';
import '../../controllers/auth_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final IncomeController incomeController;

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
              title: const Text('Pilih Periode'),
              content: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tahun',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(21, (index) {
                        final year = currentYear - 10 + index;

                        return ChoiceChip(
                          label: Text('$year'),
                          selected: tempYear == year,
                          selectedColor: forestMoss,
                          labelStyle: TextStyle(
                            color: tempYear == year
                                ? Colors.white
                                : deepPine,
                          ),
                          onSelected: (_) {
                            setDialogState(() {
                              tempYear = year;
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Bulan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(12, (index) {
                        return ChoiceChip(
                          label: Text(monthNames[index]),
                          selected: tempMonth == index + 1,
                          selectedColor: forestMoss,
                          labelStyle: TextStyle(
                            color: tempMonth == index + 1
                                ? Colors.white
                                : deepPine,
                          ),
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
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(
                      context,
                      DateTime(tempYear, tempMonth),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: forestMoss,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Terapkan'),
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
    incomeController.fetchIncomes();
  }

  static const Color deepPine = Color(0xFF122B2A);
  static const Color forestMoss = Color(0xFF34645D);
  static const Color sageMist = Color(0xFFAABBA0);
  static const Color warmStone = Color(0xFFB9A88D);
  static const Color linen = Color(0xFFE8E1D5);
  static const Color snow = Color(0xFFF7F6EF);

  String formatRupiah(int amount) {
  final formatted = amount.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp$formatted';
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: snow,
      body: SafeArea(
        child: Obx(() {
          final currentUser = authController.user.value;
          final email = currentUser?.email ?? '';

          final userName = currentUser?.displayName ??
              (email.isNotEmpty ? email.split('@').first : 'Pengguna');

         final totalIncome = incomeController.incomes.fold<int>(
              0,
              (total, income) => total + income.amount,
            );
          final int totalExpenses = 0;
          final int totalBalance = totalIncome - totalExpenses;

          final monthlyIncomes = incomeController.incomes.where((income) {
          return income.date.year == selectedMonth.year &&
              income.date.month == selectedMonth.month;
        }).toList();

          final Map<int, double> dailyIncome = {};

          for (final income in monthlyIncomes) {
            final day = income.date.day;

            dailyIncome[day] = (dailyIncome[day] ?? 0) + income.amount;
          }

          final largestDailyIncome = dailyIncome.values.isEmpty
              ? 0.0
              : dailyIncome.values.reduce((a, b) => a > b ? a : b);

          final chartMaxY = largestDailyIncome <= 0
              ? 100.0
              : largestDailyIncome * 1.2;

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
                          Get.to(() => const AddIncomeView());
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Halo,',
                              style: TextStyle(
                                color: forestMoss,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$userName 👋',
                              style: const TextStyle(
                                color: deepPine,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Bagaimana keuanganmu hari ini?',
                              style: TextStyle(
                                color: forestMoss,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Get.snackbar(
                          'Profil',
                          'Halaman profil akan kita buat berikutnya.',
                        );
                      },
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: linen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_outline,
                          color: deepPine,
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
                    color: deepPine,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOTAL SALDO',
                        style: TextStyle(
                          color: linen,
                          fontSize: 12,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        formatRupiah(totalBalance),
                        style: const TextStyle(
                          color: snow,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Divider(color: forestMoss),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _summaryItem(
                              icon: Icons.arrow_downward,
                              title: 'Pemasukan',
                              amount: formatRupiah(totalIncome),
                              iconColor: sageMist,
                            ),
                          ),
                          Expanded(
                            child: _summaryItem(
                              icon: Icons.arrow_upward,
                              title: 'Pengeluaran',
                              amount: formatRupiah(totalExpenses),
                              iconColor: warmStone,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // DIAGRAM KEUANGAN
                const Text(
                  'Statistik Keuangan',
                  style: TextStyle(
                    color: deepPine,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Ringkasan pemasukan dan pengeluaran bulanan',
                  style: TextStyle(
                    color: forestMoss,
                    fontSize: 12,
                  ),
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
                        Text(
                          '${monthNames[selectedMonth.month - 1]} ${selectedMonth.year}',
                          style: const TextStyle(
                            color: deepPine,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: _pickMonthYear,
                          icon: const Icon(
                            Icons.calendar_month,
                            color: forestMoss,
                          ),
                        ),
                      ],
                    ),

                      const SizedBox(height: 22),

                      // KETERANGAN GRAFIK
                      Row(
                        children: [
                          _legendItem(sageMist, 'Pemasukan'),
                          const SizedBox(width: 20),
                          _legendItem(warmStone, 'Pengeluaran'),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // GRAFIK BATANG
                      SizedBox(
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
                                  color: linen,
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
                                  reservedSize: 35,
                                  interval: chartInterval,
                                  getTitlesWidget: (value, meta) {
                                    return Text(
                                      value.toInt().toString(),
                                      style: const TextStyle(
                                        color: forestMoss,
                                        fontSize: 10,
                                      ),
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
                                    return Text(
                                      value.toInt().toString(),
                                      style: const TextStyle(
                                        color: forestMoss,
                                        fontSize: 10,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                           barGroups: List.generate(31, (index) {
                            final day = index + 1;
                            final income = dailyIncome[day] ?? 0.0;

                            return BarChartGroupData(
                              x: day,
                              barsSpace: 3,
                              barRods: [
                                BarChartRodData(
                                  toY: income,
                                  color: forestMoss,
                                  width: 5,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                BarChartRodData(
                                  toY: 0,
                                  color: warmStone,
                                  width: 5,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ],
                            );
                          }),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TOMBOL RIWAYAT
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Get.snackbar(
                              'Riwayat Transaksi',
                              'Halaman riwayat akan kita buat berikutnya.',
                            );
                          },
                          icon: const Icon(Icons.history),
                          label: const Text('Lihat Riwayat Transaksi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: forestMoss,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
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
                const Text(
                  'Catat Transaksi',
                  style: TextStyle(
                    color: deepPine,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _transactionButton(
                        title: 'Pemasukan',
                        subtitle: 'Tambah pemasukan',
                        icon: Icons.add_circle_outline,
                        color: forestMoss,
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
                        color: warmStone,
                        onTap: () {
                          Get.snackbar(
                            'Pengeluaran',
                            'Halaman tambah pengeluaran akan kita buat berikutnya.',
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // LOGOUT
                Center(
                  child: TextButton.icon(
                    onPressed: authController.logout,
                    icon: const Icon(Icons.logout, size: 18),
                    label: const Text('Keluar dari akun'),
                    style: TextButton.styleFrom(
                      foregroundColor: forestMoss,
                    ),
                  ),
                ),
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
              child: Text(
                title,
                style: const TextStyle(
                  color: linen,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          amount,
          style: const TextStyle(
            color: snow,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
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
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: const TextStyle(
            color: deepPine,
            fontSize: 12,
          ),
        ),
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
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
