import 'package:drift/drift.dart';
import 'app_database.dart';

part 'habit_dao.g.dart';

@DriftAccessor(tables: [Habits])
class HabitDao extends DatabaseAccessor<AppDatabase> with _$HabitDaoMixin {

  HabitDao(AppDatabase db) : super(db);

  Future<int> createHabit(HabitsCompanion habit) {
    return into(db.habits).insert(habit);
  }

  Future<HabitEntry> getHabitById(int habitId) {
    return (select(db.habits)..where((tbl) => tbl.id.equals(habitId))).getSingle();
  }

  Future<bool> updateHabit(HabitsCompanion habit) {

    return update(db.habits).replace(habit);
  }

  Future<int> deleteHabit(int habitId) {
    return (delete(db.habits)..where((tbl) => tbl.id.equals(habitId))).go();
  }

  Future<int> updateHabitCompletion(int habitId, bool isCompleted) {
    return (update(db.habits)..where((tbl) => tbl.id.equals(habitId)))
        .write(HabitsCompanion(
      isCompleted: Value(isCompleted),
    ));
  }

}