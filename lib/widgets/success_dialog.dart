
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'monely_text.dart';

class SuccessDialog extends StatelessWidget {
  final String message;

  const SuccessDialog({
    super.key,
    required this.message,
  });

  static Future<void> show(
    BuildContext context, {
    required String message,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return SuccessDialog(message: message);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: _SuccessDialogContent(message: message),
    );
  }
}

class _SuccessDialogContent extends StatefulWidget {
  final String message;

  const _SuccessDialogContent({
    required this.message,
  });

  @override
  State<_SuccessDialogContent> createState() =>
      _SuccessDialogContentState();
}

class _SuccessDialogContentState
    extends State<_SuccessDialogContent> {
  @override
  void initState() {
    super.initState();

    Future.delayed(
      const Duration(milliseconds: 1500),
      () {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.snow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0.0,
                  end: 1.0,
                ),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutBack,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: Container(
                  width: 85,
                  height: 85,
                  decoration: const BoxDecoration(
                    color: AppColors.sageMist,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.deepPine,
                    size: 48,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const MonelyText(
                text: 'Berhasil!',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.deepPine,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              MonelyText(
                text: widget.message,
                fontSize: 14,
                color: AppColors.forestMoss,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
