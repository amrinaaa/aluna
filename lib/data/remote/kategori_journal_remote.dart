import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:papb_project/domain/models/kategori_journal_models.dart';

class CategoryApi {
  final _supabase = Supabase.instance.client;
  String? get currentUserId => _supabase.auth.currentUser?.id;

  static const String _bucketName = 'cover';

  Future<String?> uploadCoverImage(String localFilePath) async {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception("User not logged in.");
    }

    final File file = File(localFilePath);
    if (!file.existsSync()) {
      throw Exception("File tidak ditemukan di path lokal: $localFilePath");
    }

    final fileExt = file.path.split('.').last.split('?').first;

    final storagePath =
        '$userId/category_covers/${DateTime.now().millisecondsSinceEpoch}.$fileExt';

    try {
      await _supabase.storage.from(_bucketName).upload(
        storagePath,
        file,
        fileOptions: const FileOptions(
          cacheControl: '3600',
          upsert: false,
        ),
      );

      final publicUrl =
      _supabase.storage.from(_bucketName).getPublicUrl(storagePath);

      return publicUrl;
    } on StorageException catch (e) {
      throw Exception(
          "Gagal mengunggah file Kategori ke Supabase Storage: ${e.message}");
    } catch (e) {
      rethrow;
    }
  }

  Future<JournalCategory> addCategory({
    required String name,
    String? coverUrl,
  }) async {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception("User not logged in.");
    }

    try {
      final response = await _supabase.from('cat_journal').insert({
        'user_id': userId,
        'name': name,
        'cover_url': coverUrl,
      }).select().single();

      return JournalCategory.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception("Gagal menyimpan Kategori ke Supabase: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan saat menyimpan Kategori: $e");
    }
  }

  Future<List<JournalCategory>> getCategories() async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception("User not logged in.");
    }

    try {
      final response = await _supabase
          .from('cat_journal')
          .select('*')
          .eq('user_id', userId);

      return (response as List)
          .map((json) => JournalCategory.fromJson(json))
          .toList();
    } on PostgrestException catch (e) {
      throw Exception("Gagal mengambil Kategori dari Supabase: ${e.message}");
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _supabase.from('cat_journal').delete().eq('id', categoryId);
    } on PostgrestException catch (e) {
      throw Exception("Gagal menghapus Kategori dari Supabase: ${e.message}");
    }
  }
}

