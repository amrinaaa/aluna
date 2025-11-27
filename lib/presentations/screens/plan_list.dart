// File: presentations/screens/plan_list_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/presentations/screens/plan_list_viewmodel.dart';
import 'package:papb_project/presentations/widgets/konfirmasi.dart';
import 'package:papb_project/presentations/widgets/statusData.dart';
import 'package:papb_project/presentations/widgets/title.dart';
import 'package:papb_project/theme/colors.dart';

class PlanListScreen extends StatelessWidget {
  const PlanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PlanListViewModel(
        context.read<PlanRepository>(),
        context.read<AuthRepository>(),
      ),
      child: Consumer<PlanListViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const PageTitle(title: "Daftar Plan & Habit"),
              backgroundColor: AppColors.background,
            ),
            body: _buildBody(context, viewModel),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // Sesuai permintaan: tombol tambah mengarah ke halaman add plan
                context.push('/add-plan');
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add, color: AppColors.white),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, PlanListViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Text(
          "Error: ${viewModel.errorMessage}",
          style: const TextStyle(color: AppColors.red),
        ),
      );
    }

    return StreamBuilder<List<PlanEntry>>(
      stream: viewModel.plansStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              "Error loading plans: ${snapshot.error}",
              style: const TextStyle(color: AppColors.red),
            ),
          );
        }

        final plans = snapshot.data ?? [];

        if (plans.isEmpty) {
          return const Center(
            child: StatusData(text: "Belum ada plan yang dibuat"),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: plans.length,
          itemBuilder: (context, index) {
            final plan = plans[index];
            return Card(
              elevation: 1,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: const Icon(Icons.checklist, color: AppColors.primary),
                ),
                title: Text(
                  plan.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(plan.description ?? "Tidak ada deskripsi"),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  onPressed: () => _confirmDelete(context, viewModel, plan),
                ),
                onTap: () {
                  // Navigasi ke detail plan saat di-klik
                  context.pushNamed(
                    'plan-detail',
                    pathParameters: {'id': plan.id.toString()},
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, PlanListViewModel viewModel, PlanEntry plan) async {
    await showConfirmationDialog(
      context: context,
      title: 'Hapus Plan',
      content: 'Anda yakin ingin menghapus plan "${plan.title}"? \nSemua habit di dalamnya juga akan terhapus.',
      confirmText: 'Hapus',
      onConfirm: () async {
        try {
          await viewModel.deletePlan(plan.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Plan berhasil dihapus')),
            );
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal menghapus plan: $e')),
            );
          }
        }
      },
    );
  }
}