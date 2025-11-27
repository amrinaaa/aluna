import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/journal_dao.dart';
import 'package:papb_project/data/remote/journal_remote.dart';
import 'package:papb_project/data/remote/kategori_journal_remote.dart';
import 'package:papb_project/data/repositories/journal_repository.dart';
import 'package:papb_project/data/repositories/kategori_journal_repository.dart';
import '../../theme/colors.dart';
import '../widgets/journalDetail.dart';

class JournalDetailPage extends StatefulWidget {
  final String journalId;

  const JournalDetailPage({super.key, required this.journalId});

  @override
  State<JournalDetailPage> createState() => _JournalDetailPageState();
}

class _JournalDetailPageState extends State<JournalDetailPage> {
  late final JournalRepository _journalRepository;
  late final CategoryRepository _categoryRepository;
  late Stream<Journal?> _journalStream;

  @override
  void initState() {
    super.initState();
    final db = AppDatabase();
    final journalDao = JournalDao(db);
    _journalRepository = JournalRepository(JournalApi(), journalDao);
    _categoryRepository = CategoryRepository(CategoryApi(), journalDao);
    _journalStream = _journalRepository.watchJournalById(widget.journalId);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Journal?>(
      stream: _journalStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: BackButton(color: AppColors.primary),
            ),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: Text("Error: ${snapshot.error}")));
        }

        final journal = snapshot.data;

        if (journal == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.pop();
            }
          });
          return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(child: Text("Jurnal ini telah dihapus.")));
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: BackButton(color: AppColors.primary),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 80.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FutureBuilder<JournalCategory?>(
                    future: journal.categoryId != null
                        ? _categoryRepository.getCategoryById(journal.categoryId!)
                        : null,
                    builder: (context, categorySnapshot) {
                      final category = categorySnapshot.data;
                      return JournalHeader(
                          categoryName: category?.name, date: journal.createdAt);
                    },
                  ),
                  const SizedBox(height: 24),
                  JournalContent(title: journal.title, content: journal.content),
                ],
              ),
            ),
          ),
          floatingActionButton: EditJournalButton(
            onPressed: () {
              context.push('/edit-journal/${journal.id}');
            },
          ),
        );
      },
    );
  }
}