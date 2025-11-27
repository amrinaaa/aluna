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

class AddJournalPage extends StatefulWidget {
  const AddJournalPage({super.key});

  @override
  State<AddJournalPage> createState() => _AddJournalPageState();
}

class _AddJournalPageState extends State<AddJournalPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();

  String? _selectedCategory;
  bool _isSaving = false;

  late Stream<List<JournalCategory>> _categoriesStream;
  bool _isStreamInitialized = false;

  late final JournalRepository _journalRepository;
  late final CategoryRepository _categoryRepository;

  String get _currentUserId {
    final userId = JournalApi().currentUserId;
    if (userId == null) {
      throw Exception("User not logged in.");
    }
    return userId;
  }

  @override
  void initState() {
    super.initState();
    final db = AppDatabase();
    final journalDao = JournalDao(db);

    _journalRepository = JournalRepository(JournalApi(), journalDao);
    _categoryRepository = CategoryRepository(CategoryApi(), journalDao);

    _initializeStream();
  }

  Future<void> _initializeStream() async {
    try {
      final userId = _currentUserId;
      setState(() {
        _categoriesStream = _categoryRepository.watchCategoriesByUserId(userId);
        _isStreamInitialized = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memulai: ${e.toString()}')),
        );
      }
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  void _goToAddCategory() {
    context.pushNamed('add-kategori-journal');
  }

  Future<void> _handleDeleteCategory(String categoryId, String categoryName) async {
    await showConfirmationDialog(
      context: context,
      title: 'Hapus Kategori',
      content: 'Apakah Anda yakin ingin menghapus kategori "$categoryName"?',
      confirmText: 'Hapus',
      confirmButtonColor: Colors.red,
      onConfirm: () async {
        try {
          await _categoryRepository.deleteCategory(categoryId);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Kategori berhasil dihapus')),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal menghapus kategori: ${e.toString()}')),
            );
          }
        }
      },
    );
  }

  void _simpanJurnal() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih Kategori terlebih dahulu.')),
        );
        return;
      }

      setState(() => _isSaving = true);

      try {
        await _journalRepository.createJournal(
          title: _judulController.text,
          content: _isiController.text,
          categoryId: _selectedCategory,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Jurnal ditambahkan')),
          );
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan jurnal: ${e.toString()}')),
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
        title: const PageTitle(title: "Tambah Jurnal"),
        backgroundColor: AppColors.background,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                !_isStreamInitialized
                    ? const Center(child: CircularProgressIndicator())
                    : StreamBuilder<List<JournalCategory>>(
                  stream: _categoriesStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting &&
                        _selectedCategory == null) {
                      return const Center(
                          child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Text("Error: ${snapshot.error}");
                    }

                    final categories = snapshot.data ?? [];

                    if (_selectedCategory == null &&
                        categories.isNotEmpty) {
                      _selectedCategory = categories.first.id;
                    } else if (_selectedCategory != null &&
                        !categories.any((c) => c.id == _selectedCategory)) {
                      _selectedCategory =
                      categories.isNotEmpty ? categories.first.id : null;
                    }

                    return CategoryDropdown(
                      items: categories
                          .map((c) => {"id": c.id, "name": c.name})
                          .toList(),
                      selectedValue: _selectedCategory,
                      onChanged: (value) {
                        setState(() => _selectedCategory = value);
                      },
                      onAdd: _goToAddCategory,
                      onDelete: (id) {
                        final category =
                        categories.firstWhere((c) => c.id == id);
                        _handleDeleteCategory(id, category.name);
                      },
                      label: "Kategori Jurnal",
                      emptyText: "Belum ada kategori jurnal",
                    );
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _judulController,
                  labelText: "Judul Jurnal",
                  keyboardType: TextInputType.multiline,
                  validator: AddJournalValidator.validateJudul,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _isiController,
                  labelText: "Isi Jurnal",
                  keyboardType: TextInputType.multiline,
                  validator: AddJournalValidator.validateIsi,
                ),
                const SizedBox(height: 16),
                AppButton(
                  text: "Simpan",
                  color: AppColors.primary,
                  isLoading: _isSaving,
                  onPressed: _simpanJurnal,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}