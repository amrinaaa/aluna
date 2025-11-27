import 'package:drift/drift.dart';
import 'app_database.dart';

part 'plan_dao.g.dart';

@DriftAccessor(tables: [Plans, Habits])
class PlanDao extends DatabaseAccessor<AppDatabase> with _$PlanDaoMixin {
  PlanDao(AppDatabase db) : super(db);

  Future<int> insertSyncedPlanWithHabits(
      PlansCompanion plan, List<HabitsCompanion> habits) {
    return transaction(() async {

      final planId = await into(db.plans).insert(plan);

      for (final habit in habits) {
        await into(db.habits).insert(habit.copyWith(planId: Value(planId)));
      }
      return planId;
    });
  }

  Future<List<HabitEntry>> getHabitsForPlan(int localPlanId) {
    return (select(db.habits)..where((tbl) => tbl.planId.equals(localPlanId)))
        .get();
  }

  Stream<List<PlanEntry>> watchPlansByUserId(String userId) {
    return (select(db.plans)
      ..where((tbl) => tbl.userId.equals(userId))
      ..orderBy([
            (tbl) => OrderingTerm(expression: tbl.id, mode: OrderingMode.asc)
      ]))
        .watch();
  }

  Stream<PlanEntry?> watchPlanById(int id) {
    return (select(db.plans)..where((tbl) => tbl.id.equals(id)))
        .watchSingleOrNull();
  }

  Stream<List<HabitEntry>> watchHabitsForPlan(int localPlanId) {
    return (select(db.habits)..where((tbl) => tbl.planId.equals(localPlanId)))
        .watch();
  }

  Future<int> deletePlan(int id) {
    return transaction(() async {
      await (delete(db.habits)..where((tbl) => tbl.planId.equals(id))).go();
      return (delete(db.plans)..where((tbl) => tbl.id.equals(id))).go();
    });
  }

}

