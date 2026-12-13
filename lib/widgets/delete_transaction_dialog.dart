
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'monely_text.dart';

class DeleteTransactionDialog extends StatelessWidget {
  final String type;
  final String category;
  final String amount;
  final String date;

  const DeleteTransactionDialog({
    super.key,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.snow,
      scrollable: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),

      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // IKON HAPUS
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: AppColors.paleRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline,
                size: 36,
                color: AppColors.softRed,
              ),
            ),

            const SizedBox(height: 20),

            // JUDUL
            const MonelyText(
              text: 'Hapus Transaksi?',
              fontSize: 22,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // PESAN KONFIRMASI
            const MonelyText(
              text:
                  'Apakah kamu yakin ingin menghapus transaksi ini? Data yang dihapus tidak dapat dikembalikan.',
              fontSize: 13,
              color: AppColors.forestMoss,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // RINGKASAN TRANSAKSI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.linen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  MonelyText(
                    text: '$type • $category',
                    fontSize: 13,
                    color: AppColors.forestMoss,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: MonelyText(
                      text: amount,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  MonelyText(
                    text: date,
                    fontSize: 12,
                    color: AppColors.forestMoss,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // TOMBOL BATAL DAN HAPUS
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.forestMoss,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      child: const MonelyText(
                        text: 'Batal',
                        fontSize: 14,
                        color: AppColors.forestMoss,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.softRed,
                        foregroundColor: AppColors.snow,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                      ),
                      child: const MonelyText(
                        text: 'Hapus',
                        fontSize: 14,
                        color: AppColors.snow,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
