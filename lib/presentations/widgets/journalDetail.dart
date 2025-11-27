import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../theme/colors.dart';

// Widget for the header (Category and Date) - Tidak ada perubahan
class JournalHeader extends StatelessWidget {
  final String? categoryName;
  final DateTime date;

  const JournalHeader({
    super.key,
    this.categoryName,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          categoryName ?? 'Tanpa Kategori',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        Text(
          DateFormat('d MMMM yyyy').format(date),
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

// Widget for displaying the journal's content - Tidak ada perubahan
class JournalContent extends StatelessWidget {
  final String title;
  final String content;

  const JournalContent({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            content,
            textAlign: TextAlign.justify,
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}

// Widget for the Floating Action Button
class EditJournalButton extends StatelessWidget {
  final VoidCallback onPressed;

  const EditJournalButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      // --- PERBAIKAN DI SINI ---
      // 1. Ganti warna background menjadi ungu
      backgroundColor: AppColors.primary,
      // 2. Ganti warna ikon menjadi putih
      foregroundColor: Colors.white,
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        // 3. Hapus border (garis tepi)
      ),
      child: const Icon(Icons.edit_outlined),
    );
  }
}