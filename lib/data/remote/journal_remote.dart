import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase.dart';
import 'package:papb_project/domain/models/journal_models.dart';

class JournalApi {
  String? get currentUserId => supabase.auth.currentUser?.id;

  Future<Journal> addJournal({
    required String title,
    required String content,
    String? categoryId,
  }) async {
    final userId = currentUserId;

    if (userId == null) {
      throw Exception("User not logged in.");
    }

    try {
      final response = await supabase.from('journals').insert({
        'user_id': userId,
        'title': title,
        'content': content,
        'category_id': categoryId,
      }).select().single();

      return Journal.fromJson(response);

    } on PostgrestException catch (e) {
      throw Exception("Gagal menyimpan Jurnal ke Supabase: ${e.message}");
    } catch (e) {
      throw Exception("Terjadi kesalahan saat menyimpan Jurnal: $e");
    }
  }

  Future<void> deleteJournal(String journalId) async {
    try {
      await supabase.from('journals').delete().eq('id', journalId);
    } on PostgrestException catch (e) {
      throw Exception("Gagal menghapus Jurnal dari Supabase: ${e.message}");
    }
  }

  Future<Journal> updateJournal({
    required String journalId,
    required String title,
    required String content,
    String? categoryId,
  }) async {
    try {
      final response = await supabase
          .from('journals')
          .update({
        'title': title,
        'content': content,
        'category_id': categoryId,
        'update_at': DateTime.now().toIso8601String(), // Perbarui timestamp
      })
          .eq('id', journalId)
          .select()
          .single();

      return Journal.fromJson(response);
    } on PostgrestException catch (e) {
      throw Exception("Gagal memperbarui Jurnal di Supabase: ${e.message}");
    }
  }
}