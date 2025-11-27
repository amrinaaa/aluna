import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'plan_dao.dart';
import 'habit_dao.dart';
import 'journal_dao.dart';
import 'user_dao.dart';

part 'app_database.g.dart';

class Users extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get username => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('JournalCategory')
class CatJournal extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get coverUrl => text().named('cover_url').nullable()();
  DateTimeColumn get createdAt =>
      dateTime().named('created_at').withDefault(currentDateAndTime)();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('Journal')
class Journals extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().named('created_at')();
  DateTimeColumn get updatedAt => dateTime().named('update_at')();
  TextColumn get categoryId => text()
      .named('category_id')
      .nullable()
      .references(CatJournal, #id, onDelete: KeyAction.setNull)();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlanEntry')
class Plans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.cascade)();

  TextColumn get coverUrl => text().nullable().named('cover_url')();
  TextColumn get localImagePath =>
      text().nullable().named('local_image_path')();
}

@DataClassName('HabitEntry')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get iconName => text()();
  TextColumn get colorHex => text()();
  IntColumn get targetPerDay => integer().withDefault(const Constant(1))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  IntColumn get planId =>
      integer().references(Plans, #id, onDelete: KeyAction.cascade)();
  TextColumn get userId => text()
      .named('user_id')
      .references(Users, #id, onDelete: KeyAction.cascade)();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(
  tables: [
    Users,
    CatJournal,
    Journals,
    Plans,
    Habits
  ],
  daos: [

    PlanDao,
    HabitDao,
    JournalDao,
    UserDao
  ],
)
class AppDatabase extends _$AppDatabase {
  static final AppDatabase _singleton = AppDatabase._internal();
  factory AppDatabase() {
    return _singleton;
  }

  AppDatabase._internal() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app.db'));
    return NativeDatabase.createInBackground(file);
  });
}

