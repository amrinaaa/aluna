import 'package:drift/drift.dart';
import 'app_database.dart';

@DataClassName('HabitProgressEntry')
class HabitProgress extends Table {
  @override
  String get tableName => 'habit_progress';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get habitId => integer().references(Habits, #id)();

  DateTimeColumn get completedDate => dateTime()();
}