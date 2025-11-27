// lib/presentations/widgets/listJournal.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'statusData.dart';
import 'package:go_router/go_router.dart';
// HAPUS IMPORT INI KARENA TIDAK DIGUNAKAN DI SINI:
// import 'package:papb_project/presentations/widgets/konfirmasi.dart';

class JournalList extends StatelessWidget {
  final List<Journal> journals;
  final void Function(Journal journal)? onTap;
  final void Function(Journal journal)? onDelete;

  const JournalList({
    super.key,
    required this.journals,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (journals.isEmpty) {
      return const Center(
        child: StatusData(text: "Anda Belum Membuat Jurnal"),
      );
    }

    return ListView.separated(
      itemCount: journals.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final journal = journals[index];
        final formattedDate = DateFormat('dd MMMM yyyy').format(journal.createdAt);

        return InkWell(
          onTap: () {
            // Navigate to the detail page with the journal's ID
            context.push('/journal-detail/${journal.id}');
          },
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          journal.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        // Memanggil callback onDelete saat tombol ditekan
                        onPressed: () => onDelete?.call(journal),
                        tooltip: 'Hapus Jurnal',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Dibuat pada: $formattedDate",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}