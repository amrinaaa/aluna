// File: presentations/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/presentations/screens/notifications_viewmodel.dart';
import 'package:papb_project/presentations/widgets/statusData.dart';
import 'package:papb_project/presentations/widgets/title.dart';
import 'package:papb_project/theme/colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => NotificationsViewModel(
        context.read<PlanRepository>(),
        context.read<AuthRepository>(),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const PageTitle(title: "Notifikasi"),
          backgroundColor: AppColors.background,
        ),
        body: Consumer<NotificationsViewModel>(
          builder: (context, viewModel, child) {
            return _buildBody(context, viewModel);
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotificationsViewModel viewModel) {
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

    if (viewModel.expiredPlans.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 64,
              color: AppColors.secondary,
            ),
            SizedBox(height: 16),
            StatusData(
              text: "Tidak ada notifikasi",
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.expiredPlans.length,
      itemBuilder: (context, index) {
        final plan = viewModel.expiredPlans[index];
        final formattedDate = DateFormat('EEE, dd MMM yyyy').format(plan.endDate);

        return Card(
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.event_available_rounded, color: AppColors.white, size: 20),
            ),
            title: Text(
              "Rencana '${plan.title}' telah Selesai",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("Berakhir pada: $formattedDate"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigasi ke detail plan saat notifikasi di-klik
              context.pushNamed(
                'plan-detail',
                pathParameters: {'id': plan.id.toString()},
              );
            },
          ),
        );
      },
    );
  }
}