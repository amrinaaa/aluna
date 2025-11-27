import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:papb_project/domain/models/plan_models.dart';

class PlanApi {
  final _supabase = Supabase.instance.client;

  String? get currentUserId => _supabase.auth.currentUser?.id;

  static const String _bucketName = 'cover';

  Future<Map<String, String?>> addPlanAndHabits(Plan plan) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception("User not logged in.");
    }

    String? coverUrl;

    if (plan.localImageFile != null) {
      try {
        final file = plan.localImageFile!;
        final fileExt = file.path.split('.').last;
        final fileName =
            '$userId/plan_covers/${DateTime.now().millisecondsSinceEpoch}.$fileExt';

        await _supabase.storage.from(_bucketName).upload(
          fileName,
          file,
          fileOptions:
          const FileOptions(cacheControl: '3600', upsert: false),
        );

        coverUrl = _supabase.storage.from(_bucketName).getPublicUrl(fileName);
      } catch (e) {
        print("Gagal mengunggah gambar: $e");
        throw Exception("Gagal mengunggah gambar: $e");
      }
    }

    final planData = {
      'user_id': userId,
      'title': plan.title,
      'description': plan.description,
      'start_date': plan.startDate.toIso8601String(),
      'end_date': plan.endDate.toIso8601String(),
      'cover_url': coverUrl,
    };

    try {
      final planResponse = await _supabase
          .from('plans')
          .insert(planData)
          .select('id')
          .single();

      final newPlanId = planResponse['id'] as String;

      if (newPlanId.isEmpty) {
        throw Exception("Failed to create plan, no ID returned.");
      }

      if (plan.habits.isNotEmpty) {
        final List<Map<String, dynamic>> habitsData = [];
        for (var habit in plan.habits) {
          habitsData.add({
            'user_id': userId,
            'plan_id': newPlanId,
            'title': habit.title,
            'icon_name': habit.iconName,
            'color_hex': habit.colorHex,
            'target_per_day': habit.targetPerDay,
          });
        }
        await _supabase.from('habits').insert(habitsData);
      }

      return {'remoteId': newPlanId, 'coverUrl': coverUrl};
    } on PostgrestException catch (e) {
      throw Exception("Gagal menyimpan Rencana ke Supabase: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan saat menyimpan Rencana: $e");
    }
  }

  Future<String> addSingleHabit(Habit habit, String remotePlanId) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception("User not logged in.");
    }

    final habitData = {
      'user_id': userId,
      'plan_id': remotePlanId,
      'title': habit.title,
      'icon_name': habit.iconName,
      'color_hex': habit.colorHex,
      'target_per_day': habit.targetPerDay,
    };

    try {
      final response = await _supabase
          .from('habits')
          .insert(habitData)
          .select('id')
          .single();

      final newHabitId = response['id'] as String;
      if (newHabitId.isEmpty) {
        throw Exception("Failed to create habit, no ID returned.");
      }
      return newHabitId;
    } on PostgrestException catch (e) {
      throw Exception("Gagal menyimpan Habit ke Supabase: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan saat menyimpan Habit: $e");
    }
  }

  Future<void> deleteSingleHabit(String remoteHabitId) async {
    try {
      await _supabase.from('habits').delete().match({'id': remoteHabitId});
    } on PostgrestException catch (e) {
      throw Exception("Gagal menghapus habit dari Supabase: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan saat menghapus habit: $e");
    }
  }

  Future<void> deletePlan(String remotePlanId) async {
    try {
      await _supabase.from('habits').delete().match({'plan_id': remotePlanId});
      await _supabase.from('plans').delete().match({'id': remotePlanId});
    } on PostgrestException catch (e) {
      throw Exception("Gagal menghapus plan dari Supabase: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan saat menghapus plan: $e");
    }
  }
}
