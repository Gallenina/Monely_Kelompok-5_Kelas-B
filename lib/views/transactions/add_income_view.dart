import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/income_controller.dart';
import '../../widgets/app_colors.dart';
import '../../widgets/monely_text.dart';
import '../../widgets/success_dialog.dart';

class AddIncomeView extends StatefulWidget {
  const AddIncomeView({super.key});

  @override
  State<AddIncomeView> createState() => _AddIncomeViewState();
}

class _AddIncomeViewState extends State<AddIncomeView> {
  final nominalController = TextEditingController();
  final noteController = TextEditingController();
  final IncomeController incomeController = Get.find<IncomeController>();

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
      await SuccessDialog.show(
        context,
        message: 'Pemasukan berhasil disimpan.',
      );

      if (mounted) {
        Get.back();
      }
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
              primary: AppColors.deepPine,
              onPrimary: AppColors.snow,
              surface: AppColors.snow,
              onSurface: AppColors.deepPine,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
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
          text: 'Tambah Pemasukan',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MonelyText(
              text: 'Jumlah Pemasukan',
              color: AppColors.deepPine,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.linen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const MonelyText(
                    text: 'Rp',
                    color: AppColors.forestMoss,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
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
                        color: AppColors.deepPine,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const MonelyText(
              text: 'Kategori',
              color: AppColors.deepPine,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: InputDecoration(
                hintText: 'Pilih kategori pemasukan',
                filled: true,
                fillColor: AppColors.linen.withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              items: categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: MonelyText(text: category, fontSize: 14),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategory = value;
                });
              },
            ),

            const SizedBox(height: 25),

            const MonelyText(
              text: 'Tanggal',
              color: AppColors.deepPine,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),

            const SizedBox(height: 10),

            InkWell(
              onTap: pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.linen.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: AppColors.forestMoss,
                    ),

                    const SizedBox(width: 12),

                    MonelyText(
                      text:
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                      color: AppColors.deepPine,
                      fontSize: 14,
                    ),

                    const Spacer(),

                    const Icon(
                      Icons.edit_calendar_outlined,
                      color: AppColors.forestMoss,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const MonelyText(
              text: 'Catatan (Opsional)',
              color: AppColors.deepPine,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),

            const SizedBox(height: 10),

            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Contoh: Gaji bulanan',
                filled: true,
                fillColor: AppColors.linen.withValues(alpha: 0.45),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 35),

            // TOMBOL SIMPAN PEMASUKAN
            SizedBox(
              width: double.infinity,
              height: 54,
              child: Obx(
                () => ElevatedButton(
                  onPressed: incomeController.isLoading.value
                      ? null
                      : saveIncome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepPine,
                    foregroundColor: AppColors.snow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const MonelyText(
                    text: 'Simpan Pemasukan',
                    color: AppColors.snow,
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
