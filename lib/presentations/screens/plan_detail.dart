import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:papb_project/presentations/screens/plan_detail_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/theme/colors.dart';
import 'package:papb_project/presentations/widgets/title.dart';
import 'package:papb_project/presentations/widgets/habit_edit_dialog.dart';
import 'package:papb_project/domain/models/plan_models.dart' as domain;
import 'package:papb_project/data/local/app_database.dart';

class PlanDetailScreen extends StatelessWidget {
  final int localPlanId;

  const PlanDetailScreen({super.key, required this.localPlanId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PlanDetailViewModel(
        context.read<PlanRepository>(),
        localPlanId,
      ),
      child: Consumer<PlanDetailViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: PageTitle(
                title: viewModel.isLoading
                    ? "Memuat..."
                    : (viewModel.plan?.title ?? "Detail Rencana"),
              ),
              backgroundColor: AppColors.background,
            ),
            body: _buildBody(context, viewModel),
          );
        },
      ),
    );
  }

  Future<void> _showAddHabitDialog(
      BuildContext context, PlanDetailViewModel viewModel) async {
    final domain.Habit? newHabit = await showDialog(
      context: context,
      builder: (_) => const HabitEditDialog(),
    );

    if (newHabit != null && context.mounted) {
      await viewModel.addNewHabit(newHabit);
      if (viewModel.errorMessage != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal menambah habit: ${viewModel.errorMessage}')),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Habit baru berhasil ditambahkan')),
        );
      }
    }
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context,
      PlanDetailViewModel viewModel, HabitEntry habit) async {
    final bool? confirmed = await showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Habit'),
          content: Text('Anda yakin ingin menghapus habit "${habit.title}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Batal'),
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
            ),
            TextButton(
              child: Text('Hapus', style: TextStyle(color: AppColors.red)),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await viewModel.deleteHabit(habit);
      if (viewModel.errorMessage != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Gagal menghapus habit: ${viewModel.errorMessage}')),
        );
      } else if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Habit berhasil dihapus')),
        );
      }
    }
  }

  Widget _buildBody(BuildContext context, PlanDetailViewModel viewModel) {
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

    if (viewModel.plan == null) {
      return const Center(child: Text("Rencana tidak ditemukan."));
    }

    final plan = viewModel.plan!;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (plan.coverUrl != null)
            Image.network(
              plan.coverUrl!,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  height: 250,
                  color: AppColors.grey.withOpacity(0.3),
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 250,
                  color: AppColors.grey.withOpacity(0.3),
                  child: const Icon(
                    Icons.broken_image,
                    color: AppColors.secondary,
                    size: 50,
                  ),
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.description ?? "Tidak ada deskripsi.",
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                _buildDateInfo("Mulai", plan.startDate),
                const SizedBox(height: 12),
                _buildDateInfo("Selesai", plan.endDate),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Habits Harian",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle,
                          color: AppColors.primary),
                      onPressed: () => _showAddHabitDialog(context, viewModel),
                    ),
                  ],
                ),
                _buildProgressSection(viewModel),
                _buildHabitList(context, viewModel),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateInfo(String label, DateTime date) {
    return Row(
      children: [
        Icon(Icons.calendar_month, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(
          "$label:",
          style: const TextStyle(fontSize: 16, color: AppColors.secondary),
        ),
        const SizedBox(width: 8),
        Text(
          DateFormat('EEE, dd MMMM yyyy').format(date),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildProgressSection(PlanDetailViewModel viewModel) {
    if (viewModel.totalHabitCount == 0) {
      return const SizedBox(height: 16);
    }

    final progress = viewModel.habitCompletionProgress;
    final percentage = (progress * 100).toInt();
    final textLabel =
        "$percentage% Selesai (${viewModel.completedHabitCount}/${viewModel.totalHabitCount})";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Progres Harian",
              style: TextStyle(
                fontSize: 16,
                color: AppColors.secondary,
              ),
            ),
            Text(
              textLabel,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: AppColors.grey.withOpacity(0.3),
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHabitList(BuildContext context, PlanDetailViewModel viewModel) {
    if (viewModel.habits.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text("Tidak ada habits untuk rencana ini.")),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: viewModel.habits.length,
      itemBuilder: (context, index) {
        final habit = viewModel.habits[index];
        final habitColor =
        Color(int.parse('0xFF${habit.colorHex.replaceAll('#', '')}'));

        return Card(
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Icon(
              Icons.circle,
              color: habitColor,
              size: 30,
            ),
            title: Text(habit.title, style: const TextStyle(fontSize: 16)),
            subtitle: Text("Target: ${habit.targetPerDay} kali sehari"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: habit.isCompleted,
                  activeColor: AppColors.primary,
                  onChanged: (bool? value) {
                    if (value != null) {
                      viewModel.toggleHabitCompletion(habit.id, value);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  onPressed: () {
                    _showDeleteConfirmationDialog(context, viewModel, habit);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
