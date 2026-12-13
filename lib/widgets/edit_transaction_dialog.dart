
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'monely_text.dart';

class EditTransactionDialog extends StatefulWidget {
  final bool isIncome;
  final int amount;
  final String category;
  final DateTime date;
  final String note;

  const EditTransactionDialog({
    super.key,
    required this.isIncome,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
  });

  @override
  State<EditTransactionDialog> createState() =>
      _EditTransactionDialogState();
}

class _EditTransactionDialogState
    extends State<EditTransactionDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nominalController;
  late final TextEditingController noteController;

  late String selectedCategory;
  late DateTime selectedDate;
  late List<String> categories;

  @override
  void initState() {
    super.initState();

    nominalController = TextEditingController(
      text: widget.amount.toString(),
    );

    noteController = TextEditingController(
      text: widget.note,
    );

    selectedCategory = widget.category;
    selectedDate = widget.date;

    categories = widget.isIncome
        ? [
            'Gaji',
            'Bonus',
            'Hadiah',
            'Beasiswa',
            'Penjualan',
            'Investasi',
            'Lainnya',
          ]
        : [
            'Makanan & Minuman',
            'Transportasi',
            'Belanja',
            'Pendidikan',
            'Tagihan',
            'Kesehatan',
            'Hiburan',
            'Lainnya',
          ];

    // Mempertahankan kategori lama jika berbeda
    // dari daftar kategori yang tersedia.
    if (!categories.contains(selectedCategory)) {
      categories.add(selectedCategory);
    }
  }

  @override
  void dispose() {
    nominalController.dispose();
    noteController.dispose();
    super.dispose();
  }

  // MEMILIH TANGGAL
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

  // FORMAT INPUT
  InputDecoration inputDecoration({
    String? hintText,
  }) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: AppColors.linen.withValues(alpha: 0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  // MENGEMBALIKAN DATA HASIL EDIT
  void saveChanges() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      EditTransactionResult(
        amount: int.parse(nominalController.text.trim()),
        category: selectedCategory,
        date: selectedDate,
        note: noteController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = widget.isIncome
        ? 'Pemasukan'
        : 'Pengeluaran';

    return AlertDialog(
      backgroundColor: AppColors.snow,
      scrollable: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),

      title: MonelyText(
        text: 'Edit $type',
        fontSize: 22,
        fontWeight: FontWeight.bold,
        textAlign: TextAlign.center,
      ),

      content: SizedBox(
        width: 340,
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: MonelyText(
                  text: 'Perbarui informasi transaksimu.',
                  fontSize: 13,
                  color: AppColors.forestMoss,
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 24),

              // NOMINAL
              MonelyText(
                text: 'Jumlah $type',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: nominalController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: inputDecoration(
                  hintText: '0',
                ).copyWith(
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(14),
                    child: MonelyText(
                      text: 'Rp',
                      color: AppColors.forestMoss,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                style: const TextStyle(
                  color: AppColors.deepPine,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                validator: (value) {
                  final amount = int.tryParse(value ?? '');

                  if (amount == null || amount <= 0) {
                    return 'Masukkan nominal yang valid.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // KATEGORI
              const MonelyText(
                text: 'Kategori',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                isExpanded: true,
                decoration: inputDecoration(),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: MonelyText(
                      text: category,
                      fontSize: 14,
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

              const SizedBox(height: 20),

              // TANGGAL
              const MonelyText(
                text: 'Tanggal',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),

              const SizedBox(height: 10),

              InkWell(
                onTap: pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.linen.withValues(
                      alpha: 0.6,
                    ),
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
                              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                          fontSize: 14,
                        ),
                      ),

                      const Icon(
                        Icons.edit_calendar_outlined,
                        color: AppColors.forestMoss,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // CATATAN
              const MonelyText(
                text: 'Catatan (Opsional)',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: noteController,
                maxLines: 3,
                decoration: inputDecoration(
                  hintText: 'Tambahkan catatan',
                ),
              ),
            ],
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const MonelyText(
            text: 'Batal',
            fontSize: 14,
            color: AppColors.forestMoss,
          ),
        ),

        ElevatedButton(
          onPressed: saveChanges,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.deepPine,
            foregroundColor: AppColors.snow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const MonelyText(
            text: 'Simpan Perubahan',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.snow,
          ),
        ),
      ],
    );
  }
}

// DATA HASIL EDIT
class EditTransactionResult {
  final int amount;
  final String category;
  final DateTime date;
  final String note;

  const EditTransactionResult({
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
  });
}
