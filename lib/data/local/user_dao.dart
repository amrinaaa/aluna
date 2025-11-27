import 'package:drift/drift.dart';
import 'app_database.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(AppDatabase db) : super(db);

  Future<List<User>> getAllUsers() => select(users).get();

  Future<User?> getUserById(String id) {
    return (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertOrUpdateUser(UsersCompanion user) async {
    await into(users).insertOnConflictUpdate(user);
  }

  Future<bool> updateUser(UsersCompanion user) => update(users).replace(user);

  Future<int> deleteUser(String id) {
    return (delete(users)..where((u) => u.id.equals(id))).go();
  }

  Future<int> clearUsers() => delete(users).go();

  Future<User?> getLoggedInUser() {
    return (select(users)..limit(1)).getSingleOrNull();
  }
}