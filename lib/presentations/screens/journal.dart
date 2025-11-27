import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/journal_dao.dart';
import 'package:papb_project/data/local/user_dao.dart';
import 'package:papb_project/data/remote/auth_remote.dart';
import 'package:papb_project/data/remote/journal_remote.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/journal_repository.dart';
import 'package:papb_project/presentations/widgets/konfirmasi.dart';
import '../../theme/colors.dart';
import '../widgets/profileButton.dart';
import '../widgets/title.dart';
import '../widgets/listJournal.dart';

class JournalPage extends StatefulWidget {
  final String? categoryId;
  const JournalPage({super.key, this.categoryId});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  late Stream<List<Journal>> _journalsStream;
  bool _isStreamInitialized = false;

  late final JournalRepository _journalRepository;
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    final db = AppDatabase();
    _authRepository = AuthRepository(AuthApi(), UserDao(db));
    _journalRepository = JournalRepository(JournalApi(), JournalDao(db));

    _initializeStream();
  }

  Future<void> _initializeStream() async {
    final user = await _authRepository.getLoggedInUser();
    if (user != null && mounted) {
      setState(() {
        if (widget.categoryId != null) {
          _journalsStream =
              _journalRepository.watchJournalsByCategoryId(widget.categoryId!);
        } else {
          _journalsStream = _journalRepository.watchJournalsByUserId(user.id);
        }
        _isStreamInitialized = true;
      });
    }
  }

  Future<void> _handleDelete(Journal journal) async {
    await showConfirmationDialog(
      context: context,
      title: 'Hapus Jurnal',
      content: 'Apakah Anda yakin ingin menghapus jurnal "${journal.title}"?',
      confirmText: 'Hapus',
      confirmButtonColor: Colors.red,
      onConfirm: () async {
        try {
          await _journalRepository.deleteJournal(journal.id);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Jurnal berhasil dihapus')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal menghapus jurnal: ${e.toString()}')),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(color: AppColors.primary),

        title: const PageTitle(title: "Jurnalku"),
        centerTitle: false,

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 8),
          ProfileIcon(size: 36, onTap: () => context.push('/profile')),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: !_isStreamInitialized
                  ? const Center(child: CircularProgressIndicator())
                  : StreamBuilder<List<Journal>>(
                stream: _journalsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text("Gagal memuat data"));
                  }
                  final journals = snapshot.data ?? [];
                  if (journals.isEmpty) {
                    return Center(
                      child: Text(
                        widget.categoryId != null
                            ? "Belum ada jurnal di kategori ini"
                            : "Anda belum membuat jurnal",
                      ),
                    );
                  }

                  return JournalList(
                    journals: journals,
                    onTap: (journal) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Kamu membuka: ${journal.title}")),
                      );
                    },
                    onDelete: _handleDelete,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => context.push('/add-journal'),
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }
}