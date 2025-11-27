import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class CardImage extends StatelessWidget {
  final String? imageUrl;
  final String title;
  final bool isJournal; // true = jurnal, false = plan
  final VoidCallback onTap;

  const CardImage({
    super.key,
    required this.title,
    required this.onTap,
    this.imageUrl,
    this.isJournal = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withOpacity(0.5), // Shadow warna secondary dengan opacity 0.5
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: imageUrl != null
                  ? ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
                  : Center(
                child: Icon(
                  isJournal ? Icons.book : Icons.event_note,
                  size: 48,
                  color: AppColors.grey,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Title dengan background
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2), // background label
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
