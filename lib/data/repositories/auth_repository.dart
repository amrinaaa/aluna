import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/user_dao.dart';
import 'package:papb_project/data/remote/auth_remote.dart';
import 'package:papb_project/domain/models/user_models.dart';

class AuthRepository {
  final AuthApi authApi;
  final UserDao userDao;

  AuthRepository(this.authApi, this.userDao);

  Future<AppUser?> register(String email, String password, String username) async {
    final user = await authApi.signUp(email, password, username);

    if (user != null) {
      await userDao.insertOrUpdateUser(
        UsersCompanion.insert(
          id: user.id,
          email: user.email,
          username: user.displayName,
        ),
      );
    }

    return user;
  }

  Future<AppUser?> login(String email, String password) async {
    final user = await authApi.signIn(email, password);

    if (user != null) {
      await userDao.insertOrUpdateUser(
        UsersCompanion.insert(
          id: user.id,
          email: user.email,
          username: user.displayName,
        ),
      );
    }

    return user;
  }

  Future<AppUser?> getLoggedInUser() async {
    final userEntry = await userDao.getLoggedInUser();

    if (userEntry != null) {
      return AppUser(
        id: userEntry.id,
        email: userEntry.email,
        displayName: userEntry.username,
      );
    }
    return null;
  }

  Future<void> logout() async {
    await authApi.signOut();
    await userDao.clearUsers();
  }
}