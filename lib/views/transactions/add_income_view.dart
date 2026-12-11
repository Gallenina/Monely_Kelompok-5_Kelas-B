
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/income_controller.dart';

class AddIncomeView extends StatefulWidget {
  const AddIncomeView({super.key});

  @override
  State<AddIncomeView> createState() => _AddIncomeViewState();
}

class _AddIncomeViewState extends State<AddIncomeView> {
  static const Color deepPine = Color(0xFF122B2A);
  static const Color forestMoss = Color(0xFF34645D);
  static const Color linen = Color(0xFFE8E1D5);
  static const Color snow = Color(0xFFF7F6EF);

  final nominalController = TextEditingController();
  final noteController = TextEditingController();
  final IncomeController incomeController =
    Get.find<IncomeController>();

  String? selectedCategory;
  DateTime selectedDate = DateTime.now();

  final List<String> categories = [
    'Gaji',
    'Bonus',
    'Hadiah',
    'Beasiswa',
    'Penjualan',
    'Investasi',
    'Lainnya',
  ];

      Future<void> saveIncome() async {
      final amount = int.tryParse(nominalController.text.trim());

      if (amount == null || amount <= 0) {
        Get.snackbar('Perhatian', 'Masukkan nominal yang valid.');
        return;
      }

      if (selectedCategory == null) {
        Get.snackbar('Perhatian', 'Silakan pilih kategori pemasukan.');
        return;
      }

      final success = await incomeController.addIncome(
        amount: amount,
        category: selectedCategory!,
        date: selectedDate,
        note: noteController.text.trim(),
      );

      if (success && mounted) {
        Get.back();
      }
    }

  @override
  void dispose() {
    nominalController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: deepPine,
              onPrimary: snow,
              surface: snow,
              onSurface: deepPine,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: snow,
      appBar: AppBar(
        backgroundColor: snow,
        foregroundColor: deepPine,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Tambah Pemasukan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Jumlah Pemasukan',
              style: TextStyle(
                color: deepPine,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: linen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Text(
                    'Rp',
                    style: TextStyle(
                      color: forestMoss,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: '0',
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(
                        color: deepPine,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Kategori',
              style: TextStyle(
                color: deepPine,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: InputDecoration(
                hintText: 'Pilih kategori pemasukan',
                filled: true,
                fillColor: linen.withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value;
                });
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'Tanggal',
              style: TextStyle(
                color: deepPine,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            InkWell(
              onTap: pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: linen.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: forestMoss,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      style: const TextStyle(
                        color: deepPine,
                        fontSize: 14,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.edit_calendar_outlined,
                      color: forestMoss,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Catatan (Opsional)',
              style: TextStyle(
                color: deepPine,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Contoh: Gaji bulanan',
                filled: true,
                fillColor: linen.withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: incomeController.isLoading.value
                ? null
                : saveIncome,
                style: ElevatedButton.styleFrom(
                  backgroundColor: deepPine,
                  foregroundColor: snow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Simpan Pemasukan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
