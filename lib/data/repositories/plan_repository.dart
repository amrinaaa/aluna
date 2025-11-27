import 'package:drift/drift.dart';
import 'package:papb_project/domain/models/plan_models.dart' as domain;
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/habit_dao.dart';
import 'package:papb_project/data/local/plan_dao.dart';
import 'package:papb_project/data/remote/plan_remote.dart';
import 'dart:io';

class PlanRepository {
  final PlanApi planApi;
  final PlanDao planDao;
  final HabitDao habitDao;

  PlanRepository(this.planApi, this.planDao, this.habitDao);

  Stream<List<PlanEntry>> watchPlansByUserId(String userId) {
    return planDao.watchPlansByUserId(userId);
  }

  Stream<PlanEntry?> watchPlanById(int id) {
    return planDao.watchPlanById(id);
  }

  Stream<List<HabitEntry>> watchHabitsForPlan(int id) {
    return planDao.watchHabitsForPlan(id);
  }

  Future<void> updateHabitCompletion(int habitId, bool isCompleted) {
    return habitDao.updateHabitCompletion(habitId, isCompleted);
  }

  Future<void> createPlan(domain.Plan plan) async {
    final userId = planApi.currentUserId;
    if (userId == null) {
      throw Exception("User not logged in. Cannot create plan.");
    }

    final Map<String, String?> remoteData = await planApi.addPlanAndHabits(plan);
    final remoteId = remoteData['remoteId'];
    final coverUrl = remoteData['coverUrl'];

    if (remoteId == null) {
      throw Exception("Failed to get remote ID from API after creation.");
    }

    final planCompanion = PlansCompanion(
      title: Value(plan.title),
      description: Value(plan.description),
      startDate: Value(plan.startDate),
      endDate: Value(plan.endDate),
      userId: Value(userId),
      remoteId: Value(remoteId),
      coverUrl: Value(coverUrl),
      isSynced: const Value(true),
      localImagePath: Value(plan.localImageFile?.path),
    );

    final habitCompanions = plan.habits.map((habit) {
      return HabitsCompanion(
        title: Value(habit.title),
        iconName: Value(habit.iconName),
        colorHex: Value(habit.colorHex),
        targetPerDay: Value(habit.targetPerDay),
        userId: Value(userId),
        isSynced: const Value(true),
      );
    }).toList();

    try {
      await planDao.insertSyncedPlanWithHabits(planCompanion, habitCompanions);
    } catch (e) {
      throw Exception("Gagal menyimpan di database lokal setelah sinkronisasi: $e");
    }
  }

  Future<void> addNewHabitToPlan(int localPlanId, domain.Habit habit) async {
    final userId = planApi.currentUserId;
    if (userId == null) {
      throw Exception("User not logged in. Cannot add habit.");
    }

    try {
      final plan = await planDao.watchPlanById(localPlanId).first;
      if (plan == null) {
        throw Exception("Plan lokal tidak ditemukan.");
      }

      final remotePlanId = plan.remoteId;
      if (remotePlanId == null) {
        throw Exception("Plan belum ter-sinkronisasi, remoteId tidak ada.");
      }

      final newHabitRemoteId = await planApi.addSingleHabit(habit, remotePlanId);

      final habitCompanion = HabitsCompanion(
        planId: Value(localPlanId),
        remoteId: Value(newHabitRemoteId),
        title: Value(habit.title),
        iconName: Value(habit.iconName),
        colorHex: Value(habit.colorHex),
        targetPerDay: Value(habit.targetPerDay),
        userId: Value(userId),
        isSynced: const Value(true),
        isCompleted: const Value(false),
      );

      await habitDao.createHabit(habitCompanion);
    } catch (e) {
      throw Exception("Gagal memproses penambahan habit baru: $e");
    }
  }

  Future<void> deleteHabit(HabitEntry habit) async {
    try {
      if (habit.remoteId != null) {
        await planApi.deleteSingleHabit(habit.remoteId!);
      }
      await habitDao.deleteHabit(habit.id);
    } catch (e) {
      throw Exception("Gagal memproses penghapusan habit: $e");
    }
  }

  Future<void> deletePlan(int localPlanId) async {
    final plan = await planDao.watchPlanById(localPlanId).first;
    if (plan == null) {
      return;
    }

    try {
      if (plan.remoteId != null) {
        await planApi.deletePlan(plan.remoteId!);
      }
      await planDao.deletePlan(localPlanId);
    } catch (e) {
      throw Exception("Gagal memproses penghapusan plan: $e");
    }
  }
}
