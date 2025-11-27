import 'dart:io'; // <-- Diperlukan untuk File
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/domain/models/plan_models.dart' as domain;
import 'package:papb_project/presentations/screens/add_plan_viewmodel.dart';

import 'package:papb_project/theme/colors.dart';
import 'package:papb_project/presentations/widgets/buttonApp.dart';
import 'package:papb_project/presentations/widgets/textField.dart';
import 'package:papb_project/presentations/widgets/title.dart';
import 'package:papb_project/presentations/widgets/habit_edit_dialog.dart';

class AddPlanScreen extends StatelessWidget {
  const AddPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return ChangeNotifierProvider(
      create: (context) => AddPlanViewModel(
        context.read<PlanRepository>(),
      ),
      child: Consumer<AddPlanViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const PageTitle(title: "Buat Rencana Baru"),
              backgroundColor: AppColors.background,
              centerTitle: false,
            ),
            body: SingleChildScrollView(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Form(
                  key: viewModel.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [

                      CustomTextField(
                        controller: viewModel.titleController,
                        labelText: "Nama Rencana",
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Judul tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: viewModel.descController,
                        labelText: "Deskripsi",
                        validator: (value) => (value == null || value.isEmpty)
                            ? 'Deskripsi tidak boleh kosong'
                            : null,
                      ),
                      const SizedBox(height: 24),

                      _buildImagePicker(context, viewModel),
                      const SizedBox(height: 24),

                      _buildDatePicker(
                        context: context,
                        label: "Tanggal Mulai",
                        date: viewModel.startDate,
                        onTap: () =>
                            _selectDate(context, viewModel, isStartDate: true),
                      ),
                      const SizedBox(height: 16),
                      _buildDatePicker(
                        context: context,
                        label: "Tanggal Selesai",
                        date: viewModel.endDate,
                        onTap: () =>
                            _selectDate(context, viewModel, isStartDate: false),
                      ),
                      const SizedBox(height: 24),

                      const Text(
                        "Habits",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: viewModel.habits.length,
                        itemBuilder: (context, index) {
                          final habit = viewModel.habits[index];
                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Icon(
                                Icons.circle,
                                color: Color(int.parse(
                                    '0xFF${habit.colorHex.replaceAll('#', '')}')),
                              ),
                              title: Text(habit.title),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.red),
                                onPressed: () => viewModel.deleteHabit(index),
                              ),
                            ),
                          );
                        },
                      ),
                      Center(
                        child: TextButton.icon(
                          icon: const Icon(Icons.add, color: AppColors.primary),
                          label: const Text(
                            "Tambah Habit",
                            style: TextStyle(color: AppColors.primary),
                          ),
                          onPressed: () => _showHabitDialog(context, viewModel),
                        ),
                      ),
                      const SizedBox(height: 24),

                      AppButton(
                        text: "Simpan Rencana",
                        color: AppColors.primary,
                        isLoading: viewModel.isLoading,
                        onPressed: () => _savePlan(context, viewModel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showHabitDialog(
      BuildContext context, AddPlanViewModel viewModel) async {
    final domain.Habit? newHabit = await showDialog(
      context: context,
      builder: (_) => const HabitEditDialog(),
    );
    if (newHabit != null) {
      viewModel.addHabit(newHabit);
    }
  }

  Future<void> _selectDate(BuildContext context, AddPlanViewModel viewModel,
      {required bool isStartDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? viewModel.startDate : viewModel.endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      if (isStartDate) {
        viewModel.setStartDate(picked);
      } else {
        viewModel.setEndDate(picked);
      }
    }
  }

  Widget _buildDatePicker({
    required BuildContext context,
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 14, color: AppColors.secondary),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEE, dd MMMM yyyy').format(date),
                  style: const TextStyle(fontSize: 16),
                ),
                const Icon(Icons.calendar_month, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _savePlan(
      BuildContext context, AddPlanViewModel viewModel) async {
    try {
      await viewModel.savePlan();
      if (viewModel.errorMessage == null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rencana berhasil disimpan')),
        );
        context.pop();
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: ${viewModel.errorMessage}')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan: $e')),
        );
      }
    }
  }

  Widget _buildImagePicker(BuildContext context, AddPlanViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Gambar Sampul (Opsional)",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: viewModel.selectedImage == null
              ?

          TextButton.icon(
            icon:
            const Icon(Icons.image_search, color: AppColors.primary),
            label: const Text(
              "Pilih Gambar Sampul",
              style: TextStyle(color: AppColors.primary),
            ),
            onPressed: () =>
                viewModel.pickImage(),
          )
              :

          Stack(
            alignment: Alignment.topRight,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  viewModel.selectedImage!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.black
                      .withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.close,
                      color: AppColors.white, size: 20),
                  onPressed: () =>
                      viewModel.removeImage(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


