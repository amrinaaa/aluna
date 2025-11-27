import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/journal_dao.dart';
import 'package:papb_project/data/remote/journal_remote.dart';
import 'package:papb_project/data/remote/kategori_journal_remote.dart';
import 'package:papb_project/data/repositories/journal_repository.dart';
import 'package:papb_project/data/repositories/kategori_journal_repository.dart';
import 'package:papb_project/presentations/widgets/konfirmasi.dart';
import '../../theme/colors.dart';
import '../../utils/validatorAddJournal.dart';
import '../widgets/buttonApp.dart';
import '../widgets/dropdownKategori.dart';
import '../widgets/textField.dart';
import '../widgets/title.dart';

class EditJournalPage extends StatefulWidget {
  final String journalId;
  const EditJournalPage({super.key, required this.journalId});

  @override
  State<EditJournalPage> createState() => _EditJournalPageState();
}

class _EditJournalPageState extends State<EditJournalPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();

  String? _selectedCategory;
  bool _isSaving = false;
  bool _isLoadingData = true;

  late Stream<List<JournalCategory>> _categoriesStream;
  bool _isStreamInitialized = false;

  late final JournalRepository _journalRepository;
  late final CategoryRepository _categoryRepository;

  @override
  void initState() {
    super.initState();
    final db = AppDatabase();
    final journalDao = JournalDao(db);
    _journalRepository = JournalRepository(JournalApi(), journalDao);
    _categoryRepository = CategoryRepository(CategoryApi(), journalDao);

    _initializeData();
  }

  Future<void> _initializeData() async {

    final journal = await _journalRepository.getJournalById(widget.journalId);
    if (journal != null && mounted) {
      setState(() {
        _judulController.text = journal.title;
        _isiController.text = journal.content;
        _selectedCategory = journal.categoryId;
        _isLoadingData = false;
      });
    } else if (mounted) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memuat data jurnal.")),
      );
      context.pop();
    }

    final userId = JournalApi().currentUserId;
    if (userId != null) {
      setState(() {
        _categoriesStream = _categoryRepository.watchCategoriesByUserId(userId);
        _isStreamInitialized = true;
      });
    }
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        await _journalRepository.updateJournal(
          journalId: widget.journalId,
          title: _judulController.text,
          content: _isiController.text,
          categoryId: _selectedCategory,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Jurnal berhasil diperbarui')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan perubahan: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const PageTitle(title: "Edit Jurnal"),
        backgroundColor: AppColors.background,
        centerTitle: false,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                !_isStreamInitialized
                    ? const SizedBox.shrink()
                    : StreamBuilder<List<JournalCategory>>(
                  stream: _categoriesStream,
                  builder: (context, snapshot) {
                    final categories = snapshot.data ?? [];
                    return CategoryDropdown(
                      items: categories.map((c) => {"id": c.id, "name": c.name}).toList(),
                      selectedValue: _selectedCategory,
                      onChanged: (value) => setState(() => _selectedCategory = value),
                      onAdd: () => context.pushNamed('add-kategori-journal'),
                      onDelete: null,
                      label: "Kategori Jurnal",
                      emptyText: "Belum ada kategori jurnal",
                    );
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _judulController,
                  labelText: "Judul Jurnal",
                  validator: AddJournalValidator.validateJudul,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _isiController,
                  labelText: "Isi Jurnal",
                  validator: AddJournalValidator.validateIsi,
                ),
                const SizedBox(height: 16),
                AppButton(
                  text: "Simpan",
                  color: AppColors.primary,
                  isLoading: _isSaving,
                  onPressed: _saveChanges,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}