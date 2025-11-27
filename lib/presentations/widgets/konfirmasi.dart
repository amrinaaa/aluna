import 'package:flutter/material.dart';
import '../../theme/colors.dart'; // Sesuaikan path jika perlu

// ---------------------------------------------------
// BAGIAN 1: WIDGET DIALOG ANDA (SUDAH BENAR)
// ---------------------------------------------------
class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final String cancelText;
  final Color confirmButtonColor;
  final VoidCallback onConfirm;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onConfirm,
    this.confirmText = 'OK',
    this.cancelText = 'Batal',
    this.confirmButtonColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      title: Text(title),
      content: Text(content),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: Text(
            cancelText,
            style: const TextStyle(color: AppColors.grey),
          ),
        ),
        TextButton(
          onPressed: () {
            onConfirm();
            Navigator.of(context).pop(true);
          },
          child: Text(
            confirmText,
            style: TextStyle(color: confirmButtonColor),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------
// BAGIAN 2: FUNGSI HELPER (TARUH DI SINI)
// ---------------------------------------------------
Future<bool?> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String content,
  String confirmText = 'OK',
  String cancelText = 'Batal',
  Color confirmButtonColor = AppColors.primary,
  required VoidCallback onConfirm,
}) {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return ConfirmationDialog(
        title: title,
        content: content,
        onConfirm: onConfirm,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmButtonColor: confirmButtonColor,
      );
    },
  );
}