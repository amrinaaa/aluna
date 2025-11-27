import 'package:papb_project/domain/models/user_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase.dart';

class AuthApi {
  Future<AppUser?> signUp(String email, String password, String username) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'display_name': username,
      },
    );

    final user = response.user;
    if (user != null) {
      final displayName = user.userMetadata?['display_name'] as String? ?? username;

      return AppUser(
        id: user.id,
        email: user.email ?? "",
        displayName: displayName,
      );
    }

    return null;
  }

  Future<AppUser?> signIn(String email, String password) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user != null) {
        final displayName = user.userMetadata?['display_name'] as String? ?? "";

        return AppUser(
          id: user.id,
          email: user.email ?? "",
          displayName: displayName,
        );
      }

      return null;
    } on AuthException {
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }
}