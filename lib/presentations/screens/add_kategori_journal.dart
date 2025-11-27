import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/colors.dart';
import '../widgets/textField.dart';
import '../widgets/uploadFoto.dart';
import '../widgets/title.dart';
import '../widgets/buttonApp.dart';
import '../../utils/validatorAddJournal.dart';

import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/journal_dao.dart';
import 'package:papb_project/data/remote/kategori_journal_remote.dart';
import 'package:papb_project/data/repositories/kategori_journal_repository.dart';

class AddKategoriJournalPage extends StatefulWidget {
  const AddKategoriJournalPage({super.key});

  @override
  State<AddKategoriJournalPage> createState() => _AddKategoriJournalPageState();
}

class _AddKategoriJournalPageState extends State<AddKategoriJournalPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  File? _coverImage;
  bool _isSaving = false;

  late final CategoryRepository _categoryRepository;

  @override
  void initState() {
    super.initState();
    final db = AppDatabase();
    _categoryRepository = CategoryRepository(
      CategoryApi(),
      JournalDao(db),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      try {
        await _categoryRepository.createCategory(
          name: _nameController.text,
          coverImagePath: _coverImage?.path,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Kategori berhasil ditambahkan!")),
          );
          context.pop(true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Gagal menyimpan kategori: ${e.toString()}")),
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
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(color: AppColors.primary),

        // --- PERBAIKAN DI SINI ---
        // 1. Pindahkan PageTitle ke dalam properti 'title'
        title: const PageTitle(title: "Tambah Kategori"),
        // 2. Atur agar judul tidak di tengah (rata kiri)
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 3. Hapus PageTitle dan SizedBox dari sini
              CustomTextField(
                controller: _nameController,
                labelText: "Nama Kategori",
                validator: AddJournalValidator.validateJudul,
              ),
              const SizedBox(height: 20),
              UploadCoverWidget(
                coverImage: _coverImage,
                onImagePicked: (file) {
                  setState(() {
                    _coverImage = file;
                  });
                },
                onDelete: () {
                  setState(() {
                    _coverImage = null;
                  });
                },
              ),
              const SizedBox(height: 20),
              AppButton(
                text: "Simpan",
                color: AppColors.primary,
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _saveCategory,
              )
            ],
          ),
        ),
      ),
    );
  }
}